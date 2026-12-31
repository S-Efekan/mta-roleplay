-- Telefon: mesaj, ilan, haber, taksi, 112, para gönderme. Aramaların kendisi eXo'nun PhoneInteraction sınıfındadır.
-- Kişiler birbirini numarayla tanır; numarayı kimin olduğunu sunucu bilir, karşı tarafa yalnız numara gider.
Telefon = inherit(Singleton)
addRemoteEvents{"telefon:sor", "telefon:mesaj", "telefon:okundu", "telefon:ilan", "telefon:ilansil", "telefon:para", "telefon:taksi", "telefon:acil", "telefon:ara"}

local HABER_SINIRI = 12

local function temiz(metin, enCok)
	metin = tostring(metin or ""):gsub("#%x%x%x%x%x%x", ""):gsub("[%c]", " "):gsub("^%s+", ""):gsub("%s+$", "")
	return utf8.sub(metin, 1, enCok)
end

function Telefon:constructor()
	self.m_Haberler = {}
	self.m_TaksiIstek = {}
	local function olay(ad, fn, bekleme)
		addEventHandler(ad, root, function(...)
			if not client or not client:isLoggedIn() then return end
			local son = client.m_TelefonZaman or {}
			client.m_TelefonZaman = son
			if getTickCount() - (son[ad] or -bekleme) < bekleme then return end
			son[ad] = getTickCount()
			fn(self, client, ...)
		end)
	end
	olay("telefon:sor", self.gonder, 700)
	olay("telefon:mesaj", self.mesaj, 800)
	olay("telefon:okundu", self.okundu, 100)
	olay("telefon:ilan", self.ilanVer, 1500)
	olay("telefon:ilansil", self.ilanSil, 500)
	olay("telefon:para", self.para, 1500)
	olay("telefon:taksi", self.taksi, 400)
	olay("telefon:acil", self.acil, 1500)
	olay("telefon:ara", self.ara, 1000)
	addEventHandler("onLoadCharacter", root, function()
		source:setPublicSync("PhoneNumber", self:numara(source)) -- arayan numara ekranda görünsün
		self:okunmamis(source)
	end)
end

function Telefon:numara(player)
	return player.m_PhoneNumber and player.m_PhoneNumber:getNumber() or false
end

-- Numaranın sahibi olan karakter; çevrimdışı da olabilir
function Telefon:sahibi(no)
	no = tonumber(no)
	if not no then return end
	local satir = sql:queryFetchSingle("SELECT OwnerId FROM ??_phone_numbers WHERE Number = ? AND OwnerType = ?", sql:getPrefix(), no, PHONE_NUMBER_TYPES.player)
	return satir and satir.OwnerId, satir and Player.getFromId(satir.OwnerId) or nil
end

-- ---- Telefon açılınca giden bilgi ----
function Telefon:gonder(player)
	player:triggerEvent("telefon:veri", {
		no = self:numara(player), banka = player:getBankMoney(), hareketler = self:hareketler(player), mesajlar = self:mesajlar(player),
		ilanlar = self:ilanlar(player), haberler = self.m_Haberler, haller = self:haller(player), kurumlar = self:kurumlar(), taksiler = self:taksiler(player)
	})
end

function Telefon:hareketler(player)
	local tur, liste = 1, {} -- 1: oyuncu hesabı (DatabasePlayer)
	for sira, h in ipairs(sqlLogs:queryFetch("(SELECT Id, -Amount AS Tutar, Reason FROM ??_MoneyNew WHERE FromType = ? AND FromId = ? AND FromBank <> 0 ORDER BY Id DESC LIMIT 10) UNION ALL (SELECT Id, Amount, Reason FROM ??_MoneyNew WHERE ToType = ? AND ToId = ? AND ToBank <> 0 ORDER BY Id DESC LIMIT 10) ORDER BY Id DESC LIMIT 10",
		sqlLogs:getPrefix(), tur, player:getId(), sqlLogs:getPrefix(), tur, player:getId()) or {}) do
		liste[#liste + 1] = {temiz(_(h.Reason or "", player), 40), h.Tutar}
	end
	return liste
end

function Telefon:kurumlar()
	local liste = {}
	for _, n in pairs(PhoneNumber.Map) do
		local tur = PHONE_NUMBER_TYPES[n:getOwnerType()]
		if tur ~= "player" then
			local sahip = n:getOwner(n)
			if sahip and sahip:getName() and #sahip:getOnlinePlayers() > 0 then liste[#liste + 1] = {ad = sahip:getName(), no = n:getNumber(), tur = tur} end
		end
	end
	table.sort(liste, function(a, b) return a.no < b.no end)
	return liste
end

function Telefon:haller(player)
	local liste = {}
	for hal, kayit in pairs(Market:getSingleton():getBook(player:getId())) do
		local fiyat = {}
		for mal, f in pairs(kayit.prices) do
			if MARKET_GOODS[mal] then fiyat[#fiyat + 1] = {MARKET_GOODS[mal].name, f} end
		end
		table.sort(fiyat, function(a, b) return a[1] < b[1] end)
		liste[#liste + 1] = {ad = MARKET_HALLS[hal].name, zaman = kayit.time, fiyat = fiyat}
	end
	table.sort(liste, function(a, b) return a.zaman > b.zaman end)
	return liste
end

-- ---- Mesajlar ----
function Telefon:mesajlar(player)
	local ben, konusma, sira = player:getId(), {}, {}
	for _, m in ipairs(sql:queryFetch("SELECT m.*, n.Number FROM ??_phone_messages m JOIN ??_phone_numbers n ON n.OwnerType = 1 AND n.OwnerId = IF(m.Sender = ?, m.Receiver, m.Sender) WHERE m.Sender = ? OR m.Receiver = ? ORDER BY m.Id DESC LIMIT 120",
		sql:getPrefix(), sql:getPrefix(), ben, ben, ben) or {}) do
		local k = konusma[m.Number]
		if not k then
			k = {no = m.Number, zaman = m.Time, yeni = false, y = {}}
			konusma[m.Number], sira[#sira + 1] = k, k
		end
		if #k.y < 12 then table.insert(k.y, 1, {m.Sender == ben and 1 or 0, m.Text}) end
		if m.Receiver == ben and m.Seen == 0 then k.yeni = true end
	end
	return sira
end

function Telefon:mesaj(player, no, metin)
	metin = temiz(metin, TELEFON_MESAJ_BOYU)
	if utf8.len(metin) < 1 then return end
	local id, hedef = self:sahibi(no)
	if not id or id == player:getId() then
		player:sendError(id and "Bu senin numaran." or "Bu numara kullanılmıyor.")
		return self:gonder(player) -- ekrana yazılan mesaj geri alınsın
	end
	local simdi = getRealTime().timestamp
	sql:queryExec("INSERT INTO ??_phone_messages (Sender, Receiver, Text, Time) VALUES (?, ?, ?, ?)", sql:getPrefix(), player:getId(), id, metin, simdi)
	StatisticsLogger:getSingleton():addChatLog(player, "phone", metin, {hedef})
	player:triggerEvent("telefon:mesajgitti", tonumber(no), metin, simdi)
	if hedef and hedef:isPhoneEnabled() then hedef:triggerEvent("telefon:mesajgeldi", self:numara(player), metin, simdi) end
end

function Telefon:okundu(player, no)
	local id = self:sahibi(no)
	if id then sql:queryExec("UPDATE ??_phone_messages SET Seen = 1 WHERE Receiver = ? AND Sender = ? AND Seen = 0", sql:getPrefix(), player:getId(), id) end
end

function Telefon:okunmamis(player)
	local s = sql:queryFetchSingle("SELECT COUNT(*) AS n FROM ??_phone_messages WHERE Receiver = ? AND Seen = 0", sql:getPrefix(), player:getId())
	if s and s.n > 0 then player:triggerEvent("telefon:okunmamis", s.n) end
end

-- ---- Arama: numaradan kişiye. Kurum numaralarını eXo kendi çözer ----
function Telefon:ara(player, no)
	no = tonumber(no)
	if not no then return end
	local id, hedef = self:sahibi(no)
	if id and hedef == player then return player:triggerEvent("telefon:aramasonucu", false, "Bu senin numaran.") end
	if hedef then return player:triggerEvent("telefon:aramasonucu", hedef) end
	if id then return player:triggerEvent("telefon:aramasonucu", false, "Aradığın kişiye ulaşılamıyor.") end
	local n = PhoneNumber.getInstance(no)
	if not n then return player:triggerEvent("telefon:aramasonucu", false, "Bu numara kullanılmıyor.") end
	player:triggerEvent("telefon:aramasonucu", "kurum", n:getOwner(n) and n:getOwner(n):getName() or "")
end

-- ---- İlanlar ----
function Telefon:ilanlar(player)
	local liste = {}
	for _, i in ipairs(sql:queryFetch("SELECT * FROM ??_phone_ads WHERE Time > ? ORDER BY Id DESC LIMIT 40", sql:getPrefix(), getRealTime().timestamp - TELEFON_ILAN_SURESI * 86400) or {}) do
		liste[#liste + 1] = {id = i.Id, b = i.Title, m = {i.Text}, no = i.Number, benim = i.PlayerId == player:getId()}
	end
	return liste
end

function Telefon:ilanVer(player, baslik, metin)
	baslik, metin = temiz(baslik, 40), temiz(metin, 160)
	if utf8.len(baslik) < 3 or utf8.len(metin) < 3 then return player:sendError("Başlık ve metin en az üç harf olmalı.") end
	local sinir = getRealTime().timestamp - TELEFON_ILAN_SURESI * 86400
	sql:queryExec("DELETE FROM ??_phone_ads WHERE Time < ?", sql:getPrefix(), sinir)
	local s = sql:queryFetchSingle("SELECT COUNT(*) AS n FROM ??_phone_ads WHERE PlayerId = ?", sql:getPrefix(), player:getId())
	if s and s.n >= TELEFON_ILAN_SINIRI then return player:sendError(("Aynı anda en çok %d ilanın olabilir."):format(TELEFON_ILAN_SINIRI)) end
	if player:getBankMoney() < TELEFON_ILAN_UCRETI then return player:sendError(("İlan ücreti %d $, hesabında bu kadar para yok."):format(TELEFON_ILAN_UCRETI)) end
	self.m_Kasa = self.m_Kasa or BankServer.get("arayuz.telefon")
	if not player:transferBankMoney(self.m_Kasa, TELEFON_ILAN_UCRETI, "İlan ücreti", "Telefon", "Ilan") then return end
	sql:queryExec("INSERT INTO ??_phone_ads (PlayerId, Title, Text, Number, Time) VALUES (?, ?, ?, ?, ?)", sql:getPrefix(), player:getId(), baslik, metin, self:numara(player) or 0, getRealTime().timestamp)
	player:sendSuccess(("İlanın %d gün yayında kalacak."):format(TELEFON_ILAN_SURESI))
	self:gonder(player)
end

function Telefon:ilanSil(player, id)
	sql:queryExec("DELETE FROM ??_phone_ads WHERE Id = ? AND PlayerId = ?", sql:getPrefix(), tonumber(id) or 0, player:getId())
	self:gonder(player)
end

-- ---- Haberler: sunucunun son dakika duyuruları telefonda da kalır ----
function Telefon:haber(metin)
	table.insert(self.m_Haberler, 1, {metin = metin, zaman = getRealTime().timestamp})
	self.m_Haberler[HABER_SINIRI + 1] = nil
end

-- ---- Para gönderme ----
function Telefon:para(player, no, tutar)
	tutar = math.floor(tonumber(tutar) or 0)
	if tutar < 1 or isNan(tutar) then return end
	local id, hedef = self:sahibi(no)
	if not id then return player:sendError("Bu numara kullanılmıyor.") end
	if id == player:getId() then return player:sendError("Kendine para gönderemezsin.") end
	if player:getBankMoney() < tutar then return player:sendError("Hesabında bu kadar para yok.") end
	if not player:transferBankMoney({"player", id, true}, tutar, "Telefondan havale", "Bank", "Transfer") then return end
	player:sendSuccess(("%s $ gönderildi."):format(convertNumber(tutar)))
	if hedef then hedef:triggerEvent("telefon:parageldi", self:numara(player), tutar) end
	self:gonder(player)
end

-- ---- Taksi ----
local function dolu(arac)
	for koltuk in pairs(getVehicleOccupants(arac)) do
		if koltuk > 0 then return true end
	end
	return false
end

function Telefon:taksiler(player)
	local liste = {}
	for _, o in ipairs(getElementsByType("player")) do
		if o ~= player and o:isLoggedIn() and o:getJob() and o:getJob().m_Key == "taksi" and isElement(o.jobVehicle) and o.vehicle == o.jobVehicle and not dolu(o.jobVehicle) then
			local m = getDistanceBetweenPoints3D(o.position, player.position)
			liste[#liste + 1] = {id = o:getId(), ad = o:getCharacterName(), sure = math.max(1, math.ceil(m / 15 / 60))}
		end
	end
	table.sort(liste, function(a, b) return a.sure < b.sure end)
	return liste
end

-- veri: {sofor = id} ya da durak taksisi için {x, y}
function Telefon:taksi(player, veri)
	if type(veri) ~= "table" then return end
	if player:getInterior() ~= 0 or player:getDimension() ~= 0 then return player:sendError("Taksiyi dışarıda bekle.") end
	if veri.sofor then
		local sofor = Player.getFromId(tonumber(veri.sofor) or 0)
		if not sofor or not isElement(sofor.jobVehicle) then return player:sendError("Bu taksi artık boş değil.") end
		if self.m_TaksiIstek[player] and getTickCount() - self.m_TaksiIstek[player] < 30000 then return player:sendError("Çağrın iletildi, cevabı bekle.") end
		self.m_TaksiIstek[player] = getTickCount()
		QuestionBox:new(sofor, ("%s taksi çağırıyor. Yeri: %s"):format(player:getCharacterName(), getOpticalZoneName(getElementPosition(player))), function()
			if not isElement(player) or not isElement(sofor) then return end
			sofor:startNavigationTo(player:getPosition())
			player:sendSuccess(("%s yola çıktı."):format(sofor:getCharacterName()))
		end, function()
			if isElement(player) then player:sendWarning("Şoför çağrını kabul etmedi.") end
		end)
		return player:sendInfo("Çağrın şoföre iletildi.")
	end
	self:durakTaksisi(player, tonumber(veri.x), tonumber(veri.y), veri.onay)
end

local function enYakinDurak(x, y)
	local en, durak = math.huge, nil
	local function bak(ad, px, py, pz)
		local m = getDistanceBetweenPoints2D(x, y, px, py)
		if m < en then en, durak = m, {ad = ad, x = px, y = py, z = pz} end
	end
	for _, a in ipairs(CITY_ADDRESSES) do bak(nil, a[1], a[2], a[3]) end
	for _, d in ipairs(TELEFON_TAKSI_DURAKLARI) do bak(d[1], d[2], d[3], d[4]) end
	return durak
end

-- Sürücüsü oyun olan taksi: yalnız müsait oyuncu taksisi yokken gelir, onu ekmeğinden etmesin
function Telefon:durakTaksisi(player, x, y, onay)
	if not x or not y then return end
	local engel = player.vehicle and "Araçtayken taksiye binemezsin." or player:getWanteds() > 0 and "Aranırken taksi seni almaz." or player:getPublicSync("cuffed") and "Ellerin kelepçeli."
		or ((player:getJailTime() or 0) > 0 or (player:getRemainingPrisonTime() or 0) > 0) and "Cezaevinden çıkamazsın." or player:getData("isInDeathMatch") and "Şu an taksiye binemezsin." or player:isDead() and "Şu an taksiye binemezsin."
		or #self:taksiler(player) > 0 and "Yakında boş taksi var, onu çağır."
	if engel then return player:sendError(engel) end
	local durak = enYakinDurak(x, y)
	local m = getDistanceBetweenPoints2D(player.position.x, player.position.y, durak.x, durak.y)
	if m < TELEFON_TAKSI_EN_AZ then return player:sendError("Orası yürüme mesafesinde.") end
	local ucret, yer = JobTaxi.getFare(m * 1.3), durak.ad or getZoneName(durak.x, durak.y, durak.z)
	if not onay then return player:triggerEvent("telefon:taksionay", {x = x, y = y, yer = yer, ucret = ucret}) end
	local nakit = player:getMoney() >= ucret
	if not nakit and player:getBankMoney() < ucret then return player:sendError(("Yolculuk %d $ tutuyor, paran yetmiyor."):format(ucret)) end
	self.m_Kasa = self.m_Kasa or BankServer.get("arayuz.telefon")
	local odendi
	if nakit then odendi = player:transferMoney(self.m_Kasa, ucret, "Taksi ücreti", "Telefon", "Taksi") else odendi = player:transferBankMoney(self.m_Kasa, ucret, "Taksi ücreti", "Telefon", "Taksi") end
	if not odendi then return end
	local sure = math.floor(math.max(4, math.min(12, m / 350)) * 1000)
	player:setFrozen(true)
	player:triggerEvent("telefon:yolculuk", yer, sure)
	fadeCamera(player, false, 1)
	setTimer(function()
		if not isElement(player) then return end
		if not player:isDead() and player:getInterior() == 0 and player:getDimension() == 0 then player:setPosition(durak.x, durak.y, durak.z + 1) end
		setTimer(function()
			if not isElement(player) then return end
			fadeCamera(player, true, 1)
			player:setFrozen(false)
		end, 1200, 1)
	end, sure, 1)
end

-- ---- 112 ----
function Telefon:acil(player, birim, metin)
	DevletOlay.acilCagri(player, temiz(metin, 120), birim == "polis" and "polis" or birim == "saglik" and "saglik" or nil)
end
