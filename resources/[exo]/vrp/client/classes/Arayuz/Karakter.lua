-- Karakter yaratma: girişten sonra karakteri olmayan oyuncuya bir kez açılır.
-- Oyuncunun kendi bedeni kullanılır; kamera önüne geçer, seçilen görünüş ve yürüyüş üstünde canlı denenir.
Karakter = {Acik = false}
addRemoteEvents{"karakter:durum", "karakter:hata", "loginsuccess"}

local kamera = {x = 0, y = 0, z = 0, tx = 0, ty = 0, tz = 0} -- o anki kamera
local yon, donus, adim = 0, 0, 1

-- Oyunda görünen ad: karakter adı, yoksa hesap adı
function Karakter.adi(oyuncu)
	return oyuncu.getPublicSync and oyuncu:getPublicSync("CharName") or getPlayerName(oyuncu)
end
function Karakter.kimlik()
	return fromJSON(localPlayer:getPrivateSync("CharIdentity") or "") or nil
end

addEventHandler("loginsuccess", root, function()
	if not Arayuz.hazir() then return end
	GirisSinematigi.beklet(true) -- tanıtım, karakter hazır olunca başlasın
	triggerServerEvent("karakter:sor", localPlayer)
end)

addEventHandler("karakter:durum", root, function(var)
	if not var then return Karakter.ac() end
	if Karakter.Acik then return Karakter.bitir() end
	GirisSinematigi.beklet(false)
end)
addEventHandler("karakter:hata", root, function(metin)
	Arayuz.guncelle("karakter", {hata = metin})
end)

-- Önü en açık yön: arkasında duvar olmayan, kamerayla arasına bir şey girmeyen
local function enAcikYon(x, y, z)
	local enIyi, puan = getPedRotation(localPlayer), -1
	for a = 0, 330, 30 do
		local s, c = -math.sin(math.rad(a)), math.cos(math.rad(a))
		if isLineOfSightClear(x, y, z + 0.3, x + s * 4.2, y + c * 4.2, z + 0.5, true, true, false, true, false, false, false, localPlayer) then
			local p = 0
			for _, uzak in ipairs({6, 15, 40}) do
				if isLineOfSightClear(x, y, z + 0.5, x - s * uzak, y - c * uzak, z + 1.5, true, false, false, true) then p = p + 1 end
			end
			if p > puan then enIyi, puan = a, p end
		end
	end
	return enIyi
end

local function hedefKamera()
	local x, y, z = getElementPosition(localPlayer)
	-- Görünüşte bütün beden, kimlikte vesikalık gibi yakın
	local uzak, boy, kay = 3.4, -0.05, 0.75
	if adim == 3 then uzak, boy, kay = 1.35, 0.66, 0.3 end
	local s, c = -math.sin(math.rad(yon)), math.cos(math.rad(yon))
	-- kay: panel sağda durduğu için karakter ekranın solunda kalır
	local sx, sy = c * kay, -s * kay
	return x + s * uzak - sx, y + c * uzak - sy, z + boy + 0.1, x - sx, y - sy, z + boy
end

local function kare()
	local x, y, z, tx, ty, tz = hedefKamera()
	local k = 0.12
	kamera.x, kamera.y, kamera.z = kamera.x + (x - kamera.x) * k, kamera.y + (y - kamera.y) * k, kamera.z + (z - kamera.z) * k
	kamera.tx, kamera.ty, kamera.tz = kamera.tx + (tx - kamera.tx) * k, kamera.ty + (ty - kamera.ty) * k, kamera.tz + (tz - kamera.tz) * k
	setCameraMatrix(kamera.x, kamera.y, kamera.z, kamera.tx, kamera.ty, kamera.tz, 0, 60)
	setPedRotation(localPlayer, (yon + donus) % 360)
	if not isElementFrozen(localPlayer) then setElementFrozen(localPlayer, true) end
end

local function yurut(id)
	for _, y in ipairs(KARAKTER_YURUYUS) do
		if y.id == id then setPedAnimation(localPlayer, "PED", y.anim, -1, true, false, false, false) end
	end
end

function Karakter.ac()
	if Karakter.Acik then return end
	if not Arayuz.hazir() or isPedDead(localPlayer) then return GirisSinematigi.beklet(false) end
	Karakter.Acik = true
	GirisSinematigi.beklet(true)
	setElementFrozen(localPlayer, true)
	HUDRadar:getSingleton():hide()
	HUDUI:getSingleton():hide()
	showChat(false)
	-- Giriş ekranının kapanması ve zeminin yüklenmesi beklenir
	setTimer(function()
		if LoginGUI:isInstantiated() or not localPlayer:isWorldLoaded() then return end
		killTimer(sourceTimer)
		local x, y, z = getElementPosition(localPlayer)
		yon, donus, adim = enAcikYon(x, y, z), 0, 1
		kamera.x, kamera.y, kamera.z, kamera.tx, kamera.ty, kamera.tz = hedefKamera()
		addEventHandler("onClientPreRender", root, kare)
		fadeCamera(true, 0.5)
		Karakter.goster()
	end, 200, 0)
end

function Karakter.goster()
	Arayuz.ac("karakter", {
		gorunus = {{cinsiyet = "Erkek", gruplar = KARAKTER_GORUNUS.Erkek}, {cinsiyet = "Kadın", gruplar = KARAKTER_GORUNUS["Kadın"]}},
		yuruyus = KARAKTER_YURUYUS, yerler = KARAKTER_YERLER, yil = {KARAKTER_YIL - KARAKTER_YAS[2], KARAKTER_YIL - KARAKTER_YAS[1]},
		no = ("SA %04d %04d"):format(math.floor(localPlayer:getId() / 10000), localPlayer:getId() % 10000)
	}, Karakter.dinle)
end

function Karakter.dinle(eylem, veri)
	if not Karakter.Acik then return end
	if eylem == "gorunus" then
		setElementModel(localPlayer, veri.skin)
	elseif eylem == "adim" then
		adim, donus = veri.adim, 0
		if adim == 2 then yurut(veri.yuruyus) else setPedAnimation(localPlayer) end
	elseif eylem == "yuruyus" then
		yurut(veri.id)
	elseif eylem == "cevir" then
		donus = (donus + (tonumber(veri.x) or 0)) % 360
	elseif eylem == "yarat" then
		triggerServerEvent("karakter:yarat", localPlayer, veri)
	elseif eylem == "kapandi" then
		-- Karakter yaratılmadan çıkılmaz: beklenmedik biçimde kapanırsa yeniden açılır
		setTimer(function() if Karakter.Acik then Karakter.goster() end end, 200, 1)
	end
end

function Karakter.bitir()
	Karakter.Acik = false
	Arayuz.kapat("karakter")
	fadeCamera(false, 0.6)
	setTimer(function()
		removeEventHandler("onClientPreRender", root, kare)
		setPedAnimation(localPlayer)
		setCameraTarget(localPlayer)
		setElementFrozen(localPlayer, false)
		GirisSinematigi.beklet(false)
		-- Yeni oyuncuda hemen ardından tanıtım başlar; görüntüyü ve göstergeyi o zaman tanıtım açar
		setTimer(function()
			if GirisSinematigi.Oynuyor then return end
			HUDRadar:getSingleton():show()
			HUDUI:getSingleton():show()
			showChat(true)
			fadeCamera(true, 0.8)
		end, 400, 1)
	end, 700, 1)
end
