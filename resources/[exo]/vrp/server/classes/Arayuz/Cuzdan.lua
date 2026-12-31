-- Cüzdandaki kartlar: kimlik, sürücü belgesi, ruhsatlar, banka kartı. Kartın üstündeki yüz karakterin o anki görünüşüdür.
Cuzdan = inherit(Singleton)
addRemoteEvents{"cuzdan:sor", "cuzdan:goster"}

local UZAKLIK = 4 -- kart gösterilebilecek en uzak mesafe, metre

function Cuzdan:constructor()
	addEventHandler("cuzdan:sor", root, function()
		if client and client:isLoggedIn() then client:triggerEvent("cuzdan:kartlar", self:kartlar(client)) end
	end)
	addEventHandler("cuzdan:goster", root, function(sira, hedef)
		if not client or not client:isLoggedIn() or not isElement(hedef) or getElementType(hedef) ~= "player" or hedef == client then return end
		if client:getInterior() ~= hedef:getInterior() or client:getDimension() ~= hedef:getDimension() or getDistanceBetweenPoints3D(client.position, hedef.position) > UZAKLIK then
			return client:sendError("Bu kişi yanında değil.")
		end
		if getTickCount() - (client.m_KartGosterme or -2000) < 1500 then return end
		client.m_KartGosterme = getTickCount()
		local kart = self:kartlar(client, true)[tonumber(sira)]
		if not kart or kart.tur == "banka" then return end
		hedef:triggerEvent("cuzdan:belge", client:getCharacterName(), kart)
		client:meChat(true, kart.tur == "kimlik" and "kimliğini gösteriyor." or kart.tur == "ehliyet" and "sürücü belgesini gösteriyor." or "ruhsatını gösteriyor.")
	end)
end

-- Polis kontrolü: sürücü belgesi, yoksa kimlik kartı görünür
function Cuzdan:belgeGoster(player, kime)
	local kartlar = self:kartlar(player, true)
	local kart = kartlar[1]
	for _, k in ipairs(kartlar) do
		if k.tur == "ehliyet" then kart = k end
	end
	kime:triggerEvent("cuzdan:belge", player:getCharacterName(), kart)
end

function Cuzdan:kimlik(player)
	local k = player.m_Kimlik
	return k and {ad = k.ad, soyad = k.soyad} or {ad = player:getName(), soyad = ""}
end

-- gosterirken: kart başkasına uzatılıyor; banka kartı listede olmaz, sıra numaraları değişmez
function Cuzdan:kartlar(player, gosterirken)
	local kisi, k, yuz = self:kimlik(player), player.m_Kimlik, player.m_Skin or player:getModel()
	local no = ("SA %04d %04d"):format(math.floor(player:getId() / 10000), player:getId() % 10000)
	local liste = {{tur = "kimlik", no = no, yuz = yuz, ad = kisi.ad, soyad = kisi.soyad, dogum = k and k.yil or "", memleket = k and k.yer or ""}}
	-- Hangi kimliği uzatacağına oyuncu karar verir; karşıdaki sahte olduğunu görmez
	local sahte = FakeId and FakeId.getActive and FakeId.getActive(player)
	if sahte then
		local ad, soyad = sahte.name:match("^(.-)%s+(%S+)$")
		liste[2] = {tur = "kimlik", kisa = not gosterirken and "Sahte kimlik" or nil, no = ("SA %04d %04d"):format(sahte.expires % 10000, sahte.expires * 7 % 10000), yuz = yuz,
			ad = ad or sahte.name, soyad = soyad or "", dogum = k and k.yil + 3 or "", memleket = k and k.yer or ""}
	end

	local siniflar = {}
	for _, s in ipairs({{"hasDrivingLicense", "Otomobil"}, {"hasBikeLicense", "Motosiklet"}, {"hasTruckLicense", "Kamyon"}, {"hasPilotsLicense", "Uçak"}}) do
		if player[s[1]](player) then siniflar[#siniflar + 1] = s[2] end
	end
	if #siniflar > 0 then
		local ceza = 0
		for _, tur in ipairs({"Driving", "Bike", "Truck", "Pilot"}) do ceza = math.max(ceza, player:getSTVO(tur)) end
		liste[#liste + 1] = {tur = "ehliyet", no = no, yuz = yuz, ad = kisi.ad, soyad = kisi.soyad, puan = ceza, enPuan = 20, siniflar = siniflar}
	end

	local ruhsatlar = {}
	for id in pairs(player.m_Permits or {}) do
		if PERMITS[id] then ruhsatlar[#ruhsatlar + 1] = id end
	end
	table.sort(ruhsatlar, function(a, b) return PERMITS[a].order < PERMITS[b].order end)
	for _, id in ipairs(ruhsatlar) do
		local ad = PERMITS[id].name
		liste[#liste + 1] = {tur = "ruhsat", baslik = utf8.upper(utf8.sub(ad, 1, 1)) .. utf8.sub(ad, 2), no = no, ad = kisi.ad, soyad = kisi.soyad, kurum = "San Andreas Valiliği", yerler = "Bütün eyalet"}
	end

	if not gosterirken then
		liste[#liste + 1] = {tur = "banka", no = ("5410 %04d %04d %04d"):format(player:getId() * 7919 % 10000, math.floor(player:getId() / 10000), player:getId() % 10000), ad = kisi.ad, soyad = kisi.soyad}
	end
	return liste
end
