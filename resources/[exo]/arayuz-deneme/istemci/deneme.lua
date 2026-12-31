-- Arayüzü gerçek oyunda gezdirir.
--   F3: yer listesi   Page Down / Page Up: sonraki, önceki yer   F6: bütün yerleri sırayla gez ve fotoğrafla
local U = exports.arayuz
local simdiki, bekleyen, tur, insa = nil, nil, nil, nil
local EN, BOY = guiGetScreenSize()

addEvent("deneme:kuruldu", true)
addEvent("deneme:cekildi", true)
addEvent("onArayuzDeneme", false)

local function gunluk(metin) triggerServerEvent("deneme:gunluk", resourceRoot, metin) end

local function dondur(don)
	setElementFrozen(localPlayer, don)
	local a = getPedOccupiedVehicle(localPlayer)
	if a then setElementFrozen(a, don) end
end

-- ---- Yer kurma ----
local function radarAyari()
	local e = U:acikEkran()
	Radar.acik = simdiki and not bekleyen and (not e or e == "telefon" or e == "defter" or e == "cuzdan") or false
end

local function kameraArkaya(yer)
	setCameraTarget(localPlayer)
	if getPedOccupiedVehicle(localPlayer) then return end
	-- Kamera açısının yönü oyunda ters sayılabiliyor: ayarla, baktığı yeri ölç, tutmuyorsa sıradakini dene
	local aday = {360 - yer.yon, yer.yon, yer.yon + 180, 180 - yer.yon}
	local i = 0
	local function dene()
		i = i + 1
		if not aday[i] then return gunluk("kamera arkaya alınamadı") end
		setPedCameraRotation(localPlayer, aday[i] % 360)
		setTimer(function()
			local x, y, _, bx, by = getCameraMatrix()
			local fark = (math.deg(math.atan2(-(bx - x), by - y)) - yer.yon + 540) % 360 - 180
			if math.abs(fark) > 25 then dene() elseif i > 1 then gunluk("kamera açısı: " .. i .. ". aday tuttu") end
		end, 120, 1)
	end
	dene()
end

local function foto(ek) triggerServerEvent("deneme:goruntu", resourceRoot, simdiki .. (ek or "")) end

local function yerHazir(ad, yer)
	if not yer.ic then
		-- Zemin yüklendi: ayak yere, tekerlek yola
		local a = getPedOccupiedVehicle(localPlayer)
		local zemin = getGroundPosition(yer.x, yer.y, yer.z + 1.5)
		if zemin ~= 0 and math.abs(zemin - yer.z) < 4 then
			if a then setElementPosition(a, yer.x, yer.y, zemin + getElementDistanceFromCentreOfMassToBaseOfModel(a) + 0.05)
			else yer.z = zemin + 1 setElementPosition(localPlayer, yer.x, yer.y, yer.z) end
		end
	end
	Dekor.temizle()
	if yer.dekor then
		local oldu, hata = pcall(Dekor.kur[yer.dekor], yer)
		if not oldu then gunluk("dekor " .. yer.dekor .. ": " .. tostring(hata)) end
	end
	bekleyen = nil
	dondur(false)
	kameraArkaya(yer)
	fadeCamera(true, 0.6)
	U:gostergeAc(true, {nakit = true})
	radarAyari()
	local x, y, z = getElementPosition(localPlayer)
	gunluk(("%s kuruldu: %.1f %.1f %.1f, bölge %s, zemin %.2f"):format(ad, x, y, z, getZoneName(x, y, z), getGroundPosition(x, y, z + 1)))
	setTimer(function() if simdiki == ad and not bekleyen then foto() end end, 2600, 1)
end

addEventHandler("deneme:kuruldu", resourceRoot, function(ad)
	local yer = {}
	for k, v in pairs(YERLER[ad]) do yer[k] = v end
	simdiki = ad
	bekleyen = {ad = ad, yer = yer, son = getTickCount() + 6000, enAz = getTickCount() + (yer.ic and 1400 or 900)}
	setPedAnimation(localPlayer)
	Dekor.temizle()
	dondur(true)
	Radar.yol = yer.yol
	if not yer.ic then Radar.dis = {yer.x, yer.y} end
	setWeather(yer.hava or 0)
	setCameraTarget(localPlayer)
end)

setTimer(function()
	local b = bekleyen
	if not b or getTickCount() < b.enAz then return end
	local yuklu = b.yer.ic or getGroundPosition(b.yer.x, b.yer.y, b.yer.z + 1.5) ~= 0
	if yuklu or getTickCount() > b.son then
		if not yuklu then gunluk(b.ad .. ": zemin yüklenmedi") end
		yerHazir(b.ad, b.yer)
	end
end, 100, 0)

-- ---- Senaryonun istekleri ----
local istek = {}
function istek.sahne() Radar.acik = false fadeCamera(false, 0.15) end
function istek.kuruldu(v)
	if v.radar then Radar.kur(v.radar) end
	local s, d = tostring(v.saat):match("(%d+):(%d+)")
	if s then setTime(tonumber(s), tonumber(d)) end
	triggerServerEvent("deneme:git", resourceRoot, v.ad, v.can, v.zirh)
end
local ARKA = {ic = "soygun_ic", gece = "soygun_dis"}
function istek.arka(v)
	if not ARKA[v.ad] then return end
	fadeCamera(false, 0.15)
	triggerServerEvent("deneme:git", resourceRoot, ARKA[v.ad], getElementHealth(localPlayer), 0)
end
function istek.yol(v) if not v.yon then Radar.yol = nil end end
function istek.tus(v)
	local a = getPedOccupiedVehicle(localPlayer)
	if v.tus == "m" then setElementData(localPlayer, "isBuckeled", not getElementData(localPlayer, "isBuckeled"), false)
	elseif not a then return
	elseif v.tus == "l" then setVehicleOverrideLights(a, getVehicleOverrideLights(a) == 2 and 1 or 2)
	elseif v.tus == "g" then setPedControlState(localPlayer, "handbrake", not getPedControlState(localPlayer, "handbrake"))
	else
		local yan = v.tus == "," and "sol" or "sag"
		setElementData(a, "sinyal", getElementData(a, "sinyal") ~= yan and yan or "", false)
	end
end

-- ---- İnşa: sarı parça oyunun kendi eşyasıdır ----
local PARCA = {koltuk = 1703, masa = 2115, dolap = 2025, raf = 1742, kapi = 1491}
local ADI = {KOLTUK = "koltuk", MASA = "masa", DOLAP = "dolap", RAF = "raf", KAPI = "kapi"}
local function insaYeri(x, z)
	local wx, wy = Dekor.bagil(insa.yer, x, 2.6 - z)
	return wx, wy, insa.yer.z - 1
end
local function insaTazele()
	if not insa or bekleyen then return end
	if not isElement(insa.nesne) then
		insa.nesne = createObject(PARCA[insa.parca], 0, 0, 0)
		if not insa.nesne then return end
		setElementInterior(insa.nesne, getElementInterior(localPlayer))
		setElementCollisionsEnabled(insa.nesne, false)
		setElementAlpha(insa.nesne, 170)
	end
	local x, y, z = insaYeri(insa.x, insa.z)
	setElementPosition(insa.nesne, x, y, z)
	setElementRotation(insa.nesne, 0, 0, insa.yer.yon + math.deg(insa.aci))
end
local insaIstek = {
	acildi = function() insa = {yer = YERLER.insa, x = 1, z = -1, aci = 0, parca = "koltuk"} end,
	tasi = function(v) insa.x, insa.z = v.x, v.z end,
	dondur = function(v) insa.aci = v.aci end,
	parca = function(v)
		insa.parca = ADI[v.ad] or "koltuk"
		if isElement(insa.nesne) then destroyElement(insa.nesne) end
	end,
	koy = function(v)
		if not isElement(insa.nesne) then return end
		setElementAlpha(insa.nesne, 255)
		setElementCollisionsEnabled(insa.nesne, true)
		Dekor.liste[#Dekor.liste + 1] = insa.nesne
		insa.nesne = nil
	end
}
addEventHandler("onClientRender", root, function()
	if not insa or not isElement(insa.nesne) or bekleyen then return end
	local x0, y0, z0, x1, y1 = getElementBoundingBox(insa.nesne)
	if not x0 then return end
	local a = insa.yer.yon + math.deg(insa.aci)
	local px, py, pz = getElementPosition(insa.nesne)
	local c, s = math.cos(math.rad(a)), math.sin(math.rad(a))
	local k = {}
	for i, q in ipairs({{x0, y0}, {x1, y0}, {x1, y1}, {x0, y1}}) do k[i] = {px + q[1] * c - q[2] * s, py + q[1] * s + q[2] * c} end
	for i = 1, 4 do
		local b = k[i % 4 + 1]
		dxDrawLine3D(k[i][1], k[i][2], pz + 0.03, b[1], b[2], pz + 0.03, tocolor(244, 179, 15), 4)
	end
end)

-- ---- Arayüzden gelenler ----
addEventHandler("onArayuzDeneme", root, function(ekran, eylem, veri)
	if ekran == "senaryo" then
		if istek[eylem] then istek[eylem](veri) end
	elseif ekran == "insa" then
		if eylem == "kapandi" then
			if insa and isElement(insa.nesne) then destroyElement(insa.nesne) end
			insa = nil
		elseif insaIstek[eylem] and (insa or eylem == "acildi") then
			insaIstek[eylem](veri)
		end
	end
	if eylem == "acildi" or eylem == "kapandi" then radarAyari() end
end)

-- Etkileşim levhası kişinin başını izler
setTimer(function()
	local h = Dekor.hedef
	insaTazele()
	if not h or bekleyen then return end
	local x, y, z = h.x, h.y, h.z
	if h.kisi then
		if not isElement(h.kisi) then return end
		x, y, z = getPedBonePosition(h.kisi, 8)
	end
	local sx, sy = getScreenFromWorldPosition(x, y, z - 0.25, 0, false)
	if not sx then sx, sy = -EN, 0 end
	sx, sy = math.floor(sx / EN * 1000) / 10 + (h.kisi and 4 or 0), math.floor(sy / BOY * 1000) / 10
	if sx ~= h.sx or sy ~= h.sy then
		h.sx, h.sy = sx, sy
		U:hedefYer(sx, sy)
	end
end, 40, 0)

-- ---- Tuşlar ve fotoğraf turu ----
local function git(ad) return U:senaryo(ad) end
local tus = {
	F3 = function() if U:acikEkran() == "secme" then U:kapat() else git("liste") end end,
	pgdn = function() if not bekleyen and not tur then git("sonraki") end end,
	pgup = function() if not bekleyen and not tur then git("onceki") end end
}
-- bindKey değil: ekranda yazı yazılırken kısayollar kapanır, bunlar kapanmasın
addEventHandler("onClientKey", root, function(dugme, basili)
	if not basili or not tus[dugme] or isMainMenuActive() or isConsoleActive() then return end
	cancelEvent()
	tus[dugme]()
end)

local function turSonraki()
	tur.i = tur.i + 1
	local ad = SIRA[tur.i]
	if not ad then tur = nil git("sokak") return end
	tur.adim = "arayuzlu"
	git(ad)
end
function tus.F6()
	if tur then tur = nil U:gizle(false) return end
	tur = {i = 0}
	turSonraki()
end
addEventHandler("deneme:cekildi", resourceRoot, function(etiket)
	if not tur then return end
	if etiket == SIRA[tur.i] and tur.adim == "arayuzlu" then
		tur.adim = "bos"
		U:gizle(true)
		Radar.gizli = true
		setTimer(function() if tur then foto("_bos") end end, 250, 1)
	elseif tur.adim == "bos" then
		U:gizle(false)
		Radar.gizli = false
		turSonraki()
	end
end)

-- ---- Başlangıç ----
addEventHandler("onClientDebugMessage", root, function(metin, duzey, dosya, satir)
	if duzey <= 2 then gunluk(("%s:%s %s"):format(tostring(dosya), tostring(satir), metin)) end
end)
addEventHandler("onClientPlayerDamage", localPlayer, cancelEvent)
addEventHandler("onClientResourceStart", resourceRoot, function()
	setPlayerHudComponentVisible("all", false)
	setPlayerHudComponentVisible("crosshair", true)
	setBlurLevel(0)
	showChat(false)
	setMinuteDuration(20000)
	fadeCamera(false, 0)
	triggerServerEvent("deneme:hazir", resourceRoot, EN, BOY)
	setTimer(git, 1500, 1, "sokak")
end)
addEventHandler("onClientResourceStop", resourceRoot, function()
	setPlayerHudComponentVisible("all", true)
	showChat(true)
end)
