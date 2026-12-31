-- Ortak ekonomi sabitleri. Gerekçeler: oyun dinamikleri tasarım belgesi ("Kazanç formülü").

BLACK_MONEY_CARRY_LIMIT = 50000		-- üstte taşınabilen en çok kara para
DEATH_MONEY_LOSS = 0.5				-- ölünce düşen nakit ve kara para oranı
NEWBIE_PROTECTION_MINUTES = 5 * 60	-- bu süre boyunca oyuncu soyulamaz, suç da işleyemez
JOB_INCOME_TAX = 0.10				-- legal ve devlet işlerinden kesilir

FIELD_RENT = 1000					-- çiftçinin tarlaya ödediği günlük kira

JOB_XP_MAX_LEVEL = 10
JOB_XP_MAX = 3600					-- 10. seviyenin toplam XP'si
JOB_LEVEL_MAX_BONUS = 0.20
JOB_LEVEL_BETTER_VEHICLE = 3
JOB_LEVEL_BIG_WORK = 5
JOB_LEVEL_SPECIAL_CUSTOMER = 7

JOB_PERFORMANCE_MIN, JOB_PERFORMANCE_MAX = 0.7, 1.3
JOB_PERFECT_SCORE = 0.95			-- minigame puanı bunun üstündeyse XP %25 artar
JOB_PERFECT_XP_FACTOR = 1.25

-- Şans: her iş bittiğinde sunucu bir kez çeker. Olasılıkların toplamı 100'dür.
JOB_LUCK = {
	{chance = 80, factor = 1},
	{chance = 15, factor = 1.5, name = "İyi gün"},
	{chance = 4, factor = 2.5, name = "Büyük iş"},
	{chance = 1, factor = 6, name = "Nadir"},
}
JOB_LUCK_PITY = 40					-- bu kadar iş üst üste şans gelmezse sonraki iş en az "Büyük iş" olur

-- base: bir birim işin taban ücreti, xp: bir birim işin XP'si, master: 10. seviyede kurulabilen işletme
JOBS = {
	pizza = {name = "Pizzacı", base = 100, xp = 4, master = "Pizzacı dükkânı"},
	balikci = {name = "Balıkçı", xp = 3, master = "Balıkhane"},
	taksi = {name = "Taksici", license = "hasDrivingLicense", licenseName = "otomobil", permit = "taksi", base = 200, xp = 6, master = "Taksi durağı"},
	ciftci = {name = "Çiftçi", base = 950, xp = 20, master = "Çiftlik"},
	kamyoncu = {name = "Kamyoncu", license = "hasTruckLicense", licenseName = "ağır vasıta", base = 900, xp = 18, master = "Nakliye şirketi"},
	avci = {name = "Avcı", permit = "av", base = 240, xp = 6, master = "Kasap"},
	madenci = {name = "Madenci", minHours = 5, base = 110, xp = 3, master = "Maden ocağı"},
	oduncu = {name = "Oduncu", base = 135, xp = 4, master = "Kereste fabrikası"},
	emlakci = {name = "Emlakçı", permit = "emlak", xp = 30, master = "Emlak ofisi"},
	tuccar = {name = "Tüccar", permit = "ticaret", xp = 30, master = "İthalat deposu"},
	esnaf = {name = "Esnaf", xp = 2},
	copcu = {name = "Çöpçü", base = 30, xp = 1},
	supurge = {name = "Sokak süpürücü", base = 12, xp = 0.5},
	helikopter = {name = "Helikopter pilotu", base = 900, xp = 18},
	forklift = {name = "Forkliftçi", base = 70, xp = 2},
	hazine = {name = "Hazine avcısı", base = 350, xp = 8},
	boksor = {name = "Boksör", base = 250, xp = 6},
	polis = {name = "Polis", base = 400, xp = 10},
	jandarma = {name = "Jandarma", base = 400, xp = 10},
	doktor = {name = "Doktor", base = 380, xp = 8},
	suc = {name = "Suç", xp = 30, black = true},
	sahteci = {name = "Sahteci", xp = 10, black = true},
}

-- Ruhsat bürosunda satılanlar. exam: soru sayısı, shooting: atış sınavı
PERMITS = {
	balik = {name = "balıkçılık ruhsatı", price = 500, order = 1, text = "Tuttuğun balığı balıkçılara satabilirsin."},
	av = {name = "av ruhsatı", price = 1000, order = 2, shooting = true, text = "Atış sınavını geçince av bölgesinde tüfek verilir."},
	taksi = {name = "taksi ruhsatı", price = 300, order = 3, exam = 5, license = "hasDrivingLicense", text = "5 soruluk sınav. Otomobil ehliyeti ister."},
	ticaret = {name = "ticaret ruhsatı", price = 5000, order = 4, license = "hasDrivingLicense", text = "Toptan hallerden alım satım yaparsın. Otomobil ehliyeti ister."},
	emlak = {name = "emlakçı lisansı", price = 10000, order = 5, exam = 5, minHours = 20, text = "5 soruluk sınav ve 20 saat oyun. Aracı olduğun satıştan %3 alırsın."},
}

-- 5. ve 7. seviyeden sonra bazen çıkan daha kazançlı işler
JOB_SPECIALS = {
	{level = JOB_LEVEL_SPECIAL_CUSTOMER, chance = 10, factor = 1.8, name = "Özel müşteri", text = "1,8"},
	{level = JOB_LEVEL_BIG_WORK, chance = 15, factor = 1.5, name = "Büyük iş", text = "1,5"},
}

-- Balık türleri: şansı ve fiyatı sunucu belirler. reel: kusursuz çekme süresi (sn), share: türlerin (fiyata göre) payı
FISHING_TIERS = {
	{name = "Yaygın", chance = 60, price = {20, 60}, reel = 4, difficulty = 1, share = 0.40},
	{name = "Orta", chance = 27, price = {70, 130}, reel = 6, difficulty = 2, share = 0.25},
	{name = "Nadir", chance = 10, price = {150, 350}, reel = 9, difficulty = 3, share = 0.20},
	{name = "Çok nadir", chance = 2.5, price = {600, 1200}, reel = 14, difficulty = 4, share = 0.10},
	{name = "Efsane", chance = 0.5, price = {2000, 4000}, reel = 20, difficulty = 5, share = 0.05},
}

-- Seviye eğrisi: 3. seviye 178, 5. seviye 711, 7. seviye 1.600, 10. seviye 3.600 XP
function getJobXPForLevel(level)
	return math.floor(JOB_XP_MAX * ((level - 1) / (JOB_XP_MAX_LEVEL - 1)) ^ 2 + 0.5)
end

function getJobLevelFromXP(xp)
	for level = JOB_XP_MAX_LEVEL, 2, -1 do
		if xp >= getJobXPForLevel(level) then return level end
	end
	return 1
end

function getJobLevelFactor(level)
	return 1 + JOB_LEVEL_MAX_BONUS * (level - 1) / (JOB_XP_MAX_LEVEL - 1)
end

-- Minigame puanını (0-1) ödeme çarpanına çevirir.
function getPerformanceFromScore(score)
	return JOB_PERFORMANCE_MIN + (JOB_PERFORMANCE_MAX - JOB_PERFORMANCE_MIN) * math.max(0, math.min(1, score))
end

-- Minigame türleri; ekranını arayuz resource'u çizer.
-- minTime: bundan hızlı gelen sonuç kabul edilmez (ms), timeout: bu sürede sonuç gelmezse puan 0 olur.
MINIGAMES = {
	balik = {minTime = 3000, timeout = 60000},
	odun = {minTime = 2000, timeout = 40000},
	maden = {minTime = 1500, timeout = 40000},
	av = {minTime = 1500, timeout = 40000},
	tarla = {minTime = 4000, timeout = 60000},
	firin = {minTime = 1500, timeout = 30000},		-- pizzayı doğru anda çıkar
	yuk = {minTime = 2500, timeout = 60000},		-- yükü dengeli yerleştir
	siparis = {minTime = 2000, timeout = 40000},	-- malzemeyi sipariş sırasına göre koy
}

-- eXo'nun balıklarının Türkçe adları (Id sırasıyla). Veritabanı sütunu latin1 olduğu için burada durur.
FISH_NAMES = {
	"Beyaz orkinos",
	"Hamsi",
	"Çapak balığı",
	"Cüce yayın",
	"Sazan",
	"Kedi balığı",
	"Tatlı su iskorpiti",
	"Altın uskumru",
	"Yılan balığı",
	"Pisi balığı",
	"Ringa",
	"Alabalık levreği",
	"Gelincik",
	"Mürekkep balığı",
	"Levrek",
	"Turna",
	"Balon balığı",
	"Gökkuşağı alabalığı",
	"Barbun",
	"Resif levreği",
	"Somon",
	"Kum balığı",
	"Sardalya",
	"Deniz hıyarı",
	"Mavi levrek",
	"Kara levrek",
	"Ahtapot",
	"Taş balığı",
	"Mersin balığı",
	"Ay balığı",
	"Dev deniz hıyarı",
	"Kaplan alabalık",
	"Çiklet",
	"Ton balığı",
	"Camgöz levrek",
	"Disk balığı",
	"Damla balığı",
	"Pullu ejder balığı",
	"Gölge somon",
	"Çamur uskumrusu",
	"Kılıç balığı",
	"Hint cam yayını",
	"Orman zıpzıpı",
	"Çamur çöpçüsü",
	"Samur balığı",
	"Göl alabalığı",
	"Tatlı su gelinciği",
	"Karaburun",
	"Kızılkanat",
	"Kızılgöz",
	"Kocaağız",
	"İnci balığı",
	"Üç dikenli balık",
	"Hayalet balığı",
	"Tatlı su levreği",
	"Sudak",
	"Çizgili mercan",
	"Orfoz",
	"Sarıağız",
	"Somon ringası",
	"Kılıç dişli balık",
	"Fener balığı",
	"Engerek balığı",
	"Çekiç çeneli balık",
	"Testere karın",
	"Işıklı ringa",
	"İri pullu balık",
	"Uzun kuyruklu berlam",
	"Üç ayaklı balık",
	"Oltacı balığı",
	"Kürek balığı",
	"Morina",
	"Mutant sardalya",
	"Mutant sazan",
	"Akrep sazan",
}
