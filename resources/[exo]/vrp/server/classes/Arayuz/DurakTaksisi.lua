-- Telefondan çağrılan, sürücüsü oyun olan taksi: yoldan gelir, oyuncuyu bekler, seçtiği yere götürür.
-- Aracı her istemci aynı yol üzerinde kendisi yürütür (client/classes/Arayuz/DurakTaksisi.lua); sunucu saniyede bir yerini
-- düzeltir, ücreti alır ve yolculuğu bitirir. İstemcinin çizimi aksasa da oyuncu gideceği yere varır.
DurakTaksisi = inherit(Object)
DurakTaksisi.Acik = {} -- [oyuncu] = taksi
addRemoteEvents{"taksi:gec", "taksi:kapi"}

local GELIS = 160 -- taksi en az bu kadar uzaktan gelir, metre
local BEKLEME = 120000 -- oyuncu binmezse gider
local YAYA = 250 -- yola bundan uzaktaki oyuncuya gelmez

-- ---- Yol ağı: eXo'nun GPS düğümleri. Deniz yolları ve arenalar ayrı parçalardır, yalnız en büyük parça kullanılır. ----
local dugum, komsu
function DurakTaksisi.yollariOku()
	if dugum then return true end
	local d = fileOpen("files/paths/sa_nodes.json", true)
	if not d then return false end
	local metin = fileRead(d, fileGetSize(d))
	fileClose(d)
	dugum, komsu = {}, {}
	-- Dosyanın her satırı bir düğümdür; bütününü fromJSON'a vermekten hızlıdır
	for id, x, y, z, k in metin:gmatch('"id": (%d+), "x": ([%d%.%-]+), "y": ([%d%.%-]+), "z": ([%d%.%-]+), "edges": (%b[])') do
		id = tonumber(id)
		dugum[id] = {tonumber(x), tonumber(y), tonumber(z)}
		local l = {}
		for b, u in k:gmatch("%[(%d+), (%d+)%]") do l[#l + 1] = tonumber(b) l[#l + 1] = tonumber(u) end
		komsu[id] = l
	end
	local gorulen, enBuyuk = {}, {}
	for id in pairs(dugum) do
		if not gorulen[id] then
			local yigin, parca = {id}, {}
			gorulen[id] = true
			while #yigin > 0 do
				local a = table.remove(yigin)
				parca[#parca + 1] = a
				for i = 1, #komsu[a], 2 do
					local b = komsu[a][i]
					if dugum[b] and not gorulen[b] then gorulen[b] = true yigin[#yigin + 1] = b end
				end
			end
			if #parca > #enBuyuk then enBuyuk = parca end
		end
	end
	local kalan = {}
	for _, id in ipairs(enBuyuk) do kalan[id] = dugum[id] end
	dugum = kalan
	return true
end

-- z verilirse alt ve üst geçitten doğru olanı seçilir
function DurakTaksisi.enYakin(x, y, z)
	local en, bulunan = math.huge, nil
	for id, d in pairs(dugum) do
		local u = (d[1] - x) ^ 2 + (d[2] - y) ^ 2 + (z and ((d[3] - z) * 3) ^ 2 or 0)
		if u < en then en, bulunan = u, id end
	end
	return bulunan, bulunan and getDistanceBetweenPoints2D(x, y, dugum[bulunan][1], dugum[bulunan][2]) or math.huge
end

local function koy(yigin, f, id)
	local i = #yigin + 1
	yigin[i] = {f, id}
	while i > 1 do
		local u = math.floor(i / 2)
		if yigin[u][1] <= yigin[i][1] then break end
		yigin[u], yigin[i] = yigin[i], yigin[u]
		i = u
	end
end
local function al(yigin)
	local ilk, son = yigin[1], table.remove(yigin)
	if #yigin == 0 then return ilk[2] end
	yigin[1] = son
	local i, n = 1, #yigin
	while true do
		local k = i * 2
		if k > n then break end
		if k < n and yigin[k + 1][1] < yigin[k][1] then k = k + 1 end
		if yigin[i][1] <= yigin[k][1] then break end
		yigin[i], yigin[k] = yigin[k], yigin[i]
		i = k
	end
	return ilk[2]
end

-- son bir düğümse oraya en kısa yol; sayıysa bas'tan o kadar uzaktaki ilk yere giden yol. Dönen: {x, y, z, ...}
function DurakTaksisi.yol(bas, son, uzak)
	local g, once, kapali, yigin, bulunan = {[bas] = 0}, {}, {}, {}, nil
	local h = son and dugum[son]
	koy(yigin, 0, bas)
	while #yigin > 0 do
		local a = al(yigin)
		if not kapali[a] then
			kapali[a] = true
			if a == son or (uzak and g[a] >= uzak) then bulunan = a break end
			local k = komsu[a]
			for i = 1, #k, 2 do
				local b, v = k[i], g[a] + k[i + 1]
				if dugum[b] and not kapali[b] and v < (g[b] or math.huge) then
					g[b], once[b] = v, a
					koy(yigin, v + (h and getDistanceBetweenPoints2D(dugum[b][1], dugum[b][2], h[1], h[2]) or 0), b)
				end
			end
		end
	end
	if not bulunan then return end
	local ters, id = {}, bulunan
	while id do ters[#ters + 1] = id id = once[id] end
	local yol = {}
	for i = #ters, 1, -1 do for k = 1, 3 do yol[#yol + 1] = dugum[ters[i]][k] end end
	return yol
end

local function ters(yol)
	local l = {}
	for i = #yol - 2, 1, -3 do l[#l + 1] = yol[i] l[#l + 1] = yol[i + 1] l[#l + 1] = yol[i + 2] end
	return l
end

-- Çağrıdan önce fiyat ve yol. Dönen: {yol, gelis, ucret, yer} ya da false, neden
function DurakTaksisi.hesapla(player, x, y)
	if not DurakTaksisi.yollariOku() then return false, "Taksi şu an çalışmıyor." end
	local px, py, pz = player.position.x, player.position.y, player.position.z
	local bas, m = DurakTaksisi.enYakin(px, py, pz)
	if m > YAYA then return false, "Taksi buraya gelemez, bir yola yaklaş." end
	local son, uzaklik = DurakTaksisi.enYakin(x, y)
	if uzaklik > 400 then return false, "Oraya yol gitmiyor, karada bir yer seç." end
	local z = dugum[son]
	if getZoneName(z[1], z[2], z[3]) == "Restricted Area" then return false, "Taksi askerî bölgeye girmez." end
	if bas == son or getDistanceBetweenPoints2D(px, py, z[1], z[2]) < TELEFON_TAKSI_EN_AZ then return false, "Orası çok yakın, yürüyerek gidebilirsin." end
	local yol, gelis = DurakTaksisi.yol(bas, son), DurakTaksisi.yol(bas, nil, GELIS)
	if not yol or not gelis then return false, "Oraya yol gitmiyor, başka bir yer seç." end
	local hazir = TaksiYolu.kur(yol)
	return {yol = yol, gelis = ters(gelis), ucret = JobTaxi.getFare(hazir.uzunluk), yer = getZoneName(z[1], z[2], z[3]), dakika = math.max(1, math.ceil(hazir.sure / 60))}
end

-- ---- Taksi ----
function DurakTaksisi:constructor(player, h, odeme)
	self.m_Oyuncu, self.m_Hesap, self.m_Odeme = player, h, odeme
	DurakTaksisi.Acik[player] = self
	local g = h.gelis
	local yon = select(4, TaksiYolu.yer(TaksiYolu.kur(g), 0))
	self.m_Arac = TemporaryVehicle.create(420, g[1], g[2], g[3] + 1, yon)
	self.m_Arac:disableRespawn(true)
	setVehicleDamageProof(self.m_Arac, true)
	setVehicleEngineState(self.m_Arac, true)
	setElementFrozen(self.m_Arac, true)
	setElementCollisionsEnabled(self.m_Arac, false)
	self.m_Sofor = createPed(({7, 142, 206, 261})[math.random(4)], g[1], g[2], g[3] + 1)
	setElementData(self.m_Sofor, "NPC:Immortal", true)
	warpPedIntoVehicle(self.m_Sofor, self.m_Arac, 0)
	self.m_Blip = Blip:new("Marker.png", g[1], g[2], player, 9999, {255, 200, 40})
	self.m_Blip:setDisplayText("Taksin", BLIP_CATEGORY.Default)
	self.m_Blip:attach(self.m_Arac)
	self.m_GirisFn, self.m_CikisFn = bind(self.binis, self), bind(self.inis, self)
	addEventHandler("onVehicleStartEnter", self.m_Arac, self.m_GirisFn)
	addEventHandler("onVehicleStartExit", self.m_Arac, self.m_CikisFn)
	self.m_Denetim = setTimer(bind(self.denetle, self), 1000, 0)
	self:yuru("gelis", g)
end

function DurakTaksisi:destructor()
	if DurakTaksisi.Acik[self.m_Oyuncu] == self then DurakTaksisi.Acik[self.m_Oyuncu] = nil end
	for _, z in ipairs{self.m_Denetim, self.m_Sayac} do if isTimer(z) then killTimer(z) end end
	if self.m_Blip then delete(self.m_Blip) end
	if isElement(self.m_Sofor) then destroyElement(self.m_Sofor) end
	if isElement(self.m_Arac) then destroyElement(self.m_Arac) end
end

function DurakTaksisi:yuru(hal, yol)
	self.m_Hal, self.m_Yol, self.m_Basladi = hal, TaksiYolu.kur(yol), getTickCount()
	setElementCollisionsEnabled(self.m_Arac, false)
	triggerClientEvent("taksi:yuru", self.m_Arac, yol)
end

-- Yerine oturan araç: çarpışması açılır ki binilebilsin
function DurakTaksisi:dur()
	local x, y, z, yon = TaksiYolu.yer(self.m_Yol, self.m_Yol.uzunluk)
	setElementPosition(self.m_Arac, x, y, z + 0.6)
	setElementRotation(self.m_Arac, 0, 0, yon)
	setElementCollisionsEnabled(self.m_Arac, true)
	return x, y, z, yon
end

function DurakTaksisi:denetle()
	local p = self.m_Oyuncu
	if not isElement(p) or not isElement(self.m_Arac) then return delete(self) end
	if self.m_Hal == "bitti" then return end
	if p:isDead() or p:getInterior() ~= 0 or p:getDimension() ~= 0 then
		if self.m_Hal ~= "yolda" then p:sendInfo("Taksi seni bulamadı, gitti.") end
		return delete(self)
	end
	if self.m_Hal == "biniyor" then return end
	if self.m_Hal == "bekliyor" then
		if getTickCount() - self.m_Basladi > BEKLEME then p:sendInfo("Taksi seni bekledi, binmeyince gitti.") return delete(self) end
		return
	end
	local t = (getTickCount() - self.m_Basladi) / 1000
	if t < self.m_Yol.sure then
		local x, y, z, yon = TaksiYolu.yer(self.m_Yol, TaksiYolu.mesafe(self.m_Yol, t))
		setElementPosition(self.m_Arac, x, y, z + 0.6)
		setElementRotation(self.m_Arac, 0, 0, yon)
		if self.m_Hal == "yolda" and p.vehicle ~= self.m_Arac then return self:indir(false) end -- başka bir yolla araçtan çıkmış
		return
	end
	if self.m_Hal == "gelis" then
		self.m_Hal, self.m_Basladi = "bekliyor", getTickCount()
		self:dur()
		p:triggerEvent("taksi:geldi", self.m_Arac)
	else
		self:var()
	end
end

-- Müşteri hangi kapıya basarsa bassın arka koltuğa oturur, başkası binemez
function DurakTaksisi:binis(player)
	if eventName == "onVehicleStartEnter" then cancelEvent() end
	if player ~= self.m_Oyuncu then return player.sendError and player:sendError("Bu taksi başkasını bekliyor.") end
	if self.m_Hal ~= "bekliyor" then return end
	self.m_Hal = "biniyor"
	if not self.m_Odeme(self.m_Hesap.ucret) then return delete(self) end
	setTimer(function() -- olay bitmeden bindirilmez
		if not isElement(player) or not isElement(self.m_Arac) or self.m_Hal ~= "biniyor" then return end
		warpPedIntoVehicle(player, self.m_Arac, 3)
		self:yuru("yolda", self.m_Hesap.yol)
		player:triggerEvent("taksi:yolda", self.m_Arac, self.m_Hesap.yer)
	end, 50, 1)
end

function DurakTaksisi:inis(player)
	if eventName == "onVehicleStartExit" then cancelEvent() end
	-- Binerken basılan tuş hemen indirmesin
	if player == self.m_Oyuncu and self.m_Hal == "yolda" and getTickCount() - self.m_Basladi > 1500 then self:indir(true) end
end

-- Aracın sağına bırakır
function DurakTaksisi:birak(x, y, z, yon)
	local p, a = self.m_Oyuncu, math.rad(yon)
	if p.vehicle then removePedFromVehicle(p) end
	p:setPosition(x + math.cos(a) * 2.6, y + math.sin(a) * 2.6, z + 1.2)
	setElementRotation(p, 0, 0, yon)
end

-- Yolda inmek isterse taksi olduğu yerde bırakıp gider
function DurakTaksisi:indir(kendi)
	if kendi then
		local x, y, z, yon = TaksiYolu.yer(self.m_Yol, TaksiYolu.mesafe(self.m_Yol, (getTickCount() - self.m_Basladi) / 1000))
		self:birak(x, y, z, yon)
	end
	self.m_Oyuncu:triggerEvent("taksi:bitti")
	delete(self)
end

function DurakTaksisi:var()
	self.m_Hal = "bitti"
	self:birak(self:dur())
	self.m_Oyuncu:triggerEvent("taksi:bitti", self.m_Hesap.yer)
	if DurakTaksisi.Acik[self.m_Oyuncu] == self then DurakTaksisi.Acik[self.m_Oyuncu] = nil end
	if self.m_Blip then delete(self.m_Blip) self.m_Blip = nil end
	self.m_Sayac = setTimer(function() delete(self) end, 6000, 1)
end

-- Yolu izlemek istemeyen boşluk tuşuyla geçer
function DurakTaksisi:gec()
	if self.m_Hal ~= "yolda" then return end
	local p = self.m_Oyuncu
	self.m_Hal = "bitti" -- denetim araya girmesin
	fadeCamera(p, false, 0.8)
	setTimer(function()
		if not isElement(p) or not isElement(self.m_Arac) then return delete(self) end
		if p:isDead() then fadeCamera(p, true, 1) return delete(self) end
		self:var()
		p:setFrozen(true) -- zemin yüklenene kadar
		setTimer(function() if isElement(p) then p:setFrozen(false) fadeCamera(p, true, 1) end end, 1500, 1)
	end, 900, 1)
end

addEventHandler("taksi:gec", root, function()
	local t = client and DurakTaksisi.Acik[client]
	if t then t:gec() end
end)
-- Sürücü koltuğunda oyunun kendi sürücüsü olduğu için MTA binme isteğini her zaman yollamaz; tuşu istemci de bildirir
addEventHandler("taksi:kapi", root, function()
	local t = client and DurakTaksisi.Acik[client]
	if not t then return end
	if t.m_Hal == "yolda" then return t:inis(client) end
	local x, y, z = getElementPosition(t.m_Arac)
	if t.m_Hal == "bekliyor" and not client.vehicle and getDistanceBetweenPoints3D(client.position.x, client.position.y, client.position.z, x, y, z) < 6 then t:binis(client) end
end)
addEventHandler("onPlayerQuit", root, function() if DurakTaksisi.Acik[source] then delete(DurakTaksisi.Acik[source]) end end)
setTimer(DurakTaksisi.yollariOku, 15000, 1) -- ilk çağrı beklemesin
