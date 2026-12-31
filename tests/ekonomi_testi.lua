-- Ekonomi ve legal mesleklerin gerçek sunucuda çalışan denemeleri. Kullanımı sunucu_testi.lua ile aynı; komut: "ekotest".
local failed = 0
local function check(name, ok)
	if not ok then failed = failed + 1 end
	outputServerLog((ok and "[TEST] ok   " or "[TEST] HATA ") .. name)
end

EkonomiTest = {steps = {}}
function EkonomiTest.add(name, fn) table.insert(EkonomiTest.steps, {name, fn}) end

-- Veritabanında gerçek karakter, oyunda taklit oyuncu. DatabasePlayer ve Player yöntemlerini aynen kullanır.
function EkonomiTest.player(id, hours)
	sql:queryExec("INSERT IGNORE INTO ??_account (Id, Name) VALUES (?, ?)", sql:getPrefix(), id, "eko_test_" .. id)
	sql:queryExec("INSERT IGNORE INTO ??_character (Id) VALUES (?)", sql:getPrefix(), id)
	local player = DatabasePlayer:new(id)
	player:load(true)
	player.sent = {}
	for name, fn in pairs(Player) do
		if type(fn) == "function" and rawget(DatabasePlayer, name) == nil and not name:find("^send") then player[name] = fn end
	end
	player.isActive = function() return true end
	player.setPrivateSync = function(_, k, v) player.sync = player.sync or {} player.sync[k] = v end
	player.setPublicSync = player.setPrivateSync
	player.triggerEvent = function(_, ...) table.insert(player.sent, {...}) end
	player.isDead = function() return false end
	player.getPlayTime = function() return (hours or 20) * 60 end
	player.setPlayerMoney = nil
	for _, name in ipairs({"sendError", "sendInfo", "sendSuccess", "sendWarning", "sendShortMessage", "sendMessage"}) do
		player[name] = function(_, text) player.message = text end
	end
	player.setMoney = function(self, money) self.m_Money = money end
	player.givePoints = function() end
	player.setWalkingStyle = function() end
	player.startNavigationTo = function() end
	player.getPosition = function() return Vector3(0, 0, 3) end
	player.getInterior = function() return 0 end
	player.getDimension = function() return 0 end
	player.getName = function() return "test" .. id end
	player.getLocale = function() return "de" end
	return player
end

EkonomiTest.add("para ve XP", function()
	local p = EkonomiTest.player(900001)
	p.m_BlackMoney, p.m_JobXP, p.m_Permits, p.m_BadLuck = 0, {}, {}, 0
	check("kara para verildi", p:giveBlackMoney(1500.7, "deneme") == 1500 and p:getBlackMoney() == 1500)
	check("yetmeyince alınmıyor", p:takeBlackMoney(1501) == false and p:getBlackMoney() == 1500)
	check("eksi ve NaN reddedildi", p:giveBlackMoney(-5) == 0 and p:takeBlackMoney(-5) == false and p:giveBlackMoney(0 / 0) == 0)
	check("taşıma sınırı", p:giveBlackMoney(60000) == 48500 and p:getBlackMoney() == 50000)
	local q = EkonomiTest.player(900002)
	q.m_BlackMoney = 0
	check("elden ele", p:transferBlackMoney(q, 20000) and p:getBlackMoney() == 30000 and q:getBlackMoney() == 20000)
	check("alıcıya sığmıyorsa geçmiyor", p:transferBlackMoney(q, 30000) and not q:transferBlackMoney(q, 1) and q:getBlackMoney() == 50000)
	check("el koyma", q:seizeBlackMoney() == 50000 and q:getBlackMoney() == 0)
	check("seviye eşikleri", getJobXPForLevel(3) == 178 and getJobXPForLevel(5) == 711 and getJobXPForLevel(7) == 1600 and getJobXPForLevel(10) == 3600
		and getJobLevelFromXP(177.9) == 2 and getJobLevelFromXP(178) == 3 and getJobLevelFromXP(99999) == 10)
	p:giveJobXP("pizza", 711) p:setPermit("av", true) p.m_BlackMoney = 123 p:saveEconomy()
	local again = sql:queryFetchSingle("SELECT * FROM ??_player_economy WHERE Id = 900001", sql:getPrefix())
	check("kayıt ve yükleme", again.BlackMoney == 123 and fromJSON(again.JobXP).pizza == 711 and fromJSON(again.Permits).av == true and p:getJobXPLevel("pizza") == 5)
	check("yeni oyuncu koruması", EkonomiTest.player(900003, 4.9):isNewbieProtected() and not p:isNewbieProtected())

	local sum, counts, bad = 0, {}, 0
	for i = 1, 100000 do local f, _ f, _, bad = PlayerEconomy.drawLuck(bad, 1) sum = sum + f counts[f] = (counts[f] or 0) + 1 end
	check(("şans ortalaması 1,185 civarı (%.3f)"):format(sum / 100000), math.abs(sum / 100000 - 1.185) < 0.03 and counts[6] > 700 and counts[6] < 1300)
	check("40 şanssız işten sonra büyük iş", PlayerEconomy.drawLuck(40) == 2.5)

	local bank = p:getBankMoney()
	local paid = p:payForJob("pizza", {performance = 9, noLuck = true})
	check("ödeme: taban x performans x seviye - vergi", paid == math.floor(100 * 1.3 * getJobLevelFactor(5) * 0.9) and p:getBankMoney() == bank + paid)
	check("XP iş başına", p:getJobXP("pizza") == 715)
	local before = p:getBlackMoney()
	check("suç kara para öder", p:payForJob("suc", {base = 1000, noLuck = true}) == 1000 and p:getBlackMoney() == before + 1000)
end)

EkonomiTest.add("ruhsat, sınav, minigame", function()
	local p = EkonomiTest.player(900004, 30)
	p.m_Permits, p.m_ExamRetry = {}, nil
	p.isWithin = nil
	local screens = ScreenManager:getSingleton()
	local passed
	Exam.start(p, "kural", "Deneme", function(_, ok) passed = ok end)
	for i = 1, 5 do
		local data = p.sent[#p.sent][3]
		local question, choice = data.baslik
		for _, q in ipairs(EXAMS.kural) do if q[1] == question then for _, row in ipairs(data.satirlar) do if row.ad == q[2] then choice = row.id end end end end
		screens.m_Handlers[p].sinav(p, "cevap", {id = choice})
	end
	check("sınavı bilen geçiyor", passed == true)
	Exam.start(p, "kural", "Deneme", function(_, ok) passed = ok end)
	for i = 1, 5 do
		local data = p.sent[#p.sent][3]
		local choice
		for _, q in ipairs(EXAMS.kural) do if q[1] == data.baslik then for _, row in ipairs(data.satirlar) do if row.ad ~= q[2] then choice = row.id end end end end
		screens.m_Handlers[p].sinav(p, "cevap", {id = choice})
	end
	check("bilmeyen kalıyor ve bekliyor", passed == false and Exam.start(p, "kural", "x", function() end) == false)
	local office = PermitOffice:getSingleton()
	BankServer.get("server.bank"):transferMoney({p, true}, 10000, "deneme", "x", "y")
	local money = p:getBankMoney()
	office:grant(p, "balik")
	check("ruhsat ücreti", p:hasPermit("balik") and p:getBankMoney() == money - 500)
	p.m_HasDrivingLicense = false
	check("ehliyetsiz ticaret ruhsatı yok", office:getMissing(p, PERMITS.ticaret) ~= nil)
	local result
	local games = JobMinigame:getSingleton()
	games:start(p, "odun", {job = "oduncu"}, function(_, s) result = s end)
	local realIsElement = isElement
	isElement = function(value) return value == p or realIsElement(value) end
	games:onResult(p, games.m_Sessions[p].id, 1)
	isElement = realIsElement
	check("fazla hızlı sonuç 0 sayılıyor", result == 0)
end)

EkonomiTest.add("balık", function()
	local fishing = Fishing:getSingleton()
	local all, counts = {}, {}
	for _, fish in pairs(Fishing.Fish) do table.insert(all, fish) end
	check("75 tür, Türkçe ad", #all == 75 and Fishing.Fish[23].Name_DE == "Sardalya")
	local sum = 0
	for i = 1, 50000 do
		local fish = fishing:drawFish(all, 0)
		counts[fish.Tier] = (counts[fish.Tier] or 0) + 1
		local size = fishing:getFishSize(fish.Id, 0.5)
		if size < fish.Size[1] or size > fish.Size[2] then error("boy " .. size) end
		sum = sum + fishing:getFishPrice(fish.Id, size)
	end
	check(("tür oranları (%d/%d/%d/%d/%d), balık başına %d $"):format(counts[1], counts[2], counts[3], counts[4], counts[5], sum / 50000), math.abs(counts[1] / 500 - 60) < 1.5 and math.abs(counts[5] / 500 - 0.5) < 0.2)
	local caveOnly = {Fishing.Fish[28]}
	check("yalnız efsane olan yerde her atış efsane değil", (function() local n = 0 for i = 1, 5000 do if fishing:drawFish(caveOnly, 0) then n = n + 1 end end return n < 60 end)())
end)

EkonomiTest.add("hal", function()
	local market = Market:getSingleton()
	local p = EkonomiTest.player(900005, 30)
	p.m_Permits = {ticaret = true}
	p.m_JobXP = {}
	market.m_Events, market.m_Traders = {}, {}
	for hall, goods in pairs(market.m_Halls) do for good, entry in pairs(goods) do entry.Stock = market:getEquilibrium(hall, good) end end
	check("bölge farkı", market:getPrice("bb", "sebze") < market:getPrice("ls", "sebze") * 0.8)
	local low, high = math.huge, 0
	for _, stock in ipairs({0, 200, 400, 5000}) do market.m_Halls.ls.un.Stock = stock local f = market:getPrice("ls", "un") / MARKET_GOODS.un.base low, high = math.min(low, f), math.max(high, f) end
	check("fiyat %65-%150 arasında", math.abs(low - 0.65) < 0.001 and math.abs(high - 1.5) < 0.001)
	market.m_Halls.ls.un.Stock = 400
	check("aynı halde al-sat zararı", market:getTotal("ls", "un", 100, true) > (function() market:changeStock("ls", "un", -100) local v = market:getTotal("ls", "un", 100, false) market:changeStock("ls", "un", 100) return v end)())

	-- Gerçek araçla sefer
	local vehicle = TemporaryVehicle.create(414, 0, 0, 5)
	vehicle.m_CargoRenter = p
	Cargo.findVehicle = (function(old) return function(player, ...) if player == p then return vehicle end return old(player, ...) end end)(Cargo.findVehicle)
	market.open = (function(old) return function(self, player, ...) if player ~= p then return old(self, player, ...) end end end)(market.open)
	BankServer.get("server.bank"):transferMoney({p, true}, 50000, "deneme", "x", "y")
	local start = p:getBankMoney()
	market:buy(p, "ap", "et", 999)
	check("araç sığasını aşmıyor", Cargo.getAmount(vehicle, "et") == 200 and Cargo.getFree(vehicle) == 0)
	market:sell(p, "sf", "et", 200)
	local profit = p:getBankMoney() - start
	check(("200 birim et seferi: %d $ kâr"):format(profit), profit > 700 and profit < 4000)
	check("sefer 30 XP", p:getJobXP("tuccar") == 30)
	-- Bütün hallerin en iyi seferleri, dinlenmiş piyasada
	local book, list = {}, {}
	for hall in pairs(MARKET_HALLS) do for good, entry in pairs(market.m_Halls[hall]) do entry.Stock = market:getEquilibrium(hall, good) end end
	for hall in pairs(MARKET_HALLS) do local prices = {} for good in pairs(MARKET_GOODS) do prices[good] = market:getPrice(hall, good) end book[hall] = {prices = prices, time = 0} end
	local routes, sum = market:getRoutes(book, 200), 0
	for i = 1, 10 do sum = sum + routes[i].profit end
	check(("en iyi 10 seferin ortalaması %d $, en iyisi %s %s-%s %d $"):format(sum / 10, routes[1].good, routes[1].from, routes[1].to, routes[1].profit), sum / 10 > 1000 and sum / 10 < 3000)
	market:recordPrices(p, "ls")
	check("defter kaydı", market:getBook(900005).ls.prices.un ~= nil)
	check("gerçek ekran yolu", pcall(Market.openBook, market, setmetatable({getPosition = function() return Vector3(0, 0, 0) end}, {__index = p})))
	vehicle:destroy()
	market:startEvent()
	market:hourly()
	check("saatlik tur ve kayıt", #sql:queryFetch("SELECT * FROM ??_market", sql:getPrefix()) == 5 * 13)
end)

EkonomiTest.add("lokanta", function()
	local manager = RestaurantManager:getSingleton()
	for _, old in ipairs(manager:getOwned(900006)) do manager:close(old) end -- yarıda kalan önceki denemeden
	local p = EkonomiTest.player(900006)
	p.m_JobXP = {}
	local shop
	for id, s in pairs(ShopManager.Map) do if s.m_RestaurantType == 2 and not RESTAURANT_EXCLUDED[id] and not manager:getFromShop(s) then shop = s break end end
	check("satılık lokanta var", shop ~= nil)
	BankServer.get("server.bank"):transferMoney({p, true}, 200000, "deneme", "x", "y")
	local before = p:getBankMoney()
	local r = manager:buy(p, shop)
	check("mekân alındı", r ~= nil and p:getBankMoney() == before - 90000)
	r.m_Menu = {pide = 70, kofte = 82, kahve = 22, mesrubat = 20, salata = 45, tost = 45}
	for _, good in ipairs(RESTAURANT_GOODS) do r:addStock(good, 30) end
	check("depo ve puan: " .. math.floor(r:getRating()), r:getRating() > 40 and r:getRating() <= 100)
	local till = r:getTill():getMoney()
	local guests = 0
	for i = 1, 8 do if r:addGuest() then guests = guests + 1 end end
	check("8 koltuk doldu: " .. guests, guests >= 6 and r:addGuest() ~= 9)
	for i in pairs(r.m_Guests) do r:serve(i, 1, p) end
	check(("misafir geliri %d $, ciro %d $"):format(r:getTill():getMoney() - till, r:getDailyTurnover()), r:getTill():getMoney() > till and manager:getDailyTurnover(p) == r:getDailyTurnover())
	check("esnaf XP", p:getJobXP("esnaf") == guests * 2)
	r:addStock("et", 5)
	r.m_Stock.et[1][2] = 0
	check("eski et bozuldu", r:spoil(getRealTime().timestamp) > 0)
	-- Sipariş panosu ve NPC sürücü
	r.m_Standing = {un = {amount = 150, price = 18}}
	manager:placeOrders(r)
	local order = sql:queryFetchSingle("SELECT * FROM ??_supply_orders WHERE ShopId = ?", sql:getPrefix(), shop:getId())
	check("eksik mal panoda", order and order.Good == "un" and order.Amount > 50)
	p:transferBankMoney(r:getTill(), 20000, "deneme", "x", "y")
	r.m_Driver = true
	manager:placeOrders(r)
	check("sürücü yolda", #manager.m_Runs == 1 and isElement(manager.m_Runs[1].vehicle))
	till = r:getTill():getMoney()
	-- Soygun: sahibi yapamaz, illegal oyuncu minigame ile yapar
	local thief = EkonomiTest.player(900013, 20)
	thief.isIllegal, p.isIllegal = function() return true end, function() return true end
	thief.isActive = function() return false end
	thief.m_BlackMoney, thief.m_JobXP = 0, {}
	manager:tryRobRun(p, manager.m_Runs[1])
	check("sahibi kendi sürücüsünü soyamaz", not JobMinigame:getSingleton():isPlaying(p))
	manager:tryRobRun(thief, manager.m_Runs[1])
	check("soygun minigame ister", JobMinigame:getSingleton():isPlaying(thief) and #manager.m_Runs == 1)
	JobMinigame:getSingleton():clear(thief)
	local value = manager:robRun(manager.m_Runs[1].vehicle)
	check("soygunda sigorta", value and #manager.m_Runs == 0 and math.abs(r:getTill():getMoney() - till - math.floor(value * 0.7)) <= 1)
	manager:placeOrders(r)
	local run = table.remove(manager.m_Runs)
	local stock = r:getStock("un")
	manager:finishRun(run)
	check("sürücü malı getirdi", r:getStock("un") == stock + run.amount)
	-- Tüccar teslimi
	r.m_Driver, r.m_Standing = false, {sebze = {amount = 200, price = 22}}
	manager:placeOrders(r)
	local vehicle, trader = TemporaryVehicle.create(414, 0, 0, 5), EkonomiTest.player(900007)
	trader.m_Permits.ticaret = true
	Cargo.change(vehicle, "sebze", 60)
	manager.getDeliveryTarget = function() return r, vehicle end
	manager.openDelivery = function() end
	order = sql:queryFetchSingle("SELECT * FROM ??_supply_orders WHERE ShopId = ?", sql:getPrefix(), shop:getId())
	before = trader:getBankMoney()
	manager:deliver(trader, order.Id)
	check("tüccar teslim etti", trader:getBankMoney() == before + 60 * 22 and Cargo.getAmount(vehicle, "sebze") == 0)
	manager.getDeliveryTarget, manager.openDelivery = nil, nil
	vehicle:destroy()
	-- Kira ve kayıt
	r.m_LastRent = 0
	check("kira alındı", r:chargeRent(getRealTime().timestamp) and r.m_Unpaid == 0)
	manager:minute()
	manager:hourly()
	for _, name in ipairs{"openManage", "openSale", "openHere"} do check(name, pcall(manager[name], manager, p, name == "openManage" and r or shop)) end
	check("tezgâh", manager:openCounter(p, shop))
	EkonomiTest.shop, EkonomiTest.owner, EkonomiTest.restaurant = shop, p, r
end)

EkonomiTest.add("inşa ve emlak", function()
	local building, estate, p = Building:getSingleton(), RealEstate:getSingleton(), EkonomiTest.player(900008)
	p.m_JobXP = {}
	if estate.m_Plots[9] then estate:clearPlot(9) end
	BankServer.get("server.bank"):transferMoney({p, true}, 400000, "deneme", "x", "y")
	check("arsa alındı", estate:buyPlot(p, 9))
	check("ikinci arsa yok", not estate:buyPlot(p, 8))
	local area = building:getArea("plot", 9)
	area.plot.Wood = 100
	p.getPosition = function() return Vector3(PLOTS[9].x, PLOTS[9].y, PLOTS[9].z) end
	local editing, before = {type = "plot", id = 9}, p:getBankMoney()
	local house = building:place(p, editing, area, 3415, PLOTS[9].x, PLOTS[9].y, PLOTS[9].z, 90)
	check("kulübe: 100 depodan, 100 hazır", house and before - p:getBankMoney() == 8000 + 100 * 30 and area.plot.Wood == 0)
	check("sınır dışına konmaz", not building:place(p, editing, area, 1408, PLOTS[9].x + 30, PLOTS[9].y, PLOTS[9].z, 0))
	check("ikinci ev konmaz", not building:place(p, editing, area, 3417, PLOTS[9].x, PLOTS[9].y, PLOTS[9].z, 0))
	check("sayı olmayan konum", not building:place(p, editing, area, 1408, "a", 0 / 0, 1, 0))
	check("katalog dışı model", not building:place(p, editing, area, 1337, PLOTS[9].x, PLOTS[9].y, PLOTS[9].z, 0))
	check("arsa evinin içi", building:getArea("plotHouse", 9) ~= nil)
	local fence = building:place(p, editing, area, 1408, PLOTS[9].x + 5, PLOTS[9].y, PLOTS[9].z, 0)
	before = p:getBankMoney()
	check("parça kaldırıldı", building:remove(p, fence) and p:getBankMoney() == before + 20 and building:countObjects("plot", 9) == 1)
	-- Lokanta sandalyesi: misafir oturur
	local r, shop, owner = EkonomiTest.restaurant, EkonomiTest.shop, EkonomiTest.owner
	local e = shop.m_EntryPosition
	owner.getPosition = function() return e end
	check("mekâna sandalye", building:place(owner, {type = "restaurant", id = shop:getId()}, building:getArea("restaurant", shop:getId()), 2310, e.x + 2, e.y, e.z, 0) and r:getSeats()[1].sit and #r:getSeats() == 8)
	-- Emlakçı
	p.m_Permits.emlak = true
	local offers = estate:getClientOffers(p)
	check("alıcı teklifleri", type(offers) == "table")
	local sum, n = 0, 0
	for _, h in pairs(HouseManager:getSingleton().m_Houses) do if not h.m_Owner then sum, n = sum + estate:getClientBase({price = h.m_Price, distance = 1200}), n + 1 end end
	check(("emlakçı işi ortalama tabanı %d $"):format(sum / n), sum / n > 600 and sum / n < 1300)
	p.getPosition = nil
	p.getPosition = function() return Vector3(1485, -1765, 18) end
	offers = estate:getClientOffers(p)
	if #offers == 0 then p.m_RealtorOffers = nil offers = estate:getClientOffers(p) end
	check("belediyeden 3 alıcı", #offers == 3)
	-- Blip gerçek oyuncu elementi ister; taklit oyuncu tablodur.
	local newBlip = Blip.new
	Blip.new = function(class, icon, x, y) return newBlip(class, icon, x, y, root, 1) end
	estate:startClient(p, offers[1])
	Blip.new = newBlip
	estate.m_Clients[p].limit = 1.06
	before = p:getBankMoney()
	estate:finishClient(p, 1.05)
	check("satış payı", p:getBankMoney() > before and p:getJobXP("emlakci") >= 30 and not estate.m_Clients[p])
	-- Vergi: önce ödenir, üç kez ödenmezse arsa gider
	before = p:getBankMoney()
	local get = DatabasePlayer.get -- taklit oyuncu element değil, çevrimdışı sayılmasın
	DatabasePlayer.get = function(id) if id == p:getId() then return p, false end return get(id) end
	estate:collectTaxes()
	check("arsa vergisi %1", before - p:getBankMoney() == 400)
	p:transferBankMoney(BankServer.get("server.bank"), p:getBankMoney(), "deneme", "x", "y")
	for i = 1, 3 do estate:collectTaxes() end
	DatabasePlayer.get = get
	check("ödenmeyen arsa döndü", not estate.m_Plots[9] and building:countObjects("plot", 9) == 0)
	check("büro ekranı", pcall(estate.open, estate, p))
	RestaurantManager:getSingleton():close(r)
	check("mekân devri", not RestaurantManager:getSingleton():getFromShop(shop) and building:countObjects("restaurant", shop:getId()) == 0)
end)

EkonomiTest.add("çevrimdışı mülk sahibi", function()
	local estate = RealEstate:getSingleton()
	local function bank(id)
		local player = DatabasePlayer:new(id)
		player:load(true)
		local money = player:getBankMoney()
		delete(player)
		return money
	end
	EkonomiTest.player(900014) -- kaydı açar
	DatabasePlayer.Map[900014] = nil
	BankServer.get("server.bank"):transferMoney({"player", 900014, true}, 1000, "deneme", "x", "y")
	if estate.m_Plots[8] then estate:clearPlot(8) end
	estate:createPlot(8, 900014, 0, {}).save()
	local start = bank(900014)
	estate:collectTaxes()
	check("çevrimdışı sahipten vergi", start - bank(900014) == 400)
	local player = DatabasePlayer:new(900014)
	player:load(true)
	player:transferBankMoney(BankServer.get("server.bank"), player:getBankMoney(), "deneme", "x", "y")
	delete(player)
	for i = 1, 3 do estate:collectTaxes() end
	check(("çevrimdışı sahibin arsası döndü, bedeli yattı: %d"):format(bank(900014)), not estate.m_Plots[8] and bank(900014) == 20000)
	check("çevrimdışı mesaj", #sql:queryFetch("SELECT Id FROM ??_offlineMessage WHERE PlayerId = 900014", sql:getPrefix()) >= 4)
	player = DatabasePlayer:new(900014)
	player:load(true)
	player:transferBankMoney(BankServer.get("server.bank"), 20000, "deneme", "x", "y")
	delete(player)
end)

EkonomiTest.add("usta işletmesi", function()
	local mastery = Mastery:getSingleton()
	if mastery.m_Businesses[900009] then mastery:close(mastery.m_Businesses[900009]) end
	local boss, worker = EkonomiTest.player(900009), EkonomiTest.player(900010)
	BankServer.get("server.bank"):transferMoney({boss, true}, 100000, "deneme", "x", "y")
	boss.m_JobXP, worker.m_JobXP = {taksi = 3599}, {}
	check("9. seviyede kurulmaz", not mastery:found(boss, "taksi"))
	boss.m_JobXP.taksi = 3600
	local before = boss:getBankMoney()
	local business = mastery:found(boss, "taksi")
	check("taksi durağı 80.000 $", business and before - boss:getBankMoney() == 80000)
	check("ikinci işletme yok", not mastery:found(boss, "taksi"))
	check("çalışan girdi", mastery:addWorker(business, worker) and not mastery:addWorker(business, worker))
	before = worker:getBankMoney()
	PlayerEconomy.workDone(worker, "taksi", 1000)
	check("pay 100, çalışana 50", business.till == 100 and worker:getBankMoney() - before == 50)
	PlayerEconomy.workDone(worker, "pizza", 1000)
	check("başka meslek sayılmaz", business.till == 100 and business.progress == 1000)
	PlayerEconomy.workDone(boss, "taksi", 7000)
	check("sözleşme bitti", business.done and business.till >= 1700)
	local till = business.till
	PlayerEconomy.workDone(boss, "taksi", 9000)
	check("sözleşme günde bir", business.till == till)
	check("ekranlar", pcall(mastery.open, mastery, boss) and pcall(mastery.openFounding, mastery, worker) and pcall(mastery.open, mastery, worker))
	-- Özel iş: 17.000 $ ekip kazancı en çok 8 hak biriktirir
	check("iş hakkı birikti", business.tokens == 8)
	local ok = mastery:startOp(boss, business)
	check("tek taksi, ikinci iş yok", ok and not mastery:startOp(boss, business) and business.tokens == 7)
	till = business.till
	business.jobs[1] = 0
	mastery:minute()
	check("durak taksisi döndü", #business.jobs == 0 and business.till >= till + 300 and business.till <= till + 700)
	check("ikinci taksi", mastery:buyUnit(boss, business) and business.units == 2 and mastery:getRefund(business) == math.floor(business.till) + 44000)
	mastery:save(business)
	local saved = fromJSON(sql:queryFetchSingle("SELECT Data FROM ??_master_business WHERE OwnerId = 900009", sql:getPrefix()).Data)
	check("özel işler kaydedildi", saved.ops.units == 2 and saved.ops.tokens == 7)
	check("özel iş ekranı", pcall(mastery.openOps, mastery, boss, business))
	business.lastWork = 0
	mastery:hourly()
	check("14 gün boş kalınca kapandı", not mastery.m_Businesses[900009] and not mastery.m_Workers[900010])
end)

EkonomiTest.add("işletmelerin özel işleri", function()
	local mastery, manager, estate = Mastery:getSingleton(), RestaurantManager:getSingleton(), RealEstate:getSingleton()
	for _, id in ipairs{900020, 900021, 900022} do if mastery.m_Businesses[id] then mastery:close(mastery.m_Businesses[id]) end end
	local bank, now = BankServer.get("server.bank"), getRealTime().timestamp
	local function boss(id, job)
		local p = EkonomiTest.player(id)
		bank:transferMoney({p, true}, 200000, "deneme", "x", "y")
		p.m_JobXP = {[job] = 3600}
		return p, mastery:found(p, job)
	end
	local names = {}
	for job, op in pairs(MASTER_OPS) do
		local value = 0
		for good, range in pairs(op.goods or {}) do value = value + (range[1] + range[2]) / 2 * MARKET_GOODS[good].base * MARKET_SELL_RATIO * (1 - MASTER_SALE_FREIGHT) end
		if op.pay then value = (op.pay[1] + op.pay[2]) / 2 * (op.chance or 100) / 100 end
		if value - op.cost < 150 or value - op.cost > 500 then table.insert(names, ("%s %d"):format(job, value - op.cost)) end
	end
	check("iş başına net 150-500 $ " .. table.concat(names, ", "), #names == 0)

	local sailor, fleet = boss(900020, "balikci")
	fleet.tokens = 3
	check("tekne açıldı", mastery:startOp(sailor, fleet) and isElement(mastery.m_Scenes.balikci[1]))
	fleet.jobs[1] = 0
	mastery:minute()
	check("balık depoda, tekne kalktı", fleet.goods.balik >= 15 and fleet.goods.balik <= 35 and not isElement(mastery.m_Scenes.balikci[1]))
	-- Sözleşme: lokantanın siparişi depodan karşılanır
	local shop
	for id, other in pairs(ShopManager.Map) do if RESTAURANT_SHOP_TYPES[other.m_RestaurantType or 0] and not RESTAURANT_EXCLUDED[id] and not manager:getFromShop(other) then shop = other break end end
	local cook = EkonomiTest.player(900023)
	bank:transferMoney({cook, true}, 200000, "deneme", "x", "y")
	local r = manager:buy(cook, shop)
	cook:transferBankMoney(r:getTill(), 5000, "deneme", "x", "y")
	r.m_Standing = {balik = {amount = 10, price = 35}}
	manager:placeOrders(r)
	local stock, till = fleet.goods.balik, fleet.till
	fleet.supply = true
	mastery:supplyRestaurants(fleet)
	check("lokantaya 10 balık", r:getStock("balik") == 10 and fleet.goods.balik == stock - 10 and fleet.till == till + 350 and r:getTill():getMoney() == 4650)
	till = fleet.till
	local price = mastery:sellGoods(sailor, fleet, "balik", "lv")
	check("hale toplu satış", price > 0 and fleet.till == till + price and fleet.goods.balik == 0)
	fleet.goods.balik = 299
	fleet.jobs[1] = 0
	mastery:minute()
	check("depo 300'de dolar", fleet.goods.balik == 300)

	-- Pizzacının kuryesi sahibin lokantasından satar
	local pizza = {owner = cook:getId(), job = "pizza"}
	till = r:getTill():getMoney()
	local bill = mastery:deliverFromRestaurant(pizza)
	check("kurye lokantadan sattı", bill and bill > 0 and r:getTill():getMoney() == till + math.floor(bill * (1 - JOB_INCOME_TAX)) and r:getDailyTurnover() == bill)
	check("paravan sınırı gerçek cirodan", Laundering:getSingleton():getFrontLimit(cook) == math.floor(bill * LAUNDER_FRONT_SHARE) and not Laundering:getSingleton():getFrontLimit(sailor))

	-- Kereste fabrikası arsa inşaatına satar
	local _, mill = boss(900021, "oduncu")
	mill.goods.kereste, till = 50, mill.till
	check("fabrikadan kereste", mastery:getAvailable("kereste", 20) == 20 and mastery:takeGoods("kereste", 20, 480) and mill.goods.kereste == 30 and math.floor(mill.till - till + 0.5) == 480)
	mastery:close(mill)

	-- Uzun dönem taşıma
	local driver, freight = boss(900021, "kamyoncu")
	check("taşıma alındı", mastery:startLong(driver, freight) and not mastery:startLong(driver, freight))
	for i = 1, 15 do PlayerEconomy.workDone(driver, "kamyoncu", 10) end
	check("15 sefer: ödül ve teminat", not freight.long and freight.till == 6000)
	mastery:startLong(driver, freight)
	freight.long[2] = 0
	mastery:minute()
	check("süresi geçen taşıma", not freight.long and freight.till == 6000)
	mastery:close(freight)

	-- Emlak ofisi portföyünden iş yeri satışı
	local agent, office = boss(900022, "emlakci")
	check("danışman sınırı 3", mastery:getWorkerLimit(office) == 3)
	estate:addListing("restaurant", shop:getId(), 50000, agent:getId())
	local buyer = EkonomiTest.player(900024)
	bank:transferMoney({buyer, true}, 200000, "deneme", "x", "y")
	check("kendi mekânını alamaz", not estate:buyListing(cook, "restaurant", shop:getId(), 50000))
	check("fiyat değiştiyse almaz", not estate:buyListing(buyer, "restaurant", shop:getId(), 40000))
	local get = DatabasePlayer.get
	DatabasePlayer.get = function(id) if id == cook:getId() then return cook, false elseif id == agent:getId() then return agent, false end return get(id) end
	local before = buyer:getBankMoney()
	check("iş yeri satıldı", estate:buyListing(buyer, "restaurant", shop:getId(), 50000) and r:isOwner(buyer) and before - buyer:getBankMoney() == 50000 and office.till == 1500)
	check("ciro yeni sahibe geçmedi", r:getDailyTurnover() == 0 and #manager:getOwned(cook:getId()) == 0)
	-- Arsa ilanı: devlet payı %5
	if estate.m_Plots[7] then estate:clearPlot(7) end
	estate:createPlot(7, cook:getId(), 0, {}).save()
	estate:addListing("plot", 7, 60000)
	check("ilan satırları", #estate:getListingRows(buyer) > 0 and #estate:getProperties(cook:getId()) == 1)
	before = cook.m_BankAccount and cook:getBankMoney()
	check("arsa satıldı", estate:buyListing(buyer, "plot", 7, 60000) and estate.m_Plots[7].OwnerId == buyer:getId() and not estate.m_Listings.plot[7])
	check("satıcıya 57.000 $", cook:getBankMoney() - before == 57000)
	DatabasePlayer.get = get
	estate:clearPlot(7)
	manager:close(r)
	mastery:close(office)
	mastery:close(fleet)
end)

EkonomiTest.add("parça parça ev", function()
	local estate, building = RealEstate:getSingleton(), Building:getSingleton()
	local p, c = EkonomiTest.player(900025), PLOTS[6]
	BankServer.get("server.bank"):transferMoney({p, true}, 100000, "deneme", "x", "y")
	if estate.m_Plots[6] then estate:clearPlot(6) end
	estate:createPlot(6, p:getId(), 500, {}).save()
	p.getPosition = function() return Vector3(c.x, c.y, c.z) end
	local editing, area = {type = "plot", id = 6}, building:getArea("plot", 6)
	local model = {}
	for _, part in ipairs(BUILD_PARTS) do if part.module then model[part.module] = part.model end end
	local function place(name, x, y, z, rotation) return building:place(p, editing, area, model[name], c.x + x, c.y + y, c.z + (z or 0), rotation or 0) end
	local function at(object, x, y, z)
		local position = object and object:getPosition()
		return position and math.abs(position.x - c.x - x) < 0.01 and math.abs(position.y - c.y - y) < 0.01 and math.abs(position.z - c.z - z) < 0.01
	end
	check("temelsiz duvar yok", not place("duvar_tugla", 0, 2))
	check("temel ızgaraya oturur", at(place("temel", 0.9, -1.2, 0.5), 0, 0, 0.5))
	check("aynı yere ikinci temel yok", not place("temel", 1, 1, 0.5))
	check("yan temel aynı yükseklikte", at(place("temel", 4.4, 0, 3), 4, 0, 0.5))
	check("duvar kenara oturur", at(place("kapili_tugla", 0.5, -1.7, 0.7), 0, -2, 0.5))
	check("yan duvar", at(place("duvar_tugla", -1.6, 0.4, 0.7, 80), -2, 0, 0.5))
	check("üst kat 3,2 m yukarıda", at(place("kat", 0, 0, 3.4), 0, 0, 3.7))
	check("eğimli çatı", at(place("egimli_cati", 0, 0, 7), 0, 0, 6.9))
	local door = place("kapi", 0, -2, 0.7)
	check("kapı boşluğa oturur", at(door, -0.52, -2, 0.5))
	estate:onPlotObject(p, door)
	check("kapı açıldı", door.m_DoorOpen)
	check("kereste depodan", area.plot.Wood == 500 - 8 - 8 - 4)
	building:remove(p, door)
	check("yükseklik kaydedildi", math.abs(sql:queryFetchSingle("SELECT Base FROM ??_plots WHERE Id = 6", sql:getPrefix()).Base - c.z - 0.5) < 0.01)
	while building:countObjects("plot", 6) > 0 do building:remove(p, building:getObjects("plot", 6)[1]) end
	check("ev kalkınca yükseklik sıfırlandı", not area.plot.Base)
	estate:clearPlot(6)
end)

EkonomiTest.add("yeni oyuncu turu ve koruma", function()
	sql:queryExec("UPDATE ??_character SET Tour = NULL WHERE Id = 900011", sql:getPrefix())
	local tour, p = Tour:getSingleton(), EkonomiTest.player(900011, 0)
	p.m_HasDrivingLicense = false
	local total = p:getMoney()
	p.getPosition = function() local s = Tour.Steps[tour.m_Active[p] and tour.m_Active[p].step or 1] return Vector3(s.x, s.y, s.z) end
	tour:begin(p)
	check("tur başladı", tour.m_Active[p].step == 1 and tour:isLicenseFree(p))
	tour:onArrive(p, 3)
	check("sıra atlanmıyor", tour.m_Active[p].step == 1)
	tour:finishStep(p, 1)
	tour:finishStep(p, 1)
	check("aynı adım iki kez ödenmiyor", p:getMoney() - total == 150)
	tour:onArrive(p, 2)
	check("ehliyet adımı", tour.m_Active[p].step == 3)
	p.m_HasDrivingLicense = true
	check("ehliyetliye ücretsiz değil", not tour:isLicenseFree(p) and Tour.Steps[3].check(p))
	tour:finishStep(p, 3)
	for n = 1, 3 do PlayerEconomy.workDone(p, "pizza", 100) end
	check("üç pizza", tour.m_Active[p].step == 5)
	tour:onArrive(p, 5)
	check("toplam ödül 1.000 $", not tour.m_Active[p] and p:getMoney() - total == 1000)
	tour:begin(p)
	check("tur yeniden ödemez", not tour.m_Active[p])
	local q = EkonomiTest.player(900013, 0)
	sql:queryExec("UPDATE ??_character SET Tour = NULL WHERE Id = 900013", sql:getPrefix())
	local para = q:getMoney()
	tour:begin(q)
	tour:skip(q)
	check("adım geçilir, ödül yok", tour.m_Active[q].step == 2 and q:getMoney() == para)
	tour:stop(q)
	check("tur bitirilir", not tour.m_Active[q])
	tour:begin(q)
	check("kaldığı yerden sürer", tour.m_Active[q].step == 2)
	for i = 2, #Tour.Steps do tour:skip(q) end
	check("hepsi geçilince tur biter", not tour.m_Active[q] and q:getMoney() == para)
	check("ilk 5 saat koruması", p:isNewbieProtected() and not EkonomiTest.player(900012, 6):isNewbieProtected())
end)

addCommandHandler("ekotest", function()
	for _, step in ipairs(EkonomiTest.steps) do
		local ok, err = pcall(step[2])
		if not ok then check(step[1] .. ": " .. tostring(err), false) end
	end
	outputServerLog(("[TEST] bitti, %d hata"):format(failed))
	failed = 0
end)
