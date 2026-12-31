-- Ekonomi ve legal mesleklerin gerçek sunucuda çalışan denemeleri. Kullanımı sunucu_testi.lua ile aynı; komut: "ekotest".
local failed = 0
local function check(name, ok)
	if not ok then failed = failed + 1 end
	outputServerLog((ok and "[TEST] ok   " or "[TEST] HATA ") .. name)
end

EkonomiTest = {steps = {}}
function EkonomiTest.add(name, fn) table.insert(EkonomiTest.steps, {name, fn}) end

-- Veritabanında gerçek karakter, oyunda taklit oyuncu. DatabasePlayer ve Player yöntemlerini aynen kullanır.
function EkonomiTest.player(id, hours)
	sql:queryExec("INSERT IGNORE INTO ??_account (Id, Name) VALUES (?, ?)", sql:getPrefix(), id, "eko_test_" .. id)
	sql:queryExec("INSERT IGNORE INTO ??_character (Id) VALUES (?)", sql:getPrefix(), id)
	local player = DatabasePlayer:new(id)
	player:load(true)
	player.sent = {}
	for name, fn in pairs(Player) do
		if type(fn) == "function" and rawget(DatabasePlayer, name) == nil and not name:find("^send") then player[name] = fn end
	end
	player.isActive = function() return true end
	player.setPrivateSync = function(_, k, v) player.sync = player.sync or {} player.sync[k] = v end
	player.setPublicSync = player.setPrivateSync
	player.triggerEvent = function(_, ...) table.insert(player.sent, {...}) end
	player.isDead = function() return false end
	player.getPlayTime = function() return (hours or 20) * 60 end
	player.setPlayerMoney = nil
	for _, name in ipairs({"sendError", "sendInfo", "sendSuccess", "sendWarning", "sendShortMessage", "sendMessage"}) do
		player[name] = function(_, text) player.message = text end
	end
	player.setMoney = function(self, money) self.m_Money = money end
	player.givePoints = function() end
	player.getName = function() return "test" .. id end
	player.getLocale = function() return "de" end
	return player
end

EkonomiTest.add("para ve XP", function()
	local p = EkonomiTest.player(900001)
	p.m_BlackMoney, p.m_JobXP, p.m_Permits, p.m_BadLuck = 0, {}, {}, 0
	check("kara para verildi", p:giveBlackMoney(1500.7, "deneme") == 1500 and p:getBlackMoney() == 1500)
	check("yetmeyince alınmıyor", p:takeBlackMoney(1501) == false and p:getBlackMoney() == 1500)
	check("eksi ve NaN reddedildi", p:giveBlackMoney(-5) == 0 and p:takeBlackMoney(-5) == false and p:giveBlackMoney(0 / 0) == 0)
	check("taşıma sınırı", p:giveBlackMoney(60000) == 48500 and p:getBlackMoney() == 50000)
	local q = EkonomiTest.player(900002)
	q.m_BlackMoney = 0
	check("elden ele", p:transferBlackMoney(q, 20000) and p:getBlackMoney() == 30000 and q:getBlackMoney() == 20000)
	check("alıcıya sığmıyorsa geçmiyor", p:transferBlackMoney(q, 30000) and not q:transferBlackMoney(q, 1) and q:getBlackMoney() == 50000)
	check("el koyma", q:seizeBlackMoney() == 50000 and q:getBlackMoney() == 0)
	check("seviye eşikleri", getJobXPForLevel(3) == 178 and getJobXPForLevel(5) == 711 and getJobXPForLevel(7) == 1600 and getJobXPForLevel(10) == 3600
		and getJobLevelFromXP(177.9) == 2 and getJobLevelFromXP(178) == 3 and getJobLevelFromXP(99999) == 10)
	p:giveJobXP("pizza", 711) p:setPermit("av", true) p.m_BlackMoney = 123 p:saveEconomy()
	local again = sql:queryFetchSingle("SELECT * FROM ??_player_economy WHERE Id = 900001", sql:getPrefix())
	check("kayıt ve yükleme", again.BlackMoney == 123 and fromJSON(again.JobXP).pizza == 711 and fromJSON(again.Permits).av == true and p:getJobXPLevel("pizza") == 5)
	check("yeni oyuncu koruması", EkonomiTest.player(900003, 4.9):isNewbieProtected() and not p:isNewbieProtected())

	local sum, counts, bad = 0, {}, 0
	for i = 1, 100000 do local f, _ f, _, bad = PlayerEconomy.drawLuck(bad) sum = sum + f counts[f] = (counts[f] or 0) + 1 end
	check(("şans ortalaması 1,185 civarı (%.3f)"):format(sum / 100000), math.abs(sum / 100000 - 1.185) < 0.03 and counts[6] > 700 and counts[6] < 1300)
	check("40 şanssız işten sonra büyük iş", PlayerEconomy.drawLuck(40) == 2.5)

	local bank = p:getBankMoney()
	local paid = p:payForJob("pizza", {performance = 9, noLuck = true})
	check("ödeme: taban x performans x seviye - vergi", paid == math.floor(100 * 1.3 * getJobLevelFactor(5) * 0.9) and p:getBankMoney() == bank + paid)
	check("XP iş başına", p:getJobXP("pizza") == 715)
	local before = p:getBlackMoney()
	check("suç kara para öder", p:payForJob("suc", {base = 1000, noLuck = true}) == 1000 and p:getBlackMoney() == before + 1000)
end)

addCommandHandler("ekotest", function()
	for _, step in ipairs(EkonomiTest.steps) do
		local ok, err = pcall(step[2])
		if not ok then check(step[1] .. ": " .. tostring(err), false) end
	end
	outputServerLog(("[TEST] bitti, %d hata"):format(failed))
	failed = 0
end)
