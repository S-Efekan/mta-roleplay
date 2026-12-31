-- vrp'nin istemci kodunu örnek bir oyuncuyla çalıştırır, arayuz resource'una giden her çağrıyı kaydeder.
--   python tests/arayuz/pencere_onizle.py tests/arayuz/ekranlar.lua /tmp/ekranlar.json
--   node tests/arayuz/ekranlar.js /tmp/ekranlar.json /tmp/ekranlar      kayıtları gerçek sayfada oynatır, resimlerini çeker
local sunucuya = {}
local acik
function getResourceFromName(ad) return ad == "arayuz" and "arayuz" or false end
function getResourceState() return "running" end
function call(_, ad, ...)
	if ad == "acikEkran" then return acik or false end
	if ad == "haritaRota" then return false end
	PY.kayit(ad, ...)
	if ad == "ac" then
		local e, v = ...
		acik = ({liste = 1, form = 1, onay = 1, oyun = 1})[e] and v.ad or e
	elseif ad == "kapat" then
		local bu = acik
		acik = nil
		if bu then Tetik("onArayuz", bu, "kapandi", {}) end
	end
	return true
end
toJSON, fromJSON = PY.json, PY.jsonoku
function triggerServerEvent(ad, ...) sunucuya[#sunucuya + 1] = ad return true end
function getVehicleNameFromModel(m) return "Sultan" end
function utf8.upper(s) return (s:upper():gsub("ı", "I"):gsub("ş", "Ş"):gsub("ç", "Ç"):gsub("ğ", "Ğ"):gsub("ü", "Ü"):gsub("ö", "Ö")) end
function getElementModel() return 101 end
function getPedWeapon(_, yuva) return ({[0] = 0, [1] = 0, [2] = 24, [4] = 29})[yuva or 2] or 0 end
function getPedTotalAmmo(_, yuva) return yuva == 2 and 42 or 180 end
function getPedWeaponSlot() return 2 end
function getPedRotation() return 0 end
function getElementData(_, k) return ({playingTimeGroup = 10})[k] or false end
function getPedAmmoInClip() return 7 end

local sync = {CharName = "Kemal Aksoy", JobXP = PY.json({balikci = 5200, taksi = 900, pizza = 140}), CharIdentity = PY.json({ad = "Kemal", soyad = "Aksoy", yil = 1994, yer = "Los Santos", cinsiyet = "Erkek"}), BlackMoney = 1200, PhoneNumber = 555342}
local sabit = {isLoggedIn = true, getRank = 0, getDimension = 0, getInterior = 0, getPlayTime = 1240, getMoney = 12480, getBankMoney = 38650, getXP = 300, getPoints = 720, getJobLevel = 4, getWeaponLevel = 3, getVehicleLevel = 3, getSkinLevel = 3,
	getFishingLevel = 4, getWanteds = 2, getGroupId = 7, getGroupName = "Aksoy Nakliyat", getGroupType = "Firma", getFactionId = 0, getId = 1042, getFaction = false, getCompany = false, getJob = false, isWorldLoaded = true, getData = false, getSessionId = "1", getName = "Efekan"}
TaklitOyuncu = {m_PublicSync = sync, m_PrivateSync = sync, getPublicSync = function(_, k) return sync[k] end, getPrivateSync = function(_, k) return sync[k] end}
for k, v in pairs(sabit) do TaklitOyuncu[k] = function() return v end end

local function adim(ad, fn)
	PY.kayit("#", ad)
	local ok, h = xpcall(fn, function(m) return tostring(m) .. debug.traceback("", 2):sub(1, 600) end)
	if not ok then PY.hata(ad .. ": " .. h) end
end
local function sec(ad, eylem, veri) Tetik("onArayuz", ad, eylem, veri or {}) end
local function kapat() if acik then call(nil, "kapat") end end

function getNetworkStats() return setmetatable({}, {__index = function() return 0 end}) end
RadioStationManager = {new = function(s) return s end, getSingleton = function(s) return s end}
local saat = 100000
function getTickCount() return saat end -- olaylar arasında zaman geçsin
PerformanceStatsGUI = {new = function(s) return s end, setVisible = function() end, getSingleton = function(s) return s end, close = function() end}
function getPlayerSerial() return "00000000000000000000000000000000" end
Tetik("onClientResourceStart", resource)

adim("menu", function()
	AnaMenu.ac()
	local function arac(id, ad, plaka, yer, yakit, can, benim)
		local e = YeniEl("vehicle")
		e.getTax = function() return 600 end
		return {id = id, eleman = e, ad = ad, plaka = plaka, yer = yer, yakit = yakit, km = 84210000, can = can, kilitli = id == 1, benim = benim, sahip = not benim and "Nermin Duru" or nil}
	end
	Tetik("anamenu:cevap", {banka = 38650, garaj = 1, aracSayisi = 2, aracSiniri = 6,
		araclar = {arac(1, "Sultan", "34 KA 187", VehiclePositionType.World, 62, 91, true), arac(2, "Walton", "34 AK 021", VehiclePositionType.Mechanic, 9, 34, true), arac(3, "Taxi", "34 ND 114", VehiclePositionType.World, 80, 100, false)},
		mulkler = {{tur = "ev", id = "ev12", ad = "Ev, No 12", kisa = "Ev", x = 2495, y = -1690, z = 14, deger = 145000, kira = 300, kiraci = 1, kasa = 4200, kilitli = true}, {tur = "dukkan", id = "dukkan3", ad = "Idlewood 24/7", kisa = "Idlewood 24/7", x = 1833, y = -1842, z = 13, deger = 220000, kasa = 9800}}})
	sec("menu", "sayfa", {sayfa = "genel"})
end)
for _, s in ipairs({{"araclar", "Araçlar"}, {"mulkler", "Mülkler"}, {"meslek", "Meslek"}, {"uyelik", "Üyelikler"}, {"islerim", "İşlerim"}, {"yardim", "Yardım"}, {"tuslar", "Tuşlar"}}) do
	adim("menu-" .. s[1], function() PY.kayit("sayfa", s[2]) sec("menu", "sayfa", {sayfa = s[1]}) end)
end
adim("menu-ayarlar", function() PY.kayit("sayfa", "Ayarlar") end)
kapat()

adim("envanter", function()
	local function b(ikon, info, ek) local t = {Info = info, Icon = ikon, Verbraucht = 1, Wegwerf = 1, Handel = 1} for k, v in pairs(ek or {}) do t[k] = v end return t end
	local bilgi, esya, canta = {}, {}, {Items = {}, Essen = {}, Objekte = {}, Drogen = {}}
	local i = 0
	local function ekle(c, ad, adet, b_, asinma) i = i + 1 bilgi[ad] = b_ esya[i] = {Objekt = ad, Menge = adet, Value = "", WearLevel = asinma} canta[c][#canta[c] + 1] = i end
	ekle("Items", "Angelrute", 1, b("Sonstiges/Angelrute.png", "Balık tutmak için", {MaxWear = 100}), 64)
	ekle("Items", "Reparaturkit", 2, b("Sonstiges/Reparaturkit.png", "Aracını onarır"))
	ekle("Items", "Taschenlampe", 1, b("Sonstiges/Taschenlampe.png", "Karanlıkta yakarsın", {Handel = 0}))
	ekle("Essen", "Burger", 3, b("Essen/Burger.png", "Açlığını giderir"))
	ekle("Essen", "Pizza", 1, b("Essen/Pizza.png", "Açlığını giderir"))
	ekle("Drogen", "Weed", 12, b("Drogen/Weed.png", "Üstünde yakalanırsan suçtur"))
	local env = Inventory:getSingleton()
	Tetik("loadPlayerInventarClient", {Items = 21, Objekte = 5, Essen = 6, Drogen = 7}, bilgi)
	env.m_ItemData, env.m_Slots, env.m_Bag, env.m_Items = bilgi, {Items = 21, Objekte = 5, Essen = 6, Drogen = 7}, canta, esya
	Envanter.ac()
end)
kapat()

adim("cuzdan", function()
	Cuzdan.toggle()
	Tetik("cuzdan:kartlar", {{tur = "kimlik", no = "SA 0000 1042", yuz = 101, ad = "Kemal", soyad = "Aksoy", dogum = 1994, memleket = "Los Santos"},
		{tur = "ehliyet", no = "SA 0000 1042", yuz = 101, ad = "Kemal", soyad = "Aksoy", puan = 6, enPuan = 20, siniflar = {"Otomobil", "Kamyon"}},
		{tur = "ruhsat", baslik = "Balıkçılık ruhsatı", no = "SA 0000 1042", ad = "Kemal", soyad = "Aksoy", kurum = "San Andreas Valiliği", yerler = "Bütün eyalet"},
		{tur = "banka", no = "5410 1598 0000 1042", ad = "Kemal", soyad = "Aksoy"}})
end)
kapat()

adim("telefon", function()
	Telefon.ac()
	local z = 1798700000
	Tetik("telefon:veri", {no = 555342, banka = 38650, hareketler = {{"Balık satışı", 1840}, {"Telefondan havale", -500}}, mesajlar = {{no = 555118, zaman = z - 600, yeni = true, y = {{0, "Halde sardalya 14 $ olmuş, geliyor musun?"}}}, {no = 555904, zaman = z - 90000, yeni = false, y = {{1, "Araç hazır mı?"}, {0, "Hazır, gel al."}}}},
		ilanlar = {{id = 4, b = "Satılık Sultan", m = {"Motoru yeni, 40.000 $"}, no = 555118, benim = false}}, haberler = {{metin = "Los Santos limanında silahlı çatışma", zaman = z - 1300}},
		haller = {{ad = "Los Santos hali", zaman = z - 5000, fiyat = {{"Domates", 12}, {"Sardalya", 14}}}}, kurumlar = {{ad = "Sürücü kursu", no = 400, tur = "company"}}, taksiler = {{id = 9, ad = "Rıfat Kolcu", sure = 3}}})
end)
adim("telefon-mesaj", function() Tetik("telefon:mesajgeldi", 555118, "Balıkları ayırdım, akşam uğra.", 1798700000) end)
kapat()

adim("destek", function()
	Destek.ac()
	Tetik("destek:veri", {{Id = 3, Kind = "hata", Text = "Walton'dan inerken yere düşüyorum.", Time = 1798699000, State = 0}, {Id = 1, Kind = "soru", Text = "Balıkçılık ruhsatı nereden alınıyor?", Time = 1798600000, State = 1, Answer = "Belediyenin önündeki ruhsat bürosundan, 500 $."}}, nil, 1798700000)
end)
kapat()

adim("karakter", function() Karakter.Acik = true Karakter.goster() end)
Karakter.Acik = false
kapat()

-- Gösterge: simgeler, silah, para, aranma
adim("gosterge", function()
	local radar, ui = HUDRadar:getSingleton(), HUDUI:getSingleton()
	radar.m_Visible, radar.m_Enabled, radar.m_GWRadar, ui.m_IsVisible, ui.m_Enabled = true, true, false, true, true
	Blip:new("Bank.png", 1460, -1010, 300, {120, 200, 120}):setDisplayText("Banka", BLIP_CATEGORY.Default)
	Blip:new("Marker.png", 2500, -1680, 9999, {250, 60, 60})
	for i = 1, 8 do saat = saat + 250 ZamanIlerle(saat) end
end)
adim("harita", function() Sehir.ac() end)
kapat()

-- Eylemler: her ekranın her düğmesine basılmış gibi. Resim çekilmez, yalnız hata aranır.
local function zaman(ms) for i = 1, ms / 250 do saat = saat + 250 ZamanIlerle(saat) end end
local function dene(ac, ad, liste)
	for _, e in ipairs(liste) do
		if acik ~= ad then ac() end
		adim("", function() sec(ad, e[1], e[2]) end)
		zaman(500)
	end
	kapat()
	zaman(500)
end
local yanimda = YeniEl("player")
Envanter.yakindaki = function() return yanimda end
dene(AnaMenu.ac, "menu", {{"eylem", {sayfa = "araclar", is = "goster", id = 1}}, {"eylem", {sayfa = "araclar", is = "garaj", id = 1}}, {"eylem", {sayfa = "araclar", is = "park", id = 1}}, {"eylem", {sayfa = "mulkler", is = "goster", id = "ev12"}},
	{"eylem", {sayfa = "mulkler", is = "garaj"}}, {"eylem", {sayfa = "meslek", is = "yukselt", id = "arac"}}, {"eylem", {sayfa = "uyelik", is = "birak"}}, {"eylem", {sayfa = "islerim", is = "defter"}}, {"eylem", {sayfa = "ayarlar", is = "sohbet", deger = false}},
	{"eylem", {sayfa = "yardim", is = "ac", id = "rehber"}}, {"eylem", {sayfa = "yardim", is = "ac", id = "destek"}}, {"ayar", {olcek = 1}}})
dene(Envanter.ac, "envanter", {{"kullan", {id = "silah2"}}, {"kullan", {id = "Essen:1"}}, {"birak", {id = "Items:2"}}, {"ikinci", {id = "Items:1"}}, {"ver", {id = "Items:2"}}})
sec("esyaver", "gonder", {adet = 1, fiyat = 100})
kapat()
dene(Telefon.ac, "telefon", {{"ara", {no = 555118}}, {"bitir"}, {"mesaj", {no = 555118, metin = "Geliyorum"}}, {"okundu", {no = 555118}}, {"kisiekle"}, {"kisisil", {no = 555118}}, {"para", {no = 555118, ad = "Ferit"}}, {"taksi", {id = 9}}, {"taksi", {durak = true}},
	{"ilanver"}, {"ilansil", {id = 4}}, {"acil", {birim = "polis"}}, {"ayar", {ad = "zil", deger = false}}, {"ayar", {ad = "acik", deger = true}}, {"konum"}})
adim("", function()
	yanimda.getPublicSync = function(_, k) return k == "PhoneNumber" and 555118 or "Ferit Solmaz" end
	yanimda.getModel = function() return 101 end
	Telefon.aramaOlayi("gelen", yanimda, false, true)
	Telefon.ac()
	sec("telefon", "cevapla")
	Telefon.aramaOlayi("kapandi", yanimda)
	Telefon.davet("Polis", "Polis seni davet etti.", function() end, function() end)
	sec("telefon", "davet", {id = 1, kabul = true})
	Tetik("telefon:taksionay", {x = 1500, y = -1700, yer = "Verdant Bluffs", ucret = 672})
	sec("telefon.taksi", "evet")
	Tetik("telefon:yolculuk", "Verdant Bluffs", 6000)
	Tetik("telefon:parageldi", 555118, 500)
	Tetik("telefon:okunmamis", 3)
end)
kapat() zaman(10000)
dene(Destek.ac, "destek", {{"yeni"}, {"kapat", {id = "3"}}, {"cevapla", {id = "3"}}})
dene(Sehir.ac, "sehir", {{"yol", {x = 1500, y = -1700}}, {"yolsil"}, {"goster", {id = "Banka", gizli = true}}})
adim("", function()
	Tetik("cuzdan:belge", "Ferit Solmaz", {tur = "kimlik", ad = "Ferit", soyad = "Solmaz"})
	Karakter.Acik = false
	Tetik("karakter:durum", false)
	zaman(2000)
	for _, e in ipairs({{"gorunus", {skin = 24}}, {"adim", {adim = 2, yuruyus = 121}}, {"yuruyus", {id = 122}}, {"cevir", {x = 20}}, {"adim", {adim = 3}}, {"yarat", {ad = "Kemal"}}}) do sec("karakter", e[1], e[2]) end
	Tetik("onClientPreRender", 16)
	Tetik("karakter:durum", true)
	zaman(3000)
end)
