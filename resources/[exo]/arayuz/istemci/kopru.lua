-- Lua ile arayüz sayfası arasındaki köprü.
-- Tek bir tam ekran, saydam, yerel tarayıcı vardır. Başka resource'lar export ile konuşur:
--   exports.arayuz:ac("telefon", veri)      ekranı açar
--   exports.arayuz:guncelle("sinav", veri)  açık ekrana veri yollar
--   exports.arayuz:gosterge({nakit = 500})  göstergeyi değiştirir
--   exports.arayuz:ekranYukle({"ui/x.js", "ui/x.css"})  çağıran resource'un kendi ekranını sayfaya ekler
--   exports.arayuz:ac("oyun", {ad = "balik1", tur = "balik", zorluk = 1..5})  minigame; tür bilinmiyorsa false döner
--   exports.arayuz:bildirim("Araç çekildi.", "iyi" / "kotu" / "uyari" / "bilgi")
-- Oyuncunun yaptığı her iş "onArayuz" olayıyla döner: (ad, eylem, veri). Kapanınca eylem "kapandi" olur.
-- liste, form, onay ve oyun ekranlarında ad, veri.ad içindeki addır.
-- `/arayuz <ekran>` ile açılan örnek ekranın olayları "onArayuzDeneme" adıyla gelir, gerçek sistemlere hiç uğramaz.

local GENISLIK, YUKSEKLIK = guiGetScreenSize()
local tarayici, hazir = nil, false
local kuyruk = {}
local durum = {ekran = nil, deneme = false, gizli = false, harita = true, yazi = false, tuslar = {}, gosterge = false, fare = false, haritali = true, masada = false}
local tutulan = {} -- basılıyken arayüze giden tuşlar; bırakma olayı da oraya gitsin

addEvent("onArayuz", false)
addEvent("onArayuzDeneme", false)
addEvent("arayuz:eylem", false)

local function calistir(ad, veri)
	-- toJSON değeri bir diziye sarar: [ [ ... ] ]. JSON geçerli JavaScript olduğu için doğrudan yazılır.
	executeBrowserJavascript(tarayici, ("Kopru(%q,%s[0])"):format(ad, toJSON(veri, true)))
end

local function gonder(ad, ...)
	local veri = {...}
	if #veri == 0 then veri = {false} end
	if hazir then
		calistir(ad, veri)
	else
		kuyruk[#kuyruk + 1] = {ad, veri}
	end
	return true
end

-- Görünecek bir şey yokken tarayıcı çizim yapmaz
local function calismaAyari()
	if tarayici then setBrowserRenderingPaused(tarayici, not (durum.ekran or durum.gosterge)) end
end

local function fareAyari(ac)
	if durum.fare == ac then return end
	durum.fare = ac
	showCursor(ac, ac) -- masadayken fare tıklaması ve yürüme oyuna gitmez
end

local function yaziAyari(ac)
	if durum.yazi == ac then return end
	durum.yazi = ac
	-- Harfler onClientCharacter ile gelir, tarayıcı odağı kullanılmaz: vrp her tıklamada odağı kaldırıyor.
	-- Uzak adresli bir tarayıcıda odak kalırsa MTA harf ve tuş olaylarını hiç yollamaz.
	focusBrowser(nil)
	guiSetInputEnabled(ac) -- yazarken oyun kısayolları çalışmaz
end

-- ---- Dışarıya açık fonksiyonlar ----
local OYUNLAR = {balik = true, odun = true, maden = true, av = true, tarla = true, firin = true, yuk = true, siparis = true, kilit = true, kablo = true, isi = true, muhur = true, cizgi = true}
function ac(ekran, veri)
	if ekran == "oyun" and not (type(veri) == "table" and OYUNLAR[veri.tur]) then return false end
	durum.deneme = false
	if ekran == "sehir" then
		sehirAc(veri)
		if veri and veri.secim then veri = {ben = veri.ben, secim = veri.secim, tus = veri.tus, gruplar = {}} end -- seçerken liste yok
	end
	return gonder("ac", ekran, veri or {})
end
-- ad verilirse yalnız o ekran açıksa kapanır
function kapat(ad)
	if ad and durum.ekran ~= ad then return false end
	return gonder("kapat")
end
function bildirim(metin, tur) return gonder("bildirim", metin, tur or "") end
function ayarla(ayarlar) return gonder("ayarla", ayarlar) end
function guncelle(ekran, veri)
	if ekran == "sehir" and type(veri) == "table" then
		sehirGuncelle(veri)
		if durum.ekran ~= "sehir" then return true end
		-- Simgelerin yeri haritada değişir; sayfadaki liste yalnız listenin kendisi değişince yeniden kurulur
		veri = {ben = veri.ben, hedef = veri.hedef, mesafe = veri.mesafe, gruplar = veri.listeDegisti and veri.gruplar or nil}
	end
	return gonder("guncelle", ekran, veri or {})
end
function gosterge(yeni) return gonder("gosterge", yeni) end
function sohbet(metin, tur) return gonder("sohbet", metin, tur or "") end
function fis(satirlar) return gonder("fis", satirlar) end
function acikEkran() return durum.ekran end
function deneme(ekran) durum.deneme = true return gonder("deneme", ekran) end
-- Dosyalar çağıran resource'un meta.xml'inde <file> olarak durmalı
function ekranYukle(dosyalar)
	if not sourceResource or type(dosyalar) ~= "table" then return false end
	local l = {}
	for i, d in ipairs(dosyalar) do l[i] = ("http://mta/%s/%s"):format(getResourceName(sourceResource), d) end
	return gonder("yukle", l)
end
function gizle(gizli) durum.gizli = gizli and true or false end
function gostergeAc(acik, harita)
	durum.gosterge, durum.harita = acik and true or false, harita ~= false
	calismaAyari()
	return gonder("gostergeGizle", not durum.gosterge)
end

-- ---- Sayfadan gelenler ----
-- Sayfa her ekranı açarken söyler: fare gerekiyor mu (oyuncu durur), küçük harita görünsün mü
function masadaMi() return durum.masada end
-- Giriş sinematiği gibi ara sahnelerde hiçbir şey çizilmez
local function perde() return durum.gizli or getElementData(localPlayer, "sinematik") or isPlayerMapVisible() end
function haritaGorunur()
	return hazir and durum.gosterge and durum.harita and durum.haritali and not perde()
end

local ic = {
	hazir = function()
		hazir = true
		for _, k in ipairs(kuyruk) do calistir(k[1], k[2]) end
		kuyruk = {}
		calismaAyari()
	end,
	yazi = function(v) yaziAyari(v.acik) end,
	radar = function(v) haritaKutu(v) sehirOlcek(v.rem) end,
	sehir = function(v) sehirEylem(v) end,
	tuslar = function(v)
		durum.tuslar = {}
		for _, k in ipairs(v.tuslar or {}) do durum.tuslar[k] = true end
	end,
	hata = function(v) outputDebugString("arayuz sayfası: " .. tostring(v.m), 1) end,
	yok = function(v) outputChatBox("Ekranlar: " .. table.concat(v.ekranlar or {}, ", ")) end
}

addEventHandler("arayuz:eylem", root, function(ekran, eylem, json)
	if source ~= tarayici then return end
	local veri = fromJSON(json) or {}
	if ekran == "arayuz" then
		if ic[eylem] then ic[eylem](veri) end
		return
	end
	if eylem == "acildi" then
		durum.ekran, durum.masada, durum.haritali = ekran, veri.fare and true or false, veri.harita and true or false
		calismaAyari()
		fareAyari(durum.masada)
	elseif eylem == "kapandi" then
		durum.ekran, durum.masada, durum.haritali = nil, false, true
		if ekran == "sehir" then sehirKapat() end
		if not veri.devam then fareAyari(false) end -- yerine başka ekran açılıyorsa imleç yerinde kalır
		yaziAyari(false)
		calismaAyari()
		if veri.cevap then return end -- cevap zaten gitti; "kapandi" yalnız cevapsız kapanınca söylenir
	end
	triggerEvent(durum.deneme and "onArayuzDeneme" or "onArayuz", resourceRoot, ekran, eylem, veri)
end)

-- ---- Tuşlar ----
local AD = {
	arrow_u = "ArrowUp", arrow_d = "ArrowDown", arrow_l = "ArrowLeft", arrow_r = "ArrowRight",
	enter = "Enter", num_enter = "Enter", backspace = "Backspace", escape = "Escape", tab = "Tab", space = " ",
	num_add = "+", num_sub = "-", ["="] = "+"
}
for i = 0, 9 do AD["num_" .. i] = tostring(i) end
for i = 1, 12 do AD["F" .. i] = "F" .. i end
-- Ekran açıkken bile oyuna kalan tuşlar: sohbet, konsol, ekran görüntüsü, ses
local OYUNUN = {t = true, y = true, F8 = true, F12 = true, z = true}
local TEKERLEK = {mouse_wheel_up = 40, mouse_wheel_down = -40}

-- MTA basılı tutulan tuşu yeniden bildirmez; oklar ve yazarken silme tuşu burada yinelenir
local function yinele(k, dugme)
	local basis = tutulan[k]
	local function bas()
		if tutulan[k] ~= basis or not getKeyState(dugme) or (k == "Backspace" and not durum.yazi) then return false end
		gonder("tus", k, true, true)
		return true
	end
	setTimer(function()
		if bas() then setTimer(function() if not bas() then killTimer(sourceTimer) end end, 50, 0) end
	end, 400, 1)
end

-- Harf üreten tuşlar; yazarken bunların yerine harfin kendisi gider
local function harfTusu(dugme)
	return #dugme == 1 or dugme == "space" or (dugme:sub(1, 4) == "num_" and dugme ~= "num_enter")
end

local function tusAdi(dugme)
	if AD[dugme] then return AD[dugme] end
	if #dugme == 1 then return dugme end
end

addEventHandler("onClientKey", root, function(dugme, basili)
	if not hazir or isMainMenuActive() or isConsoleActive() or isChatBoxInputActive() then return end
	if TEKERLEK[dugme] and durum.fare then
		injectBrowserMouseWheel(tarayici, TEKERLEK[dugme], 0)
		return cancelEvent()
	end
	if getElementData(localPlayer, "sinematik") then return end
	if durum.yazi and basili and harfTusu(dugme) then
		if dugme ~= "v" or not (getKeyState("lctrl") or getKeyState("rctrl")) then cancelEvent() end -- Ctrl+V: onClientPaste
		return
	end
	local k = tusAdi(dugme)
	if not k then return end
	if not basili then
		if tutulan[k] then tutulan[k] = nil gonder("tus", k, false) end
		return
	end
	-- Escape art arda iptal edilemez, ikinci basış oyunun menüsünü açar. Asıl kapatma tuşu Backspace.
	if durum.tuslar[k] or (durum.masada and not OYUNUN[k]) or (durum.ekran and (k == "Backspace" or k == "Escape")) then
		tutulan[k] = {}
		gonder("tus", k, true)
		cancelEvent()
		if k:sub(1, 5) == "Arrow" or (durum.yazi and k == "Backspace") then yinele(k, dugme) end
	end
end)

-- Yazı: harfi klavye düzenine göre MTA verir (ş, ğ, büyük harf). Dinleyici, tuşu iptal edilse de çalışır.
local function yaz(metin)
	if durum.yazi and hazir and not (isMainMenuActive() or isConsoleActive() or isChatBoxInputActive()) then gonder("yaz", metin) end
end
addEventHandler("onClientCharacter", root, yaz)
addEventHandler("onClientPaste", root, yaz)

-- ---- Fare ----
addEventHandler("onClientCursorMove", root, function(_, _, x, y)
	if durum.fare and tarayici then injectBrowserMouseMove(tarayici, x, y) end
end)
addEventHandler("onClientClick", root, function(dugme, hal)
	if not durum.fare or not tarayici then return end
	if hal == "down" then injectBrowserMouseDown(tarayici, dugme) else injectBrowserMouseUp(tarayici, dugme) end
end)

-- ---- Çizim ----
addEventHandler("onClientRender", root, function()
	if not hazir or not (durum.ekran or durum.gosterge) or perde() then return end
	-- Tarayıcı görüntüsü ön çarpımlı alfa taşır; "add" olmazsa gölgeler ve yarı saydam yerler koyu çıkar
	dxSetBlendMode("add")
	dxDrawImage(0, 0, GENISLIK, YUKSEKLIK, tarayici)
	dxSetBlendMode("blend")
end)

addEventHandler("onClientResourceStart", resourceRoot, function()
	tarayici = createBrowser(GENISLIK, YUKSEKLIK, true, true)
	if not tarayici then
		outputDebugString("arayuz: tarayici acilamadi", 1)
		return
	end
	addEventHandler("onClientBrowserCreated", tarayici, function()
		loadBrowserURL(source, "http://mta/local/ui/index.html")
	end)
end)
addEventHandler("onClientResourceStop", resourceRoot, function()
	fareAyari(false)
	yaziAyari(false)
end)
