-- Gösterge çerçevesinin altına oyunun haritasını çizer. Çerçeve ve köşeler arayüz sayfasında durur.
Radar = {acik = false, yer = nil, yol = nil}

local PIKSEL = 1536 / 6000 -- haritada bir metre kaç piksel
local METRE = 0.95 -- ekranda bir metre kaç birim (1080p'de piksel)
local harita = dxCreateTexture("resim/harita.jpg", "dxt5", true, "clamp")
local simge = {}
for _, ad in ipairs({"LocalPlayer", "North", "Rescue", "Police", "Pizza", "Stadthalle", "Bank", "Bar"}) do simge[ad] = dxCreateTexture("resim/" .. ad .. ".png", "argb", true, "clamp") end
local ISARET = {
	{"Rescue", 1182.6, -1332}, {"Police", 1555, -1675}, {"Pizza", 2105, -1806}, {"Stadthalle", 1481, -1749}, {"Bar", 2309.6, -1643.6}, {"Bar", 1836.9, -1681.8}
}
local yuzey

function Radar.kur(yer)
	Radar.yer = yer
	if yuzey then destroyElement(yuzey) end
	yuzey = dxCreateRenderTarget(math.ceil(yer.w), math.ceil(yer.h), false)
end

local function ciz()
	local y = Radar.yer
	if not Radar.acik or Radar.gizli or not y or not yuzey or isPlayerMapVisible() then return end
	local px, py = getElementPosition(localPlayer)
	if getElementInterior(localPlayer) ~= 0 and Radar.dis then px, py = Radar.dis[1], Radar.dis[2] end
	local kx, ky, _, bx, by = getCameraMatrix()
	local aci = math.atan2(bx - kx, by - ky) -- kameranın baktığı yön yukarı gelir
	local olcek = METRE * y.h / 240
	local ox, oy = y.w / 2, y.h * 0.58
	local c, s = math.cos(aci), math.sin(aci)
	local function ekran(x, yy)
		local dx, dy = (x - px) * olcek, (yy - py) * olcek
		return ox + dx * c - dy * s, oy - (dx * s + dy * c)
	end

	dxSetRenderTarget(yuzey, true)
	dxDrawRectangle(0, 0, y.w, y.h, tocolor(108, 137, 161)) -- deniz
	local boy = 6000 * olcek
	local hx, hy = (px + 3000) * olcek, (3000 - py) * olcek
	dxDrawImage(ox - hx, oy - hy, boy, boy, harita, -math.deg(aci), hx - boy / 2, hy - boy / 2)
	if Radar.yol then
		for i = 2, #Radar.yol do
			local ax, ay = ekran(Radar.yol[i - 1][1], Radar.yol[i - 1][2])
			local cx, cy = ekran(Radar.yol[i][1], Radar.yol[i][2])
			dxDrawLine(ax, ay, cx, cy, tocolor(47, 123, 224), 7 * y.h / 240)
		end
	end
	local b = 26 * y.h / 240
	for _, i in ipairs(ISARET) do
		local ix, iy = ekran(i[2], i[3])
		if ix > -b and ix < y.w + b and iy > -b and iy < y.h + b then dxDrawImage(ix - b / 2, iy - b / 2, b, b, simge[i[1]]) end
	end
	-- Kuzey, çerçevenin kenarına yapışır
	local nx, ny = -s, -c
	local k = math.min((y.w / 2 - b) / math.max(0.001, math.abs(nx)), (ny < 0 and oy - b or y.h - oy - b) / math.max(0.001, math.abs(ny)))
	dxDrawImage(ox + nx * k - b / 2, oy + ny * k - b / 2, b, b, simge.North)
	local _, _, yon = getElementRotation(getPedOccupiedVehicle(localPlayer) or localPlayer)
	dxDrawImage(ox - b * 0.55, oy - b * 0.55, b * 1.1, b * 1.1, simge.LocalPlayer, -yon - math.deg(aci))
	dxSetRenderTarget()

	-- Yuvarlak köşe: köşe satırları içeriden başlar
	local r = y.r
	dxDrawImageSection(y.x, y.y + r, y.w, y.h - 2 * r, 0, r, y.w, y.h - 2 * r, yuzey)
	for i = 0, math.ceil(r) - 1 do
		local g = r - math.sqrt(math.max(0, r * r - (r - i - 0.5) ^ 2))
		dxDrawImageSection(y.x + g, y.y + i, y.w - 2 * g, 1, g, i, y.w - 2 * g, 1, yuzey)
		dxDrawImageSection(y.x + g, y.y + y.h - i - 1, y.w - 2 * g, 1, g, y.h - i - 1, y.w - 2 * g, 1, yuzey)
	end
end
addEventHandler("onClientRender", root, ciz, true, "high+5") -- arayüzden önce, yani altına
addEventHandler("onClientRestore", root, function(silindi) if silindi and Radar.yer then Radar.kur(Radar.yer) end end)
