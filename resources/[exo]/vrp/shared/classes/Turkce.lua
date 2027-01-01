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

-- ---- Tabloda birebir olmayan metinler ----
-- eXo birçok yazıyı parçalardan kurar ("Besitzer: " .. ad, "3. " .. soru, satır satır). Bütünü tabloda yoksa parçasına bakılır.
-- Sonuçlar saklanır: ekrana her karede aynı metin çizilir.
local TEMIZ = {} -- sonundaki boşluk ve iki nokta olmadan aynı tablo
for almanca, metin in pairs(TR) do
	local k = almanca:match("^%s*(.-)%s*:?%s*$")
	if k ~= "" and k ~= almanca and not TR[k] and not almanca:find("%%[sdi]") then TEMIZ[k] = metin:match("^%s*(.-)%s*:?%s*$") end
end

local sakli, sakliSayi = {}, 0
local bul

local function parca(metin)
	if metin:find("\n", 1, true) then
		local duz = metin:gsub("\r", "") -- veritabanındaki satır sonları \r\n olabilir
		if TR[duz] then return TR[duz] end
		local degisti, satirlar = false, {}
		for satir in (metin .. "\n"):gmatch("(.-)\r?\n") do
			local c = satir ~= "" and bul(satir)
			degisti = degisti or c
			satirlar[#satirlar + 1] = c or satir
		end
		return degisti and table.concat(satirlar, "\n")
	end
	local bas, govde, son = metin:match("^([%s%d%.%)#]*)(.-)(%s*)$")
	if govde == "" then return end
	-- Renk kodu
	local renk, kalan = metin:match("^(#%x%x%x%x%x%x)(.+)$")
	if renk then
		local c = bul(kalan)
		return c and renk .. c
	end
	local c = TR[govde] or TEMIZ[govde]
	if c and (bas ~= "" or son ~= "" or TEMIZ[govde]) then return bas .. c .. son end
	-- "Runde 3"
	local once, sonra = govde:match("^(.-)(%s+[%d%s/%.,%$%%]+)$")
	if once and (TR[once] or TEMIZ[once]) then return bas .. (TR[once] or TEMIZ[once]) .. sonra .. son end
	-- "Etiket:" ve "Etiket: değer"
	local etiket, ara, deger = govde:match("^([^:]+)(%s*:%s*)(.*)$")
	if etiket then
		local e = TR[etiket .. ":"] and TR[etiket .. ":"]:gsub(":%s*$", "") or TR[etiket] or TEMIZ[etiket]
		if e then return bas .. e .. ara .. (deger ~= "" and (TR[deger] or deger) or "") .. son end
	end
	-- "Etiket (12)"
	local ad, sayi = govde:match("^(.-)(%s*%([%d%s/%.,%$%%]+%))$")
	if ad and (TR[ad] or TEMIZ[ad]) then return bas .. (TR[ad] or TEMIZ[ad]) .. sayi .. son end
end

-- Çeviri yoksa nil
function bul(metin)
	if type(metin) ~= "string" then return end
	local c = TR[metin]
	if c then return c end
	c = sakli[metin]
	if c == nil then
		c = parca(metin) or false
		if sakliSayi > 4000 then sakli, sakliSayi = {}, 0 end
		sakli[metin], sakliSayi = c, sakliSayi + 1
	end
	return c or nil
end

function turkce(metin)
	return bul(metin) or metin
end

-- Ekrana giden bir tablonun görünen alanlarını çevirir, asıl tabloya dokunmaz
local GORUNEN = {ad = true, alt = true, metin = true, baslik = true, sag = true, ["not"] = true, etiket = true, aciklama = true, bilgi = true, evet = true, hayir = true, kullan = true, ikinci = true, yer = true, e = true}
function turkceTablo(t, derin)
	if type(t) ~= "table" or (derin or 0) > 8 then return t end
	local y = {}
	for k, v in pairs(t) do
		if type(v) == "table" then y[k] = turkceTablo(v, (derin or 0) + 1)
		elseif type(v) == "string" and GORUNEN[k] then y[k] = bul(v) or v
		else y[k] = v end
	end
	return y
end

-- Tabloda olmayan kalıplar ("%s: %s", Türkçe yazılanlar) da oyuncuya gider; içine konan eşya, birlik ve yer adları çevrilir.
-- SQL, adres ve dosya yolu kalıplarına dokunulmaz.
local kalipTuru = {}
local function metinKalibi(kalip)
	local t = kalipTuru[kalip]
	if t == nil then
		t = type(kalip) == "string" and kalip:find("%s", 1, true) ~= nil and kalip:find("[ \n]") ~= nil and not kalip:find("[`?=;{}]") and not kalip:find("://", 1, true)
			and not kalip:find("SELECT ", 1, true) and not kalip:find("UPDATE ", 1, true) and not kalip:find("INSERT ", 1, true) and not kalip:find("DELETE ", 1, true)
		kalipTuru[kalip] = t
	end
	return t
end

function string.format(kalip, ...)
	local ceviri = TR[kalip] or ((turkceKalip[kalip] or metinKalibi(kalip)) and kalip)
	if not ceviri then
		return hamFormat(kalip, ...)
	end
	local sayi, degerler = select("#", ...), {...}
	for i = 1, sayi do
		if type(degerler[i]) == "string" then
			degerler[i] = bul(degerler[i]) or degerler[i]
		end
	end
	return hamFormat(ceviri, unpack(degerler, 1, sayi))
end

local hamSohbet = outputChatBox
function outputChatBox(metin, ...)
	return hamSohbet(bul(metin) or metin, ...)
end

if triggerServerEvent then -- istemci
	local hamCiz, hamGenislik, hamBoyut = dxDrawText, dxGetTextWidth, dxGetTextSize

	function dxDrawText(metin, ...)
		return hamCiz(bul(metin) or metin, ...)
	end

	function dxGetTextWidth(metin, ...)
		return hamGenislik(bul(metin) or metin, ...)
	end

	function dxGetTextSize(metin, ...)
		return hamBoyut(bul(metin) or metin, ...)
	end
end

-- Türkçe alfabeye göre sıralama: table.sort(liste, function(a, b) return turkceOnce(a.ad, b.ad) end)
local SIRA = {["Ç"] = "c~", ["ç"] = "c~", ["Ğ"] = "g~", ["ğ"] = "g~", ["I"] = "h~", ["ı"] = "h~", ["İ"] = "i", ["Ö"] = "o~", ["ö"] = "o~", ["Ş"] = "s~", ["ş"] = "s~", ["Ü"] = "u~", ["ü"] = "u~"}
local function anahtar(metin) return (tostring(metin):gsub("[%z\1-\127\194-\244][\128-\191]*", SIRA):lower()) end
function turkceOnce(a, b) return anahtar(a) < anahtar(b) end
