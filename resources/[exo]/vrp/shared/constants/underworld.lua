-- Yeraltı katmanı: şehrin yalnız illegal tarafın girebildiği ikinci kopyası.
-- 60000'den büyük olamaz, HUDRadar daha büyük boyutları iç mekân sayıyor.
UNDERWORLD_DIMENSION = 50000

ILLEGAL_MIN_PLAYTIME = 10 * 60 -- dakika
ILLEGAL_STATE_WAIT = 14 * 86400 -- devletten ayrılan bu kadar bekler
ILLEGAL_CLEAN_COST = 25000
ILLEGAL_CLEAN_TIME = 7 * 86400
-- Ortak kazanç formülündeki şans ve performansın ortalaması; tablodaki tutarlar buna bölünür
ILLEGAL_REWARD_MEAN = 1.19

UNDERWORLD_OPEN_HOUR = 19
UNDERWORLD_CLOSE_HOUR = 23
UNDERWORLD_ALWAYS_OPEN_PLAYERS = 15
UNDERWORLD_COMBAT_WAIT = 5 * 60 -- sn
UNDERWORLD_ACTIVE_GATES = 6
UNDERWORLD_RAID_MINUTES = 30
UNDERWORLD_GATES = {
	{2862.3, -1439.8, 11.0, "East Beach"},
	{1955.0, -1095.4, 25.8, "Glen Park"},
	{432.8, -1749.6, 9.0, "Santa Maria"},
	{1225.9, -2346.1, 13.4, "Havalimanı göleti"},
	{2199.4, -1995.0, 13.5, "Willowfield"},
	{1677.3, -2107.4, 13.5, "El Corona"},
	{1484.5, -1888.8, 22.2, "Verdant Bluffs"},
	{2456.6, -1519.0, 24.0, "East Los Santos"},
	{2768.4, -1623.0, 12.2, "East Beach güney"},
	{1789.5, -1109.3, 24.1, "Downtown"},
}

-- rect: x1, y1, x2, y2. walls: duvar yazısı noktaları, istemci en yakın duvarı ışınla bulur
TURF_ZONES = {
	{name = "Ganton", rect = {2222.5, -1852.8, 2632.8, -1628.5}, walls = {
		{2326.9, -1681.6, 14.9}, {2413.8, -1646.8, 14.0}, {2244.5, -1637.6, 15.8}, {2402.3, -1715.3, 14.1}, {2266.7, -1701.1, 13.7}}},
	{name = "Idlewood", rect = {1812.6, -1852.8, 2222.5, -1494}, walls = {
		{2066.0, -1703.5, 14.1}, {1863.9, -1597.3, 14.3}, {2178.8, -1600.0, 14.3}, {2146.5, -1808.5, 16.1}, {1972.3, -1634.4, 16.0}}},
	{name = "Jefferson", rect = {2056.8, -1494, 2266.2, -1126.3}, walls = {
		{2250.3, -1280.2, 25.5}, {2148.9, -1484.9, 26.6}, {2094.9, -1145.1, 26.6}, {2100.8, -1321.9, 26.0}, {2233.3, -1159.7, 25.9}}},
	{name = "Glen Park", rect = {1812.6, -1449.6, 2056.8, -1100.8}, walls = {
		{1939.0, -1114.5, 27.5}, {1906.0, -1113.0, 26.7}, {1913.1, -1361.5, 14.0}, {1832.6, -1309.6, 13.6}, {1987.0, -1281.4, 24.0}}},
	{name = "East Los Santos", rect = {2266.2, -1628.5, 2632.8, -1135}, walls = {
		{2427.2, -1137.3, 34.3}, {2348.4, -1373.2, 24.4}, {2587.4, -1207.5, 57.7}, {2433.6, -1275.1, 24.8}, {2334.7, -1266.1, 28.0}}},
	{name = "Las Colinas", rect = {2056.8, -1126.3, 2747.7, -920.8}, walls = {
		{2576.7, -1070.7, 69.8}, {2066.1, -993.2, 48.8}, {2319.8, -1053.2, 52.5}, {2459.4, -947.7, 80.1}, {2188.8, -1081.4, 43.8}}},
	{name = "Willowfield", rect = {1970.6, -2179.2, 2541.7, -1852.8}, walls = {
		{2238.1, -1906.8, 14.9}, {2522.7, -2019.1, 14.1}, {2333.4, -1943.2, 15.0}, {2437.8, -2020.8, 13.9}, {2479.0, -1963.0, 16.8}}},
	{name = "Playa del Seville", rect = {2703.5, -2126.9, 2959.3, -1852.8}, walls = {
		{2761.9, -2015.6, 13.9}, {2782.4, -1944.3, 13.5}, {2751.9, -1962.8, 13.5}, {2723.8, -2026.7, 12.6}, {2721.7, -1925.3, 12.7}}},
}

function getTurfZoneAt(x, y)
	for id, zone in ipairs(TURF_ZONES) do
		local r = zone.rect
		if x >= r[1] and x < r[3] and y >= r[2] and y < r[4] then return id end
	end
	return nil
end

TURF_WALL_RANGE = 6
TURF_WALL_COOLDOWN = 10 * 60
TURF_MAX_ZONES = 3
TURF_WALLS_TO_ATTACK = 2
TURF_WAR_COST = 5000
TURF_WAR_NOTICE = 3600
TURF_WAR_MIN = 4
TURF_WAR_MAX = 8
TURF_WAR_HOLD = 600 -- sn, toplam üstünlük
TURF_WAR_LENGTH = 1800
TURF_WAR_JOIN = 180
TURF_PROTECTION = 48 * 3600
TURF_SALE_SHARE = 0.10
TURF_TRIBUTE = 1000
TURF_TRIBUTE_TIME = 15 * 60

GANG_CANDIDATE_TIME = 14 * 86400
GANG_MAX_MEMBERS = 16
GANG_MIN_ACTIVE = 4
GANG_DUES = 10000
GANG_LEAVE_WAIT = 7 * 86400
GANG_FOUNDER_MIN_CRIMES = 3

GANG_BASE_COST = 60000
GANG_BASE_UPKEEP = 5000
GANG_BASE_MAX_PARTS = 200
GANG_BASE_SIZE = 25 -- merkezden kenara, metre
GANG_BASE_RAID_PARTS = 3
GANG_BASE_RAID_SHARE = 0.15
GANG_BASE_RAID_WAIT = 48 * 3600
-- Yeraltında havalimanı boştur; düz pist arsa olarak kullanılır
GANG_BASE_PLOTS = {}
for _, y in ipairs({-2493.5, -2593.5}) do
	for i = 0, 5 do GANG_BASE_PLOTS[#GANG_BASE_PLOTS + 1] = {1480 + i * 90, y, 13.55} end
end
GANG_BASE_PARTS = {
	{id = "duvar", name = "Beton duvar", model = 8650, price = 600, defence = true},
	{id = "cit", name = "Tel çit", model = 987, price = 350, defence = true},
	{id = "bariyer", name = "Beton bariyer", model = 1422, price = 150, defence = true},
	{id = "kum", name = "Kum torbası", model = 2060, price = 80, defence = true},
	{id = "sandik", name = "Sandık", model = 2977, price = 120},
	{id = "varil", name = "Varil", model = 1218, price = 60},
	{id = "konteyner", name = "Konteyner", model = 2934, price = 1500, defence = true},
	{id = "masa", name = "Masa", model = 2115, price = 200},
	{id = "kanepe", name = "Kanepe", model = 1753, price = 350},
	{id = "isik", name = "Sokak lambası", model = 1232, price = 300},
	{id = "kasa", name = "Çete kasası", model = 2332, price = 5000, unique = true},
}

-- Kara para aklama
LAUNDER_SHARK_CUT, LAUNDER_SHARK_DAILY = 0.35, 5000
LAUNDER_FRONT_CUT, LAUNDER_FRONT_SHARE = 0.20, 0.30
LAUNDER_GOODS_CUT, LAUNDER_GOODS_MAX = 0.15, 10000
LAUNDER_NIGHT_CUT, LAUNDER_NIGHT_PLAYER, LAUNDER_NIGHT_GROUP = 0.10, 20000, 50000

FAKE_ID_VALID = 7 * 86400
ILLEGAL_USE_KEY = "e"

MINIGAMES.kilit = {minTime = 3000, timeout = 40000}		-- maymuncuk
MINIGAMES.kablo = {minTime = 2500, timeout = 40000}		-- düz kontak
MINIGAMES.isi = {minTime = 6000, timeout = 40000}		-- laboratuvar
MINIGAMES.muhur = {minTime = 2500, timeout = 40000}		-- kimlik baskısı
MINIGAMES.cizgi = {minTime = 3000, timeout = 40000}		-- duvar yazısı
