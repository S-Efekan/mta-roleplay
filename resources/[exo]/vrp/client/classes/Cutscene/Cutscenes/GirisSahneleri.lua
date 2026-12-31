-- Giriş sinematiğinin sahneleri. Metin, yer veya sıra değiştirmek için yalnız bu dosya yeter.
--
-- bolum    sol üstteki kutunun küçük başlığı
-- ad       sağ alttaki büyük yazı (renk: isteğe bağlı)
-- saat     {saat, dakika}; saatSon verilirse sahne boyunca oraya ilerler. hava: MTA hava numarası
-- kamera   {x, y, z,  baktığı x, y, z,  bitiş x, y, z,  bitişte baktığı x, y, z}
-- takip    kamera yerine: hareketli aracı izler. arac = araclar içindeki sıra, yer ve bak araca göre {sağ, ileri, yukarı}
-- yakin    sokak seviyesi: arada duvar varsa kamera duvarın önüne alınır
-- yazilar  {metin, milisaniye}
-- kisiler  {skin, x, y, z, yön, animasyon bloğu, animasyon}
-- araclar  {model, x, y, z, yön, renk = {r, g, b}, git = {x, y}, siren = true}; git: sahne boyunca o noktaya sürer
-- esyalar  {model, x, y, z, yön}
-- Kişi, araç ve eşyanın z değeri yaklaşıktır, oyun yüklenen zemine oturtur.

local LEGAL, DEVLET, ILLEGAL = {126, 200, 120}, {110, 168, 235}, {226, 104, 92}
local BEKLE = {"COP_AMBIENT", "Coplook_loop"}
local KONUS = {"PED", "IDLE_CHAT"}

local function kisi(skin, x, y, z, yon, anim)
	return {skin, x, y, z, yon, anim[1], anim[2]}
end

GIRIS_SAHNELERI = {
	-- ---- Şehir ----
	{
		bolum = "ŞEHİR", ad = "Los Santos",
		saat = {6, 10}, saatSon = {7, 0}, hava = 1,
		kamera = {1770, -2010, 150, 1650, -1810, 125, 1701.2, -1899.1, 109.3, 1609.5, -1751.5, 109.3},
		yazilar = {
			{"Los Santos'a hoş geldin.", 4000},
			{"Cebinde biraz para, önünde koca bir şehir var. Burada ne olacağına sen karar verirsin.", 6500}
		}
	},
	{
		bolum = "ŞEHİR", ad = "Belediye",
		saat = {9, 30}, hava = 1,
		kamera = {1513.7, -1730.5, 30.1, 1513.2, -1731.3, 29.6, 1448.9, -1729.3, 29.9, 1449.3, -1730.1, 29.4},
		yazilar = {{"Merkezde belediye ve karakol var. Kimliğini belediyeden çıkarırsın, ilk işin bu olsun.", 7000}}
	},
	{
		bolum = "ŞEHİR", ad = "Santa Maria Sahili",
		saat = {18, 40}, saatSon = {19, 20}, hava = 1,
		kamera = {334.2, -2145.1, 32.2, 334.4, -2144.1, 32.2, 332.5, -2032, 24.7, 332.9, -2031, 24.7},
		yazilar = {{"Batıda sahil, iskele ve pahalı evler. Para buralarda yaşar.", 6500}}
	},
	{
		bolum = "ŞEHİR", ad = "Doğu Los Santos",
		saat = {20, 15}, hava = 1,
		kamera = {2336, -1555.6, 45.5, 2336.3, -1554.7, 45.5, 2333.6, -1475, 57.4, 2333.3, -1474.1, 57.2},
		yazilar = {{"Doğu yakası yoksul ve sert. Gece aracını nereye bıraktığına dikkat et.", 6500}}
	},

	-- ---- Yapılabilecekler ----
	{
		bolum = "NE YAPABİLİRSİN", ad = "Çalış",
		saat = {12, 0}, hava = 1, yakin = true,
		kamera = {2087, -1789, 18, 2102, -1804, 14, 2091, -1796, 15.6, 2103, -1806, 14},
		yazilar = {
			{"Pizzacı hiçbir şart aramaz. Motoru al, siparişi yetiştir, paranı kazan.", 6500},
			{"Maaş yok: ne kadar çalışırsan o kadar kazanırsın. Şansın da payı var.", 6000}
		},
		kisiler = {
			kisi(155, 2101.6, -1803.6, 13.55, 60, BEKLE),
			kisi(226, 2100.2, -1802.6, 13.55, 240, KONUS)
		},
		araclar = {
			{448, 2098.6, -1800.4, 13.2, 50},
			{448, 2098.4, -1798.2, 13.2, 50}
		}
	},
	{
		bolum = "NE YAPABİLİRSİN", ad = "Meslekte yüksel",
		saat = {16, 20}, hava = 1,
		takip = {arac = 1, yer = {-3.2, -9, 3}, bak = {0, 6, 0.8}},
		yazilar = {
			{"Ehliyetini alınca taksiye çıkabilir, kamyon sürebilirsin.", 5000},
			{"İşini yaptıkça seviye atlarsın. En üst seviyedeki taksici kendi durağını açar.", 6500}
		},
		araclar = {
			{420, 1310, -1393, 13.4, 90, git = {1180, -1393}, surucu = 60},
			{426, 1285, -1393, 13.4, 90, git = {1155, -1393}, surucu = 37, renk = {52, 58, 70}}
		}
	},
	{
		bolum = "NE YAPABİLİRSİN", ad = "Şehrin dışına çık",
		saat = {8, 0}, hava = 1,
		kamera = {-202.2, -346.6, 41.3, -202.2, -345.7, 41, -240, -246.7, 43.9, -239.8, -245.8, 43.6},
		yazilar = {{"Kırsalda tarla sür, odun kes, maden çıkar. Oltanı al, suya in: ne tutacağın biraz da şansına kalmış.", 7500}}
	},
	{
		bolum = "NE YAPABİLİRSİN", ad = "Ticaret yap",
		saat = {7, 30}, hava = 1, yakin = true,
		kamera = {2413, -2453, 19, 2402, -2442, 14, 2409.5, -2449.5, 15.8, 2401, -2441, 14},
		yazilar = {{"Malı ucuz olduğu halden al, pahalı olduğu yere götür. Fiyatlar sürekli değişir, bilen kazanır.", 7500}},
		kisiler = {
			kisi(158, 2402.5, -2442.2, 13.6, 215, BEKLE),
			kisi(160, 2400.6, -2443.4, 13.6, 290, KONUS)
		},
		araclar = {{478, 2406.4, -2438.6, 13.6, 65, renk = {150, 140, 120}}},
		esyalar = {
			{3861, 2399.4, -2439.6, 13.7, 45}, {3862, 2396.4, -2442.6, 13.7, 45},
			{1271, 2403.6, -2440.6, 13, 10}, {1271, 2404.5, -2440.2, 13, 35}
		}
	},
	{
		bolum = "NE YAPABİLİRSİN", ad = "Kendi düzenini kur",
		saat = {17, 45}, hava = 1,
		kamera = {1309, -693.6, 121.3, 1323.1, -670.8, 112.6, 1314.8, -684.1, 117.8, 1328.9, -661.3, 109.1},
		yazilar = {{"Biriktirdiğin parayla araba, ev ve dükkân al. Lokantanı aç, menüsünü ve fiyatını sen belirle.", 7500}}
	},

	-- ---- Taraflar ----
	{
		bolum = "ÜÇ TARAF", ad = "Legal sivil", renk = LEGAL,
		saat = {11, 0}, hava = 1,
		kamera = {1823.1, -1886.3, 34.7, 1822.4, -1886.7, 34.2, 1816.1, -1914.7, 26.8, 1815.4, -1914.9, 26.6},
		yazilar = {
			{"Herkes oyuna legal sivil olarak başlar. Kazancın temizdir, polisten kaçman gerekmez.", 6500},
			{"Karşılığı: para daha yavaş birikir ve soyulabilirsin.", 5000}
		}
	},
	{
		bolum = "ÜÇ TARAF", ad = "Devlet", renk = DEVLET,
		saat = {15, 0}, hava = 1,
		kamera = {1497, -1675.5, 48.4, 1553.1, -1675.6, 16.2, 1505, -1675.5, 36, 1553.1, -1675.6, 15},
		yazilar = {
			{"Polis, jandarma, doktor. Sınavı ve eğitimi geçen göreve başlar, silahı ve aracı devlet verir.", 6500},
			{"Karşılığı: kurallara bağlısın. Yetkini kötüye kullanırsan atılırsın.", 5500}
		},
		kisiler = {
			kisi(280, 1538.5, -1671.5, 13.5, 90, BEKLE),
			kisi(281, 1538.5, -1674.5, 13.5, 90, BEKLE)
		},
		araclar = {
			{596, 1528, -1722, 13.4, 0, git = {1528, -1622}, surucu = 280, siren = true, renk = {0, 0, 0, 255, 255, 255}}
		}
	},
	{
		bolum = "ÜÇ TARAF", ad = "İllegal sivil", renk = ILLEGAL,
		saat = {23, 30}, hava = 1, yakin = true,
		kamera = {2488.5, -1672, 16.5, 2495, -1688, 14.4, 2491.5, -1677.5, 14.8, 2495.3, -1689, 14.4},
		yazilar = {
			{"Ev soyar, araç kaçırır, kaçak mal satarsın. En büyük para bu taraftadır.", 6000},
			{"Karşılığı: kazancın kara paradır, aklamadan bankaya girmez. Yakalanırsan hapse girersin.", 7000}
		},
		kisiler = {
			kisi(28, 2495.3, -1689.4, 14.4, 180, {"BOMBER", "BOM_Plant_Loop"}),
			kisi(29, 2497.6, -1687.2, 13.6, 350, BEKLE)
		},
		araclar = {{482, 2503.5, -1673, 13.3, 40, renk = {30, 32, 36}}}
	},
	{
		bolum = "ÜÇ TARAF", ad = "Çeteler", renk = ILLEGAL,
		saat = {20, 45}, hava = 1, yakin = true,
		kamera = {2474, -1664, 17.5, 2487, -1680, 13.6, 2478, -1670, 14.8, 2488, -1681, 13.8},
		yazilar = {
			{("Çete kurmak %d kişi ve toplam %s ister."):format(GANG_FOUNDER_COUNT, toMoneyString(GANG_FOUNDER_COUNT * GANG_FOUNDER_COST)), 5000},
			{"Bölge savaşları yeraltında geçer. Siviller bunu görmez, bilmez.", 6000}
		},
		kisiler = {
			kisi(106, 2489, -1680.5, 13.4, 200, KONUS),
			kisi(105, 2488.4, -1682, 13.4, 330, BEKLE),
			kisi(107, 2486.6, -1680.4, 13.4, 250, {"DEALER", "DEALER_IDLE"})
		},
		araclar = {{492, 2484.5, -1684.5, 13.2, 90, renk = {38, 66, 44}}}
	},

	-- ---- Son ----
	{
		bolum = "BAŞLA", ad = "Şimdi sıra sende",
		saat = {7, 0}, hava = 1,
		kamera = {1469, -919.3, 100.2, 1468.4, -918.4, 99.9, 1464, -926, 104, 1463.5, -925.1, 103.8},
		yazilar = {
			{"Tarafını bugün seçmek zorunda değilsin. Önce şehri tanı, bir iş bul, biraz para kazan.", 6500},
			{"Karakterini, araçlarını ve mülklerini F1 ile açılan menüden yönetirsin.", 6000}
		}
	}
}
