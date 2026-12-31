-- F1 menüsü, cüzdan, karakter, telefon ve destek kodunun gerçek sunucuda çalışan denemeleri. Kullanımı sunucu_testi.lua ile aynı; komut: "arayuztest".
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
	sql:queryExec("DELETE FROM ??_character_identity WHERE Id = ?", pre, id)
	sql:queryExec("DELETE FROM ??_phone_messages WHERE Sender = ? OR Receiver = ?", pre, id, id)
	sql:queryExec("DELETE FROM ??_phone_ads WHERE PlayerId = ?", pre, id)
	sql:queryExec("DELETE FROM ??_support WHERE PlayerId = ?", pre, id)
	sql:queryExec("INSERT IGNORE INTO ??_account (Id, Name) VALUES (?, ?)", pre, id, "arayuz_test_" .. id)
	sql:queryExec("INSERT IGNORE INTO ??_character (Id) VALUES (?)", pre, id)
	sql:queryExec("UPDATE ??_character SET FactionId = 0, WantedLevel = 0 WHERE Id = ?", pre, id)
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
	p.getSerial = function() return "ARAYUZ-TEST-" .. id end
	p.getPlayTime = function() return 20 * 60 end
	p.getName = function() return "arayuz_test_" .. id end
	p.getLocale = function() return "de" end
	p.getZoneName = function() return "Market" end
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


local function bekle(ms) ilerleme = ilerleme + ms end
local adimlar = {}
local function adim(ad, fn) adimlar[#adimlar + 1] = {ad, fn} end

adim("tablolar", function()
	for _, t in ipairs({"character_identity", "phone_messages", "phone_ads", "support"}) do
		check(t .. " tablosu var", type(sql:queryFetch("SELECT * FROM ??_" .. t .. " LIMIT 1", sql:getPrefix())) == "table")
	end
end)

adim("karakter", function()
	local p, q = oyuncu(920001), oyuncu(920002)
	p.setSkin = function(self, s) self.m_Skin = s end
	p.changeWalkingstyle = function(self, y) self.yuruyus = y end
	q.setSkin, q.changeWalkingstyle = p.setSkin, p.changeWalkingstyle
	gonder(p, "karakter:sor")
	check("karakteri olmayana ekran açılır", p.olay["karakter:durum"] and p.olay["karakter:durum"][1] == false)
	local iyi = {ad = "ışıl", soyad = "öztürk", yil = 1999, yer = "Los Santos", cinsiyet = "Kadın", skin = 40, yuruyus = 129}
	local function dene(ad, degisen)
		local v = table.copy(iyi)
		for k, d in pairs(degisen) do v[k] = d end
		p.olay["karakter:hata"] = nil
		bekle(2000)
		gonder(p, "karakter:yarat", v)
		check(ad, p.olay["karakter:hata"] ~= nil and not p.m_Kimlik)
	end
	dene("rakamlı ad olmaz", {ad = "Ali3"})
	dene("çok genç olmaz", {yil = KARAKTER_YIL - 10})
	dene("listede olmayan yer olmaz", {yer = "Ankara"})
	dene("yasak görünüş olmaz", {skin = 280})
	dene("erkek yürüyüşü kadına olmaz", {yuruyus = 118})
	bekle(2000)
	gonder(p, "karakter:yarat", iyi)
	check("karakter yaratıldı: " .. p:getCharacterName(), p:getCharacterName() == "Işıl Öztürk" and p.veri.CharName == "Işıl Öztürk" and p.m_Skin == 40 and p.yuruyus == 129)
	check("ekran kapanır", p.olay["karakter:durum"][1] == true)
	p.m_Kimlik = nil
	Karakter:getSingleton():yukle(p)
	check("veritabanından Türkçe harfle gelir", p:getCharacterName() == "Işıl Öztürk")
	bekle(2000)
	gonder(p, "karakter:yarat", {ad = "Baska", soyad = "Biri"})
	check("ikinci kez yaratılmaz", p:getCharacterName() == "Işıl Öztürk")
	Karakter:getSingleton():yukle(q)
	bekle(2000)
	gonder(q, "karakter:yarat", iyi)
	check("aynı ad ikinciye verilmez", not q.m_Kimlik and q.olay["karakter:hata"] ~= nil)
end)

adim("cüzdan", function()
	local p, q = oyuncu(920003), oyuncu(920004)
	p.meChat = function(self, _, m) self.me = m end
	p.setPermit = nil
	p.m_Permits = {}
	for id in pairs(PERMITS) do p.m_Permits[id] = true break end
	p.position, q.position = p.yer, Vector3(2, 0, 0)
	p.getModel = function() return 7 end
	gonder(p, "cuzdan:sor")
	local k = p.olay["cuzdan:kartlar"][1]
	check("kimlik, ehliyet, ruhsat, banka", #k == 4 and k[1].tur == "kimlik" and k[2].tur == "ehliyet" and k[3].tur == "ruhsat" and k[4].tur == "banka")
	check("kartta karakterin yüzü", k[1].yuz == 7 or k[1].yuz == p.m_Skin)
	Cuzdan:getSingleton():belgeGoster(p, q)
	check("polise ehliyet gösterilir", q.olay["cuzdan:belge"][2].tur == "ehliyet")
end)

adim("menü", function()
	local p = oyuncu(920005)
	gonder(p, "anamenu:sor")
	local c = p.olay["anamenu:cevap"]
	check("menü bilgisi geldi", c and type(c[1].araclar) == "table" and type(c[1].mulkler) == "table" and type(c[1].banka) == "number")
end)

adim("telefon", function()
	local p, q = oyuncu(920006), oyuncu(920007)
	for _, k in ipairs({p, q}) do
		k.m_PhoneNumber = k.m_PhoneNumber or PhoneNumber.load(1, k:getId()) or PhoneNumber.generateNumber(1, k:getId())
		k.position = k.yer
		k.isPhoneEnabled = function() return true end
	end
	local t = Telefon:getSingleton()
	local pn, qn = t:numara(p), t:numara(q)
	check(("numaralar: %s, %s"):format(tostring(pn), tostring(qn)), pn and qn and pn ~= qn)
	gonder(p, "telefon:sor")
	local v = p.olay["telefon:veri"] and p.olay["telefon:veri"][1]
	check("telefon bilgisi geldi", v and v.no == pn and type(v.ilanlar) == "table" and type(v.kurumlar) == "table" and type(v.hareketler) == "table" and type(v.haller) == "table")
	gonder(p, "telefon:mesaj", qn, "  Çağrını gördüm, #ff0000geliyorum ")
	check("mesaj gitti", p.olay["telefon:mesajgitti"] and q.olay["telefon:mesajgeldi"] and q.olay["telefon:mesajgeldi"][1] == pn and q.olay["telefon:mesajgeldi"][2] == "Çağrını gördüm, geliyorum")
	local m = t:mesajlar(q)
	check("yazışma okunmamış görünür", #m == 1 and m[1].no == pn and m[1].yeni and m[1].y[1][1] == 0)
	gonder(q, "telefon:okundu", pn)
	check("okundu sayılır", not t:mesajlar(q)[1].yeni)
	p.mesaj = nil
	bekle(2000)
	gonder(p, "telefon:mesaj", pn, "kendime")
	check("kendine mesaj olmaz", p.mesaj ~= nil and #t:mesajlar(p) == 1)
	gonder(p, "telefon:ara", qn)
	check("arama kişiyi bulur", p.olay["telefon:aramasonucu"][1] == q)
	bekle(2000)
	gonder(p, "telefon:ara", 1)
	check("olmayan numara", p.olay["telefon:aramasonucu"][1] == false)

	local once = p:getBankMoney()
	if once < 5000 then BankServer.get("arayuz.telefon"):transferMoney({p, true, true}, 5000 - once, "test", "Telefon", "Test") once = p:getBankMoney() end
	local qonce = q:getBankMoney()
	bekle(2000)
	gonder(p, "telefon:para", qn, 1200)
	check(("havale: %d, %d"):format(once - p:getBankMoney(), q:getBankMoney() - qonce), once - p:getBankMoney() == 1200 and q:getBankMoney() - qonce == 1200)
	bekle(2000)
	gonder(p, "telefon:para", qn, 99999999)
	bekle(2000)
	gonder(p, "telefon:para", qn, -500)
	check("olmayan para ve eksi tutar gitmez", once - p:getBankMoney() == 1200)

	once = p:getBankMoney()
	bekle(2000)
	gonder(p, "telefon:ilan", "Satılık Sultan", "Motoru yeni, 40.000 $")
	check("ilan yayında", once - p:getBankMoney() == TELEFON_ILAN_UCRETI and #t:ilanlar(q) >= 1 and t:ilanlar(p)[1].benim and not t:ilanlar(q)[1].benim)
	bekle(2000)
	gonder(q, "telefon:ilansil", t:ilanlar(p)[1].id)
	check("başkası silemez", t:ilanlar(p)[1] and t:ilanlar(p)[1].b == "Satılık Sultan")
	gonder(p, "telefon:ilansil", t:ilanlar(p)[1].id)
	check("sahibi siler", not t:ilanlar(p)[1] or t:ilanlar(p)[1].b ~= "Satılık Sultan")

	p.vehicle, p.getData = nil, function() return nil end
	p.getJailTime, p.getRemainingPrisonTime = function() return 0 end, function() return 0 end
	bekle(2000)
	p.position = p.yer
	gonder(p, "telefon:taksi", {x = 1500, y = -1700})
	local o = p.olay["telefon:taksionay"]
	check("durak taksisi fiyat sorar: " .. tostring(o and o[1].yer) .. " " .. tostring(o and o[1].ucret), o and o[1].ucret > 0)
	bekle(2000)
	p.mesaj = nil
	gonder(p, "telefon:acil", "polis", "Silahlı soygun var")
	check("112 cevap verir: " .. tostring(p.mesaj), p.mesaj ~= nil)
	t:haber("Deneme haberi")
	check("haber listede", t.m_Haberler[1].metin == "Deneme haberi")
	table.remove(t.m_Haberler, 1)
end)

adim("durak taksisi", function()
	local p = oyuncu(920011)
	p.vehicle, p.getData = nil, function() return nil end
	p.isDead = function() return false end
	local eskiBlip, eskiBin, eskiTimer = Blip.new, warpPedIntoVehicle, setTimer
	p.yer = Vector3(1480, -1740, 13.5) -- belediyenin önü
	p.position = p.yer
	p.setPosition = function(self, x, y, z) self.yer = y and Vector3(x, y, z) or x self.position = self.yer end
	local yakin, neden = DurakTaksisi.hesapla(p, 1490, -1735)
	check("yanı başına taksi gitmez: " .. tostring(neden), yakin == false)
	local oniki = DurakTaksisi.hesapla(p, 1200, -1740)
	check("300 metreye taksi gider: " .. tostring(oniki and oniki.ucret), oniki and oniki.ucret > 0)
	check("denize gitmez", DurakTaksisi.hesapla(p, 2900, -2950) == false)
	local basla = gercek.getTickCount()
	local h = DurakTaksisi.hesapla(p, -2000, 150)
	local y = TaksiYolu.kur(h.yol)
	check(("San Fierro yolu %d m, %d dk, %d $, hesap %d ms"):format(y.uzunluk, h.dakika, h.ucret, gercek.getTickCount() - basla), y.uzunluk > 3500 and gercek.getTickCount() - basla < 1500)
	local onceki, atlama = 0, 0
	for t = 0, y.sure, 0.5 do local m = TaksiYolu.mesafe(y, t) atlama = math.max(atlama, m - onceki) onceki = m end
	check("taksi yolda sıçramaz, sonunda varır", atlama <= TaksiYolu.HIZ * 0.5 + 0.1 and TaksiYolu.mesafe(y, y.sure) == y.uzunluk)
	local g = TaksiYolu.kur(h.gelis)
	check("taksi uzaktan gelir: " .. math.floor(g.uzunluk) .. " m", g.uzunluk >= 155)

	local odenen = 0
	Blip.new = function() return {setDisplayText = function() end, attach = function() end, delete = function() end} end
	local gercekDelete = delete
	delete = function(o, ...) if type(o) == "table" and rawget(o, "attach") then return end return gercekDelete(o, ...) end
	warpPedIntoVehicle = function(ped, a, k) if sahte[ped] then p.vehicle, p.koltuk = a, k return true end return eskiBin(ped, a, k) end
	setTimer = function(fn, ms, kac, ...) if kac == 1 and ms <= 100 then fn(...) return end return eskiTimer(fn, ms, kac, ...) end
	local removePed = removePedFromVehicle
	removePedFromVehicle = function(ped) if sahte[ped] then p.vehicle = nil return true end return removePed(ped) end
	local eskiDon = setElementRotation
	setElementRotation = function(e, ...) if sahte[e] then return true end return eskiDon(e, ...) end
	local h2 = DurakTaksisi.hesapla(p, 1200, -1740)
	local t = DurakTaksisi:new(p, h2, function(u) odenen = odenen + u return true end)
	local ilk = t.m_Arac.position
	bekle(3000) t:denetle()
	check("araç gelirken ilerliyor", (t.m_Arac.position - ilk).length > 5)
	bekle(g.sure * 1000 + 2000) t:denetle()
	check("taksi geldi, bekliyor", t.m_Hal == "bekliyor" and (t.m_Arac.position - p.yer).length < 60 and p.olay["taksi:geldi"] ~= nil)
	t:binis(p)
	check("müşteri arka koltukta, ücret bir kez alındı", t.m_Hal == "yolda" and p.koltuk == 3 and odenen == h2.ucret)
	t:inis(p)
	check("bindiği tuşla hemen inmez", t.m_Hal == "yolda")
	bekle(t.m_Yol.sure * 1000 + 1000) t:denetle()
	check("hedefe vardı", p.vehicle == nil and (Vector2(p.yer.x, p.yer.y) - Vector2(1200, -1740)).length < 80 and not DurakTaksisi.Acik[p])
	delete(t)
	Blip.new, warpPedIntoVehicle, setTimer, delete, removePedFromVehicle, setElementRotation = eskiBlip, eskiBin, eskiTimer, gercekDelete, removePed, eskiDon
end)

adim("destek", function()
	local p, y = oyuncu(920008), oyuncu(920009)
	p.getRank = function() return 0 end
	y.getRank = function() return RANK.Ticketsupporter end
	gonder(p, "destek:yaz", "hata", "kısa")
	check("kısa talep olmaz", #sql:queryFetch("SELECT Id FROM ??_support WHERE PlayerId = 920008", sql:getPrefix()) == 0)
	for i = 1, 4 do
		bekle(1000)
		gonder(p, "destek:yaz", "hata", "Araçtan inerken yere düşüyorum " .. i)
	end
	local v = p.olay["destek:veri"]
	check("en çok üç açık talep", #v[1] == 3 and not v[2])
	bekle(1000)
	gonder(y, "destek:sor")
	local acik = y.olay["destek:veri"][2]
	local benim
	for _, t in ipairs(acik) do if t.PlayerId == 920008 then benim = benim or t end end
	check("yetkili talebi görür", benim and benim.Name ~= "?" and benim.Position ~= "")
	bekle(1000)
	gonder(p, "destek:cevapla", benim.Id, "kendi kendime")
	gonder(y, "destek:cevapla", benim.Id, "Düzelttik, yeniden dene.")
	bekle(1000)
	gonder(p, "destek:sor")
	local cevapli
	for _, t in ipairs(p.olay["destek:veri"][1]) do if t.Id == benim.Id then cevapli = t end end
	check("yalnız yetkili cevaplar", cevapli and cevapli.State == 1 and cevapli.Answer == "Düzelttik, yeniden dene.")
	bekle(1000)
	gonder(p, "destek:kapat", benim.Id + 1)
	check("kendi talebini kapatır", sql:queryFetchSingle("SELECT State FROM ??_support WHERE Id = ?", sql:getPrefix(), benim.Id + 1).State == 2)
	sql:queryExec("DELETE FROM ??_support WHERE PlayerId = 920008", sql:getPrefix())
end)

addCommandHandler("arayuztest", function()
	failed, kisiler, ilerleme = 0, {}, 0
	sahteKur()
	for _, a in ipairs(adimlar) do
		local ok, err = pcall(a[2])
		if not ok then check(a[1] .. ": " .. tostring(err), false) end
	end
	sahteBitir()
	for _, p in ipairs(kisiler) do DatabasePlayer.Map[p:getId()] = nil end
	outputServerLog(("[TEST] arayuz bitti, %d hata"):format(failed))
end)
