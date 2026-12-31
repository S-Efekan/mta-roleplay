-- eXo pencerelerinin ortak görünüşü. Renkler Color.lua içinde (Panel, Satir, Dugme…), arayuz ekranlarıyla aynıdır.
local KOSE = "files/images/GUI/Kose.png" -- 64x64 beyaz daire, dört çeyreği köşe olarak kullanılır

-- Köşesi yuvarlak dolu kutu. yan: nil dört köşe, "sol" ya da "sag" yalnız o yanın köşeleri
function dxKutu(x, y, w, h, renk, r, yan)
	x, y, w, h = math.floor(x), math.floor(y), math.floor(w + 0.5), math.floor(h + 0.5)
	r = math.floor(math.min(r or 6, w / 2, h / 2))
	if r < 2 then return dxDrawRectangle(x, y, w, h, renk) end
	local sol, sag = yan ~= "sag" and r or 0, yan ~= "sol" and r or 0
	if w - sol - sag > 0 then dxDrawRectangle(x + sol, y, w - sol - sag, h, renk) end
	if sol > 0 then
		dxDrawRectangle(x, y + r, r, h - 2 * r, renk)
		dxDrawImageSection(x, y, r, r, 0, 0, 32, 32, KOSE, 0, 0, 0, renk)
		dxDrawImageSection(x, y + h - r, r, r, 0, 32, 32, 32, KOSE, 0, 0, 0, renk)
	end
	if sag > 0 then
		dxDrawRectangle(x + w - r, y + r, r, h - 2 * r, renk)
		dxDrawImageSection(x + w - r, y, r, r, 32, 0, 32, 32, KOSE, 0, 0, 0, renk)
		dxDrawImageSection(x + w - r, y + h - r, r, r, 32, 32, 32, 32, KOSE, 0, 0, 0, renk)
	end
end

-- Rengin saydamlığına bakmadan aynı renk mi
function Color.ayni(a, b)
	return bitExtract(a, 0, 24) == bitExtract(b, 0, 24)
end
