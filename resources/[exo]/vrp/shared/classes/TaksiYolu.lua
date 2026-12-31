-- Durak taksisinin yol hesabı: sunucu ile istemci aynı anda aynı yeri bulsun diye ikisi de bunu kullanır.
TaksiYolu = {HIZ = 20, IVME = 5} -- m/sn, m/sn²

-- yol: {x, y, z, x, y, z, ...}; her noktaya kadar olan uzunlukları verir
function TaksiYolu.kur(yol)
	local y = {n = #yol / 3, nokta = yol, boy = {0}}
	for i = 2, y.n do
		local a, b = (i - 2) * 3, (i - 1) * 3
		y.boy[i] = y.boy[i - 1] + getDistanceBetweenPoints2D(yol[a + 1], yol[a + 2], yol[b + 1], yol[b + 2])
	end
	y.uzunluk = y.boy[y.n]
	-- Kısa yolda azami hıza çıkılmaz
	y.hiz = math.min(TaksiYolu.HIZ, math.sqrt(y.uzunluk * TaksiYolu.IVME))
	y.kalkis = y.hiz / TaksiYolu.IVME
	y.sure = y.hiz > 0 and y.uzunluk / y.hiz + y.kalkis or 0 -- saniye
	return y
end

-- t saniye sonra kaç metre gidilmiş
function TaksiYolu.mesafe(y, t)
	if t <= 0 then return 0 elseif t >= y.sure then return y.uzunluk end
	if t < y.kalkis then return TaksiYolu.IVME * t * t / 2 end
	local kalan = y.sure - t
	if kalan < y.kalkis then return y.uzunluk - TaksiYolu.IVME * kalan * kalan / 2 end
	return y.hiz * (t - y.kalkis / 2)
end

function TaksiYolu.nokta(y, m)
	m = math.max(0, math.min(y.uzunluk, m))
	local a, b = 1, y.n
	while b - a > 1 do
		local o = math.floor((a + b) / 2)
		if y.boy[o] <= m then a = o else b = o end
	end
	local p, i, j = y.nokta, (a - 1) * 3, (b - 1) * 3
	local o = (m - y.boy[a]) / math.max(0.01, y.boy[b] - y.boy[a])
	return p[i + 1] + (p[j + 1] - p[i + 1]) * o, p[i + 2] + (p[j + 2] - p[i + 2]) * o, p[i + 3] + (p[j + 3] - p[i + 3]) * o
end

-- Köşeler yuvarlanır, araç yolun sağından gider. Dönen: x, y, yolun yüksekliği, yön (derece)
function TaksiYolu.yer(y, m)
	local function yumusak(d)
		local x1, y1, z1 = TaksiYolu.nokta(y, d - 4)
		local x2, y2, z2 = TaksiYolu.nokta(y, d)
		local x3, y3, z3 = TaksiYolu.nokta(y, d + 4)
		return (x1 + x2 + x3) / 3, (y1 + y2 + y3) / 3, (z1 + z2 + z3) / 3
	end
	local x, yy, z = yumusak(m)
	local ax, ay = yumusak(m - 2)
	local bx, by = yumusak(m + 2)
	local dx, dy = bx - ax, by - ay
	local u = math.sqrt(dx * dx + dy * dy)
	if u < 0.01 then return x, yy, z, 0 end
	return x + dy / u * 2.2, yy - dx / u * 2.2, z, math.deg(math.atan2(-dx, dy)) % 360
end
