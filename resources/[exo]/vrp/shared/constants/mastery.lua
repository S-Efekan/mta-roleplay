-- 10. seviye işletmeleri. Meslek başına ad JOBS[...].master içindedir; oyuncu başına tek işletme.
MASTER_PRICE = 80000
MASTER_WORKERS = 5
MASTER_SHARE = 0.10				-- çalışanın işinden işletme kasasına (çalışandan kesilmez)
MASTER_WORKER_BONUS = 0.05		-- çalışanın iş başına ek kazancı
MASTER_IDLE_DAYS = 14
MASTER_CONTRACT_TARGET = 8000	-- günlük sözleşme: ekibin bir günde kazanması gereken tutar
MASTER_CONTRACT_REWARD = 1600
MASTER_CONTRACTS = {
	taksi = "Havalimanı servisi", pizza = "Ofis siparişleri", balikci = "Lokantalara balık", ciftci = "Hal için hasat", kamyoncu = "Uzun dönem taşıma",
	emlakci = "Site satışı", tuccar = "Limandaki toplu mal", avci = "Lokantalarla et sözleşmesi", madenci = "Çimento fabrikası", oduncu = "İnşaat malzemesi siparişi",
}
MASTER_IMPORT_AMOUNT, MASTER_IMPORT_FACTOR = 100, 0.7	-- ithalat deposu: günde bir parti, taban fiyatın bu katı

-- Özel işler: ekibin kazandığı her MASTER_TOKEN_WORK dolar bir iş hakkı verir. İş hakkı ve masrafla başlar, süresi dolunca
-- malı işletme deposuna (goods) ya da parayı kasaya (pay) bırakır. Aralıklar şansa göre çekilir.
-- unit: aynı anda kaç iş yürüyeceğini belirleyen araç/kişi; fiyatlıysa satın alınır, ilki kuruluşta gelir.
MASTER_TOKEN_WORK, MASTER_TOKEN_MAX = 1500, 8
MASTER_DEPOT = 300
MASTER_SALE_FREIGHT = 0.10		-- hale toplu satışta nakliye payı
MASTER_WOOD_FACTOR = 1.2			-- arsa inşaatına satılan kerestenin taban fiyat katı (devletin hazır kerestesi daha pahalı)
MASTER_WORKER_LIMITS = {emlakci = 3}
MASTER_OPS = {
	balikci = {name = "Tekneyi denize gönder", unit = "Tekne", units = 3, price = 12000, cost = 300, minutes = 30, goods = {balik = {15, 35}}},
	ciftci = {name = "Irgata tarla sür", unit = "Irgat", units = 3, price = 6000, cost = 250, minutes = 30, goods = {sebze = {14, 26}, un = {8, 16}}},
	madenci = {name = "Ocakta damar kazdır", unit = "Kazı ekibi", units = 3, price = 10000, cost = 250, minutes = 25, goods = {parca = {10, 22}}},
	oduncu = {name = "Fabrikada kereste biçtir", unit = "Hızar", units = 3, price = 10000, cost = 250, minutes = 25, goods = {kereste = {20, 44}}},
	avci = {name = "Av sahibinden karkas al", unit = "Soğuk oda", units = 2, price = 9000, cost = 300, minutes = 25, goods = {et = {14, 28}}},
	taksi = {name = "Durak taksisini çağrıya çıkar", unit = "Taksi", units = 5, price = 8000, cost = 100, minutes = 20, pay = {300, 700}},
	pizza = {name = "Kuryeyi siparişe yolla", unit = "Kurye", units = 3, price = 4000, cost = 100, minutes = 15, pay = {250, 650}, courier = true},
	emlakci = {name = "Danışmanı müşteriye gönder", unit = "Danışman", units = 3, price = 6000, cost = 200, minutes = 30, pay = {900, 1500}, chance = 50},
}
MASTER_COURIER_PORTIONS, MASTER_COURIER_FACTOR = 8, 1.1		-- kendi lokantandan çıkan paket servis
-- Nakliye şirketi: üç günde bitecek uzun dönem taşıma
MASTER_LONG_TRIPS, MASTER_LONG_DAYS, MASTER_LONG_DEPOSIT, MASTER_LONG_REWARD = 15, 3, 1000, 5000

-- Mülk ilanı: sahibi kendi satarsa devlet, emlak ofisi satarsa ofis payını alır.
LISTING_FEE, LISTING_OFFICE_FEE = 0.05, 0.03
LISTING_MIN, LISTING_MAX = 1000, 5000000
