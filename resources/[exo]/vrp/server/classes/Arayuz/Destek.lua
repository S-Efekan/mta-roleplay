-- Destek talepleri: oyuncu yazar, yetkili oyun içinden cevaplar. eXo bunu kendi web sitesinde tutuyordu.
Destek = inherit(Singleton)
addRemoteEvents{"destek:sor", "destek:yaz", "destek:cevapla", "destek:kapat"}

local TURLER = {hata = "Oyun hatası", oyuncu = "Oyuncu şikâyeti", kayip = "Kayıp eşya ya da para", soru = "Soru"}
local EN_COK_ACIK = 3

local function temiz(metin)
	metin = tostring(metin or ""):gsub("#%x%x%x%x%x%x", ""):gsub("[%c]", " "):gsub("^%s+", ""):gsub("%s+$", "")
	return utf8.sub(metin, 1, 240)
end

function Destek:constructor()
	local function olay(ad, fn)
		addEventHandler(ad, root, function(...)
			if not client or not client:isLoggedIn() then return end
			if getTickCount() - (client.m_DestekZaman or -1000) < 400 then return end
			client.m_DestekZaman = getTickCount()
			fn(self, client, ...)
		end)
	end
	olay("destek:sor", self.gonder)
	olay("destek:yaz", self.yaz)
	olay("destek:cevapla", self.cevapla)
	olay("destek:kapat", self.kapat)
	addEventHandler("onLoadCharacter", root, function()
		local yeni = sql:queryFetchSingle("SELECT COUNT(*) AS n FROM ??_support WHERE PlayerId = ? AND Seen = 0", sql:getPrefix(), source:getId())
		if yeni and yeni.n > 0 then source:sendInfo("Destek talebine cevap geldi. F1 menüsünde Yardım sayfasından okuyabilirsin.") end
		if source:getRank() >= RANK.Ticketsupporter then
			local acik = sql:queryFetchSingle("SELECT COUNT(*) AS n FROM ??_support WHERE State = 0", sql:getPrefix())
			if acik and acik.n > 0 then source:sendInfo(("%d açık destek talebi var. (/tickets)"):format(acik.n)) end
		end
	end)
end

function Destek:yetkili(oyuncu)
	return oyuncu:getRank() >= RANK.Ticketsupporter
end

function Destek:gonder(oyuncu)
	local kendi = sql:queryFetch("SELECT Id, Kind, Text, Time, State, Answer FROM ??_support WHERE PlayerId = ? ORDER BY Id DESC LIMIT 15", sql:getPrefix(), oyuncu:getId()) or {}
	sql:queryExec("UPDATE ??_support SET Seen = 1 WHERE PlayerId = ? AND Seen = 0", sql:getPrefix(), oyuncu:getId())
	local acik = nil
	if self:yetkili(oyuncu) then
		acik = sql:queryFetch("SELECT Id, PlayerId, Kind, Text, Position, Time FROM ??_support WHERE State = 0 ORDER BY Id ASC LIMIT 40", sql:getPrefix()) or {}
		for _, t in ipairs(acik) do t.Name = Account.getNameFromId(t.PlayerId) or "?" end
	end
	oyuncu:triggerEvent("destek:veri", kendi, acik, getRealTime().timestamp)
end

function Destek:yaz(oyuncu, tur, metin)
	metin = temiz(metin)
	if not TURLER[tur] or utf8.len(metin) < 10 then return oyuncu:sendError("Sorunu en az bir cümleyle anlat.") end
	local acik = sql:queryFetchSingle("SELECT COUNT(*) AS n FROM ??_support WHERE PlayerId = ? AND State = 0", sql:getPrefix(), oyuncu:getId())
	if acik and acik.n >= EN_COK_ACIK then return oyuncu:sendError(("Cevap bekleyen %d talebin var, önce onların cevabını bekle."):format(acik.n)) end
	local p = oyuncu:getPosition()
	sql:queryExec("INSERT INTO ??_support (PlayerId, Kind, Text, Position, Time) VALUES (?, ?, ?, ?, ?)", sql:getPrefix(),
		oyuncu:getId(), tur, metin, ("%s (%d, %d)"):format(getZoneName(p), p.x, p.y), getRealTime().timestamp)
	oyuncu:sendSuccess("Talebin yetkililere ulaştı.")
	Admin:getSingleton():sendShortMessage(("%s destek istedi (%s): %s"):format(oyuncu:getName(), TURLER[tur], metin))
	self:gonder(oyuncu)
end

function Destek:cevapla(oyuncu, id, metin)
	if not self:yetkili(oyuncu) then return end
	id, metin = tonumber(id), temiz(metin)
	if not id or utf8.len(metin) < 2 then return end
	local talep = sql:queryFetchSingle("SELECT PlayerId, State FROM ??_support WHERE Id = ?", sql:getPrefix(), id)
	if not talep or talep.State ~= 0 then return oyuncu:sendError("Bu talep zaten kapanmış.") end
	local sahip = DatabasePlayer.getFromId(talep.PlayerId)
	local oyunda = isElement(sahip)
	sql:queryExec("UPDATE ??_support SET State = 1, AdminId = ?, Answer = ?, Seen = 0 WHERE Id = ?", sql:getPrefix(), oyuncu:getId(), metin, id)
	if oyunda then sahip:sendInfo("Destek cevabı: " .. metin) end
	StatisticsLogger:getSingleton():addAdminAction(oyuncu, "destek", ("#%d %s"):format(id, metin))
	oyuncu:sendSuccess("Cevap iletildi.")
	self:gonder(oyuncu)
end

function Destek:kapat(oyuncu, id)
	id = tonumber(id)
	local talep = id and sql:queryFetchSingle("SELECT PlayerId, State FROM ??_support WHERE Id = ?", sql:getPrefix(), id)
	if not talep or talep.State ~= 0 or talep.PlayerId ~= oyuncu:getId() and not self:yetkili(oyuncu) then return end
	sql:queryExec("UPDATE ??_support SET State = 2 WHERE Id = ?", sql:getPrefix(), id)
	self:gonder(oyuncu)
end
