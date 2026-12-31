-- NPC görevleri: devriye, ihbar, yol kontrolü ve ambulans çağrısı. Oyuncu azken de iş ve kazanç sağlar.
DevletGorev = {}

local BEKLEME = 60 * 1000
local HASTANE = {1178.5, -1339, 14}
local SUPHELI = {7, 21, 22, 28, 29, 30, 47, 48, 66, 67}
local HASTA = {9, 10, 11, 12, 14, 15, 20, 32, 34, 35, 37, 41, 53, 60, 69}
local IHBAR = {"Kavga ihbarı", "Şüpheli şahıs", "Dükkândan hırsızlık", "Tehdit ihbarı", "Gürültü ve taşkınlık", "Kundaklama şüphesi"}
local YAKINMA = {ritim = {"Göğüs ağrısı", "Bayılma", "Kalp çarpıntısı"}, dikis = {"Düşme sonucu kesik", "Cam kesiği", "Bıçak yarası"}}

local function mesafe(a, x, y) return getDistanceBetweenPoints2D(a[1], a[2], x, y) end

-- Oyuncuya yakın bir noktadan başlayıp birbirine yakın noktalar seçer, en kısa sırayla dizer.
local function devriyeNoktalari(player, havuz, adet)
	local pos = player:getPosition()
	local liste = {unpack(havuz)}
	table.sort(liste, function(a, b) return mesafe(a, pos.x, pos.y) < mesafe(b, pos.x, pos.y) end)
	local merkez = liste[math.random(1, math.min(10, #liste))]
	table.sort(liste, function(a, b) return mesafe(a, merkez[1], merkez[2]) < mesafe(b, merkez[1], merkez[2]) end)
	local secilen = {}
	for i = 1, math.min(#liste, adet * 2) do secilen[i] = liste[i] end
	while #secilen > adet do table.remove(secilen, math.random(#secilen)) end
	local sira, x, y = {}, pos.x, pos.y
	while #secilen > 0 do
		local en = 1
		for i = 2, #secilen do
			if mesafe(secilen[i], x, y) < mesafe(secilen[en], x, y) then en = i end
		end
		local n = table.remove(secilen, en)
		sira[#sira + 1] = n
		x, y = n[1], n[2]
	end
	return sira
end

-- 200 m'den yakın olmayan rastgele nokta
local function uzakNokta(player, havuz)
	local pos = player:getPosition()
	local liste = {}
	for _, n in ipairs(havuz) do
		if mesafe(n, pos.x, pos.y) > 200 then liste[#liste + 1] = n end
	end
	table.sort(liste, function(a, b) return mesafe(a, pos.x, pos.y) < mesafe(b, pos.x, pos.y) end)
	return liste[math.random(1, math.min(14, #liste))] or havuz[math.random(#havuz)]
end

local function havuz(player)
	return player:getFaction():getId() == DEVLET_MESLEK.jandarma.birlik and DEVLET_NOKTA.kirsal or DEVLET_NOKTA.sehir
end

local function pedKur(modeller, n, blokAd, animAd)
	local ped = NPC:new(modeller[math.random(#modeller)], n[1], n[2], n[3], math.random(0, 359))
	ped:setImmortal(true)
	ped:setFrozen(true)
	if blokAd then setPedAnimation(ped, blokAd, animAd, -1, true, false, false, true) end
	return ped
end

local function temizle(player)
	local g = player.m_DevletGorev
	player.m_DevletGorev = nil
	if g then
		for _, e in pairs(g.elementler) do
			if isElement(e) then e:destroy() end
		end
	end
	player.m_DevletGorevSon = getTickCount()
end

local function bittiFn(tur, taban)
	return function(player, tamam, sebep)
		local g = player.m_DevletGorev
		temizle(player)
		if not isElement(player) or not g then return end
		if tamam then
			DevletKazanc.ode(player, tur, {basari = g.basari, taban = taban})
			if tur == "ihbar" or tur == "kontrol" then RaidEvidence.add(1, "NPC görevi") end
		else
			player:sendError("Görev bitti: " .. (sebep or "tamamlanamadı."))
		end
	end
end

local GOREV = {}

GOREV.devriye = {ad = "Devriye", alt = "Görev aracıyla 6 noktayı dolaş", birlik = {[1] = true, [2] = true, [3] = true}, basla = function(player)
	player.m_DevletGorev.basari = 0.5
	return {noktalar = devriyeNoktalari(player, havuz(player), 6), yaricap = 10, arac = "gorev", sure = 25 * 60, baslik = "Devriye", bitti = bittiFn("devriye")}
end}

GOREV.ihbar = {ad = "İhbar", alt = "Yere git, şüpheliyi bul, parmak iziyle kimliğini doğrula", birlik = {[1] = true, [2] = true, [3] = true}, basla = function(player)
	local n = uzakNokta(player, havuz(player))
	table.insert(player.m_DevletGorev.elementler, pedKur(SUPHELI, n))
	return {noktalar = {n}, yaricap = 2.5, sure = 15 * 60, baslik = IHBAR[math.random(#IHBAR)], aciklama = {"Araçtan in ve şüpheliye yaklaş"},
		nokta = function(p)
			DevletMinigame.basla(p, "parmakizi", "Kimlik doğrulama", function(p2, basari)
				if not p2.m_DevletGorev then return end
				p2.m_DevletGorev.basari = basari
				if basari < 0.3 then DevletRota.bitir(p2, false, "şüphelinin kimliği doğrulanamadı.") else DevletRota.ilerle(p2) end
			end)
			return false
		end, bitti = bittiFn("ihbar")}
end}

GOREV.kontrol = {ad = "Yol kontrolü", alt = "Durdurulan kamyonda kaçak yükü bul", birlik = {[3] = true}, basla = function(player)
	local n = uzakNokta(player, DEVLET_NOKTA.kirsal)
	table.insert(player.m_DevletGorev.elementler, pedKur({15, 32, 44, 58, 133, 202}, n))
	return {noktalar = {n}, yaricap = 2.5, sure = 15 * 60, baslik = "Yol kontrolü", aciklama = {"Kamyoncuya yaklaş, yük belgelerini iste"},
		nokta = function(p)
			DevletMinigame.basla(p, "arama", "Yük kontrolü", function(p2, basari)
				if not p2.m_DevletGorev then return end
				p2.m_DevletGorev.basari = basari
				if basari == 0 then DevletRota.bitir(p2, false, "kaçak yük bulunamadı.") else DevletRota.ilerle(p2) end
			end)
			return false
		end, bitti = bittiFn("kontrol")}
end}

GOREV.cagri = {ad = "Ambulans çağrısı", alt = "Hastaya müdahale et, ambulansla hastaneye götür", birlik = {[4] = true}, basla = function(player)
	local n = uzakNokta(player, DEVLET_NOKTA.sehir)
	local tur = math.random(2) == 1 and "ritim" or "dikis"
	local hasta = pedKur(HASTA, n, "crack", "crckdeth2")
	table.insert(player.m_DevletGorev.elementler, hasta)
	local neden = YAKINMA[tur][math.random(#YAKINMA[tur])]
	return {noktalar = {n, HASTANE}, yaricap = 3, sure = 20 * 60, baslik = neden, aciklama = {"Hastaya yaklaş", "Hastayı ambulansla hastaneye götür"},
		nokta = function(p, i)
			if i == 2 then return true end
			DevletMinigame.basla(p, tur, neden, function(p2, basari)
				local rota = p2.m_DevletRota
				if not p2.m_DevletGorev or not rota then return end
				p2.m_DevletGorev.basari = basari
				if basari < 0.3 then return DevletRota.bitir(p2, false, "hasta kaybedildi.") end
				if isElement(hasta) then hasta:destroy() end
				rota.arac, rota.yaricap = "ambulans", 10
				p2:sendInfo("Hasta sedyede. Ambulansı yumuşak kullan.")
				DevletRota.ilerle(p2)
			end)
			return false
		end, bitti = bittiFn("cagri")}
end}

function DevletGorev.uygun(player)
	local birlik = player:getFaction()
	return birlik and (birlik:isStateFaction() or birlik:isRescueFaction()) and player:isFactionDuty()
end

function DevletGorev.ac(player)
	if not DevletGorev.uygun(player) then return player:sendError("Önce görev başı yapmalısın.") end
	local id = player:getFaction():getId()
	local satirlar = {}
	for anahtar, g in pairs(GOREV) do
		if g.birlik[id] then
			local prim = DEVLET_PRIM[anahtar]
			satirlar[#satirlar + 1] = {id = anahtar, ad = g.ad, alt = g.alt, sag = prim[1] .. " $",
				kapali = player.m_DevletGorev and "Zaten bir görevdesin" or nil}
		end
	end
	table.sort(satirlar, function(a, b) return a.ad < b.ad end)
	local tuslar = {{is = "al", e = "Görevi al"}}
	if player.m_DevletGorev then tuslar[2] = {is = "birak", e = "Görevi bırak", bos = true} end
	DevletEkran.liste(player, {baslik = "Görevler", alt = StateCareer.durumYazisi(player), satirlar = satirlar, tuslar = tuslar}, function(p, is, anahtar)
		if is == "birak" then return DevletRota.bitir(p, false, "bıraktın.") end
		DevletGorev.basla(p, anahtar)
	end)
end

function DevletGorev.basla(player, anahtar)
	local g = GOREV[anahtar]
	if not g or not DevletGorev.uygun(player) or not g.birlik[player:getFaction():getId()] then return false end
	if player.m_DevletGorev or player.m_DevletRota then player:sendError("Önce elindeki işi bitir.") return false end
	local kalan = (player.m_DevletGorevSon or -BEKLEME) + BEKLEME - getTickCount()
	if kalan > 0 then player:sendError(("Yeni görev için %d saniye bekle."):format(math.ceil(kalan / 1000))) return false end
	if player:getInterior() ~= 0 or player:getDimension() ~= 0 then
		player:sendInfo("Binadan çıkınca harita işaretini izle.")
	end
	player.m_DevletGorev = {anahtar = anahtar, elementler = {}}
	DevletRota.basla(player, g.basla(player))
	return true
end

addCommandHandler("gorev", function(player) if player:isLoggedIn() then DevletGorev.ac(player) end end)
