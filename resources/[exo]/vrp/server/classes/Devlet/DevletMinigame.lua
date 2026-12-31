-- Kısa minigame'ler. Soruyu sunucu üretir; cevap yapıları sunucuda denetlenir.
-- parmakizi, arama ve siralama sonucu sunucuda hesaplanır. ritim, dikis ve atis zamanlama ister;
-- bunlarda istemcinin sayısı alınır ama en kısa süre ve üst sınır denetlenir.
DevletMinigame = {}
addRemoteEvents{"devletMinigameBitti"}

local ENCOK = 90 * 1000
local sayac = 0

local function karistir(t)
	for i = #t, 2, -1 do
		local j = math.random(i)
		t[i], t[j] = t[j], t[i]
	end
	return t
end

local function sinirla(n, ust)
	n = tonumber(n)
	if not n or n ~= n then return 0 end
	return math.max(0, math.min(ust, math.floor(n)))
end

local YUKLER = {"Un çuvalı", "Elma kasası", "Domates kasası", "Gübre", "Çimento", "Boya", "Motor yağı", "Halı", "Tuğla", "Su damacanası",
	"Oyuncak kolisi", "Ayakkabı kolisi", "Süt güğümü", "Kitap kolisi", "Televizyon", "Yem çuvalı", "Kömür", "Balık kasası"}

local TURLER = {}

TURLER.parmakizi = {
	enaz = 2500,
	kur = function()
		local turlar, cevap = {}, {}
		for i = 1, 3 do
			local secenek = {}
			for n = 1, 6 do secenek[n] = math.random(1, 1000000) end
			cevap[i] = math.random(6)
			turlar[i] = {hedef = secenek[cevap[i]], secenek = secenek}
		end
		return {turlar = turlar, sure = 30}, cevap
	end,
	puanla = function(cevap, veri)
		if type(veri) ~= "table" then return 0 end
		local dogru = 0
		for i, c in ipairs(cevap) do
			if veri[i] == c then dogru = dogru + 1 end
		end
		return dogru / #cevap
	end
}

TURLER.arama = {
	enaz = 2500,
	kur = function()
		local adlar = karistir({unpack(YUKLER)})
		local kutular, cevap = {}, {}
		for i = 1, 12 do
			local kg = math.random(4, 60) * 5
			kutular[i] = {adlar[i], kg, kg + math.random(-2, 2)}
		end
		while table.size(cevap) < 2 do
			local i = math.random(12)
			if not cevap[i] then
				cevap[i] = true
				kutular[i][3] = kutular[i][2] + math.random(6, 14)
			end
		end
		return {kutular = kutular, adet = 2, sure = 25}, cevap
	end,
	puanla = function(cevap, veri)
		if type(veri) ~= "table" then return 0 end
		local dogru, sayilan = 0, {}
		for n = 1, 2 do
			local i = veri[n]
			if i and cevap[i] and not sayilan[i] then
				sayilan[i] = true
				dogru = dogru + 1
			end
		end
		return dogru / 2
	end
}

TURLER.siralama = {
	enaz = 2000,
	kur = function()
		local sayilar, var = {}, {}
		while #sayilar < 8 do
			local n = math.random(10, 99)
			if not var[n] then
				var[n] = true
				sayilar[#sayilar + 1] = n
			end
		end
		local cevap = {unpack(sayilar)}
		table.sort(cevap)
		return {sayilar = sayilar, sure = 20}, cevap
	end,
	puanla = function(cevap, veri)
		if type(veri) ~= "table" then return 0 end
		local dogru = 0
		for i, c in ipairs(cevap) do
			if veri[i] ~= c then break end
			dogru = dogru + 1
		end
		return dogru / #cevap
	end
}

TURLER.ritim = {
	enaz = 7000,
	kur = function() return {vurus = 10, aralik = 850}, 10 end,
	puanla = function(ust, veri) return sinirla(veri, ust) / ust end
}

TURLER.dikis = {
	enaz = 2500,
	kur = function() return {nokta = 10, sure = 15}, 10 end,
	puanla = function(ust, veri) return sinirla(veri, ust) / ust end
}

TURLER.atis = {
	enaz = 12000,
	kur = function() return {hedef = 16, aralik = 1100}, 16 end,
	puanla = function(ust, veri) return sinirla(veri, ust) / ust end
}

-- fn(player, basari 0..1). Pencere kapatılırsa ya da süre dolarsa basari 0'dır.
function DevletMinigame.basla(player, tur, baslik, fn)
	if player.m_DevletMinigame then return false end
	local t = TURLER[tur]
	local veri, cevap = t.kur()
	sayac = sayac + 1
	local oyun = {no = sayac, tur = tur, cevap = cevap, basla = getTickCount(), fn = fn}
	oyun.zaman = setTimer(function()
		if isElement(player) then DevletMinigame.bitir(player, 0) end
	end, ENCOK, 1)
	player.m_DevletMinigame = oyun
	player:triggerEvent("devletMinigameAc", sayac, tur, baslik, veri)
	return true
end

function DevletMinigame.bitir(player, basari)
	local oyun = player.m_DevletMinigame
	if not oyun then return end
	player.m_DevletMinigame = nil
	if isTimer(oyun.zaman) then killTimer(oyun.zaman) end
	player:triggerEvent("devletMinigameKapat")
	oyun.fn(player, basari)
end

function DevletMinigame.iptal(player)
	local oyun = player.m_DevletMinigame
	if not oyun then return end
	player.m_DevletMinigame = nil
	if isTimer(oyun.zaman) then killTimer(oyun.zaman) end
	if isElement(player) then player:triggerEvent("devletMinigameKapat") end
end

addEventHandler("devletMinigameBitti", root, function(no, veri)
	if not client then return end
	local oyun = client.m_DevletMinigame
	if not oyun or oyun.no ~= no then return end
	local t = TURLER[oyun.tur]
	local basari = 0
	if veri and getTickCount() - oyun.basla >= t.enaz then
		basari = t.puanla(oyun.cevap, veri)
	end
	DevletMinigame.bitir(client, basari)
end)
