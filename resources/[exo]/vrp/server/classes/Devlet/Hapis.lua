-- Hapis hayatı: kalan süre, NPC avukat, hapis işi ve firar kaydı.
Hapis = {}

local ISLER = {
	mutfak = {ad = "Mutfak", alt = "Tabakları küçükten büyüğe diz", oyun = "siralama"},
	atolye = {ad = "Atölye", alt = "Döşeme dik", oyun = "dikis"},
	camasir = {ad = "Çamaşırhane", alt = "Ütüyü ritimle bas", oyun = "ritim"},
}

function Hapis.icerideMi(player)
	return player.m_JailTime and player.m_JailTime > 0 and isTimer(player.m_JailTimer)
end

function Hapis.kalan(player)
	if not Hapis.icerideMi(player) then return 0 end
	return math.ceil(getTimerDetails(player.m_JailTimer) / 1000)
end

function Hapis.sureKur(player, saniye)
	if isTimer(player.m_JailTimer) then killTimer(player.m_JailTimer) end
	player.m_JailStart = getRealTime().timestamp
	player.m_JailTimer = setTimer(function()
		if isElement(player) and player:getData("inJail") then
			FactionState:getSingleton():freePlayer(player)
		end
	end, math.max(1, saniye) * 1000, 1)
end

function Hapis.azalt(player, saniye)
	local kalan = Hapis.kalan(player) - saniye
	if kalan <= 5 then
		FactionState:getSingleton():freePlayer(player)
		return
	end
	player.m_JailTime = math.max(1, math.ceil(kalan / 60))
	Hapis.sureKur(player, kalan)
	player:triggerEvent("playerJailTimeChanged", kalan)
end

function Hapis.ceza(player)
	return sql:queryFetchSingle("SELECT * FROM ??_criminal_records WHERE PlayerId = ? ORDER BY Id DESC LIMIT 1", sql:getPrefix(), player:getId())
end

function Hapis.ekran(player)
	if not Hapis.icerideMi(player) then return player:sendError("Hapiste değilsin.") end
	local ceza = Hapis.ceza(player)
	if not ceza then return end
	local ucret = ceza.Minutes * HAPIS.avukatUcreti
	local isUst = ceza.Minutes * 60 * HAPIS.isUstSinir
	local satirlar = {{id = "avukat", ad = "Avukat tut", alt = ("Ceza yüzde %d azalır"):format(HAPIS.avukatIndirimi * 100), sag = ucret .. " $",
		kapali = ceza.Lawyer == 1 and "Avukatını kullandın" or nil}}
	for _, anahtar in ipairs({"mutfak", "camasir", "atolye"}) do
		local is = ISLER[anahtar]
		satirlar[#satirlar + 1] = {id = anahtar, ad = is.ad, alt = is.alt, sag = ("-%d sn"):format(HAPIS.isIndirimi),
			kapali = ceza.WorkSeconds >= isUst and "Cezanın yarısını çalışarak indirdin" or nil}
	end
	satirlar[#satirlar + 1] = {id = "ihbar", ad = "Muhbirlik", alt = "Doğru bilgi cezayı yüzde 30 indirir, yanlış bilgi yüzde 20 artırır",
		kapali = Informant.bekleyen(player:getId()) and "Verdiğin bilgi araştırılıyor" or nil}

	DevletEkran.liste(player, {baslik = "Cezaevi", alt = ("Kalan süre: %d dk. Suç: %s"):format(math.ceil(Hapis.kalan(player) / 60), ceza.Crimes),
		satirlar = satirlar, tuslar = {{is = "sec", e = "Seç"}}}, function(p, _, id)
		if not Hapis.icerideMi(p) then return end
		if id == "avukat" then Hapis.avukat(p)
		elseif id == "ihbar" then Informant.form(p)
		else Hapis.calis(p, id) end
	end)
end

function Hapis.avukat(player)
	local ceza = Hapis.ceza(player)
	if ceza.Lawyer == 1 then return end
	local ucret = ceza.Minutes * HAPIS.avukatUcreti
	if player:getBankMoney() < ucret then return player:sendError(("Avukat %d $ istiyor, bankada bu kadar yok."):format(ucret)) end
	if not player:transferBankMoney(BankServer.get("faction.state"), ucret, "Avukat ücreti", "Faction", "Avukat") then return end
	sql:queryExec("UPDATE ??_criminal_records SET Lawyer = 1 WHERE Id = ?", sql:getPrefix(), ceza.Id)
	player:sendSuccess("Avukat cezanı indirtti.")
	Hapis.azalt(player, math.floor(ceza.Minutes * 60 * HAPIS.avukatIndirimi))
end

function Hapis.calis(player, anahtar)
	local is = ISLER[anahtar]
	if PrisonBreakManager:getSingleton():getCurrent() then return player:sendError("Alarm varken iş yok.") end
	local gecen = getTickCount() - (player.m_HapisIs or -HAPIS.isBekleme * 1000)
	if gecen < HAPIS.isBekleme * 1000 then
		return player:sendError(("Sıradaki iş için %d saniye bekle."):format(math.ceil(HAPIS.isBekleme - gecen / 1000)))
	end
	DevletMinigame.basla(player, is.oyun, is.ad, function(p, basari)
		if not Hapis.icerideMi(p) then return end
		p.m_HapisIs = getTickCount()
		local ceza = Hapis.ceza(p)
		local pay = math.floor(math.min(HAPIS.isIndirimi * basari, ceza.Minutes * 60 * HAPIS.isUstSinir - ceza.WorkSeconds))
		if pay <= 0 then return p:sendInfo("Bu iş cezadan düşmedi.") end
		sql:queryExec("UPDATE ??_criminal_records SET WorkSeconds = WorkSeconds + ? WHERE Id = ?", sql:getPrefix(), pay, ceza.Id)
		p:sendSuccess(("Cezandan %d saniye düştü."):format(pay))
		Hapis.azalt(p, pay)
	end)
end

-- Firar ----------------------------------------------------------------------

function Hapis.firar(player)
	local dakika = math.max(1, math.ceil(Hapis.kalan(player) / 60))
	sql:queryExec("REPLACE INTO ??_fugitives (PlayerId, Minutes, Date) VALUES (?, ?, ?)", sql:getPrefix(), player:getId(), dakika, getRealTime().timestamp)
	player.m_Firari = true
end

function Hapis.girisDenetle(player)
	player.m_Firari = CriminalRecord.getFugitive(player:getId()) and true or nil
end

-- Yakalanana kadar aranır: yıldız zamanla silinse bile firari 4 yıldızın altına inmez.
setTimer(function()
	for _, player in pairs(getElementsByType("player")) do
		if player.m_Firari and player:isLoggedIn() and not Hapis.icerideMi(player) and player:getWanteds() < 4 then player:setWanteds(4) end
	end
end, 60 * 1000, 0)

-- Yakalama primi: polis ve jandarma. Yalnız sunucunun gördüğü yıldızlar sayılır, kişi başına günde bir kez.
function Hapis.yakalamaPrimi(polis, player)
	local yildiz = CriminalRecord.verifiedWanteds(player)
	if polis == player then return end
	if yildiz <= 0 then
		polis:sendInfo("Bu yakalamada prim yok: yıldızların hepsi elle verilmiş.")
		return StateCareer.addTask(polis)
	end
	DevletKazanc.ode(polis, "yakalama", {taban = DEVLET_PRIM.yakalama[1] + yildiz * DEVLET_PRIM_YILDIZ, hedefId = player:getId()})
	if yildiz >= 3 then RaidEvidence.add(2, "Yakalama") end
end

addCommandHandler("hapis", function(player) if player:isLoggedIn() then Hapis.ekran(player) end end)
