-- Lokanta sistemi: eXo'nun yemek dükkânlarını oyuncu satın alıp işletir.
-- seats: aynı anda oturan misafir, rent: günlük kira, dishes: menüdeki en çok yemek, storage: depo (birim)
RESTAURANT_TYPES = {
	bufe = {name = "Büfe", price = 40000, seats = 4, rent = 600, dishes = 4, storage = 200},
	lokanta = {name = "Lokanta", price = 90000, seats = 8, rent = 1400, dishes = 6, storage = 400},
	restoran = {name = "Restoran", price = 160000, seats = 12, rent = 2400, dishes = 9, storage = 700},
}
-- eXo dükkân türü (SHOP_TYPES) - mekân türü
RESTAURANT_SHOP_TYPES = {[1] = "bufe", [4] = "bufe", [2] = "lokanta", [3] = "restoran"}
RESTAURANT_EXCLUDED = {[27] = true}		-- Idlewood pizzacısı: pizzacılık mesleğinin yeri

-- recipe: bir porsiyonun harcadığı birim. price: misafirin normal bulduğu fiyat
RESTAURANT_DISHES = {
	tost = {name = "Tost", recipe = {un = 0.6, et = 0.3}, price = 45, health = 30},
	salata = {name = "Salata", recipe = {sebze = 1}, price = 45, health = 30},
	corba = {name = "Çorba", recipe = {sebze = 0.8, un = 0.4}, price = 50, health = 35},
	pide = {name = "Pide", recipe = {un = 1, et = 0.45}, price = 70, health = 50},
	kofte = {name = "Izgara köfte", recipe = {et = 0.8, sebze = 0.4}, price = 82, health = 60},
	balik = {name = "Balık tabağı", recipe = {balik = 1, sebze = 0.5}, price = 98, health = 75},
	biftek = {name = "Biftek", recipe = {et = 1.1, sebze = 0.3}, price = 100, health = 80},
	kahve = {name = "Kahve", recipe = {kahve = 0.25}, price = 22, health = 10, drink = true},
	mesrubat = {name = "Meşrubat", recipe = {icecek = 0.5}, price = 20, health = 10, drink = true},
}
RESTAURANT_DISH_ORDER = {"tost", "salata", "corba", "pide", "kofte", "balik", "biftek", "kahve", "mesrubat"}
RESTAURANT_GOODS = {"un", "sebze", "et", "balik", "icecek", "kahve"}

RESTAURANT_PRICE_MIN, RESTAURANT_PRICE_MAX = 0.6, 1.8	-- normal fiyatın katı olarak menü fiyatı sınırı
RESTAURANT_GUESTS_PER_PLAYER = 3		-- çevrimiçi oyuncu başına saatlik misafir
RESTAURANT_GUESTS_MIN = 12				-- boş sunucuda bile saatlik toplam misafir
RESTAURANT_ORDER_WAIT = 60				-- misafir siparişi bu kadar bekler (sn)
RESTAURANT_STAFF_FEE = 5				-- NPC personelin misafir başına ücreti
RESTAURANT_WORKER_SHARE = 0.15			-- oyuncu çalışanın hazırladığı hesaptan payı
RESTAURANT_NPC_LIMIT = 60				-- aynı anda görünen en çok misafir
RESTAURANT_DRIVER_RATE, RESTAURANT_DRIVER_MIN = 0.15, 300
RESTAURANT_INSURANCE = 0.7
RESTAURANT_IDLE_DAYS = 14				-- bu kadar gün açılmayan mekân devlete döner
