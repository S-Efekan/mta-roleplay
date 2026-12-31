-- Tab ile açılan envanter. Eşyaları ve kuralları eXo'nun Inventory sınıfı tutar, burası onları arayuz ekranına taşır.
Envanter = {Acik = false}

local SIRA = {{"Items", "Eşya"}, {"Essen", "Yiyecek"}, {"Objekte", "Kurulacak"}, {"Drogen", "Uyuşturucu"}}
local KULLAN = {Items = "Kullan", Essen = "Ye", Objekte = "Yerleştir", Drogen = "Kullan"}
local RESIM = "http://mta/" .. getResourceName(getThisResource()) .. "/"
local YAKIN = 4 -- eşya verilebilecek en uzak mesafe, metre

-- Yanındaki en yakın oyuncu; cüzdan da bunu kullanır
function Envanter.yakindaki()
	local x, y, z = getElementPosition(localPlayer)
	local enYakin, mesafe = nil, YAKIN
	for _, oyuncu in ipairs(getElementsByType("player", root, true)) do
		if oyuncu ~= localPlayer and getElementDimension(oyuncu) == getElementDimension(localPlayer) and getElementInterior(oyuncu) == getElementInterior(localPlayer) then
			local u = getDistanceBetweenPoints3D(x, y, z, getElementPosition(oyuncu))
			if u < mesafe then enYakin, mesafe = oyuncu, u end
		end
	end
	return enYakin
end

local function elinKolunBagli()
	return localPlayer:getData("isTied") or localPlayer:getPublicSync("cuffed") or localPlayer:getData("Admin:IsFrozen")
end

local yerler = {} -- ekrandaki id -> çanta, göz ve eşya
local function topla()
	local env = Inventory:getSingleton()
	local canta, esyalar, bilgi, slot = env:getBagData(), env:getItems(), env:getItemData(), env.m_Slots or {}
	local liste, doluluk, silahSayisi = {}, {}, 0
	yerler = {}
	for i = 1, 12 do
		local silah = getPedWeapon(localPlayer, i)
		if silah and silah ~= 0 and WEAPON_NAMES[silah] then
			local id, mermi = "silah" .. i, getPedTotalAmmo(localPlayer, i)
			yerler[id] = {silah = i}
			silahSayisi = silahSayisi + 1
			liste[#liste + 1] = {id = id, ad = _(WEAPON_NAMES[silah]), adet = i <= 1 and 1 or mermi, resim = RESIM .. FileModdingHelper:getSingleton():getWeaponImage(silah), silah = true,
				kullan = getPedWeaponSlot(localPlayer) == i and "Kaldır" or "Eline al", birakilmaz = true, not_ = i > 1 and mermi .. " mermi" or ""}
		end
	end
	if canta and esyalar and bilgi then
		for i = 1, #SIRA do
			local s = SIRA[i] -- "_" burada çeviri fonksiyonu, döngü değişkeni olamaz
			local gozler, dolu = {}, 0
			for goz in pairs(canta[s[1]] or {}) do gozler[#gozler + 1] = tonumber(goz) end
			table.sort(gozler)
			for j = 1, #gozler do
				local goz = gozler[j]
				local esya = esyalar[(canta[s[1]][goz] or canta[s[1]][tostring(goz)])]
				local b = esya and bilgi[esya.Objekt]
				if b then
					local id, aciklama = s[1] .. ":" .. goz, _(b.Info or "")
					dolu = dolu + 1
					yerler[id] = {canta = s[1], goz = goz, esya = esya, bilgi = b}
					if esya.Objekt == "Kleidung" and SkinInfo[tonumber(esya.Value)] then aciklama = SkinInfo[tonumber(esya.Value)][1] end
					liste[#liste + 1] = {id = id, ad = _(esya.Objekt), adet = tonumber(esya.Menge) or 1, resim = RESIM .. "files/images/Inventory/items/" .. b.Icon, not_ = aciklama, tur = s[2],
						saglam = esya.WearLevel and b.MaxWear and math.max(0, math.min(1, esya.WearLevel / b.MaxWear)) or nil,
						kullan = KULLAN[s[1]], ikinci = FISHING_RODS and FISHING_RODS[esya.Objekt] and "Takımını seç" or nil, birakilmaz = b.Wegwerf ~= 1, verilir = b.Handel == 1}
				end
			end
			doluluk[#doluluk + 1] = {s[2], dolu, slot[s[1]] or Envanter.SLOT[s[1]]}
		end
	end
	for _, e in ipairs(liste) do e["not"], e.not_ = e.not_, nil end -- "not" Lua'da ayrılmış sözcük
	local yakin = Envanter.yakindaki()
	return {sunucu = true, kare = math.max(20, #liste), atilir = "Çöpe at", yakin = yakin and Karakter.adi(yakin) or false, doluluk = doluluk, goz = {{ad = "Envanter", esya = liste}}}
end
Envanter.SLOT = {Items = 21, Objekte = 5, Essen = 6, Drogen = 7}

function Envanter.ac()
	if not Arayuz.bosMu() or isPedDead(localPlayer) then return end
	Envanter.Acik = true
	triggerServerEvent("refreshInventory", localPlayer)
	Arayuz.ac("envanter", topla(), Envanter.dinle)
end
function Envanter.kapat() Arayuz.kapat("envanter") end
function Envanter.toggle() if Envanter.Acik then Envanter.kapat() else Envanter.ac() end end
function Envanter.tazele()
	if Envanter.Acik then Arayuz.guncelle("envanter", topla()) end
end

function Envanter.dinle(eylem, veri)
	if eylem == "kapandi" then
		Envanter.Acik = false
		Inventory:getSingleton().Show = false
		return
	end
	local y = yerler[veri.id]
	if not y then return end
	if elinKolunBagli() then return Arayuz.bildirim("Şu an eşyalarına uzanamıyorsun.", "kotu") end
	if y.silah then
		if eylem == "kullan" then
			setPedWeaponSlot(localPlayer, getPedWeaponSlot(localPlayer) == y.silah and 0 or y.silah)
			setTimer(Envanter.tazele, 150, 1)
		end
		return
	end
	local ad = y.esya.Objekt
	if eylem == "kullan" then
		triggerServerEvent("onPlayerItemUseServer", localPlayer, y.goz - 1, y.canta, ad, y.goz, y.bilgi.Verbraucht == 1)
	elseif eylem == "ikinci" then
		Envanter.kapat()
		triggerServerEvent("onPlayerSecondaryItemUseServer", localPlayer, y.goz - 1, y.canta, ad, y.goz)
	elseif eylem == "birak" then
		if y.bilgi.Wegwerf == 1 then triggerServerEvent("throwItem", localPlayer, false, y.canta, y.goz - 1, y.goz, ad) end
	elseif eylem == "ver" then
		Envanter.ver(y)
	end
end

-- Yanındakine ver ya da sat; karşı taraf onaylayınca eşya geçer
function Envanter.ver(y)
	local kime, adet = Envanter.yakindaki(), tonumber(y.esya.Menge) or 1
	if not kime or y.bilgi.Handel ~= 1 then return end
	Arayuz.ac("form", {
		ad = "esyaver", baslik = _(y.esya.Objekt), alt = Karakter.adi(kime) .. " kişisine", gonder = "Teklif et",
		alanlar = {{id = "adet", ad = "Adet", tur = "sayi", deger = 1, en_az = 1, en_cok = adet}, {id = "fiyat", ad = "Fiyat", tur = "sayi", para = true, deger = 0, en_az = 0, en_cok = 1000000, adim = 100}},
		["not"] = "Fiyatı 0 bırakırsan hediye olur."
	}, function(eylem, veri)
		if eylem ~= "gonder" or not isElement(kime) then return end
		triggerServerEvent("requestTrade", localPlayer, "Item", kime, y.esya.Objekt, math.min(adet, tonumber(veri.adet) or 1), tonumber(veri.fiyat) or 0, y.esya.Value)
		Arayuz.bildirim("Teklifin iletildi, cevabı bekleniyor.", "bilgi")
	end)
end
