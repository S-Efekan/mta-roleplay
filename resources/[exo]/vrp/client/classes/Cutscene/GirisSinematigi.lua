-- Giriş sinematiği: yeni oyuncuya şehri, yapılabilecekleri ve tarafları gerçek yerlerde gösterir.
-- Sahneler: Cutscenes/GirisSahneleri.lua. İlk girişte kendiliğinden, sonra /tanitim ile açılır.
--
-- Başka ekranlardan:
--   GirisSinematigi:getSingleton():baslat(bitinceFonksiyon)
--   GirisSinematigi.beklet(true / false)   ilk açılışı karakter yaratma gibi bir ekran kapanana kadar bekletir
--   GirisSinematigi.Oynuyor                oynarken true (element verisi: "sinematik")

GirisSinematigi = inherit(Singleton)
GirisSinematigi.Oynuyor = false
GirisSinematigi.Bekletiliyor = false
addRemoteEvents{"giris:durum"}

local KARARMA = 600 -- sahne geçişindeki kararma, ms
local SIYAH = 500 -- sahne kurulduktan sonra modeller yüklenirken siyah beklenen süre, ms
local GEC_SURESI = 900 -- tanıtımı geçmek için boşluk tuşunu basılı tutma süresi, ms
local RADYO = 4 -- Bounce FM; oyuncunun kendi oyun dosyalarından çalar
local SERBEST_TUS = {escape = true, f8 = true, f12 = true}

function GirisSinematigi.beklet(durum)
	GirisSinematigi.Bekletiliyor = durum and true or false
end

function GirisSinematigi:constructor()
	self.m_Ciz = bind(self.ciz, self)
	self.m_Kare = bind(self.kare, self)
	self.m_Tus = bind(self.tus, self)
	self.m_Hasar = bind(self.hasar, self)
	addCommandHandler("tanitim", function() self:baslat() end)
	addEventHandler("giris:durum", root, bind(self.durum, self))
	triggerServerEvent("giris:sor", localPlayer)
end

-- Sunucunun cevabı: bu karakter tanıtımı izlemiş mi?
function GirisSinematigi:durum(izlendi)
	if izlendi then
		Tour:getSingleton():sor()
		return
	end
	if self.m_Bekleyen or GirisSinematigi.Oynuyor then return end
	self.m_Bekleyen = setTimer(function()
		if GirisSinematigi.Bekletiliyor or LoginGUI:isInstantiated() or isPedDead(localPlayer) then return end
		killTimer(self.m_Bekleyen)
		self.m_Bekleyen = nil
		self:baslat(function() Tour:getSingleton():sor() end, true)
	end, 100, 0)
end

-- ---- Başlangıç ve bitiş ----
function GirisSinematigi:baslat(bitince, ilk)
	if GirisSinematigi.Oynuyor then return false end
	if not ilk and (isPedInVehicle(localPlayer) or isPedDead(localPlayer) or isElementFrozen(localPlayer) or not isPedOnGround(localPlayer)
		or getCameraTarget() ~= localPlayer) then
		ErrorBox:new("Tanıtımı izlemek için yaya ve boşta olmalısın.")
		return false
	end

	GirisSinematigi.Oynuyor = true
	setElementData(localPlayer, "sinematik", true, false)
	self.m_Bitince, self.m_Ilk = bitince, ilk
	self.m_Kapaniyor, self.m_GecBasi = false, nil
	self.m_Sira, self.m_Sahne, self.m_Parcalar = 0, nil, {}
	self.m_Onceki = {
		boyut = getElementDimension(localPlayer), hava = getWeather(), sis = getFogDistance(), uzak = getFarClipDistance()
	}

	-- Harita eklentileri 0. boyutta durur. Yalnız istemcide değişir, sunucuya gitmez.
	setElementDimension(localPlayer, 0)
	setElementFrozen(localPlayer, true)
	setCameraInterior(0)
	setOcclusionsEnabled(false)
	setFogDistance(250)
	setFarClipDistance(1500)
	HUDRadar:getSingleton():hide()
	HUDUI:getSingleton():hide()
	self:radyo(RADYO)

	local b = screenHeight / 1080
	self.m_B = b
	self.m_Yazi = dxCreateFont("files/fonts/Overpass.ttf", math.max(9, math.floor(20 * b)), false, "antialiased") or "default"
	self.m_Kalin = dxCreateFont("files/fonts/Overpass-Bold.ttf", math.max(8, math.floor(13 * b)), false, "antialiased") or "default-bold"
	self.m_Buyuk = dxCreateFont("files/fonts/Overpass-Bold.ttf", math.max(18, math.floor(40 * b)), false, "antialiased") or "default-bold"

	fadeCamera(false, 0)
	addEventHandler("onClientPreRender", root, self.m_Kare)
	addEventHandler("onClientRender", root, self.m_Ciz, true, "low-1000")
	addEventHandler("onClientKey", root, self.m_Tus, true, "high+1000")
	addEventHandler("onClientPlayerDamage", localPlayer, self.m_Hasar, true, "high+1000")
	self:sonraki()
	return true
end

function GirisSinematigi:bitir()
	if not GirisSinematigi.Oynuyor or self.m_Kapaniyor then return end
	self.m_Kapaniyor = true
	fadeCamera(false, 0.3)
	setTimer(function() self:topla() end, 400, 1)
end

function GirisSinematigi:topla()
	removeEventHandler("onClientPreRender", root, self.m_Kare)
	removeEventHandler("onClientRender", root, self.m_Ciz)
	removeEventHandler("onClientKey", root, self.m_Tus)
	removeEventHandler("onClientPlayerDamage", localPlayer, self.m_Hasar)
	self:temizle()
	for _, yazi in ipairs({self.m_Yazi, self.m_Kalin, self.m_Buyuk}) do
		if isElement(yazi) then destroyElement(yazi) end
	end
	self:radyo(0)

	local o = self.m_Onceki
	setWeather(o.hava)
	setFogDistance(o.sis)
	setFarClipDistance(o.uzak)
	setOcclusionsEnabled(true)
	setElementDimension(localPlayer, o.boyut)
	setCameraInterior(getElementInterior(localPlayer))
	triggerServerEvent("onClientRequestTime", localPlayer) -- saati sunucudan geri al
	if getElementInterior(localPlayer) == 0 then
		local x, y, z = getElementPosition(localPlayer)
		enginePreloadWorldArea(x, y, z)
	end
	setCameraTarget(localPlayer)
	HUDRadar:getSingleton():show()
	HUDUI:getSingleton():show()
	showChat(true)

	GirisSinematigi.Oynuyor = false
	setElementData(localPlayer, "sinematik", false, false)
	local ilk, bitince = self.m_Ilk, self.m_Bitince
	self.m_Bitince = nil
	setTimer(function()
		-- Zemin yeniden yüklensin diye biraz sonra bırakılır
		setElementFrozen(localPlayer, false)
		fadeCamera(true, 1)
		if ilk then
			triggerServerEvent("unfreezePlayer", localPlayer)
			triggerServerEvent("giris:bitti", localPlayer)
		end
		if bitince then bitince() end
	end, 500, 1)
end

function GirisSinematigi:radyo(kanal)
	-- RadioGUI oyunun radyosunu hep iptal eder; onun yaptığı gibi bir anlığına izin verilir
	removeEventHandler("onClientPlayerRadioSwitch", root, cancelEvent)
	setRadioChannel(kanal)
	addEventHandler("onClientPlayerRadioSwitch", root, cancelEvent)
end

function GirisSinematigi:hasar()
	if self.m_Ilk then cancelEvent() else self:bitir() end
end

function GirisSinematigi:tus(dugme, basili)
	if not basili or SERBEST_TUS[dugme:lower()] or isMainMenuActive() or isConsoleActive() then return end
	cancelEvent()
	if self.m_Kapaniyor then return end
	if dugme == "space" then
		self.m_GecBasi = getTickCount()
	elseif (dugme == "enter" or dugme == "num_enter") and self:gecen() > SIYAH then
		self.m_Bitis = math.min(self.m_Bitis, self:gecen() + KARARMA)
	end
end

-- ---- Sahne kurma ----
function GirisSinematigi:temizle()
	for _, e in ipairs(self.m_Parcalar) do
		if isElement(e) then destroyElement(e) end
	end
	self.m_Parcalar, self.m_Araclar, self.m_Kisiler = {}, {}, {}
end

function GirisSinematigi:ekle(e)
	if not e then return end
	setElementDimension(e, 0)
	self.m_Parcalar[#self.m_Parcalar + 1] = e
	return e
end

local function zemin(x, y, z)
	local g = getGroundPosition(x, y, z + 2)
	return g and g ~= 0 and math.abs(g - z) < 4 and g or z - 1
end

-- Sokak seviyesindeki kamera duvarın içinde veya yerin altında kalmasın
local function kamerayiDuzelt(kx, ky, kz, bx, by, bz)
	local carpti, cx, cy, cz = processLineOfSight(bx, by, bz + 0.8, kx, ky, kz, true, false, false, true, false)
	if carpti then
		local d = getDistanceBetweenPoints3D(bx, by, bz, cx, cy, cz)
		local k = math.max(0, d - 0.6) / math.max(0.1, d)
		kx, ky, kz = bx + (cx - bx) * k, by + (cy - by) * k, bz + (cz - bz) * k
	end
	local g = getGroundPosition(kx, ky, kz + 1)
	if g and g ~= 0 and kz < g + 0.8 then kz = g + 0.8 end
	return kx, ky, kz
end

function GirisSinematigi:kur(sahne)
	for _, k in ipairs(sahne.kisiler or {}) do
		local ped = self:ekle(createPed(k[1], k[2], k[3], zemin(k[2], k[3], k[4]) + 1, k[5]))
		if ped then
			setElementFrozen(ped, true)
			self.m_Kisiler[#self.m_Kisiler + 1] = {ped = ped, blok = k[6], anim = k[7]}
		end
	end
	for i, a in ipairs(sahne.araclar or {}) do
		local z = zemin(a[2], a[3], a[4])
		local arac = self:ekle(createVehicle(a[1], a[2], a[3], z + 0.7, 0, 0, a[5], "LS " .. (100 + i * 37)))
		if arac then
			setElementFrozen(arac, true)
			setElementCollisionsEnabled(arac, false)
			if a.renk then setVehicleColor(arac, unpack(a.renk)) end
			if a.siren then setVehicleSirensOn(arac, true) end
			local gece = sahne.saat[1] >= 19 or sahne.saat[1] < 7
			setVehicleOverrideLights(arac, a.git and gece and 2 or 1)
			if a.git then setVehicleEngineState(arac, true) end
			if a.surucu then
				local surucu = self:ekle(createPed(a.surucu, a[2], a[3], z + 2))
				if surucu then warpPedIntoVehicle(surucu, arac) end
			end
			self.m_Araclar[i] = {arac = arac, x = a[2], y = a[3], z = z, git = a.git, gitZ = a.git and zemin(a.git[1], a.git[2], a[4])}
		end
	end
	for _, e in ipairs(sahne.esyalar or {}) do
		local x, y = e[2], e[3]
		local nesne = self:ekle(createObject(e[1], x, y, e[4], 0, 0, e[5] or 0))
		if nesne then
			local _, _, alt = getElementBoundingBox(nesne)
			if alt then setElementPosition(nesne, x, y, zemin(x, y, e[4]) - alt) end
		end
	end
end

function GirisSinematigi:sonraki()
	self.m_Sira = self.m_Sira + 1
	local sahne = GIRIS_SAHNELERI[self.m_Sira]
	if not sahne then return self:bitir() end
	self:temizle()
	self.m_Sahne = sahne
	setWeather(sahne.hava)
	setTime(sahne.saat[1], sahne.saat[2])

	-- Kamera oyuncudan uzakta: yalnız bu çağrı o bölgenin binalarını ve zeminini hemen yükler
	local k = sahne.kamera
	if k then
		setCameraMatrix(k[1], k[2], k[3], k[4], k[5], k[6])
		enginePreloadWorldArea(k[4], k[5], k[6])
		enginePreloadWorldArea(k[1], k[2], k[3])
	else
		local a = sahne.araclar[sahne.takip.arac]
		setCameraMatrix(a[2], a[3], a[4] + 5, a.git[1], a.git[2], a[4])
		enginePreloadWorldArea(a[2], a[3], a[4])
	end

	-- Bir kişi veya araç kurulamazsa sahne onsuz sürer
	local oldu, hata = pcall(self.kur, self, sahne)
	if not oldu then outputDebugString("Giriş sinematiği, sahne " .. self.m_Sira .. ": " .. tostring(hata), 2) end

	self.m_Yol = k
	if k and sahne.yakin then
		local d = {unpack(k)}
		d[1], d[2], d[3] = kamerayiDuzelt(unpack(k, 1, 6))
		d[7], d[8], d[9] = kamerayiDuzelt(unpack(k, 7, 12))
		self.m_Yol = d
	end

	-- Yazıların başlangıç ve bitişi, sahne saatine göre
	local t = SIYAH + 300
	self.m_Yazilar = {}
	for i, y in ipairs(sahne.yazilar) do
		self.m_Yazilar[i] = {satirlar = self:bol(y[1]), bas = t, son = t + y[2]}
		t = t + y[2]
	end
	self.m_Bitis = t + KARARMA
	self.m_Sure = self.m_Bitis
	self.m_Acildi, self.m_Karardi = false, false
	self.m_Bas = getTickCount() -- yükleme oyunu bir an durdurur, süre ondan sonra başlar
end

function GirisSinematigi:gecen()
	return getTickCount() - self.m_Bas
end

-- ---- Her kare ----
function GirisSinematigi:kare()
	if not self.m_Sahne then return end
	if not isElementFrozen(localPlayer) then setElementFrozen(localPlayer, true) end -- sunucu girişten sonra serbest bırakır
	if isChatVisible() then showChat(false) end -- eXo oturum açılınca sohbeti yeniden açar

	if self.m_GecBasi and not self.m_Kapaniyor then
		if not getKeyState("space") then
			self.m_GecBasi = nil
		elseif getTickCount() - self.m_GecBasi >= GEC_SURESI then
			self:bitir()
		end
	end

	local t = self:gecen()
	if not self.m_Kapaniyor then
		if t >= self.m_Bitis then
			self:sonraki()
			if self.m_Kapaniyor then return end
			t = 0
		elseif not self.m_Karardi and t >= self.m_Bitis - KARARMA then
			self.m_Karardi = true
			fadeCamera(false, KARARMA / 1000)
		elseif not self.m_Acildi and t >= SIYAH then
			self.m_Acildi = true
			fadeCamera(true, KARARMA / 1000)
		end
	end

	local sahne = self.m_Sahne
	local oran = math.min(1, t / self.m_Sure)
	if sahne.saatSon then
		local bas, son = sahne.saat[1] * 60 + sahne.saat[2], sahne.saatSon[1] * 60 + sahne.saatSon[2]
		local dk = math.floor(bas + (son - bas) * oran)
		setTime(math.floor(dk / 60), dk % 60)
	end

	for _, k in ipairs(self.m_Kisiler) do
		if not k.oldu and isElement(k.ped) and isElementStreamedIn(k.ped) then
			setPedAnimation(k.ped, k.blok, k.anim, -1, true, false, false, false)
			k.oldu = true
		end
	end
	for _, a in pairs(self.m_Araclar) do
		if isElement(a.arac) and (a.git or t < SIYAH) then
			local x, y, z = a.x, a.y, a.z
			if a.git then x, y, z = x + (a.git[1] - x) * oran, y + (a.git[2] - y) * oran, z + (a.gitZ - z) * oran end
			local yukseklik = isElementStreamedIn(a.arac) and getElementDistanceFromCentreOfMassToBaseOfModel(a.arac) or 0.7
			setElementPosition(a.arac, x, y, z + yukseklik)
			a.sx, a.sy, a.sz = x, y, z
		end
	end

	self:kamera(oran)
end

function GirisSinematigi:kamera(oran)
	local k, takip = self.m_Yol, self.m_Sahne.takip
	if k then
		local function ara(i) return k[i] + (k[i + 6] - k[i]) * oran end
		setCameraMatrix(ara(1), ara(2), ara(3), ara(4), ara(5), ara(6))
		return
	end
	local a = self.m_Araclar[takip.arac]
	if not a or not a.sx then return end
	local yon = math.rad(self.m_Sahne.araclar[takip.arac][5])
	local function nokta(p)
		return a.sx + p[1] * math.cos(yon) - p[2] * math.sin(yon), a.sy + p[1] * math.sin(yon) + p[2] * math.cos(yon), a.sz + p[3]
	end
	local x, y, z = nokta(takip.yer)
	setCameraMatrix(x, y, z, nokta(takip.bak))
end

-- ---- Yazılar ----
function GirisSinematigi:bol(metin)
	local en, satirlar, satir = 640 * self.m_B, {}, ""
	for kelime in metin:gmatch("%S+") do
		local dene = satir == "" and kelime or satir .. " " .. kelime
		if satir ~= "" and dxGetTextWidth(dene, 1, self.m_Yazi) > en then
			satirlar[#satirlar + 1] = satir
			satir = kelime
		else
			satir = dene
		end
	end
	satirlar[#satirlar + 1] = satir
	return satirlar
end

local function gorunurluk(t, bas, son, gecis)
	return math.max(0, math.min(1, (t - bas) / gecis, (son - t) / gecis))
end

function GirisSinematigi:ciz()
	local sahne = self.m_Sahne
	if not sahne then return end
	local b, t = self.m_B, self:gecen()
	local en, boy = screenWidth, screenHeight
	local serit = math.floor(84 * b)
	dxDrawRectangle(0, 0, en, serit, tocolor(0, 0, 0))
	dxDrawRectangle(0, boy - serit, en, serit, tocolor(0, 0, 0))
	if self.m_Kapaniyor then return end

	-- Sol üst: anlatım
	local sol, ust, pay = 48 * b, serit + 36 * b, 24 * b
	for _, y in ipairs(self.m_Yazilar) do
		local g = gorunurluk(t, y.bas, math.min(y.son, self.m_Bitis - KARARMA / 2), 250)
		if g > 0 then
			local satirBoyu, baslikBoyu = dxGetFontHeight(1, self.m_Yazi), dxGetFontHeight(1, self.m_Kalin)
			local kutuEn, kutuBoy = 640 * b + pay * 2, pay * 1.6 + baslikBoyu + 6 * b + #y.satirlar * satirBoyu
			dxDrawRectangle(sol, ust, kutuEn, kutuBoy, tocolor(0, 0, 0, 175 * g))
			local r = sahne.renk or {205, 205, 205}
			local yy = ust + pay * 0.8
			dxDrawText(sahne.bolum, sol + pay, yy, sol + kutuEn, yy + baslikBoyu, tocolor(r[1], r[2], r[3], 255 * g), 1, self.m_Kalin)
			yy = yy + baslikBoyu + 6 * b
			for i, satir in ipairs(y.satirlar) do
				local sy = yy + (i - 1) * satirBoyu
				dxDrawText(satir, sol + pay, sy, sol + kutuEn, sy + satirBoyu, tocolor(255, 255, 255, 255 * g), 1, self.m_Yazi)
			end
		end
	end

	-- Sağ alt: yerin veya tarafın adı
	local g = gorunurluk(t, SIYAH + 300, self.m_Bitis - KARARMA / 2, 400)
	if g > 0 then
		local r = sahne.renk or {255, 255, 255}
		local alt = boy - serit - 28 * b
		dxDrawText(sahne.ad, 2 * b, 2 * b, en - 46 * b, alt + 2 * b, tocolor(0, 0, 0, 200 * g), 1, self.m_Buyuk, "right", "bottom")
		dxDrawText(sahne.ad, 0, 0, en - 48 * b, alt, tocolor(r[1], r[2], r[3], 255 * g), 1, self.m_Buyuk, "right", "bottom")
	end

	-- Alt şerit: tuşlar
	dxDrawText("Enter  sonraki      Boşluk (basılı tut)  tanıtımı geç", sol, boy - serit, en, boy, tocolor(150, 150, 150), 1, self.m_Kalin, "left", "center")
	if self.m_GecBasi then
		local dolu = math.min(1, (getTickCount() - self.m_GecBasi) / GEC_SURESI)
		dxDrawRectangle(0, boy - 4 * b, en * dolu, 4 * b, tocolor(255, 255, 255))
	end
end
