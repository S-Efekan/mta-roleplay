-- Devlet minigame'leri. Tek sade panel; soruları sunucu üretir, sonucu sunucu değerlendirir.
DevletMinigame = {}
addRemoteEvents{"devletMinigameAc", "devletMinigameKapat"}

local sx, sy = guiGetScreenSize()
local O = math.max(0.75, math.min(2, sy / 1080))		-- ölçek
local W, H = 720 * O, 520 * O
local X, Y = (sx - W) / 2, (sy - H) / 2

local ZEMIN, KART, KART2 = tocolor(18, 20, 24, 235), tocolor(34, 38, 45, 255), tocolor(50, 56, 66, 255)
local YAZI, SOLUK, VURGU = tocolor(240, 242, 245, 255), tocolor(150, 158, 170, 255), tocolor(58, 186, 242, 255)
local IYI, KOTU = tocolor(70, 190, 110, 255), tocolor(225, 80, 75, 255)

local oyun
local TUR = {}
local yaziKalin, yaziNormal

local function yazi(metin, x, y, w, h, renk, buyuk, ax, ay)
	dxDrawText(metin, x, y, x + w, y + h, renk or YAZI, 1, buyuk and yaziKalin or yaziNormal, ax or "center", ay or "center", true, true)
end

local function kutu(x, y, w, h, renk) dxDrawRectangle(x, y, w, h, renk) end

local function fare()
	local cx, cy = getCursorPosition()
	if not cx then return -1, -1 end
	return cx * sx, cy * sy
end

local function icinde(x, y, w, h, fx, fy)
	if not fx then fx, fy = fare() end
	return fx >= x and fx <= x + w and fy >= y and fy <= y + h
end

local function gecen() return getTickCount() - oyun.basla end

local function bitir(sonuc)
	if not oyun or oyun.bitti then return end
	oyun.bitti = true
	triggerServerEvent("devletMinigameBitti", localPlayer, oyun.no, sonuc)
end

-- Parmak izi -----------------------------------------------------------------

-- Tohumdan her seferinde aynı izi çizer
local function iz(tohum, x, y, b, renk)
	local a, c, d = tohum % 97 / 97, math.floor(tohum / 97) % 89 / 89, math.floor(tohum / 8633) % 83 / 83
	local mx, my = x + b * (0.38 + a * 0.24), y + b * (0.40 + c * 0.2)
	local kopuk = 1 + math.floor(d * 5)
	for halka = 1, 6 do
		local ry, rx = b * 0.075 * halka, b * 0.055 * halka * (0.8 + a * 0.5)
		local egim = (c - 0.5) * 1.4
		local ox, oy
		for n = 0, 20 do
			local t = n / 20 * math.pi * 2
			local px, py = math.cos(t) * rx, math.sin(t) * ry
			px, py = mx + px + py * egim * 0.35, my + py
			local bosluk = (n + halka * kopuk) % (6 + kopuk) == 0
			if ox and not bosluk then dxDrawLine(ox, oy, px, py, renk, math.max(1.5, b * 0.018)) end
			ox, oy = px, py
		end
	end
end

TUR.parmakizi = {
	metin = "Üstteki iz ile aynı olanı seç",
	basla = function(o) o.tur, o.cevap = 1, {} end,
	kutular = function()
		local b = 130 * O
		local liste = {}
		for i = 1, 6 do
			liste[i] = {X + 60 * O + ((i - 1) % 6) * 101 * O, Y + 330 * O, 95 * O, 115 * O}
		end
		return liste, b
	end,
	ciz = function(o)
		local t = o.veri.turlar[o.tur]
		if not t then return end
		kutu(X + W / 2 - 75 * O, Y + 130 * O, 150 * O, 165 * O, KART)
		iz(t.hedef, X + W / 2 - 70 * O, Y + 137 * O, 140 * O, VURGU)
		for i, k in ipairs(TUR.parmakizi.kutular()) do
			kutu(k[1], k[2], k[3], k[4], icinde(k[1], k[2], k[3], k[4]) and KART2 or KART)
			iz(t.secenek[i], k[1] + 3 * O, k[2] + 8 * O, 90 * O, YAZI)
		end
		yazi(("%d / %d"):format(o.tur, #o.veri.turlar), X, Y + 460 * O, W, 30 * O, SOLUK)
	end,
	tikla = function(o, fx, fy)
		for i, k in ipairs(TUR.parmakizi.kutular()) do
			if icinde(k[1], k[2], k[3], k[4], fx, fy) then
				o.cevap[o.tur] = i
				o.tur = o.tur + 1
				playSoundFrontEnd(1)
				if o.tur > #o.veri.turlar then bitir(o.cevap) end
				return
			end
		end
	end,
	sureBitti = function(o) bitir(o.cevap) end
}

-- Yük kontrolü ---------------------------------------------------------------

local function izgara(sutun, satir, ust, yuk)
	local bosluk = 12 * O
	local w = (W - 80 * O - bosluk * (sutun - 1)) / sutun
	local h = ((yuk or 300 * O) - bosluk * (satir - 1)) / satir
	local liste = {}
	for i = 0, sutun * satir - 1 do
		liste[i + 1] = {X + 40 * O + (i % sutun) * (w + bosluk), Y + (ust or 130 * O) + math.floor(i / sutun) * (h + bosluk), w, h}
	end
	return liste
end

TUR.arama = {
	metin = "Beyanı ile tartısı tutmayan iki yükü bul",
	basla = function(o) o.secili = {} end,
	ciz = function(o)
		for i, k in ipairs(izgara(4, 3)) do
			local y = o.veri.kutular[i]
			local secili = table.find(o.secili, i)
			kutu(k[1], k[2], k[3], k[4], icinde(k[1], k[2], k[3], k[4]) and KART2 or KART)
			if secili then kutu(k[1], k[2], k[3], 3 * O, VURGU) end
			yazi(y[1], k[1], k[2] + 6 * O, k[3], k[4] * 0.4, YAZI)
			yazi(("Beyan %d kg\nTartı %d kg"):format(y[2], y[3]), k[1], k[2] + k[4] * 0.42, k[3], k[4] * 0.5, SOLUK)
		end
	end,
	tikla = function(o, fx, fy)
		for i, k in ipairs(izgara(4, 3)) do
			if icinde(k[1], k[2], k[3], k[4], fx, fy) then
				local n = table.find(o.secili, i)
				if n then table.remove(o.secili, n) else table.insert(o.secili, i) end
				playSoundFrontEnd(1)
				if #o.secili >= o.veri.adet then bitir(o.secili) end
				return
			end
		end
	end,
	sureBitti = function(o) bitir(o.secili) end
}

-- Sıralama -------------------------------------------------------------------

TUR.siralama = {
	metin = "Küçükten büyüğe sırayla tıkla",
	basla = function(o) o.sira = {} end,
	ciz = function(o)
		for i, k in ipairs(izgara(4, 2, 150 * O, 250 * O)) do
			local n = o.veri.sayilar[i]
			local secili = table.find(o.sira, n)
			kutu(k[1], k[2], k[3], k[4], secili and ZEMIN or icinde(k[1], k[2], k[3], k[4]) and KART2 or KART)
			yazi(tostring(n), k[1], k[2], k[3], k[4], secili and SOLUK or YAZI, true)
		end
	end,
	tikla = function(o, fx, fy)
		for i, k in ipairs(izgara(4, 2, 150 * O, 250 * O)) do
			local n = o.veri.sayilar[i]
			if icinde(k[1], k[2], k[3], k[4], fx, fy) and not table.find(o.sira, n) then
				table.insert(o.sira, n)
				playSoundFrontEnd(1)
				if #o.sira == #o.veri.sayilar then bitir(o.sira) end
				return
			end
		end
	end,
	sureBitti = function(o) bitir(o.sira) end
}

-- Ritim ----------------------------------------------------------------------

TUR.ritim = {
	metin = "Çizgi ortadan geçerken Boşluk tuşuna bas",
	basla = function(o) o.dogru, o.sonVurus = 0, 0 end,
	an = function(o) return (gecen() - 1500) / o.veri.aralik end,		-- 1. vuruş 1,5 sn sonra
	ciz = function(o)
		local an = TUR.ritim.an(o)
		local my, orta = Y + 270 * O, X + W / 2
		kutu(X + 40 * O, my - 60 * O, W - 80 * O, 120 * O, KART)
		kutu(orta - 26 * O, my - 60 * O, 52 * O, 120 * O, KART2)
		for v = 0, o.veri.vurus - 1 do
			local px = orta + (v - an) * 190 * O
			if px > X + 45 * O and px < X + W - 45 * O then
				kutu(px - 2 * O, my - 48 * O, 4 * O, 96 * O, o["v" .. v] == true and IYI or o["v" .. v] == false and KOTU or VURGU)
			end
		end
		yazi(("%d / %d"):format(o.dogru, o.veri.vurus), X, Y + 360 * O, W, 50 * O, YAZI, true)
		for v = 0, o.veri.vurus - 1 do
			if o["v" .. v] == nil and an - v > 0.22 then o["v" .. v] = false end
		end
		if an > o.veri.vurus - 1 + 0.6 then bitir(o.dogru) end
	end,
	tus = function(o, tus)
		if tus ~= "space" then return end
		local an = TUR.ritim.an(o)
		local v = math.floor(an + 0.5)
		if v < 0 or v >= o.veri.vurus or o["v" .. v] ~= nil then return end
		o["v" .. v] = math.abs(an - v) <= 0.16
		if o["v" .. v] then o.dogru = o.dogru + 1 playSoundFrontEnd(1) else playSoundFrontEnd(4) end
	end
}

-- Dikiş ----------------------------------------------------------------------

TUR.dikis = {
	metin = "İğneyi sırayla noktalardan geçir",
	basla = function(o)
		o.i, o.dogru, o.nokta = 1, 0, {}
		for n = 1, o.veri.nokta do
			o.nokta[n] = {X + 70 * O + (W - 140 * O) * (n - 1) / (o.veri.nokta - 1), Y + 270 * O + (n % 2 == 0 and 55 or -55) * O + math.random(-15, 15) * O}
		end
	end,
	ciz = function(o)
		kutu(X + 50 * O, Y + 267 * O, W - 100 * O, 6 * O, KOTU)
		for n = 2, o.i - 1 do
			dxDrawLine(o.nokta[n - 1][1], o.nokta[n - 1][2], o.nokta[n][1], o.nokta[n][2], YAZI, 3 * O)
		end
		for n, k in ipairs(o.nokta) do
			local b = n == o.i and 11 * O or 7 * O
			kutu(k[1] - b, k[2] - b, b * 2, b * 2, n < o.i and IYI or n == o.i and VURGU or KART2)
		end
	end,
	tikla = function(o, fx, fy)
		local k = o.nokta[o.i]
		if not k then return end
		if getDistanceBetweenPoints2D(fx, fy, k[1], k[2]) <= 16 * O then
			o.dogru = o.dogru + 1
			playSoundFrontEnd(1)
		else
			playSoundFrontEnd(4)
		end
		o.i = o.i + 1
		if o.i > #o.nokta then bitir(o.dogru) end
	end,
	sureBitti = function(o) bitir(o.dogru) end
}

-- Atış -----------------------------------------------------------------------

TUR.atis = {
	metin = "Kırmızı hedefleri vur, mavilere ateş etme",
	basla = function(o)
		o.dogru, o.hedefler = 0, {}
		for n = 1, o.veri.hedef do
			o.hedefler[n] = {X + math.random(60, 610) * O, Y + math.random(140, 420) * O, sivil = n % 4 == 0}
		end
	end,
	simdiki = function(o)
		local n = math.floor((gecen() - 1000) / o.veri.aralik) + 1
		return n, o.hedefler[n]
	end,
	ciz = function(o)
		local n, h = TUR.atis.simdiki(o)
		if n > o.veri.hedef then
			-- Vurulmayan her sivil de doğru sayılır
			for _, s in ipairs(o.hedefler) do
				if s.sivil and not s.vuruldu then o.dogru = o.dogru + 1 end
			end
			return bitir(o.dogru)
		end
		if h and not h.vuruldu then
			local renk = h.sivil and VURGU or KOTU
			kutu(h[1], h[2] + 18 * O, 44 * O, 46 * O, renk)
			kutu(h[1] + 11 * O, h[2] - 6 * O, 22 * O, 22 * O, renk)
		end
		yazi(("%d / %d"):format(math.max(0, math.min(n, o.veri.hedef)), o.veri.hedef), X, Y + 480 * O, W, 30 * O, SOLUK)
	end,
	tikla = function(o, fx, fy)
		local _, h = TUR.atis.simdiki(o)
		playSoundFrontEnd(1)
		if h and not h.vuruldu and icinde(h[1] - 4 * O, h[2] - 10 * O, 52 * O, 80 * O, fx, fy) then
			h.vuruldu = true
			if not h.sivil then o.dogru = o.dogru + 1 end
		end
	end
}

-------------------------------------------------------------------------------

local function ciz()
	if not oyun then return end
	kutu(X, Y, W, H, ZEMIN)
	yazi(oyun.baslik, X + 40 * O, Y + 24 * O, W - 80 * O, 40 * O, YAZI, true, "left")
	yazi(TUR[oyun.ad].metin, X + 40 * O, Y + 66 * O, W - 80 * O, 30 * O, SOLUK, false, "left")
	if oyun.veri.sure then
		local kalan = 1 - gecen() / (oyun.veri.sure * 1000)
		kutu(X, Y, W * math.max(0, kalan), 4 * O, kalan < 0.25 and KOTU or VURGU)
		if kalan <= 0 and not oyun.bitti then TUR[oyun.ad].sureBitti(oyun) end
	end
	if not oyun.bitti then TUR[oyun.ad].ciz(oyun) else yazi("Bekle...", X, Y, W, H, SOLUK, true) end
end

local function tikla(tus, durum, fx, fy)
	if oyun and not oyun.bitti and tus == "left" and durum == "down" and TUR[oyun.ad].tikla then TUR[oyun.ad].tikla(oyun, fx, fy) end
end

local function tus(ad, basildi)
	if not oyun or not basildi then return end
	if ad == "escape" then
		cancelEvent()
		return bitir(false)
	end
	if TUR[oyun.ad].tus and not oyun.bitti then
		cancelEvent()
		TUR[oyun.ad].tus(oyun, ad)
	end
end

local function kapat()
	if not oyun then return end
	oyun = nil
	removeEventHandler("onClientRender", root, ciz)
	removeEventHandler("onClientClick", root, tikla)
	removeEventHandler("onClientKey", root, tus)
	Cursor:hide()
	toggleAllControls(true, true, false)
end

addEventHandler("devletMinigameAc", root, function(no, ad, baslik, veri)
	kapat()
	yaziKalin = yaziKalin or dxCreateFont("files/fonts/EkMukta-Bold.ttf", 20 * O) or "default-bold"
	yaziNormal = yaziNormal or dxCreateFont("files/fonts/EkMukta.ttf", 13 * O) or "default"
	oyun = {no = no, ad = ad, baslik = baslik, veri = veri, basla = getTickCount()}
	TUR[ad].basla(oyun)
	toggleAllControls(false, true, false)
	Cursor:show()
	addEventHandler("onClientRender", root, ciz, false, "low-10")
	addEventHandler("onClientClick", root, tikla)
	addEventHandler("onClientKey", root, tus)
end)
addEventHandler("devletMinigameKapat", root, kapat)
