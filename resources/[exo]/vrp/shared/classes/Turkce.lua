-- ****************************************************************************
-- *  Sunucunun dili Türkçe. eXo'nun kaynak metinleri Almanca kaldı; metin ekrana
-- *  veya sohbete giderken TR tablosundan (shared/translation/tr.lua) çevrilir.
-- *  Yeni metinler doğrudan Türkçe yazılır, tabloya eklenmez.
-- ****************************************************************************
local TR = TR
local hamFormat = string.format

-- Tablodan çıkan kalıplar da tanınsın ki _() içinden gelen %s değerleri de çevrilsin
local turkceKalip = {}
for _, metin in pairs(TR) do
	if metin:find("%s", 1, true) then turkceKalip[metin] = true end
end

function turkce(metin)
	return TR[metin] or metin
end

function string.format(kalip, ...)
	local ceviri = TR[kalip] or (turkceKalip[kalip] and kalip)
	if not ceviri then
		return hamFormat(kalip, ...)
	end
	local sayi, degerler = select("#", ...), {...}
	for i = 1, sayi do
		if type(degerler[i]) == "string" then
			degerler[i] = TR[degerler[i]] or degerler[i]
		end
	end
	return hamFormat(ceviri, unpack(degerler, 1, sayi))
end

local hamSohbet = outputChatBox
function outputChatBox(metin, ...)
	return hamSohbet(TR[metin] or metin, ...)
end

if triggerServerEvent then -- istemci
	local hamCiz, hamGenislik, hamBoyut = dxDrawText, dxGetTextWidth, dxGetTextSize

	function dxDrawText(metin, ...)
		return hamCiz(TR[metin] or metin, ...)
	end

	function dxGetTextWidth(metin, ...)
		return hamGenislik(TR[metin] or metin, ...)
	end

	function dxGetTextSize(metin, ...)
		return hamBoyut(TR[metin] or metin, ...)
	end
end

-- Türkçe alfabeye göre sıralama: table.sort(liste, function(a, b) return turkceOnce(a.ad, b.ad) end)
local SIRA = {["Ç"] = "c~", ["ç"] = "c~", ["Ğ"] = "g~", ["ğ"] = "g~", ["I"] = "h~", ["ı"] = "h~", ["İ"] = "i", ["Ö"] = "o~", ["ö"] = "o~", ["Ş"] = "s~", ["ş"] = "s~", ["Ü"] = "u~", ["ü"] = "u~"}
local function anahtar(metin) return (tostring(metin):gsub("[%z\1-\127\194-\244][\128-\191]*", SIRA):lower()) end
function turkceOnce(a, b) return anahtar(a) < anahtar(b) end
