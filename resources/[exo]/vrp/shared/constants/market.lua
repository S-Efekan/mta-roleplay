-- Mallar ve toptan haller. base: denge fiyatı ($/birim), weight: araçta kapladığı yer, spoil: bozulma süresi (gün)
MARKET_GOODS = {
	un = {name = "Un", base = 14, used = true},
	sebze = {name = "Sebze", base = 18, used = true, spoil = 3},
	et = {name = "Et", base = 32, used = true, spoil = 3},
	balik = {name = "Balık", base = 30, used = true, spoil = 3},
	icecek = {name = "İçecek", base = 16, used = true},
	parca = {name = "Tamir parçası", base = 40, used = true},
	kereste = {name = "Kereste", base = 20, used = true},
	kumas = {name = "Kumaş", base = 28},
	kahve = {name = "Kahve çekirdeği", base = 34},
	elektronik = {name = "Elektronik", base = 48, weight = 1.5},
	mobilya = {name = "Mobilya", base = 75, weight = 3},
	sarap = {name = "Şarap", base = 45, weight = 1.5},
	antika = {name = "Antika", base = 90, weight = 2.5},
}
MARKET_ORDER = {"un", "sebze", "et", "balik", "icecek", "parca", "kereste", "kumas", "kahve", "elektronik", "mobilya", "sarap", "antika"}

-- cheap: orada bol, expensive: orada kıt olan mallar. Konumlar eXo'nun yük noktalarının yanında.
MARKET_HALLS = {
	ls = {name = "Los Santos limanı", x = 2409.5, y = -2441.5, z = 13.6, cheap = {"balik", "kumas", "mobilya"}, expensive = {"sebze", "sarap", "kereste"}},
	sf = {name = "San Fierro limanı", x = -1734.5, y = 87.0, z = 3.55, cheap = {"elektronik", "balik", "parca"}, expensive = {"et", "un", "antika"}},
	lv = {name = "Las Venturas hali", x = 1600.0, y = 2294.0, z = 10.82, cheap = {"icecek", "antika"}, expensive = {"balik", "kahve", "mobilya", "elektronik"}},
	bb = {name = "Blueberry hali", x = 84.5, y = -250.3, z = 1.58, cheap = {"sebze", "un", "sarap"}, expensive = {"parca", "elektronik", "kumas"}},
	ap = {name = "Angel Pine hali", x = -1973.5, y = -2432.6, z = 30.6, cheap = {"et", "kereste", "kahve"}, expensive = {"icecek", "kumas", "antika"}},
}
MARKET_HALL_ORDER = {"ls", "sf", "lv", "bb", "ap"}

MARKET_PRICE_MIN, MARKET_PRICE_MAX = 0.65, 1.5
MARKET_STOCK_TARGET = 400			-- aktif tüccar başına denge stoğu
MARKET_SELL_RATIO = 0.95			-- hal alırken bu kadarını öder
MARKET_FUEL_COST = 0.05				-- metre başına $, karşılaştırma ekranındaki tahmin için
MARKET_MIN_TRIP = 50				-- XP ve usta işletmesi için en az satılan birim

-- Aracın taşıdığı birim. Listede olmayan araç yük alamaz.
CARGO_CAPACITY = {
	[478] = 120, [422] = 80, [600] = 60, [543] = 80, [605] = 80, [554] = 100, [482] = 120, [440] = 120, [413] = 120, [459] = 120, [418] = 90,
	[498] = 200, [609] = 200, [414] = 200, [499] = 200, [456] = 260, [455] = 300, [578] = 320, [573] = 200, [508] = 120,
}
MARKET_RENTAL_MODEL, MARKET_RENTAL_PRICE = 413, 400

-- stock / target oranından fiyat katsayısı: boş depo 1,5, denge 1, iki kat stok 0,65
function getMarketPriceFactor(ratio)
	local factor = ratio <= 1 and MARKET_PRICE_MAX - (MARKET_PRICE_MAX - 1) * ratio or 1 - (1 - MARKET_PRICE_MIN) * (ratio - 1)
	return math.max(MARKET_PRICE_MIN, math.min(MARKET_PRICE_MAX, factor))
end
