-- Karakter yaratma: seçilebilen görünüşler, yürüyüşler ve kimlik kuralları. Sunucu yalnız bu listelerdekini kabul eder.
KARAKTER_GORUNUS = {
	Erkek = {
		{ad = "Sokak", skin = {7, 21, 22, 24, 25, 28, 29, 30, 47, 48, 66, 67, 143, 170, 176, 180, 184, 185, 188, 202, 206}},
		{ad = "Günlük", skin = {1, 2, 14, 15, 20, 35, 36, 37, 44, 46, 59, 60, 72, 98, 101, 128, 182, 183, 186, 217, 221, 222, 229, 234, 235, 236, 240, 250, 258, 259}},
		{ad = "Takım elbise", skin = {17, 57, 147, 187, 223, 227, 228}},
		{ad = "Rock", skin = {23, 73, 95, 99, 100, 181, 241, 242}},
		{ad = "Kasaba", skin = {32, 33, 34, 50, 132, 133, 158, 159, 160, 161, 168, 200}},
		{ad = "Yaşlı", skin = {43, 49, 58, 62, 94, 156, 210}},
		{ad = "Sokakta yaşayan", skin = {78, 79, 134, 135, 136, 137, 212, 213, 230, 239}}
	},
	["Kadın"] = {
		{ad = "Sokak", skin = {13, 41, 55, 69, 190, 195, 207, 226, 193}},
		{ad = "Günlük", skin = {40, 56, 93, 151, 157, 191, 192, 198, 201, 215, 216, 233, 263}},
		{ad = "Şık", skin = {9, 12, 76, 91, 141, 148, 150, 169, 211, 214, 219, 224, 225}},
		{ad = "Kasaba", skin = {31, 131, 199}},
		{ad = "Yaşlı", skin = {10, 38, 39, 53, 54, 88, 89, 129, 130, 196, 197, 218, 231, 232}}
	}
}

-- anim: karakter yaratma ekranında yerinde oynatılan yürüyüş (PED bloğu)
KARAKTER_YURUYUS = {
	{id = 118, ad = "Sıradan", cinsiyet = "Erkek", anim = "WALK_civi"},
	{id = 121, ad = "Mahalle", cinsiyet = "Erkek", anim = "WALK_gang1"},
	{id = 122, ad = "Kendinden emin", cinsiyet = "Erkek", anim = "WALK_gang2"},
	{id = 119, ad = "Yorgun", cinsiyet = "Erkek", anim = "WALK_shuffle"},
	{id = 124, ad = "Ağır", cinsiyet = "Erkek", anim = "WALK_fat"},
	{id = 120, ad = "Yaşlı", cinsiyet = "Erkek", anim = "WALK_old"},
	{id = 129, ad = "Sıradan", cinsiyet = "Kadın", anim = "WOMAN_walknorm"},
	{id = 131, ad = "Aceleci", cinsiyet = "Kadın", anim = "WOMAN_walkbusy"},
	{id = 132, ad = "Salınarak", cinsiyet = "Kadın", anim = "WOMAN_walksexy"},
	{id = 133, ad = "Kendinden emin", cinsiyet = "Kadın", anim = "WOMAN_walkpro"},
	{id = 134, ad = "Yaşlı", cinsiyet = "Kadın", anim = "WOMAN_walkold"}
}

KARAKTER_YERLER = {"Los Santos", "San Fierro", "Las Venturas", "Blueberry", "Angel Pine", "Fort Carson", "Liberty City", "Vice City"}
KARAKTER_YIL = 2026			-- yaş bu yıla göre hesaplanır
KARAKTER_YAS = {18, 80}		-- en küçük ve en büyük yaş

-- Ad ve soyad: 2-20 harf, Türkçe harfler serbest; ad iki kelime olabilir. Baş harfler büyütülmüş halini, geçersizse nil döner.
local HARF = "abcçdefgğhıijklmnoöpqrsştuüvwxyzâîû"
local BUYUK = "ABCÇDEFGĞHIİJKLMNOÖPQRSŞTUÜVWXYZÂÎÛ"
local kucuk, buyuk = {}, {}
for i = 1, utf8.len(HARF) do
	local k, b = utf8.sub(HARF, i, i), utf8.sub(BUYUK, i, i)
	kucuk[b], buyuk[k] = k, b
end
function karakterAdi(metin)
	if type(metin) ~= "string" then return end
	metin = metin:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
	local uzunluk = utf8.len(metin)
	if not uzunluk or uzunluk < 2 or uzunluk > 20 then return end
	local sonuc, bas, bosluk = "", true, 0
	for i = 1, uzunluk do
		local h = utf8.sub(metin, i, i)
		if h == " " then
			bosluk, bas = bosluk + 1, true
			if bosluk > 1 then return end
			sonuc = sonuc .. h
		else
			h = kucuk[h] or h
			if not buyuk[h] then return end
			sonuc, bas = sonuc .. (bas and buyuk[h] or h), false
		end
	end
	return sonuc
end

function karakterGorunusVarMi(cinsiyet, skin)
	for _, grup in ipairs(KARAKTER_GORUNUS[cinsiyet] or {}) do
		if table.find(grup.skin, skin) then return true end
	end
	return false
end
