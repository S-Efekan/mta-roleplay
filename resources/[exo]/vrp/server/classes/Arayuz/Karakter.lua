-- Karakterin kimliği: ad, soyad, doğum ve cinsiyet. Hesap adından ayrıdır; oyunda insanlar karakter adını görür.
-- Bir kez yaratılır. İstemci tarafı: client/classes/Arayuz/Karakter.lua
Karakter = inherit(Singleton)
addRemoteEvents{"karakter:sor", "karakter:yarat", "onLoadCharacter"}

function Karakter:constructor()
	addEventHandler("onLoadCharacter", root, function() self:yukle(source) end)
	addEventHandler("karakter:sor", root, function()
		if client and client:isLoggedIn() then self:bildir(client) end
	end)
	addEventHandler("karakter:yarat", root, function(veri)
		if client and client:isLoggedIn() then self:yarat(client, veri) end
	end)
end

function Karakter:yukle(player)
	local satir = sql:queryFetchSingle("SELECT * FROM ??_character_identity WHERE Id = ?", sql:getPrefix(), player:getId())
	player.m_KarakterYuklendi = true
	self:ata(player, satir and {ad = satir.FirstName, soyad = satir.LastName, yil = satir.BirthYear, yer = satir.BirthPlace, cinsiyet = satir.Gender} or nil)
end

function Karakter:ata(player, kimlik)
	player.m_Kimlik = kimlik
	player:setPublicSync("CharName", kimlik and ("%s %s"):format(kimlik.ad, kimlik.soyad) or false)
	player:setPrivateSync("CharIdentity", kimlik and toJSON(kimlik, true) or false)
end

function Karakter:bildir(player)
	if not player.m_KarakterYuklendi then self:yukle(player) end
	player:triggerEvent("karakter:durum", player.m_Kimlik ~= nil)
end

function Karakter:yarat(player, veri)
	if type(veri) ~= "table" or not player.m_KarakterYuklendi then return end
	if player.m_Kimlik then return self:bildir(player) end
	if getTickCount() - (player.m_KarakterDeneme or -2000) < 1000 then return end
	player.m_KarakterDeneme = getTickCount()
	local function hata(metin) player:triggerEvent("karakter:hata", metin) end

	local ad, soyad = karakterAdi(veri.ad), karakterAdi(veri.soyad)
	if not ad or not soyad then return hata("Ad ve soyad en az iki harf olmalı, yalnız harf kullan.") end
	local yil = math.floor(tonumber(veri.yil) or 0)
	if yil < KARAKTER_YIL - KARAKTER_YAS[2] or yil > KARAKTER_YIL - KARAKTER_YAS[1] then return hata("Doğum yılı geçersiz.") end
	if not table.find(KARAKTER_YERLER, veri.yer) then return hata("Doğum yeri listede yok.") end
	local skin = tonumber(veri.skin)
	if not KARAKTER_GORUNUS[veri.cinsiyet] or not karakterGorunusVarMi(veri.cinsiyet, skin) then return hata("Bu görünüş seçilemez.") end
	local yuruyus
	for _, y in ipairs(KARAKTER_YURUYUS) do
		if y.id == tonumber(veri.yuruyus) and y.cinsiyet == veri.cinsiyet then yuruyus = y.id end
	end
	if not yuruyus then return hata("Bu yürüyüş seçilemez.") end
	if sql:queryFetchSingle("SELECT Id FROM ??_character_identity WHERE FirstName = ? AND LastName = ?", sql:getPrefix(), ad, soyad) then
		return hata("Bu adda biri zaten yaşıyor, başka bir ad seç.")
	end
	if not sql:queryExec("INSERT INTO ??_character_identity (Id, FirstName, LastName, BirthYear, BirthPlace, Gender) VALUES (?, ?, ?, ?, ?, ?)",
		sql:getPrefix(), player:getId(), ad, soyad, yil, veri.yer, veri.cinsiyet) then
		return hata("Kaydedilemedi, birazdan yeniden dene.")
	end

	player:setSkin(skin, true)
	player:changeWalkingstyle(yuruyus)
	self:ata(player, {ad = ad, soyad = soyad, yil = yil, yer = veri.yer, cinsiyet = veri.cinsiyet})
	self:bildir(player)
end

-- Oyunda görünen ad; karakteri henüz yaratılmamış oyuncuda hesap adı
function Player:getCharacterName()
	return self.m_Kimlik and ("%s %s"):format(self.m_Kimlik.ad, self.m_Kimlik.soyad) or self:getName()
end
