-- Devlet tarafının gerçek sunucuda çalışan denemeleri. Kullanımı sunucu_testi.lua ile aynı; komut: "devlettest".
-- Oyuncular taklit, veritabanı ve kod gerçektir. Boş bir TEST veritabanıyla kullan.
local failed = 0
local function check(name, ok)
	if not ok then failed = failed + 1 end
	outputServerLog((ok and "[TEST] ok   " or "[TEST] HATA ") .. name)
end

local gercek = {isElement = isElement, getElementPosition = getElementPosition, getElementsByType = getElementsByType, getTickCount = getTickCount,
	instanceof = instanceof, takeAllWeapons = takeAllWeapons}
local rutbe = Faction.getPlayerRank
local kisiler, ilerleme, sahte = {}, 0, {}

local function sahteKur()
	isElement = function(e) if e ~= nil and sahte[e] then return true end return gercek.isElement(e) end
	getElementPosition = function(e) if e ~= nil and sahte[e] then return e.yer.x, e.yer.y, e.yer.z end return gercek.getElementPosition(e) end
	getElementsByType = function(t, ...) if t == "player" then return kisiler end return gercek.getElementsByType(t, ...) end
	Faction.getPlayerRank = function(self, p) return rutbe(self, type(p) == "table" and p:getId() or p) end
	takeAllWeapons = function() end
	instanceof = function(e, ...)
		local s = e ~= nil and sahte[e]
		if s then sahte[e] = nil end
		local sonuc = gercek.instanceof(e, ...)
		if s then sahte[e] = true end
		return sonuc
	end
	getTickCount = function() return gercek.getTickCount() + ilerleme end
end

local function sahteBitir()
	Faction.getPlayerRank = rutbe
	for ad, fn in pairs(gercek) do _G[ad] = fn end
end

local function oyuncu(id)
	local pre = sql:getPrefix()
	sql:queryExec("DELETE FROM ??_state_career WHERE PlayerId = ?", pre, id)
	sql:queryExec("DELETE FROM ??_criminal_records WHERE PlayerId = ?", pre, id)
	sql:queryExec("DELETE FROM ??_fugitives WHERE PlayerId = ?", pre, id)
	sql:queryExec("DELETE FROM ??_informant_tips WHERE PlayerId = ?", pre, id)
	sql:queryExec("DELETE FROM ??_state_rewards WHERE Target = ?", pre, id)
	sql:queryExec("INSERT IGNORE INTO ??_account (Id, Name) VALUES (?, ?)", pre, id, "devlet_test_" .. id)
	sql:queryExec("INSERT IGNORE INTO ??_character (Id) VALUES (?)", pre, id)
	sql:queryExec("UPDATE ??_character SET FactionId = 0, WantedLevel = 0 WHERE Id = ?", pre, id)
	StateCareer.Map[id] = nil
	local p = DatabasePlayer:new(id)
	p:load(true)
	for name, fn in pairs(Player) do
		if type(fn) == "function" and rawget(DatabasePlayer, name) == nil and not name:find("^send") then p[name] = fn end
	end
	sahte[p] = true
	p.yer, p.veri, p.olay = Vector3(0, 0, 0), {}, {}
	p.m_HasDrivingLicense = true
	p.isActive, p.isLoggedIn, p.isDead = function() return true end, function() return true end, function() return false end
	p.getPosition, p.getInterior, p.getDimension = function(self) return self.yer end, function() return 0 end, function() return 0 end
	p.setCorrectSkin, p.setFactionDuty = function() end, function(self, d) self.gorevde = d end
	p.setPosition, p.setInterior, p.setDimension = function(self, v) self.yer = v end, function() end, function() end
	p.getData, p.setData = function(self, k) return self.veri[k] end, function(self, k, v) self.veri[k] = v end
	p.setPrivateSync = function(self, k, v) self.veri[k] = v end
	p.setPublicSync = p.setPrivateSync
	p.getPublicSync = p.getData
	p.isFactionDuty = function(self) return self.gorevde end
	p.getSerial = function() return "DEVLET-TEST-" .. id end
	p.getPlayTime = function() return 20 * 60 end
	p.getName = function() return "devlet_test_" .. id end
	p.getLocale = function() return "de" end
	p.setWanteds = function(self, n) self.yildiz = n end
	p.getWanteds = function(self) return self.yildiz or 0 end
	p.getCrimes = function() return {} end
	p.givePoints, p.giveAchievement, p.reloadBlips = function() end, function() end, function() end
	p.triggerEvent = function(self, ad, ...) self.olay[ad] = {...} end
	for _, name in ipairs({"sendError", "sendInfo", "sendSuccess", "sendWarning", "sendShortMessage", "sendMessage"}) do
		p[name] = function(self, text) self.mesaj = text end
	end
	p.setFaction = DatabasePlayer.setFaction
	DatabasePlayer.Map[id] = p
	kisiler[#kisiler + 1] = p
	return p
end

-- Olayı oyuncudan gelmiş gibi işler
local function gonder(p, olay, ...)
	for _, fn in ipairs(getEventHandlers(olay, root)) do
		client, source = p, p
		fn(...)
	end
	client, source = nil, nil
end

local function ekran(p) return p.olay.devletEkranAc or {} end
local function bas(p, is, id) gonder(p, "devletEkranCevap", ekran(p)[1], is, id) end

local adimlar = {}
local function adim(ad, fn) adimlar[#adimlar + 1] = {ad, fn} end

adim("başvuru ve sınav", function()
	local p = oyuncu(910001)
	p.getPlayTime = function() return 60 end
	StateCareer.basvuruEkrani(p)
	check("az oynayan başvuramaz", ekran(p)[3].satirlar[1].kapali ~= nil)
	p.getPlayTime = function() return 20 * 60 end
	StateCareer.basvuruEkrani(p)
	check("üç meslek açık", #ekran(p)[3].satirlar == 3 and not ekran(p)[3].satirlar[1].kapali)
	bas(p, "sec", "polis")
	check("başvuru kaydı", StateCareer.get(910001).Stage == "yazili")
	bas(p, "basla", "surus")
	check("aşama atlanamaz", StateCareer.get(910001).Stage == "yazili" and not p.m_DevletRota)
	bas(p, "basla", "yazili")
	bas(p, "cevap", "s9")
	check("olmayan şık sayılmaz", p.m_DevletSinav.no == 1)
	for i = 1, 20 do bas(p, "cevap", "s1") if not p.m_DevletSinav then break end end
	local r = StateCareer.get(910001)
	check("rastgele cevapla kalınır ve kilitlenir", r.Stage == "yazili" and r.ExamLock > getRealTime().timestamp)
	r.ExamLock = 0
	StateCareer.basvuruEkrani(p)
	bas(p, "basla", "yazili")
	for i = 1, 20 do bas(p, "cevap", p.m_DevletSinav.cevap) end
	check("doğru cevapla geçilir", r.Stage == "surus" and r.ExamLock == 0)

	r.Stage = "beceri"
	StateCareer.basvuruEkrani(p)
	bas(p, "basla", "beceri")
	gonder(p, "devletMinigameBitti", p.olay.devletMinigameAc[1], 16)
	check("anında biten atış sayılmaz", r.Stage == "beceri")
	bas(p, "basla", "beceri")
	ilerleme = ilerleme + 20000
	gonder(p, "devletMinigameBitti", p.olay.devletMinigameAc[1], 12)
	check("atış geçildi", r.Stage == "akademi")

	bas(p, "basla", "akademi")
	for i = 1, 400 do
		if p:getFaction() then break end
		local e = ekran(p)
		if e[2] == "onay" then
			ilerleme = ilerleme + 9000
			bas(p)
		elseif e[3].baslik == "Akademi" then
			for _, s in ipairs(e[3].satirlar) do if not s.kapali then bas(p, "oku", s.id) break end end
		else
			bas(p, "cevap", "s" .. math.random(4))
		end
		if i == 400 then check("akademi bitti", false) end
	end
end)

adim("akademi ve staj", function()
	local p = oyuncu(910002)
	local r = StateCareer.get(910002)
	r.Track, r.Stage = "polis", "akademi"
	for i, d in ipairs(DEVLET_DERSLER) do
		if table.find(d.meslek, "polis") then r.Lessons = r.Lessons + 2 ^ i end
	end
	StateCareer.akademiEkrani(p)
	local f = p:getFaction()
	check("sınavla polis oldu, rütbe 0", f and f:getId() == 1 and f:getPlayerRank(910002) == 0 and r.Stage == "stajyer")
	check("birlik adı Türkçe", f and f:getName() == "Polis" and f:getRankName(0) == "Stajyer Polis")
	check("devlet görevlisi", p:isStateEmployee())
	r.Tasks = 14
	StateCareer.addTask(p)
	check("7 gün dolmadan terfi yok", f:getPlayerRank(910002) == 0)
	r.JoinedAt = r.JoinedAt - 8 * 86400
	StateCareer.addTask(p)
	check("7 gün ve 15 görevle terfi", f:getPlayerRank(910002) == 1)
	r.WeekStart, r.WeekTasks = r.WeekStart - 8 * 86400, 2
	StateCareer.haftaDenetle(910002)
	check("5 görevin altı pasif", r.Passive == 1)
	for i = 1, 5 do StateCareer.addTask(p) end
	check("5 görevle yeniden aktif", r.Passive == 0)

	p.gorevde = true
	DevletGorev.ac(p)
	check("polis kontrol görevi görmez", #ekran(p)[3].satirlar == 2)
	local once = p:getBankMoney()
	bas(p, "al", "ihbar")
	local rota = p.m_DevletRota
	check("ihbar başladı", rota and #rota.noktalar == 1)
	gonder(p, "devletRotaNokta", rota.no)
	check("uzaktan varış sayılmaz", not p.m_DevletMinigame)
	local n = rota.noktalar[1]
	p.yer = Vector3(n[1], n[2], n[3])
	gonder(p, "devletRotaNokta", rota.no)
	check("ışınlanma sayılmaz", not p.m_DevletMinigame)
	ilerleme = ilerleme + 600000
	gonder(p, "devletRotaNokta", rota.no)
	check("varınca parmak izi açılır", p.m_DevletMinigame and p.m_DevletMinigame.tur == "parmakizi")
	ilerleme = ilerleme + 5000
	gonder(p, "devletMinigameBitti", p.m_DevletMinigame.no, p.m_DevletMinigame.cevap)
	check(("ihbar primi ödendi (%d $): %s"):format(p:getBankMoney() - once, tostring(p.mesaj)), p:getBankMoney() > once and not p.m_DevletGorev and not p.m_DevletRota)
	check("XP geldi", p:getJobXP("polis") >= 10)
	DevletGorev.ac(p)
	bas(p, "al", "devriye")
	check("iki görev arası bekleme", not p.m_DevletGorev)
	ilerleme = ilerleme + 70000
	DevletGorev.ac(p)
	bas(p, "al", "devriye")
	check("devriye 6 nokta", p.m_DevletRota and #p.m_DevletRota.noktalar == 6)
	gonder(p, "devletRotaIptal")
	check("görev iptali", not p.m_DevletRota and not p.m_DevletGorev)

	-- Yakalama primi
	local s = oyuncu(910003)
	s.yildiz = 3
	once = p:getBankMoney()
	Hapis.yakalamaPrimi(p, s)
	check("yakalama primi", p:getBankMoney() > once)
	once = p:getBankMoney()
	Hapis.yakalamaPrimi(p, s)
	check("aynı kişi günde bir kez", p:getBankMoney() == once)
	local t = oyuncu(910004)
	t.yildiz = 2
	CriminalRecord.officerWanted(t, 2, "deneme")
	Hapis.yakalamaPrimi(p, t)
	check("elle verilen yıldıza prim yok", p:getBankMoney() == once)

	-- Polis bilgisayarı
	p.yer = Vector3(5000, 5000, 0)
	PoliceComputer.ac(p)
	check("uzakta bilgisayar açılmaz", p.mesaj:find("karakolda", 1, true) ~= nil)
	p.yer = Vector3(1554, -1675, 16)
	PoliceComputer.ac(p)
	check("karakolda açılır", ekran(p)[3].baslik == "Polis bilgisayarı")
	for _, id in ipairs({"aranan", "calinti", "muhbir", "savci", "kisi", "plaka"}) do
		PoliceComputer.ac(p)
		bas(p, "ac", id)
		check("ekran: " .. id, ekran(p)[1] ~= nil and p.m_DevletEkran ~= nil)
	end
	PoliceComputer.kisiKaydi(p, 910003)
	check("kişi kaydı", ekran(p)[3].satirlar[1].sag == "3 yıldız")
	PoliceComputer.setStolen(1, true, "deneme")
	check("çalıntı kaydı", PoliceComputer.isStolen(1))
	PoliceComputer.setStolen(1, false)
	check("çalıntı silindi", not PoliceComputer.isStolen(1))
	DatabasePlayer.Map[910002] = nil		-- çevrimdışı atılma
	f:removePlayer(910002)
	check("ayrılma zamanı", StateCareer.getLeftAt(910002) ~= nil and not f:getPlayerRank(910002))
end)

adim("hâkim ve hapis", function()
	local p = oyuncu(910005)
	check("temiz sabıka", CriminalRecord.isClean(910005))
	p.yildiz = 1
	check("1 yıldız 5 dakika", Mahkeme.yargila(p) == 5)
	check("sabıka yazıldı", not CriminalRecord.isClean(910005))
	p.yildiz = MAX_WANTED_LEVEL
	check("en çok 45 dakika", Mahkeme.yargila(p) == 45)
	CriminalRecord.clear(910005)
	check("sabıka silindi", CriminalRecord.isClean(910005))

	p.yildiz = 6
	p:addCrimeReason("Ev soyma")
	local dk, suclar = Mahkeme.yargila(p, {teslim = true})
	check(("suç adı geçti, ceza %d dk"):format(dk), suclar[1] == "Ev soyma" and dk > 5 and dk < 45)
	p.m_JailTime = dk
	p.veri.inJail = true
	Hapis.sureKur(p, dk * 60)
	check("içeride", Hapis.icerideMi(p) and Hapis.kalan(p) > dk * 60 - 5)
	p:__giveBankMoney(100000, "deneme", true)
	Hapis.ekran(p)
	bas(p, "sec", "avukat")
	check("avukat yüzde 20 indirdi", math.abs(Hapis.kalan(p) - dk * 60 * 0.8) < 5)
	Hapis.ekran(p)
	check("avukat bir kez", ekran(p)[3].satirlar[1].kapali ~= nil)
	local kalan = Hapis.kalan(p)
	bas(p, "sec", "mutfak")
	ilerleme = ilerleme + 5000
	gonder(p, "devletMinigameBitti", p.m_DevletMinigame.no, p.m_DevletMinigame.cevap)
	check("iş 30 saniye düşürdü", math.abs(kalan - 30 - Hapis.kalan(p)) < 3)
	Hapis.ekran(p)
	bas(p, "sec", "ihbar")
	gonder(p, "devletEkranCevap", ekran(p)[1], "gonder", {tur = "sahteci", bilgi = "Olmayan Kisi"})
	check("muhbir bilgisi kaydedildi", Informant.bekleyen(910005))
	local polis = oyuncu(910006)
	kalan = Hapis.kalan(p)
	Informant.dogrula(polis, Informant.bekleyen(910005).Id)
	check("yanlış bilgi cezayı artırdı", Hapis.kalan(p) > kalan)
	Hapis.firar(p)
	check("firari kaydı", CriminalRecord.getFugitive(910005) and p.m_Firari and not CriminalRecord.clear(910005))
	local kacak = Mahkeme.yargila(p)
	check(("firar cezası eklendi, %d dk"):format(kacak), kacak <= 60 and not CriminalRecord.getFugitive(910005))
	killTimer(p.m_JailTimer)
end)

adim("toplu kaçış şartları", function()
	local p = oyuncu(910007)
	p.isIllegal = function() return false end
	check("legal başlatamaz", not PrisonBreakManager:getSingleton():BombArea_Place(nil, p))
	p.isIllegal = function() return true end
	check("tek başına başlamaz", not PrisonBreakManager:getSingleton():BombArea_Place(nil, p) and p.mesaj ~= nil)
end)

adim("minigame denetimi", function()
	local p = oyuncu(910008)
	for _, tur in ipairs({"parmakizi", "arama", "siralama", "ritim", "dikis", "atis"}) do
		local sonuc
		DevletMinigame.basla(p, tur, tur, function(_, b) sonuc = b end)
		local o = p.m_DevletMinigame
		local cevap = o.cevap
		if tur == "arama" then
			cevap = {}
			for i in pairs(o.cevap) do cevap[#cevap + 1] = i end
		end
		ilerleme = ilerleme + 20000
		gonder(p, "devletMinigameBitti", o.no, cevap)
		check(tur .. " tam puan", sonuc == 1)
		DevletMinigame.basla(p, tur, tur, function(_, b) sonuc = b end)
		ilerleme = ilerleme + 20000
		gonder(p, "devletMinigameBitti", p.m_DevletMinigame.no, {{}, "x", -1})
		check(tur .. " bozuk cevap sıfır", sonuc == 0)
	end
end)

addCommandHandler("devlettest", function()
	failed, kisiler, ilerleme = 0, {}, 0
	sahteKur()
	for _, a in ipairs(adimlar) do
		local ok, err = pcall(a[2])
		if not ok then check(a[1] .. ": " .. tostring(err), false) end
	end
	sahteBitir()
	for _, p in ipairs(kisiler) do DatabasePlayer.Map[p:getId()] = nil end
	outputServerLog(("[TEST] bitti, %d hata"):format(failed))
end)
