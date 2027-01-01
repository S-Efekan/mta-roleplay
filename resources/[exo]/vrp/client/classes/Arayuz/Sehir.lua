-- M: büyük harita. Çizim arayuz'de (istemci/sehirharita.lua, liste ui/js/sehir.js); yerler eXo'nun haritadaki simgelerinden, yol tarifi GPS sınıfından gelir.
-- CustomF11Map.toggle ve setCustomClickCallback arayuz çalışırken buraya yönlenir.
Sehir = {Acik = false}

local secici, zamanlayici, tur, sonListe

local function renk(c)
	local r, g, b = fromcolor(c)
	return ("#%02x%02x%02x"):format(r, g, b)
end

local function simgeRengi(blip)
	local c = blip:getColor()
	if c == Color.White and core:get("HUD", "coloredBlips", true) then c = blip:getOptionalColor() end
	return renk(c)
end

local function yeri(blip)
	local e = blip:getAttachedElement()
	if e and (not isElement(e) or getElementInterior(e) ~= 0 or getElementDimension(e) ~= 0) then return end
	local x, y = blip:getPosition()
	if x and math.abs(x) < 3500 and math.abs(y) < 3500 then return {math.floor(x), math.floor(y), getZoneName(x, y, 0)} end
end

local function satir(ad, id, blipler)
	local yerler = {}
	for _, b in pairs(blipler) do yerler[#yerler + 1] = yeri(b) end
	if #yerler == 0 then return end
	local b = blipler[1]
	return {id = id, ad = ad, resim = "http://mta/" .. getResourceName(getThisResource()) .. "/" .. b:getImagePath(), renk = simgeRengi(b), gizli = not core:get("BlipVisibility", b:getSaveName(), true), yerler = yerler}
end

local function gruplar()
	local l = {}
	-- Adı olmayan simgeler o an yapılan işin hedefleridir
	local is, sira = {}, {}
	for _, b in pairs(Blip.Blips) do
		if not b:getDisplayText() and b.m_RawImagePath ~= "North.png" then
			local a = b.m_RawImagePath .. simgeRengi(b)
			if not is[a] then is[a] = {} sira[#sira + 1] = a end
			table.insert(is[a], b)
		end
	end
	local g = {ad = "Şu anki işin", satirlar = {}}
	for _, a in ipairs(sira) do g.satirlar[#g.satirlar + 1] = satir("İşaretli yer", is[a][1]:getSaveName(), is[a]) end
	if #g.satirlar > 0 then l[1] = g end

	for i = 1, #BLIP_CATEGORY_ORDER do
		local kat = BLIP_CATEGORY_ORDER[i] -- "_" burada çeviri fonksiyonu, döngü değişkeni olamaz
		g = {ad = _(kat), satirlar = {}}
		for metin, blipler in pairs(Blip.DisplayTexts[kat] or {}) do
			if blipler[1] then g.satirlar[#g.satirlar + 1] = satir(_(metin), blipler[1]:getSaveName(), blipler) end
		end
		table.sort(g.satirlar, function(a, b) return turkceOnce(a.ad, b.ad) end)
		if #g.satirlar > 0 then l[#l + 1] = g end
	end
	return l
end

local function alanlar()
	local l = {}
	for _, a in pairs(HUDRadar:getSingleton().m_Areas) do l[#l + 1] = {a.X, a.Y, a.Width, a.Height, renk(a.color), a.flashing and true or false} end
	return l
end

-- Soldaki listenin içeriği; yalnız bu değişince sayfadaki liste yeniden kurulur
local function listeIzi(g)
	local l = {}
	for _, grup in ipairs(g) do
		for _, s in ipairs(grup.satirlar) do l[#l + 1] = s.id .. s.ad .. #s.yerler .. tostring(s.gizli) end
	end
	return table.concat(l, "|")
end

local function anlik()
	local x, y = getElementPosition(localPlayer)
	local _, _, yon = getElementRotation(getPedOccupiedVehicle(localPlayer) or localPlayer)
	local r = Arayuz.cagir("haritaRota")
	return {ben = {x = math.floor(x), y = math.floor(y), yon = math.floor(yon)}, hedef = r and {x = r.x, y = r.y} or false, mesafe = r and r.mesafe or false}
end

local function isinla(x, y)
	fadeCamera(false)
	setTimer(function()
		local e = localPlayer.vehicle or localPlayer
		e:setFrozen(true)
		e:setPosition(x, y, 0)
		setTimer(function()
			triggerServerEvent("adminTriggerFunction", root, "gotocords", {x, y, getGroundPosition(x, y, 500) + 2})
			fadeCamera(true)
			e:setFrozen(false)
		end, 250, 1)
	end, 2000, 1)
end

local function dinle(eylem, veri)
	if eylem == "kapandi" then
		Sehir.Acik, secici = false, nil
		if isTimer(zamanlayici) then killTimer(zamanlayici) end
	elseif eylem == "sec" and secici then
		if secici(veri.x, veri.y) then
			secici = nil
			Arayuz.kapat("sehir")
		end
	elseif eylem == "yol" then
		GPS:getSingleton():startNavigationTo(Vector3(veri.x, veri.y, 0))
		Arayuz.guncelle("sehir", anlik())
	elseif eylem == "yolsil" then
		if veri.x and getKeyState("lshift") and localPlayer:getRank() >= ADMIN_RANK_PERMISSION["gotocords"] then
			Arayuz.kapat("sehir")
			return isinla(veri.x, veri.y)
		end
		GPS:getSingleton():stopNavigation()
		Arayuz.guncelle("sehir", anlik())
	elseif eylem == "goster" then
		core:set("BlipVisibility", veri.id, not veri.gizli)
	end
end

function Sehir.ac(baslik)
	local veri = anlik()
	veri.gruplar, veri.alanlar, veri.secim = gruplar(), alanlar(), baslik or false
	veri.tus = tostring(core:get("KeyBindings", "KeyToggleMap", "m")):lower()
	sonListe = listeIzi(veri.gruplar)
	Sehir.Acik, tur = true, 0
	Arayuz.ac("sehir", veri, dinle)
	if isTimer(zamanlayici) then killTimer(zamanlayici) end
	zamanlayici = setTimer(function()
		tur = tur + 1
		local yeni = anlik()
		if tur % 5 == 0 then
			yeni.gruplar, yeni.alanlar = gruplar(), alanlar()
			local iz = listeIzi(yeni.gruplar)
			yeni.listeDegisti, sonListe = iz ~= sonListe, iz
		end
		Arayuz.guncelle("sehir", yeni)
	end, 400, 0)
end

function Sehir.toggle()
	if Sehir.Acik then return Arayuz.kapat("sehir") end
	if Arayuz.bosMu() then Sehir.ac() end
end

-- fn(x, y) true dönerse harita kapanır
function Sehir.sec(fn)
	if secici then return end
	secici = fn
	Sehir.ac("Haritada bir yere tıkla")
end
