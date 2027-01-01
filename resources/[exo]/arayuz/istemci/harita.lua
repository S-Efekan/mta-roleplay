-- Küçük harita. Çerçevesi arayüz sayfasında, içi burada çizilir: 500 metrelik döşemeler, simgeler, yol tarifi.
--   exports.arayuz:haritaIsaret({{tur = "polis", x = 1555, y = -1675}, ...})   simgeler harita/simge içinde
--     başka alanlar: resim (":vrp/..." gibi dosya yolu), renk (tocolor), boy (varsayılan 30), hep (uzaktayken kenarda kalır),
--     eleman (yeri her karede ondan okunur), z (yükseklik farkı varsa küçük ok çıkar)
--   exports.arayuz:haritaAlan({{x, y, en, boy, renk, yanip}, ...})   sol üst köşesi x, y olan bölgeler
--   exports.arayuz:haritaYol(x, y)   oyuncudan oraya yoldan giden mavi çizgi; haritaYol() siler
-- Döşemeleri ve yol ağını tools/harita_uret.py üretir.

local KARE, PAY, PM = 500, 6, 2 -- metre, metre, metre başına piksel
local DENIZ = tocolor(24, 46, 60)
local MAVI, KENAR = tocolor(58, 142, 255), tocolor(11, 13, 15)
local kutu, yuzey -- sayfadaki çerçevenin yeri
local doseme, simge = {}, {}
local isaretler, alanlar, rota, hedef = {}, {}, nil, nil
local olcek, disarida = 1, {0, 0}

-- ---- Döşemeler: yalnız yakındakiler bellekte durur, her karede en çok biri yüklenir ----
local function dosemeAdi(i, j) return ("harita/%d_%d.png"):format(i, j) end
function haritaDosemeleri(sol, sag, alt, ust)
	local yuklendi = false
	for i = math.max(0, math.floor((3000 - ust) / KARE)), math.min(11, math.floor((3000 - alt) / KARE)) do
		for j = math.max(0, math.floor((sol + 3000) / KARE)), math.min(11, math.floor((sag + 3000) / KARE)) do
			local k = i * 12 + j
			local d = doseme[k]
			if not d and not yuklendi then
				-- Deniz olan karelerin dosyası yoktur
				d = {doku = fileExists(dosemeAdi(i, j)) and dxCreateTexture(dosemeAdi(i, j), "argb", true, "clamp") or false, i = i, j = j}
				doseme[k], yuklendi = d, true
			end
			if d then d.son = getTickCount() end
		end
	end
	return doseme
end
setTimer(function()
	local n = 0
	for _, d in pairs(doseme) do if d.doku then n = n + 1 end end
	-- Son bakılan yerler bellekte kalır: haritayı yeniden açınca ya da geri dönünce tekrar yüklenmez
	local sure = n > 24 and 3000 or 120000
	for k, d in pairs(doseme) do
		if getTickCount() - d.son > sure then
			if d.doku then destroyElement(d.doku) end
			doseme[k] = nil
		end
	end
end, 5000, 0)

function haritaResim(ad, yol)
	yol = yol or "harita/simge/" .. ad .. ".png"
	if simge[ad] == nil then simge[ad] = fileExists(yol) and dxCreateTexture(yol, "argb", true, "clamp") or false end
	return simge[ad]
end

-- ---- Yol tarifi: kavşaktan kavşağa en kısa yol ----
local kavsak, komsu
local function yollariOku()
	kavsak, komsu = {}, {}
	local d = fileOpen("harita/yollar.txt", true)
	if not d then return end
	local metin = fileRead(d, fileGetSize(d))
	fileClose(d)
	for satir in metin:gmatch("[^\n]+") do
		local s, n = {}, 0
		for v in satir:gmatch("%S+") do n = n + 1 s[n] = tonumber(v) end
		local a, b, p, boy = s[1], s[2], {}, 0
		for k = 3, n - 1, 2 do
			p[#p + 1] = {s[k], s[k + 1]}
			if #p > 1 then boy = boy + getDistanceBetweenPoints2D(p[#p - 1][1], p[#p - 1][2], s[k], s[k + 1]) end
		end
		kavsak[a], kavsak[b] = p[1], p[#p]
		komsu[a], komsu[b] = komsu[a] or {}, komsu[b] or {}
		table.insert(komsu[a], {b, boy, p, false})
		table.insert(komsu[b], {a, boy, p, true})
	end
end
-- Noktaya en yakın yol parçası: üzerindeki yer ve iki ucu
local function yolaDusur(x, y)
	local en, sonuc = math.huge, nil
	for a, l in pairs(komsu) do
		for _, k in ipairs(l) do
			if not k[4] then
				local p = k[3]
				for i = 2, #p do
					local ax, ay, bx, by = p[i - 1][1], p[i - 1][2], p[i][1], p[i][2]
					local dx, dy = bx - ax, by - ay
					local t = math.max(0, math.min(1, ((x - ax) * dx + (y - ay) * dy) / math.max(0.01, dx * dx + dy * dy)))
					local qx, qy = ax + dx * t, ay + dy * t
					local u = (qx - x) ^ 2 + (qy - y) ^ 2
					if u < en then en, sonuc = u, {x = qx, y = qy, p = p, i = i, a = a, b = k[1]} end
				end
			end
		end
	end
	return sonuc
end
local function ucaKadar(d, sona) -- parçanın düşülen yerinden bir ucuna giden noktalar
	local n, boy = {{d.x, d.y}}, 0
	for i = sona and d.i or d.i - 1, sona and #d.p or 1, sona and 1 or -1 do
		boy = boy + getDistanceBetweenPoints2D(n[#n][1], n[#n][2], d.p[i][1], d.p[i][2])
		n[#n + 1] = d.p[i]
	end
	return n, boy
end
local function rotaBul(x0, y0, x1, y1)
	if not komsu then yollariOku() end
	local bas, son = yolaDusur(x0, y0), yolaDusur(x1, y1)
	if not bas or not son then return end
	if bas.p == son.p then return {{bas.x, bas.y}, {son.x, son.y}} end
	local acik, g, once, kapali = {}, {}, {}, {}
	local bitis = {}
	for _, u in ipairs({{son.a, false}, {son.b, true}}) do
		local n, boy = ucaKadar(son, u[2])
		if not bitis[u[1]] or boy < bitis[u[1]].boy then bitis[u[1]] = {n = n, boy = boy} end
	end
	for _, u in ipairs({{bas.a, false}, {bas.b, true}}) do
		local n, boy = ucaKadar(bas, u[2])
		if not g[u[1]] or boy < g[u[1]] then g[u[1]], once[u[1]], acik[u[1]] = boy, {nil, n, false}, true end
	end
	local enIyi, enSon = math.huge, nil
	while true do
		local k, f = nil, math.huge
		for a in pairs(acik) do
			local v = g[a] + getDistanceBetweenPoints2D(kavsak[a][1], kavsak[a][2], x1, y1)
			if v < f then k, f = a, v end
		end
		if not k or f >= enIyi then break end
		acik[k], kapali[k] = nil, true
		if bitis[k] and g[k] + bitis[k].boy < enIyi then enIyi, enSon = g[k] + bitis[k].boy, k end
		for _, l in ipairs(komsu[k]) do
			local v = g[k] + l[2]
			if not kapali[l[1]] and v < (g[l[1]] or math.huge) then g[l[1]], once[l[1]], acik[l[1]] = v, {k, l[3], l[4]}, true end
		end
	end
	if not enSon then return end
	local zincir, k = {}, enSon
	while k do table.insert(zincir, 1, once[k]) k = once[k][1] end
	local yol = {}
	local function ekle(n, ters)
		for i = ters and #n or 1, ters and 1 or #n, ters and -1 or 1 do yol[#yol + 1] = n[i] end
	end
	for _, z in ipairs(zincir) do ekle(z[2], z[3]) end
	ekle(bitis[enSon].n, true)
	return yol, enIyi
end

-- Oyuncu yolun üzerindeyse geçtiği kısım silinir; yolun tamamı yalnız yoldan çıkınca yeniden aranır
local function rotayiKisalt(x, y)
	if not rota or #rota < 2 then return false end
	local en, n, qx, qy = 30 * 30, nil, nil, nil
	for i = 2, math.min(#rota, 60) do
		local ax, ay, bx, by = rota[i - 1][1], rota[i - 1][2], rota[i][1], rota[i][2]
		local dx, dy = bx - ax, by - ay
		local t = math.max(0, math.min(1, ((x - ax) * dx + (y - ay) * dy) / math.max(0.01, dx * dx + dy * dy)))
		local u = (ax + dx * t - x) ^ 2 + (ay + dy * t - y) ^ 2
		if u < en then en, n, qx, qy = u, i, ax + dx * t, ay + dy * t end
	end
	if not n then return false end
	local yeni, boy = {{qx, qy}}, 0
	for i = n, #rota do
		local s = yeni[#yeni]
		boy = boy + getDistanceBetweenPoints2D(s[1], s[2], rota[i][1], rota[i][2])
		yeni[#yeni + 1] = rota[i]
	end
	rota, hedef.boy = yeni, boy
	return true
end
local function rotaTazele()
	if not hedef or getElementInterior(kisi()) ~= 0 then return end
	local x, y = getElementPosition(kisi())
	if rotayiKisalt(x, y) then return end
	local yol, boy = rotaBul(x, y, hedef[1], hedef[2])
	if yol then rota, hedef.boy = yol, boy end
end
setTimer(rotaTazele, 1500, 0)

-- Gösterge ve harita bu oyuncuyu gösterir; izleme modunda izlenen oyuncudur
local izlenen
function kisi() return isElement(izlenen) and izlenen or localPlayer end
function gostergeKisi(oyuncu) izlenen = oyuncu ~= localPlayer and oyuncu or nil return true end

-- ---- Dışarıya açık ----
function haritaAlan(l) alanlar = type(l) == "table" and l or {} return true end
function haritaIsaret(l) isaretler = type(l) == "table" and l or {} return true end
function haritaYol(x, y)
	rota, hedef = nil, tonumber(x) and tonumber(y) and {tonumber(x), tonumber(y)} or nil
	rotaTazele()
	return hedef and hedef.boy or false
end
-- F11 haritası için: {rota = {{x, y}, ...}, x, y, mesafe}, hedef yoksa false
function haritaRota()
	return hedef and {rota = rota or {}, x = hedef[1], y = hedef[2], mesafe = hedef.boy or false} or false
end
-- İç mekânda harita, girilen kapının yerini gösterir
function haritaYeri(x, y) disarida = {x, y} return true end

function haritaKutu(k) -- sayfa bildirir
	if kutu and kutu.x == k.x and kutu.y == k.y and kutu.w == k.w and kutu.h == k.h then return end
	kutu = k
	if yuzey then destroyElement(yuzey) end
	yuzey = dxCreateRenderTarget(math.ceil(k.w), math.ceil(k.h), false)
end
addEventHandler("onClientRestore", root, function(silindi)
	if silindi and kutu then local k = kutu kutu = nil haritaKutu(k) end
end)

-- ---- Çizim ----
addEventHandler("onClientRender", root, function()
	if not kutu or not yuzey or not haritaGorunur() then return end
	local ben = kisi()
	local px, py, pz = getElementPosition(ben)
	if getElementInterior(ben) == 0 then disarida[1], disarida[2] = px, py else px, py = disarida[1], disarida[2] end
	local w, h, oran = kutu.w, kutu.h, kutu.h / 240

	-- Hızlandıkça uzağı gösterir
	local arac = getPedOccupiedVehicle(ben)
	local istenen = 1.25
	if arac then
		local vx, vy, vz = getElementVelocity(arac)
		istenen = 1.05 - math.min(0.45, (vx * vx + vy * vy + vz * vz) ^ 0.5 * 0.45)
	end
	olcek = olcek + (istenen - olcek) * 0.05
	local m = olcek * oran -- metre başına ekran pikseli
	local ox, oy = w / 2, h * 0.6

	local kx, ky, _, bx, by = getCameraMatrix()
	local aci = math.atan2(bx - kx, by - ky)
	local c, s = math.cos(aci), math.sin(aci)
	local function yer(x, y)
		local dx, dy = (x - px) * m, (y - py) * m
		return ox + dx * c - dy * s, oy - (dx * s + dy * c)
	end
	local derece = -math.deg(aci)
	local r = math.sqrt(w * w / 4 + (h * 0.6) ^ 2) / m
	haritaDosemeleri(px - r, px + r, py - r, py + r)

	dxSetRenderTarget(yuzey, true)
	dxDrawRectangle(0, 0, w, h, DENIZ)
	local boy = (KARE + 2 * PAY) * m
	for _, d in pairs(doseme) do
		if d.doku then
			local x, y = yer(-3000 + (d.j + 0.5) * KARE, 3000 - (d.i + 0.5) * KARE)
			if x > -boy and x < w + boy and y > -boy and y < h + boy then dxDrawImage(x - boy / 2, y - boy / 2, boy, boy, d.doku, derece) end
		end
	end
	for _, a in ipairs(alanlar) do
		local x1, y1, x2, y2 = a[1], a[2], a[1] + a[3], a[2] - a[4]
		local renk = a[6] and getTickCount() % 1000 > 500 and tocolor(240, 82, 63, 150) or a[5]
		local ax, ay = yer(x1, y1)
		local bx, by_ = yer(x2, y1)
		local cx, cy = yer(x1, y2)
		local dx, dy = yer(x2, y2)
		if math.max(ax, bx, cx, dx) > 0 and math.min(ax, bx, cx, dx) < w and math.max(ay, by_, cy, dy) > 0 and math.min(ay, by_, cy, dy) < h then
			dxDrawPrimitive("trianglestrip", false, {ax, ay, renk}, {bx, by_, renk}, {cx, cy, renk}, {dx, dy, renk})
		end
	end
	if rota then
		for tur = 1, 2 do
			local en, renk = (tur == 1 and 11 or 7) * oran, tur == 1 and KENAR or MAVI
			local ax, ay = yer(rota[1][1], rota[1][2])
			for i = 2, #rota do
				local nx, ny = yer(rota[i][1], rota[i][2])
				if math.max(ax, nx) > -20 and math.min(ax, nx) < w + 20 and math.max(ay, ny) > -20 and math.min(ay, ny) < h + 20 then
					dxDrawLine(ax, ay, nx, ny, renk, en)
					dxDrawCircle(nx, ny, en / 2, 0, 360, renk, renk, 12)
				end
				ax, ay = nx, ny
			end
		end
	end
	local b = 30 * oran
	local function kenarda(x, y) -- uzaktaki simge çerçevenin kenarında kalır
		local dx, dy = x - ox, y - oy
		local p = b * 0.62
		local k = math.max(1, dx > 0 and dx / (w - p - ox) or dx / (p - ox), dy > 0 and dy / (h - p - oy) or dy / (p - oy))
		return ox + dx / k, oy + dy / k
	end
	for _, i in ipairs(isaretler) do
		local d, ix, iy, iz = haritaResim(i.resim or i.tur, i.resim), i.x, i.y, i.z
		if isElement(i.eleman) then ix, iy = getElementPosition(i.eleman) end
		if d and ix then
			local x, y = yer(ix, iy)
			if i.hep then x, y = kenarda(x, y) end
			local n = (i.boy or 30) * oran
			if x > -n and x < w + n and y > -n and y < h + n then
				dxDrawImage(x - n / 2, y - n / 2, n, n, d, 0, 0, 0, i.renk or -1)
				-- Hedef başka katta: üstünde ya da altında küçük ok
				if iz and math.abs(iz - pz) > 4 then
					local u, g, t = iz > pz and -1 or 1, n * 0.2, y + (iz > pz and -1 or 1) * n * 0.55
					dxDrawPrimitive("trianglelist", false, {x - g, t, -1}, {x + g, t, -1}, {x, t + u * g * 1.2, -1})
				end
			end
		end
	end
	if hedef and haritaResim("hedef") then
		local x, y = kenarda(yer(hedef[1], hedef[2]))
		dxDrawImage(x - b * 0.45, y - b * 0.45, b * 0.9, b * 0.9, simge.hedef)
	end
	if haritaResim("kuzey") then
		local x, y = kenarda(ox - s * 9999, oy - c * 9999)
		dxDrawImage(x - b * 0.4, y - b * 0.4, b * 0.8, b * 0.8, simge.kuzey, derece)
	end
	if haritaResim("ben") then
		local _, _, yon = getElementRotation(arac or ben)
		dxDrawImage(ox - b * 0.55, oy - b * 0.55, b * 1.1, b * 1.1, simge.ben, derece - yon)
	end
	dxSetRenderTarget()

	-- Yuvarlak köşe: köşe satırları içeriden başlar
	local k = kutu.r
	dxDrawImageSection(kutu.x, kutu.y + k, w, h - 2 * k, 0, k, w, h - 2 * k, yuzey)
	for i = 0, math.ceil(k) - 1 do
		local g = k - math.sqrt(math.max(0, k * k - (k - i - 0.5) ^ 2))
		dxDrawImageSection(kutu.x + g, kutu.y + i, w - 2 * g, 1, g, i, w - 2 * g, 1, yuzey)
		dxDrawImageSection(kutu.x + g, kutu.y + h - i - 1, w - 2 * g, 1, g, h - i - 1, w - 2 * g, 1, yuzey)
	end
end, true, "high+5") -- sayfadan önce, yani çerçevenin altına
