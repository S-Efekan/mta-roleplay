-- İnşa sistemi: ev içi, arsa, arsadaki evin içi ve lokanta dekoru aynı aracı kullanır.
-- wood: kaç birim kereste ister (yalnız arsa yapıları), interior: içine girilebilen evin iç mekânı (HOUSE_INTERIOR_TABLE)
BUILD_REFUND = 0.5						-- kaldırılan parçanın geri ödenen payı
BUILD_WOOD_READY_FACTOR = 1.5			-- depoda kereste yoksa hazır alınır, taban fiyatın bu kadar katı

BUILD_CATEGORIES = {
	{key = "oturma", name = "Oturma"}, {key = "masa", name = "Masa"}, {key = "yatak", name = "Yatak ve dolap"}, {key = "mutfak", name = "Mutfak ve banyo"},
	{key = "dekor", name = "Dekor"}, {key = "ev", name = "Ev parçaları"}, {key = "yapi", name = "Hazır yapı"}, {key = "cit", name = "Çit ve kapı"}, {key = "bahce", name = "Bahçe"},
}

-- Ev parçaları 4 x 4 m hücrelere oturur; modelleri tools/yapi_uret.py üretir (files/models/yapi). Kullanılan model numaraları
-- oyunun Liberty City sahnesine ait, haritada geçmez. snap: cell hücre ortası, edge hücre kenarı, corner köşe, door kapı boşluğu
-- slot: aynı yere aynı türden ikinci parça konmaz
BUILD_CELL, BUILD_FLOOR_HEIGHT, BUILD_FLOORS = 4, 3.2, 4
BUILD_PARTS = {
	{3910, "ev", "Beton temel", 80, module = "temel", snap = "cell", slot = "floor"}, {3917, "ev", "Ahşap kat", 50, wood = 8, module = "kat", snap = "cell", slot = "floor"},
	{3891, "ev", "Ahşap duvar", 60, wood = 8, module = "duvar_ahsap", snap = "edge", slot = "wall"}, {3895, "ev", "Pencereli ahşap duvar", 120, wood = 7, module = "pencere_ahsap", snap = "edge", slot = "wall"},
	{3897, "ev", "Kapı boşluklu ahşap duvar", 80, wood = 7, module = "kapili_ahsap", snap = "edge", slot = "wall"}, {3898, "ev", "Tuğla duvar", 180, module = "duvar_tugla", snap = "edge", slot = "wall"},
	{3905, "ev", "Pencereli tuğla duvar", 240, module = "pencere_tugla", snap = "edge", slot = "wall"}, {3906, "ev", "Kapı boşluklu tuğla duvar", 200, module = "kapili_tugla", snap = "edge", slot = "wall"},
	{3935, "ev", "Kapı", 120, wood = 4, module = "kapi", snap = "door", slot = "door", door = true}, {3932, "ev", "Merdiven", 150, wood = 12, module = "merdiven", snap = "cell", slot = "stairs"},
	{3919, "ev", "Düz çatı", 90, wood = 4, module = "duz_cati", snap = "cell", slot = "floor"}, {3923, "ev", "Eğimli kiremit çatı", 140, wood = 8, module = "egimli_cati", snap = "cell", slot = "roof"},
	{3927, "ev", "Ahşap çatı üçgeni", 40, wood = 4, module = "ucgen_ahsap", snap = "edge", slot = "wall"}, {3930, "ev", "Tuğla çatı üçgeni", 90, module = "ucgen_tugla", snap = "edge", slot = "wall"},
	{3938, "ev", "Ahşap kolon", 20, wood = 2, module = "kolon", snap = "corner", slot = "corner"},
	{1721, "oturma", "Ahşap sandalye", 60}, {1811, "oturma", "Yemek sandalyesi", 80}, {2310, "oturma", "Mutfak sandalyesi", 70}, {2636, "oturma", "Lokanta sandalyesi", 60},
	{1806, "oturma", "Ofis koltuğu", 150}, {1714, "oturma", "Yönetici koltuğu", 300}, {1704, "oturma", "Tekli koltuk", 400}, {1764, "oturma", "İkili kanepe", 600},
	{1702, "oturma", "Deri kanepe", 900}, {1713, "oturma", "Açık renk kanepe", 900}, {2290, "oturma", "Üçlü kanepe", 1400}, {1280, "oturma", "Park bankı", 200},
	{1433, "masa", "Küçük masa", 80}, {1827, "masa", "Yuvarlak cam masa", 250}, {2115, "masa", "Yemek masası", 200}, {2112, "masa", "Yuvarlak yemek masası", 300},
	{2637, "masa", "Lokanta masası", 150}, {2644, "masa", "Büfe masası", 150}, {1813, "masa", "Sehpa", 120}, {1822, "masa", "Büyük sehpa", 300}, {1998, "masa", "Çalışma masası", 450},
	{1700, "yatak", "Yatak", 800}, {1745, "yatak", "Çift kişilik yatak", 1000}, {1797, "yatak", "Geniş yatak", 1800}, {2298, "yatak", "Komodinli yatak", 2400},
	{2025, "yatak", "Gardırop", 500}, {2087, "yatak", "Şifonyer", 350}, {1743, "yatak", "Konsol", 300}, {1741, "yatak", "Küçük dolap", 200},
	{2127, "mutfak", "Buzdolabı", 700}, {2131, "mutfak", "Çift kapılı buzdolabı", 1100}, {2130, "mutfak", "Kırmızı lavabo dolabı", 400}, {2129, "mutfak", "Kırmızı tezgâh", 300},
	{2132, "mutfak", "Beyaz lavabo dolabı", 400}, {2134, "mutfak", "Beyaz tezgâh", 300}, {2135, "mutfak", "Ocak", 600}, {2149, "mutfak", "Mikrodalga", 150},
	{2514, "mutfak", "Klozet", 300}, {2516, "mutfak", "Küvet", 700}, {2517, "mutfak", "Duş", 600}, {2518, "mutfak", "Lavabo", 250},
	{1518, "dekor", "Televizyon", 400}, {1786, "dekor", "Büyük televizyon", 1500}, {2296, "dekor", "Televizyon ünitesi", 2200}, {2099, "dekor", "Müzik seti", 600}, {2229, "dekor", "Hoparlör", 300},
	{2001, "dekor", "Saksı bitkisi", 100}, {2010, "dekor", "Uzun bitki", 120}, {2011, "dekor", "Palmiye saksısı", 150}, {2811, "dekor", "Küçük saksı", 80},
	{2815, "dekor", "Küçük halı", 120}, {2817, "dekor", "Yeşil halı", 150}, {2833, "dekor", "Desenli halı", 250}, {2836, "dekor", "Kilim", 250}, {2847, "dekor", "Yatak odası halısı", 200},
	{2255, "dekor", "Tablo", 200}, {2261, "dekor", "Manzara tablosu", 250}, {2270, "dekor", "Ahşap çerçeveli tablo", 200}, {2282, "dekor", "Kalın çerçeveli tablo", 300},
	{2023, "dekor", "Ayaklı lamba", 150}, {2069, "dekor", "Uzun lamba", 200}, {2238, "dekor", "Lav lambası", 100}, {2964, "dekor", "Bilardo masası", 3000}, {1736, "dekor", "Geyik başı", 800},
	{2628, "dekor", "Ağırlık sehpası", 1200}, {2627, "dekor", "Koşu bandı", 1500}, {1985, "dekor", "Kum torbası", 500},
	{3415, "yapi", "Dağ kulübesi", 8000, wood = 200, interior = 12}, {3417, "yapi", "Kütük ev", 10000, wood = 260, interior = 12}, {3418, "yapi", "Eski kulübe", 5000, wood = 140, interior = 11},
	{3283, "yapi", "Kır evi", 14000, wood = 320, interior = 3}, {3285, "yapi", "Verandalı kır evi", 16000, wood = 360, interior = 3}, {3242, "yapi", "Büyük kır evi", 20000, wood = 400, interior = 4},
	{3252, "yapi", "Su kulesi", 3000, wood = 80}, {3425, "yapi", "Yel değirmeni", 4000, wood = 40}, {3863, "yapi", "Tezgâh tentesi", 800, wood = 20}, {3862, "yapi", "Meyve tezgâhı", 800, wood = 20},
	{1408, "cit", "Ahşap çit", 40, wood = 4}, {1418, "cit", "Alçak ahşap çit", 40, wood = 3}, {1456, "cit", "Çiftlik çiti", 40, wood = 4}, {1460, "cit", "Kırık dal çit", 30, wood = 3},
	{1411, "cit", "Tel çit", 80}, {1412, "cit", "Uzun tel çit", 120}, {1419, "cit", "Demir korkuluk", 90}, {980, "cit", "Otomatik kapı", 2500, gate = true}, {975, "cit", "Demir bahçe kapısı", 2000, gate = true},
	{672, "bahce", "Ağaç", 200}, {700, "bahce", "İnce ağaç", 200}, {621, "bahce", "Palmiye", 250}, {1360, "bahce", "Çiçeklik", 100}, {1361, "bahce", "Yuvarlak çiçeklik", 100}, {1364, "bahce", "Uzun çiçeklik", 140},
	{1223, "bahce", "Bahçe lambası", 250}, {1226, "bahce", "Sokak lambası", 400}, {1281, "bahce", "Şemsiyeli masa", 350}, {1481, "bahce", "Mangal", 250}, {1454, "bahce", "Saman balyası", 40},
	{1463, "bahce", "Odun yığını", 60, wood = 5}, {1431, "bahce", "Kasa yığını", 60, wood = 5},
}
BUILD_PART_BY_MODEL = {}
for i, part in ipairs(BUILD_PARTS) do
	BUILD_PARTS[i] = {model = part[1], category = part[2], name = part[3], price = part[4], wood = part.wood, interior = part.interior, gate = part.gate, module = part.module, snap = part.snap, slot = part.slot, door = part.door}
	BUILD_PART_BY_MODEL[part[1]] = BUILD_PARTS[i]
end

-- limit: parça sınırı, categories: kullanılabilen türler, range: girişten en uzak nokta (m)
BUILD_AREAS = {
	house = {name = "Ev içi", limit = 60, range = 40, categories = {"oturma", "masa", "yatak", "mutfak", "dekor"}},
	plotHouse = {name = "Arsa evi", limit = 60, range = 40, categories = {"oturma", "masa", "yatak", "mutfak", "dekor"}},
	restaurant = {name = "Mekân", limit = 40, range = 35, categories = {"oturma", "masa", "dekor"}},
	plot = {name = "Arsa", limit = 150, categories = {"ev", "yapi", "cit", "bahce", "oturma", "masa", "yatak", "mutfak", "dekor"}},
}

-- Ev parçasını arsanın ızgarasına oturtur. İstemci önizlemede, sunucu kayıtta aynı işlevi kullanır.
function snapBuildModule(part, centerX, centerY, x, y, rotation)
	local cell, half = BUILD_CELL, BUILD_CELL / 2
	local function grid(value, offset) return math.floor((value - offset) / cell + 0.5) * cell + offset end
	rotation = math.floor(rotation / 90 + 0.5) * 90 % 360
	x, y = x - centerX, y - centerY
	if part.snap == "cell" then x, y = grid(x, 0), grid(y, 0)
	elseif part.snap == "corner" then x, y = grid(x, half), grid(y, half)
	elseif rotation % 180 == 0 then x, y = grid(x, 0), grid(y, half)
	else x, y = grid(x, half), grid(y, 0) end
	if part.snap == "door" then
		-- Menteşe, kapı boşluğunun kenarında
		x, y = x - 0.52 * math.cos(math.rad(rotation)), y - 0.52 * math.sin(math.rad(rotation))
	end
	return x + centerX, y + centerY, rotation
end

PLOT_PRICE = 40000
PLOT_SIZE = 44			-- karenin kenarı (m)
PLOT_HEIGHT = 25		-- zemin arsa merkezinden en çok bu kadar farklı olabilir
PLOT_WOOD_MAX = 600
PLOTS = {
	{name = "Verdant Meadows 1", x = 60, y = 2500, z = 16.5}, {name = "Verdant Meadows 2", x = 130, y = 2500, z = 16.5}, {name = "Verdant Meadows 3", x = 200, y = 2500, z = 16.5},
	{name = "Verdant Meadows 4", x = 270, y = 2500, z = 16.5}, {name = "Verdant Meadows 5", x = 340, y = 2500, z = 16.5},
	{name = "Leafy Hollow 1", x = -1160, y = -1030, z = 128.2}, {name = "Leafy Hollow 2", x = -1100, y = -1030, z = 128.2},
	{name = "Leafy Hollow 3", x = -1160, y = -960, z = 128.2}, {name = "Leafy Hollow 4", x = -1100, y = -960, z = 128.2},
}
PLOT_INTERIOR_DIMENSION = 45000		-- arsa evinin boyutu: bu sayı + arsa numarası

PROPERTY_TAX = {0.01, 0.02, 0.03}	-- haftalık, birinci/ikinci/üçüncü mülk
PROPERTY_TAX_MISSES = 3				-- bu kadar hafta ödenmezse mülk devlete döner
HOUSE_LIMIT = 3
VEHICLE_TAX = 600					-- haftalık, araç başına
REALTOR_COMMISSION = 0.03
REALTOR_NPC_COMMISSION_MAX = 1500	-- NPC alıcıya satışta taban ücret sınırı
