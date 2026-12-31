-- Durak taksisini yolunda yürütür. Araç donuktur; yeri her karede yoldan hesaplanır, yüksekliği ve eğimi yerdeki zeminden alınır.
addRemoteEvents{"taksi:yuru", "taksi:geldi", "taksi:yolda", "taksi:bitti"}

local yuruyen = {} -- [araç] = {yol, t0, z}
local yolda = false
local function kapi() triggerServerEvent("taksi:kapi", localPlayer) end

local function zemin(arac, x, y, z)
	local vurdu, _, _, hz = processLineOfSight(x, y, z + 2.5, x, y, z - 5, true, false, false, true, false, false, false, false, arac)
	return vurdu and hz or nil
end

local function kare()
	local bos = true
	for arac, d in pairs(yuruyen) do
		if not isElement(arac) then
			yuruyen[arac] = nil
		else
			bos = false
			local t = (getTickCount() - d.t0) / 1000
			local x, y, z, yon = TaksiYolu.yer(d.yol, TaksiYolu.mesafe(d.yol, t))
			local egim, boy = 0, 0.6
			if isElementStreamedIn(arac) then
				local a = math.rad(yon)
				local ox, oy = -math.sin(a) * 1.5, math.cos(a) * 1.5
				local on, arka = zemin(arac, x + ox, y + oy, z), zemin(arac, x - ox, y - oy, z)
				if on and arka and math.abs(on - arka) < 1.5 then
					z, egim = (on + arka) / 2, math.deg(math.atan2(on - arka, 3))
				end
				boy = getElementDistanceFromCentreOfMassToBaseOfModel(arac) or boy
				-- Kaldırım ve kasislerde zıplamasın
				if d.z and math.abs(d.z - z) < 3 then z = d.z + (z - d.z) * 0.25 end
				if d.egim then egim = d.egim + (egim - d.egim) * 0.2 end
				d.z, d.egim = z, egim
			end
			setElementPosition(arac, x, y, z + boy)
			setElementRotation(arac, egim, 0, yon)
			if t > d.yol.sure + 1 then yuruyen[arac] = nil end
		end
	end
	if bos then removeEventHandler("onClientPreRender", root, kare) end
end

addEventHandler("taksi:yuru", root, function(yol)
	if not isElement(source) then return end
	if not next(yuruyen) then
		removeEventHandler("onClientPreRender", root, kare)
		addEventHandler("onClientPreRender", root, kare)
	end
	yuruyen[source] = {yol = TaksiYolu.kur(yol), t0 = getTickCount()}
end)

-- ---- Müşterinin gördükleri ----
local function yazi()
	local s = screenHeight / 1080
	local metin, x, y = "Boşluk  yolu geç      F  burada in", screenWidth / 2, screenHeight - 70 * s
	local f = getVRPFont(VRPFont(math.floor(30 * s)))
	dxDrawText(metin, x + 1, y + 1, x + 1, y + 1, tocolor(0, 0, 0, 200), 1, f, "center", "center")
	dxDrawText(metin, x, y, x, y, tocolor(243, 243, 240), 1, f, "center", "center")
end
local function gec() triggerServerEvent("taksi:gec", localPlayer) end

local function bitir()
	unbindKey("enter_exit", "down", kapi)
	if not yolda then return end
	yolda = false
	removeEventHandler("onClientRender", root, yazi)
	unbindKey("space", "down", gec)
end

addEventHandler("taksi:geldi", root, function()
	unbindKey("enter_exit", "down", kapi)
	bindKey("enter_exit", "down", kapi)
	Arayuz.bildirim("Taksin geldi. Yanına gidip F tuşuna bas.", "iyi")
end)
addEventHandler("taksi:yolda", root, function(arac, yer)
	Arayuz.bildirim("Yola çıktın: " .. yer, "bilgi")
	if yolda then return end
	yolda = true
	addEventHandler("onClientRender", root, yazi)
	bindKey("space", "down", gec)
end)
addEventHandler("taksi:bitti", root, function(yer)
	bitir()
	if yer then Arayuz.bildirim("Geldin: " .. yer, "iyi") end
end)
addEventHandler("onClientPlayerWasted", localPlayer, bitir)
