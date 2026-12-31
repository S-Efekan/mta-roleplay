-- Oyuncuyu sahnenin yerine koyar, aracını kurar, ekran görüntüsünü ve istemci hatalarını bu klasöre yazar.
-- goruntu/<sahne>.jpg: arayüzle birlikte, goruntu/<sahne>_bos.jpg: arayüzsüz (yalnız F6 turunda), gunluk.txt: olanlar ve hatalar.

local GUNLUK = "gunluk.txt"
local araclar, oran = {}, {}

for _, ad in ipairs({"deneme:hazir", "deneme:git", "deneme:goruntu", "deneme:gunluk"}) do addEvent(ad, true) end

local function yaz(metin)
	local d = fileExists(GUNLUK) and fileOpen(GUNLUK) or fileCreate(GUNLUK)
	if not d then return end
	fileSetPos(d, fileGetSize(d))
	local z = getRealTime()
	fileWrite(d, ("[%02d:%02d:%02d] %s\n"):format(z.hour, z.minute, z.second, tostring(metin):sub(1, 1500)))
	fileClose(d)
end

local function temizle(oyuncu)
	if isPedInVehicle(oyuncu) then removePedFromVehicle(oyuncu) end
	for _, e in ipairs(araclar[oyuncu] or {}) do if isElement(e) then destroyElement(e) end end
	araclar[oyuncu] = {}
end

local function dogur(oyuncu)
	spawnPlayer(oyuncu, 2097, -1806.3, 13.6, 270, SKIN, 0, 0)
	setCameraTarget(oyuncu, oyuncu)
end

local function git(ad, can, zirh)
	local yer = YERLER[ad]
	if source ~= resourceRoot or not client or not yer then return end
	if isPedDead(client) then dogur(client) end
	temizle(client)
	takeAllWeapons(client)
	setElementModel(client, yer.skin or SKIN)
	setElementHealth(client, math.max(5, tonumber(can) or 100))
	setPedArmor(client, tonumber(zirh) or 0)
	setElementInterior(client, yer.ic or 0)
	setElementPosition(client, yer.x, yer.y, yer.z + 0.2)
	setElementRotation(client, 0, 0, yer.yon, "default", true)
	if yer.silah then giveWeapon(client, yer.silah, 500, true) end
	local a = yer.arac
	if a then
		local arac = createVehicle(a.model, yer.x, yer.y, yer.z + 0.3, 0, 0, yer.yon, a.plaka)
		if a.renk then setVehicleColor(arac, unpack(a.renk)) end
		setElementData(arac, "fuel", a.yakit)
		setElementData(arac, "mileage", a.km * 1000)
		warpPedIntoVehicle(client, arac)
		setVehicleEngineState(arac, true)
		setVehicleOverrideLights(arac, 2)
		if a.siren then setVehicleSirensOn(arac, true) end
		araclar[client][1] = arac
		if a.yolcu then
			local yolcu = createPed(a.yolcu, yer.x, yer.y, yer.z + 2)
			warpPedIntoVehicle(yolcu, arac, 3)
			araclar[client][2] = yolcu
		end
	end
	setElementData(client, "isBuckeled", true)
	triggerClientEvent(client, "deneme:kuruldu", resourceRoot, ad, araclar[client][1] or false)
	yaz("sahne " .. ad)
end
addEventHandler("deneme:git", resourceRoot, git)

addEventHandler("deneme:hazir", resourceRoot, function(en, boy)
	yaz(("%s bağlandı, ekran %sx%s, sürüm %s"):format(getPlayerName(client), tostring(en), tostring(boy), tostring(getPlayerVersion(client))))
	dogur(client)
	oran[client] = (tonumber(en) and tonumber(boy) and boy / en) or 9 / 16
end)

-- Ekran görüntüsü yalnız deneme içindir; oyun moduna taşınmaz
addEventHandler("deneme:goruntu", resourceRoot, function(etiket)
	if type(etiket) ~= "string" or not etiket:match("^[%w_]+$") then return end
	if not takePlayerScreenShot(client, 1600, math.floor(1600 * (oran[client] or 9 / 16)), etiket, 82, 2000000, 5000) then yaz("görüntü istenemedi: " .. etiket) end
end)
addEventHandler("onPlayerScreenShot", root, function(_, durum, resim, _, etiket)
	if durum == "ok" and resim then
		local yol = "goruntu/" .. etiket .. ".jpg"
		if fileExists(yol) then fileDelete(yol) end
		local d = fileCreate(yol)
		if d then fileWrite(d, resim) fileClose(d) end
	else
		yaz("görüntü alınamadı: " .. tostring(etiket) .. " " .. tostring(durum))
	end
	triggerClientEvent(source, "deneme:cekildi", resourceRoot, etiket)
end)

addEventHandler("deneme:gunluk", resourceRoot, function(metin) yaz("istemci: " .. tostring(metin)) end)
addEventHandler("onDebugMessage", root, function(metin, duzey, dosya, satir)
	if duzey <= 2 then yaz(("sunucu: %s:%s %s"):format(tostring(dosya), tostring(satir), metin)) end
end)

addEventHandler("onPlayerWasted", root, function()
	setTimer(function(o) if isElement(o) then dogur(o) end end, 1500, 1, source)
end)
addEventHandler("onPlayerQuit", root, function()
	temizle(source)
	araclar[source], oran[source] = nil, nil
	yaz(getPlayerName(source) .. " çıktı")
end)
addEventHandler("onResourceStart", resourceRoot, function()
	setGameType("Arayüz denemesi")
	setMapName("San Andreas")
	yaz("---- başladı")
end)
