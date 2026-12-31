-- Sahnelerin kişileri, araçları ve eşyaları. Hepsi yalnız bu oyuncunun ekranında vardır ve sahne değişince silinir.
Dekor = {kur = {}, liste = {}, hedef = nil}

function Dekor.temizle()
	for _, e in ipairs(Dekor.liste) do
		if isElement(e) then destroyElement(e) elseif isTimer(e) then killTimer(e) end
	end
	Dekor.liste, Dekor.hedef = {}, nil
end

local function ekle(e)
	if not e then return end
	setElementDimension(e, getElementDimension(localPlayer))
	setElementInterior(e, getElementInterior(localPlayer))
	Dekor.liste[#Dekor.liste + 1] = e
	return e
end

-- Oyuncuya göre konum: sağ, ileri (metre)
local function bagil(yer, sag, ileri)
	local a = math.rad(yer.yon)
	return yer.x + sag * math.cos(a) - ileri * math.sin(a), yer.y + sag * math.sin(a) + ileri * math.cos(a)
end
Dekor.bagil = bagil

local function kisi(skin, x, y, z, yon, anim)
	local p = ekle(createPed(skin, x, y, z, yon))
	if not p then return end
	setElementFrozen(p, true)
	addEventHandler("onClientPedDamage", p, cancelEvent)
	if anim then setPedAnimation(p, anim[1], anim[2], -1, true, false, false, false) end
	return p
end
local function karsi(yer, skin, sag, ileri, anim, donus)
	local x, y = bagil(yer, sag, ileri)
	return kisi(skin, x, y, yer.z, yer.yon + 180 + (donus or 0), anim)
end
local function arac(model, x, y, z, yon, renk, plaka)
	local a = ekle(createVehicle(model, x, y, z, 0, 0, yon, plaka or "34 MTA"))
	if a and renk then setVehicleColor(a, unpack(renk)) end
	return a
end
local function esya(model, x, y, z, yon)
	return ekle(createObject(model, x, y, z, 0, 0, yon or 0))
end

local BEKLER, KONUSUR, ELDE = {"COP_AMBIENT", "Coplook_loop"}, {"PED", "IDLE_CHAT"}, {"DEALER", "DEALER_IDLE"}

function Dekor.kur.nermin(yer)
	local p = karsi(yer, 226, 0.9, 2.6, BEKLER)
	Dekor.hedef = {kisi = p}
	kisi(155, 2103.6, -1809.4, 13.55, 20, KONUSUR)
	kisi(37, 2103.0, -1808.2, 13.55, 200, KONUSUR)
	arac(404, 2097.5, -1796.5, 13.4, 90, {92, 60, 44})
	arac(448, 2100.6, -1799.4, 13.2, 60)
end
function Dekor.kur.mahalle(yer)
	kisi(106, 2489.0, -1680.5, 13.4, 200, KONUSUR)
	kisi(105, 2488.4, -1682.0, 13.4, 330, BEKLER)
	arac(492, 2484.5, -1684.5, 13.2, 90, {38, 66, 44})
end
function Dekor.kur.memur(yer)
	karsi(yer, 150, 0.4, 2.4, BEKLER)
end
function Dekor.kur.bagaj(yer)
	local x, y = bagil(yer, 0.6, 3.6)
	local a = arac(404, x, y, yer.z, yer.yon, {92, 60, 44}, "34 KA 118")
	if a then setVehicleDoorOpenRatio(a, 1, 1, 0) end
end
function Dekor.kur.atm()
	esya(2942, 1833.93, -1850.99, 13.03, 0)
end
function Dekor.kur.kaza(yer)
	local x, y = 1048.2, -1492.5
	local a = arac(492, x, y, yer.z, 24, {120, 30, 28}, "06 LS 402")
	if a then
		setElementFrozen(a, true)
		for _, i in ipairs({0, 1, 3, 4, 5}) do setVehiclePanelState(a, i, 2) end
		setVehicleDoorState(a, 0, 3)
		setVehicleLightState(a, 0, 1)
		setVehicleDoorOpenRatio(a, 2, 1, 0)
		ekle(createEffect("overheat_car", x - 0.8, y + 1.8, yer.z + 0.4, 0, 0, 0))
	end
	local b = arac(416, x - 3.6, y + 8, yer.z + 0.3, 200)
	if b then setVehicleSirensOn(b, true) setVehicleOverrideLights(b, 2) end
	if yer.yatan then
		setPedAnimation(localPlayer, "CRACK", "crckdeth2", -1, true, false, false, true)
		kisi(275, x + 1.5, y + 3, yer.z, 160, BEKLER)
	else
		kisi(37, 1048.0, -1497.0, yer.z, 0, {"CRACK", "crckdeth2"})
		setPedAnimation(localPlayer, "MEDIC", "CPR", -1, true, false, false, true)
	end
end
function Dekor.kur.hal(yer)
	local renkli = {3860, 3861, 3862, 3863}
	for i = 0, 5 do
		local x, y = bagil(yer, -6 + (i % 3) * 4.2, 4.2 + math.floor(i / 3) * 6)
		esya(renkli[i % 4 + 1], x, y, yer.z + 0.15, yer.yon)
	end
	local x, y = bagil(yer, -2.6, 2.6)
	for i = 0, 2 do esya(1271, x + (i % 2) * 0.75, y, yer.z - 0.65 + math.floor(i / 2) * 0.7, i * 7) end
	karsi(yer, 158, 1.2, 2.8, BEKLER)
	karsi(yer, 160, -4.5, 3.4, KONUSUR, 40)
	x, y = bagil(yer, 7, 1)
	arac(478, x, y, yer.z, yer.yon + 20, {150, 140, 120})
end
function Dekor.kur.lokanta(yer)
	karsi(yer, 226, 0.8, 2.6, BEKLER)
end
function Dekor.kur.emlakci(yer)
	karsi(yer, 147, 0.7, 2.6, KONUSUR)
end
function Dekor.kur.emniyet(yer)
	karsi(yer, 281, 0.8, 3.2, BEKLER)
end
function Dekor.kur.cevirme(yer)
	local x, y = bagil(yer, 0.6, 9.5)
	local a = arac(492, x, y, yer.z, yer.yon, {70, 84, 60}, "06 LS 402")
	if a then
		setElementFrozen(a, true)
		setVehicleOverrideLights(a, 2)
		local s = ekle(createPed(37, x, y, yer.z + 1))
		if s then warpPedIntoVehicle(s, a) end
	end
end
function Dekor.kur.soygun(yer)
	local x, y = bagil(yer, 1.2, 3.4)
	Dekor.hedef = {x = x, y = y, z = yer.z + 0.3}
end
function Dekor.kur.cete(yer)
	karsi(yer, 106, 0.9, 2.8, BEKLER, 10)
	karsi(yer, 105, -1.6, 3.0, ELDE, -25)
	karsi(yer, 107, 2.2, 1.6, KONUSUR, 60)
end
function Dekor.kur.aklayan(yer)
	karsi(yer, 228, 0.8, 2.8, BEKLER)
	karsi(yer, 163, -1.4, 3.6, BEKLER, -15)
end
function Dekor.kur.savas(yer)
	local biz, onlar = {{-2.4, 3, 105}, {2.6, 5, 106}, {5, 2, 107}}, {{-3, 24, 102}, {0.6, 27, 103}, {4, 23, 104}, {-6, 28, 102}}
	arac(492, (bagil(yer, -2, 6)), select(2, bagil(yer, -2, 6)), yer.z, yer.yon + 80, {38, 66, 44})
	arac(566, (bagil(yer, 1.5, 21)), select(2, bagil(yer, 1.5, 21)), yer.z, yer.yon + 95, {92, 40, 110})
	local function diz(t, bakis, karsiX, karsiY)
		for i, k in ipairs(t) do
			local x, y = bagil(yer, k[1], k[2])
			local p = kisi(k[3], x, y, yer.z, bakis)
			if p then
				givePedWeapon(p, 30, 9999, true)
				setPedAimTarget(p, karsiX + i, karsiY, yer.z + 1.8)
				setPedControlState(p, "aim_weapon", true)
				Dekor.liste[#Dekor.liste + 1] = setTimer(function()
					if isElement(p) then setPedControlState(p, "fire", math.random() < 0.35) end
				end, 350 + i * 60, 0)
			end
		end
	end
	local ox, oy = bagil(yer, 0, 25)
	local bx, by = bagil(yer, 0, 4)
	diz(biz, yer.yon, ox, oy)
	diz(onlar, yer.yon + 180, bx, by)
end
