-- Sürekli görünen gösterge: can, zırh, nefes, saat, yer levhası, araç.
-- Kendi kendine açılmaz; exports.arayuz:gostergeAc(true) ya da /arayuz gosterge ile açılır.
-- Para, silah, aranma gibi oyun moduna ait bilgileri vrp yollar (client/classes/Arayuz/Gosterge.lua).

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

local function yerBilgisi(yeni)
	if getElementInterior(kisi()) ~= 0 then return end
	local x, y, z = getElementPosition(kisi())
	local ad = getZoneName(x, y, z)
	if ad == "Unknown" or ad == yer.ad then yer.aday = nil return end
	-- Sınırda gidip gelirken levha yanıp sönmesin: 1,5 saniye içeride kalmak gerekir
	if yer.aday ~= ad then yer.aday, yer.sayac = ad, 0 end
	yer.sayac = yer.sayac + 1
	if yer.sayac < 6 then return end
	yer.ad, yer.aday = ad, nil
	yeni.yer = {ad = ad, sehir = getZoneName(x, y, z, true)}
end

local function sinyal(a)
	local sol, sag = getElementData(a, "i:left"), getElementData(a, "i:right")
	return sol and sag and "warn" or sol and "sol" or sag and "sag" or ""
end
local function aracBilgisi(yeni)
	local a = getPedOccupiedVehicle(kisi())
	if not a or getPedOccupiedVehicleSeat(kisi()) ~= 0 then yeni.arac = false return end
	local vx, vy, vz = getElementVelocity(a)
	yeni.arac = {
		hiz = math.floor((vx * vx + vy * vy + vz * vz) ^ 0.5 * 195 + 0.5),
		yakit = math.floor(tonumber(getElementData(a, "fuel")) or 100),
		km = math.floor((tonumber(getElementData(a, "mileage")) or 0) / 100) / 10,
		kemer = getElementData(kisi(), "isBuckeled") and true or getVehicleType(a) ~= "Automobile" or not getVehicleEngineState(a),
		far = getVehicleOverrideLights(a) == 2,
		elfreni = getElementData(a, "Handbrake") and true or isElementFrozen(a) or getPedControlState(localPlayer, "handbrake"),
		ariza = getElementHealth(a) < 400,
		motor = getVehicleEngineState(a),
		sinyal = sinyal(a)
	}
end

-- Suyun altında kalan nefes, yüzde olarak. Havuzda gezince ve ciğer geliştikçe sınır büyür.
local function nefes()
	if not isElementInWater(kisi()) then return 100 end
	local en_cok = 1000 + getPedStat(kisi(), 22) * 1.5 + getPedStat(kisi(), 225) * 1.5
	return math.min(100, math.ceil(getPedOxygenLevel(kisi()) / en_cok * 100))
end

local tur = 0
local function tazele()
	tur = tur + 1
	local yeni = {}
	aracBilgisi(yeni)
	if tur % 3 == 1 then
		local s, d = getTime()
		yeni.can = math.ceil(getElementHealth(kisi()))
		yeni.zirh = math.floor(getPedArmor(kisi()))
		yeni.nefes = nefes()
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
