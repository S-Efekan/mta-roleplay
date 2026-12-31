-- Sürekli görünen gösterge: can, zırh, para, saat, yer levhası, araç.
-- Kendi kendine açılmaz; exports.arayuz:gostergeAc(true) ya da /arayuz gosterge ile açılır.
-- eXo'nun parası MTA'nın parasından ayrıdır: oyun modu exports.arayuz:gosterge({nakit = ...}) yollarsa o geçerli olur.

local gonderilen, zamanlayici, haric = {}, nil, {}
local yer = {ad = nil, aday = nil, sayac = 0}

local function degisen(yeni)
	local fark, var = {}, false
	for k, v in pairs(yeni) do
		local iz = type(v) == "table" and toJSON(v, true) or tostring(v)
		if gonderilen[k] ~= iz and not haric[k] then gonderilen[k] = iz fark[k] = v var = true end
	end
	return var and fark or nil
end

-- Yalnız oyuncunun kendi katmanındakiler sayılır: şehirdeki levha yeraltındakileri ele vermez
local function nufus(ad)
	local n = 0
	for _, p in ipairs(getElementsByType("player")) do
		if getElementDimension(p) == getElementDimension(localPlayer) then
			local x, y, z = getElementPosition(p)
			if getZoneName(x, y, z) == ad then n = n + 1 end
		end
	end
	return n
end

local function yerBilgisi(yeni)
	if getElementInterior(localPlayer) ~= 0 then return end
	local x, y, z = getElementPosition(localPlayer)
	local ad = getZoneName(x, y, z)
	if ad == "Unknown" or ad == yer.ad then yer.aday = nil return end
	-- Sınırda gidip gelirken levha yanıp sönmesin: 1,5 saniye içeride kalmak gerekir
	if yer.aday ~= ad then yer.aday, yer.sayac = ad, 0 end
	yer.sayac = yer.sayac + 1
	if yer.sayac < 6 then return end
	yer.ad, yer.aday = ad, nil
	yeni.yer = {ad = ad, sehir = getZoneName(x, y, z, true), nufus = nufus(ad), rakim = math.max(0, math.floor(z))}
end

local function aracBilgisi(yeni)
	local a = getPedOccupiedVehicle(localPlayer)
	if not a then yeni.arac = false return end
	local vx, vy, vz = getElementVelocity(a)
	yeni.arac = {
		hiz = math.floor((vx * vx + vy * vy + vz * vz) ^ 0.5 * 180 + 0.5),
		yakit = math.floor(tonumber(getElementData(a, "fuel")) or 100),
		km = math.floor((tonumber(getElementData(a, "mileage")) or 0) / 100) / 10,
		vites = getVehicleCurrentGear(a),
		kemer = getElementData(localPlayer, "isBuckeled") and true or false,
		far = getVehicleOverrideLights(a) == 2,
		elfreni = getPedControlState(localPlayer, "handbrake"),
		ariza = getElementHealth(a) < 400,
		sinyal = getElementData(a, "sinyal") or ""
	}
end

local tur = 0
local function tazele()
	tur = tur + 1
	local yeni = {}
	aracBilgisi(yeni)
	if tur % 3 == 1 then
		local s, d = getTime()
		yeni.can = math.floor(getElementHealth(localPlayer))
		yeni.zirh = math.floor(getPedArmor(localPlayer))
		yeni.saat = ("%02d:%02d"):format(s, d)
		if not getResourceFromName("vrp") then yeni.nakit = getPlayerMoney() end
		yerBilgisi(yeni)
	end
	local fark = degisen(yeni)
	if fark then gosterge(fark) end
end

local gostergeAcAsil = gostergeAc
-- disarida: Lua'nın karışmayacağı anahtarlar, örneğin {nakit = true}; {harita = true} küçük haritayı da kapatır. Yeniden çağırmak her şeyi baştan yollar.
function gostergeAc(acik, disarida)
	haric = disarida or {}
	gonderilen, yer = {}, {sayac = 0}
	if acik and not zamanlayici then
		zamanlayici = setTimer(tazele, 100, 0)
	elseif not acik and zamanlayici then
		killTimer(zamanlayici)
		zamanlayici = nil
	end
	return gostergeAcAsil(acik, not haric.harita)
end

addEventHandler("onClientPlayerVoiceStart", root, function() gosterge({konusan = getPlayerName(source)}) end)
addEventHandler("onClientPlayerVoiceStop", root, function() gosterge({konusan = false}) end)

-- /arayuz            ekranların listesi
-- /arayuz telefon    ekranı örnek veriyle açar
-- /arayuz gosterge   göstergeyi açar, kapatır
local acik = false
addCommandHandler("arayuz", function(_, ekran)
	if ekran == "gosterge" then
		acik = not acik
		gostergeAc(acik)
	else
		deneme(ekran or "?")
	end
end)
