-- Her sahnenin San Andreas'taki yeri. Koordinatların çoğu eXo'nun kendi kapı, durak ve sürüş rotalarından alındı.
-- x, y, z, yon: oyuncunun yeri ve baktığı yön. ic: iç mekân numarası. arac: sunucunun kurduğu, oyuncunun bindiği araç.
-- dekor: istemci/dekor.lua içindeki kurucu. yol: haritadaki mavi rota.
SKIN = 60

YERLER = {
	nufus = {x = 384.8, y = 173.8, z = 1008.38, yon = 90, ic = 3, dekor = "memur"},
	sokak = {x = 2097.0, y = -1806.3, z = 13.55, yon = 270, dekor = "nermin"},
	telefon = {x = 2495.0, y = -1684.0, z = 13.5, yon = 90, dekor = "mahalle"},
	cuzdan = {x = 1481.0, y = -1764.3, z = 18.8, yon = 0},
	envanter = {x = 2102.4, y = -1784.0, z = 13.4, yon = 90, dekor = "bagaj"},
	atm = {x = 1833.93, y = -1852.4, z = 13.4, yon = 0, dekor = "atm"},
	arac = {x = 900.0, y = -1393.3, z = 13.2, yon = 90, arac = {model = 426, plaka = "34 KA 118", yakit = 61, km = 82417}},
	yarali = {x = 1048.2, y = -1497.0, z = 13.4, yon = 0, dekor = "kaza", yatan = true},
	yardim = {x = 1830.0, y = -1681.75, z = 13.4, yon = 270},

	isler = {x = 1481.0, y = -1752.0, z = 15.4, yon = 180},
	taksi = {x = 1290.0, y = -1392.6, z = 13.2, yon = 90, arac = {model = 420, plaka = "34 T 2204", yakit = 48, km = 214063, yolcu = 40},
		yol = {{1290, -1393}, {1200, -1393}, {1200, -1325}}},
	hal = {x = 2405.4, y = -2445.4, z = 13.6, yon = 45, dekor = "hal"},
	lokanta = {x = 460.16, y = -88.62, z = 999.55, yon = 90, ic = 4, dekor = "lokanta"},
	emlak = {x = 223.27, y = 1287.43, z = 1082.1, yon = 0, ic = 1, dekor = "emlakci"},
	insa = {x = 140.18, y = 1366.58, z = 1083.9, yon = 0, ic = 5},

	sinav = {x = 246.78, y = 63.0, z = 1003.64, yon = 0, ic = 6, dekor = "emniyet"},
	gbt = {x = 1665.0, y = -1729.75, z = 13.4, yon = 90, arac = {model = 596, plaka = "A 3404", yakit = 74, km = 41220, siren = true, renk = {0, 0, 0, 255, 255, 255}}, dekor = "cevirme",
		yol = {{1665, -1730}, {1528, -1730}, {1528, -1600}, {1427, -1590}, {1427, -1440}}, skin = 280},
	hasta = {x = 1050.4, y = -1497.0, z = 13.4, yon = 90, dekor = "kaza", skin = 276},

	soygun = {x = 2495.33, y = -1689.4, z = 14.77, yon = 180},
	soygun_ic = {x = 2496.05, y = -1693.6, z = 1014.74, yon = 180, ic = 3, dekor = "soygun"},
	soygun_dis = {x = 2495.33, y = -1683.0, z = 13.5, yon = 0},
	harita = {x = 318.57, y = 1115.21, z = 1083.9, yon = 0, ic = 5, dekor = "cete"},
	savas = {x = 2478.0, y = -1668.0, z = 13.4, yon = 270, dekor = "savas", silah = 30, hava = 4},
	aklama = {x = 2541.7, y = -1304.0, z = 1025.1, yon = 270, ic = 2, dekor = "aklayan"},
	cete = {x = 2352.34, y = -1181.25, z = 1027.98, yon = 180, ic = 5, dekor = "cete"}
}
SIRA = {"nufus", "sokak", "telefon", "cuzdan", "envanter", "atm", "arac", "yarali", "yardim", "isler", "taksi", "hal", "lokanta", "emlak", "insa",
	"sinav", "gbt", "hasta", "soygun", "harita", "savas", "aklama", "cete"}
