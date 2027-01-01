-- Büyük harita ve yer seçme haritası (M). Harita, simgeler ve yol burada, ekran kartında çizilir; sayfada (ui/js/sehir.js) yalnız yer listesi durur.
-- Sayfa haritayı kendisi çizerken her fare hareketinde bütün ekran yeniden boyanıyor ve oyun kasıyordu.
-- harita/buyuk_*.dds oyuna girince bir kez yüklenir ve bellekte kalır; yaklaşınca küçük haritanın 500 metrelik döşemeleri gelir.

local W, H = guiGetScreenSize()
local R = math.min(W / 192, H / 108) -- sayfadaki 1 rem
local DENIZ, KENAR, MAVI = tocolor(24, 46, 60), tocolor(11, 13, 15), tocolor(58, 142, 255)
local YAKIN = 0.8 -- piksel/metre; bundan yakında keskin döşemeler çizilir
local BOLGE = {{"Los Santos", 1750, -1500}, {"San Fierro", -2260, 420}, {"Las Venturas", 2010, 1700}, {"Red County", 700, -250}, {"Flint County", -700, -1300}, {"Whetstone", -1900, -1950}, {"Bone County", 0, 1500}, {"Tierra Robada", -1750, 1750}}
local SEMT = {}
for ad, x, y, b in ("Mount Chiliad|-2505|-1593|109;Easter Bay Airport|-1357|-170|86;Back o Beyond|-744|-2248|81;Shady Creeks|-1579|-2174|78;Los Santos International|1770|-2469|74;San Fierro Bay|-2306|1838|65;Las Venturas Airport|1519|1533|64;The Panopticon|-633|12|63;Ocean Docks|2515|-2372|63;Foster Valley|-1992|-776|60;Mulholland|1540|-610|60;Verdant Bluffs|1267|-2113|58;Richman|426|-1033|57;Downtown|-1788|661|56;Missionary Hill|-2586|-620|56;Santa Maria Beach|360|-1928|53;Easter Basin|-1560|311|52;Ocean Flats|-2821|11|51;Redsands West|1527|2133|51;Prickle Pine|1640|2686|50;North Rock|2528|-518|49;Restricted Area|165|1889|49;Esplanade North|-1930|1432|48;Doherty|-1994|-40|48;Palisades|-2868|898|47;Blueberry Acres|-108|36|47;Verona Beach|922|-1854|47;Whitewood Estates|1027|2086|47;Bayside|-2547|2448|46;East Beach|2812|-1521|46;Market|1132|-1357|46;Rodeo|390|-1495|46;Fern Ridge|907|-10|45;Fort Carson|-126|1023|44;Willowfield|2292|-1990|44;El Castillo del Diablo|-194|2341|44;Las Colinas|2465|-1035|43;Los Santos Inlet|-138|-1974|43;Calton Heights|-2128|1051|42;Hunter Quarry|598|870|41;East Los Santos|2430|-1399|41;Julius Thruway North|2001|2537|41;The Farm|-1058|-1052|40;Palomino Creek|2368|40|40;Commerce|1512|-1782|40;Idlewood|2013|-1655|40;Flint Range|-390|-1462|39;Blueberry|210|-145|39;Julius Thruway East|2697|1874|38;Esplanade East|-1442|968|37;Angel Pine|-2144|-2398|37;Octane Springs|501|1442|37;Verdant Meadows|236|2507|37;Montgomery|1302|312|37;Downtown Los Santos|1575|-1254|37;Mulholland Intersection|1638|-959|37;Come-A-Lot|2355|1073|37;LVA Freight Depot|1545|1030|36;Creek|2835|2303|35;Blackfield|1080|1464|35;Roca Escalante|2420|2363|35;Garcia|-2293|20|34;Rockshore West|2258|705|34;King's|-2170|413|33;Fallen Tree|-622|-539|33;The Sherman Dam|-724|2042|33;Arco del Oeste|-746|2396|33;Queens|-2466|333|33;Juniper Hollow|-2404|1163|32;Juniper Hill|-2404|773|32;Glen Park|1922|-1213|32;Vinewood|806|-1188|32;The Camel's Toe|2364|1293|32;Old Venturas Strip|2424|2107|32;Redsands East|1942|2214|32;Avispa Country Club|-2550|-312|32;Paradiso|-2637|1030|31;Rockshore East|2720|810|31;Pilgrim|2561|1583|31;Starfish Casino|2461|1917|31;Garver Bridge|-1293|928|31;Leafy Hollow|-990|-1729|30;El Corona|1830|-2013|30;Marina|767|-1595|30;Ganton|2427|-1740|30;Temple|1173|-1024|30;The Strip|2080|1554|30;Gant Bridge|-2678|1832|29;El Quebrados|-1508|2638|28;Dillimore|720|-539|28;Jefferson|2157|-1313|28;The Visage|1944|1869|28;Caligula's Palace|2270|1659|28;'The Big Ear'|-274|1542|28;Financial|-1786|960|27;Blackfield Intersection|1283|942|27;Pilson Intersection|1238|2375|27;Spinybed|2310|2762|27;Kincaid Bridge|-1171|807|27;Santa Flora|-2637|626|26;The Emerald Isle|2124|2355|26;Sobell Rail Yards|2836|1742|26;Linden Station|2836|1366|26;Lil' Probe Inn|32|1420|26;Flint Intersection|-85|-1436|26;Playa del Seville|2831|-1989|26;Greenglass College|1075|1071|25;Randolph Industrial Estate|1690|710|25;Flint Water|-210|-608|25;Hankypanky Point|2668|224|24;Royal Casino|2262|1463|24;K.A.C.C. Military Fuels|2624|2744|24;Harry Gold Parkway|1797|1602|24;Bayside Tunnel|-2120|2636|24;Yellow Bell Golf Course|1326|2793|24;Las Payasadas|-244|2698|23;Julius Thruway South|2091|843|23;Blackfield Chapel|1444|707|23;San Andreas Sound|2604|474|23;Fisher's Lagoon|2024|-110|23;Sherman Reservoir|-694|1794|23;Valle Ocultado|-826|2729|23;City Hall|-2730|368|22;Hashbury|-2502|-84|22;Las Barrancas|-822|1516|22;Hilltop Farm|1072|-334|22;Pirates in Men's Pants|1922|1586|22;Julius Thruway West|1223|1765|22;Battery Point|-2637|1379|21;Los Flores|2660|-1275|21;The Four Dragons Casino|1922|973|21;Linden Side|2836|1070|21;Robada Intersection|-990|1264|21;Bayside Marina|-2253|2375|20;The Pink Swan|1922|1183|20;The High Roller|1922|1376|20;Last Dime Motel|1910|710|20;Green Palms|257|1412|19;Easter Bay Chemicals|-1044|-682|19;Chinatown|-2176|661|18;Fallow Bridge|518|460|18;Conference Center|1188|-1781|18;Montgomery Intersection|1642|291|18;The Clown's Pocket|2300|1833|17;Easter Tunnel|-1578|-782|16;Regular Tom|-340|1802|15;Little Mexico|1767|-1733|15;The Mako Span|1724|484|14;Martin Bridge|-172|384|14;Pershing Square|1512|-1650|14;Hampton Barns|682|315|13;Las Brujas|-286|2170|12;Cranberry Station|-1964|140|12;Aldea Malvada|-1324|2556|11;Yellow Bell Station|1434|2644|10;Market Station|826|-1360|9;Beacon Hill|-359|-1026|9;Frederick Bridge|2766|445|7;Unity Station|1752|-1952|7;Shady Cabin|-1616|-2247|3" .. ";"):gmatch("([^|;]+)|([^|]+)|([^|]+)|([^;]+);") do SEMT[#SEMT + 1] = {ad, tonumber(x), tonumber(y), b * 10} end

local S, sol = nil, 0 -- açık haritanın verisi; listenin kapladığı en
local X, Y, Z = 0, 0, 0 -- ortadaki yer ve ölçek
local tut, secili, ustteki = nil, nil, nil
local buyuk, yaziTipi = {}, {}

-- ---- Önbellek ----
local function buyukYukle(k)
	if not buyuk[k] then buyuk[k] = dxCreateTexture(("harita/buyuk_%d_%d.dds"):format(math.floor(k / 2), k % 2), "dxt1", true, "clamp") or nil end
	return buyuk[k]
end
addEventHandler("onClientResourceStart", resourceRoot, function()
	for k = 0, 3 do setTimer(buyukYukle, 3000 + k * 700, 1, k) end
end)
local function tip(ad, rem)
	if not yaziTipi[ad] then yaziTipi[ad] = dxCreateFont("ui/fontlar/barlow-600.ttf", math.max(6, math.floor(rem * R * 0.75)), false, "antialiased") or "default-bold" end
	return yaziTipi[ad]
end

-- Oyuncu arayüzü büyütünce sayfa yeni rem'i bildirir: yazılar ve listenin eni ona uyar
function sehirOlcek(rem)
	if not tonumber(rem) or math.abs(rem - R) < 0.01 then return end
	R = rem
	for _, f in pairs(yaziTipi) do if isElement(f) then destroyElement(f) end end
	yaziTipi = {}
	ustteki = nil
	if S then sol = S.secim and 0 or 48 * R end
end

-- ---- Görünüm ----
local function orta() return (W + sol) / 2 end
local function ex(x) return orta() + (x - X) * Z end
local function ey(y) return H / 2 - (y - Y) * Z end
local function dx(px) return (px - orta()) / Z + X end
local function dy(py) return Y - (py - H / 2) / Z end
local function arada(v, a, b) return math.max(a, math.min(b, v)) end
local function sinirla()
	Z = arada(Z, H / 6000, 0.19 * R)
	local px, py = math.max(0, 3000 - (W - sol) / 2 / Z), math.max(0, 3000 - H / 2 / Z)
	X, Y = arada(X, -px, px), arada(Y, -py, py)
end
local function yaklas(kat, px, py)
	local x, y = dx(px), dy(py)
	Z = Z * kat
	sinirla()
	X, Y = X + x - dx(px), Y + y - dy(py)
	sinirla()
end
local function fare()
	local x, y = getCursorPosition()
	if x then return x * W, y * H end
end

-- ---- kopru.lua çağırır ----
local function yukle(veri)
	for _, a in ipairs({"ben", "hedef", "gruplar", "alanlar", "secim"}) do
		if veri[a] ~= nil then S[a] = veri[a] end
	end
	if veri.gruplar then
		S.simgeler = {}
		for _, g in ipairs(veri.gruplar) do
			for _, s in ipairs(g.satirlar) do
				local r, gr, b = (s.renk or "#ffffff"):match("#(%x%x)(%x%x)(%x%x)")
				S.simgeler[#S.simgeler + 1] = {id = s.id, ad = s.ad, gizli = s.gizli, yerler = s.yerler, yol = s.resim:gsub("^http://mta/", ":"), renk = r and tocolor(tonumber(r, 16), tonumber(gr, 16), tonumber(b, 16)) or -1}
			end
		end
	end
	if veri.alanlar then
		for _, a in ipairs(veri.alanlar) do
			local r, g, b = tostring(a[5]):match("#(%x%x)(%x%x)(%x%x)")
			a.renk = r and tocolor(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16), 115) or tocolor(255, 255, 255, 60)
		end
	end
end
function sehirAc(veri)
	if type(veri) ~= "table" or not veri.ben then return end
	local ilk = not S
	S = {simgeler = {}, alanlar = {}}
	yukle(veri)
	sol = S.secim and 0 or 48 * R
	tut, secili = nil, nil
	if ilk then
		X, Y, Z = S.ben.x, S.ben.y, 0.055 * R
		sinirla()
	end
end
function sehirGuncelle(veri) if S and type(veri) == "table" then yukle(veri) end end
function sehirKapat() S, tut = nil, nil end
function sehirAcik() return S and true or false end

-- Sayfadaki liste ve boş alan: git {x, y}, sec id, kat (yaklaş), bas, sag, ben, gizle {id, gizli}
local function bildir(eylem, veri) triggerEvent("onArayuz", resourceRoot, "sehir", eylem, veri) end
function sehirEylem(v)
	if not S then return end
	local fx, fy = fare()
	if v.sec ~= nil then secili = v.sec end
	if v.x then X, Y = v.x, v.y sinirla() end
	if v.kat then
		if not fx or fx < sol then fx, fy = orta(), H / 2 end
		yaklas(v.kat, fx, fy)
	end
	if v.ben then X, Y, Z = S.ben.x, S.ben.y, math.max(Z, 0.09 * R) sinirla() end
	if v.gizle then
		for _, s in ipairs(S.simgeler) do if s.id == v.gizle then s.gizli = v.gizli end end
	end
	if v.bas and fx then tut = {fx, fy, X, Y} end
	if v.sag and fx and not S.secim then bildir("yolsil", {x = dx(fx), y = dy(fy)}) end
end
addEventHandler("onClientClick", root, function(dugme, hal)
	if not S or not tut or dugme ~= "left" or hal ~= "up" then return end
	local t, fx, fy = tut, fare()
	tut = nil
	if t.oynadi or not fx then return end
	local u = ustteki
	local x, y = u and u.q[1] or dx(t[1]), u and u.q[2] or dy(t[2])
	if S.secim then bildir("sec", {x = x, y = y}) else bildir("yol", {x = x, y = y, ad = u and u.s.ad or ""}) end
end)

-- ---- Çizim ----
local function yazi(m, x, y, renk, f)
	local k = math.max(1, math.floor(0.14 * R + 0.5))
	for a = -1, 1, 2 do
		for b = -1, 1, 2 do dxDrawText(m, x + a * k, y + b * k, x + a * k, y + b * k, KENAR, 1, f, "center", "center") end
	end
	dxDrawText(m, x, y, x, y, renk, 1, f, "center", "center")
end

local function metre(m) return m < 950 and ("%d m"):format(math.floor(m / 10 + 0.5) * 10) or (("%.1f km"):format(m / 1000):gsub("%.", ",")) end

local function yerAdlari()
	local dolu = {}
	local function sigar(x, y, w, h)
		if x + w < sol or x - w > W or y + h < 0 or y - h > H then return false end
		for _, d in ipairs(dolu) do
			if math.abs(d[1] - x) < d[3] + w and math.abs(d[2] - y) < d[4] + h then return false end
		end
		dolu[#dolu + 1] = {x, y, w, h}
		return true
	end
	if Z < 0.03 * R then
		for _, q in ipairs(BOLGE) do
			local x, y = ex(q[2]), ey(q[3])
			if sigar(x, y, #q[1] * 0.8 * R, 1.6 * R) then yazi(q[1], x, y, -1, tip("bolge", 2.6)) end
		end
	else
		local renk = tocolor(255, 255, 255, 215)
		for _, q in ipairs(SEMT) do
			if q[4] * Z > #q[1] * 0.85 * R then
				local x, y = ex(q[2]), ey(q[3])
				if sigar(x, y, #q[1] * 0.56 * R, 1.4 * R) then yazi(q[1], x, y, renk, tip("semt", 2)) end
			end
		end
	end
end

local function yolCiz()
	local t = haritaRota()
	local rota = t and t.rota
	if not rota or #rota < 2 then return end
	local n, l = 1, {{ex(rota[1][1]), ey(rota[1][2])}}
	for i = 2, #rota do -- ekranda üst üste düşen noktalar atlanır
		local x, y = ex(rota[i][1]), ey(rota[i][2])
		if i == #rota or math.abs(x - l[n][1]) + math.abs(y - l[n][2]) > 4 then n = n + 1 l[n] = {x, y} end
	end
	for tur = 1, 2 do
		local en, renk = (tur == 1 and 1.1 or 0.65) * R, tur == 1 and KENAR or MAVI
		for i = 2, n do
			local a, b = l[i - 1], l[i]
			if math.max(a[1], b[1]) > sol and math.min(a[1], b[1]) < W and math.max(a[2], b[2]) > 0 and math.min(a[2], b[2]) < H then
				dxDrawLine(a[1], a[2], b[1], b[2], renk, en)
				if en > 4 then dxDrawCircle(b[1], b[2], en / 2, 0, 360, renk, renk, 8) end
			end
		end
	end
end

addEventHandler("onClientRender", root, function()
	if not S then return end
	local fx, fy = fare()
	if tut and fx then
		local a, b = fx - tut[1], fy - tut[2]
		if not tut.oynadi and a * a + b * b > (0.6 * R) ^ 2 then tut.oynadi = true end
		if tut.oynadi then X, Y = tut[3] - a / Z, tut[4] + b / Z sinirla() end
	end

	dxDrawRectangle(0, 0, W, H, DENIZ)
	local b = 3000 * Z
	for k = 0, 3 do
		local d, x, y = buyukYukle(k), ex(-3000 + k % 2 * 3000), ey(3000 - math.floor(k / 2) * 3000)
		if d and x < W and x + b > sol and y < H and y + b > 0 then dxDrawImage(x, y, b + 1, b + 1, d) end
	end
	if Z > YAKIN then
		local n = 512 * Z
		for _, d in pairs(haritaDosemeleri(dx(sol), dx(W), dy(H), dy(0))) do
			local x, y = ex(-3006 + d.j * 500), ey(3006 - d.i * 500)
			if d.doku and x < W and x + n > sol and y < H and y + n > 0 then dxDrawImage(x, y, n, n, d.doku) end
		end
	end

	for _, a in ipairs(S.alanlar) do
		dxDrawRectangle(ex(a[1]), ey(a[2]), a[3] * Z, a[4] * Z, a[6] and getTickCount() % 1000 > 500 and tocolor(240, 82, 63, 150) or a.renk)
	end
	yerAdlari()
	yolCiz()

	local n, once = arada(1.9 + Z * 19 / R, 2.3, 3.6) * R, ustteki
	ustteki = nil
	local function simge(s, buyut)
		local d = haritaResim(s.yol, s.yol)
		local m = buyut and n * 1.5 or n
		for _, q in ipairs(s.yerler) do
			local x, y = ex(q[1]), ey(q[2])
			if x > sol - n and x < W + n and y > -n and y < H + n then
				if d then dxDrawImage(x - m / 2, y - m / 2, m, m, d, 0, 0, 0, s.renk) end
				if fx and fx > sol and not (tut and tut.oynadi) then
					local u = (fx - x) ^ 2 + (fy - y) ^ 2
					if u < (n * 0.6) ^ 2 and (not ustteki or u <= ustteki.u) then ustteki = {u = u, s = s, q = q, x = x, y = y} end
				end
			end
		end
	end
	local ozel
	for _, s in ipairs(S.simgeler) do
		if secili and s.id == secili and not S.secim then ozel = s elseif not s.gizli then simge(s) end
	end
	if ozel then simge(ozel, true) end

	if S.hedef then
		local d = haritaResim("hedef")
		if d then dxDrawImage(ex(S.hedef.x) - 1.5 * R, ey(S.hedef.y) - 1.5 * R, 3 * R, 3 * R, d) end
	end
	local ben = haritaResim("ben")
	if ben then dxDrawImage(ex(S.ben.x) - 1.9 * R, ey(S.ben.y) - 1.9 * R, 3.8 * R, 3.8 * R, ben, -(S.ben.yon or 0)) end

	local u = ustteki
	if u then
		if not once or once.q ~= u.q then
			local m = metre(((u.q[1] - S.ben.x) ^ 2 + (u.q[2] - S.ben.y) ^ 2) ^ 0.5)
			u.alt = u.q[3] and u.q[3] ~= "" and u.q[3] .. ", " .. m or m
			u.en = math.max(dxGetTextWidth(u.s.ad, 1, tip("semt", 2)), dxGetTextWidth(u.alt, 1, tip("alt", 1.7))) + 2.4 * R
		else
			u.alt, u.en = once.alt, once.en
		end
		local x, y = arada(u.x, sol + u.en / 2 + R, W - u.en / 2 - R), u.y - n * 0.7 - 5.8 * R
		if y < R then y = u.y + n * 0.8 end
		dxDrawRectangle(x - u.en / 2, y, u.en, 5.8 * R, tocolor(22, 25, 28))
		dxDrawText(u.s.ad, x, y + 1.9 * R, x, y + 1.9 * R, tocolor(243, 243, 240), 1, tip("semt", 2), "center", "center")
		dxDrawText(u.alt, x, y + 4.2 * R, x, y + 4.2 * R, tocolor(164, 170, 176), 1, tip("alt", 1.7), "center", "center")
	end
end, true, "high+5") -- sayfadan önce, yani listenin altına
