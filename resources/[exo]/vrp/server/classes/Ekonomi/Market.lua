-- Toptan haller: fiyat stoktan doğar, bölge farkı stoğun denge noktasındadır, olaylar bir süre fiyatı oynatır.
Market = inherit(Singleton)

local RANGE = 25

function Market:constructor()
	self.m_Bank = BankServer.get("server.market")
	self.m_Events = {}			-- {good, factor, start, stop, text}
	self.m_Traders = {}			-- [oyuncu id] = son işlem
	self.m_Npcs = {}
	self.m_Halls = {}
	for hall, definition in pairs(MARKET_HALLS) do
		self.m_Halls[hall] = {}
		for good in pairs(MARKET_GOODS) do
			self.m_Halls[hall][good] = {Stock = self:getEquilibrium(hall, good), Average = false}
		end
	end
	for _, row in ipairs(sql:queryFetch("SELECT * FROM ??_market", sql:getPrefix())) do
		local entry = self.m_Halls[row.Hall] and self.m_Halls[row.Hall][row.Good]
		if entry then entry.Stock, entry.Average = row.Stock, row.Average end
	end
	for hall, definition in pairs(MARKET_HALLS) do
		for good, entry in pairs(self.m_Halls[hall]) do entry.Average = entry.Average or self:getPrice(hall, good) end
		self.m_Npcs[hall] = ServiceNPC.create(hall == "bb" and 158 or 27, Vector3(definition.x, definition.y, definition.z), 0, definition.name,
			function(player) self:open(player, hall) end, {name = definition.name, category = BLIP_CATEGORY.Shop, color = {230, 170, 60}})
	end
	self.m_Timer = setTimer(bind(self.hourly, self), 60 * 60 * 1000, 0)
	addCommandHandler("defter", function(player) if player:isLoggedIn() then self:openBook(player) end end)
	PlayerManager:getSingleton():getQuitHook():register(function(player)
		if isElement(player.m_CargoRental) then player.m_CargoRental:destroy() end
	end)
end

function Market:destructor()
	self:save()
end

function Market:save()
	for hall, goods in pairs(self.m_Halls) do
		for good, entry in pairs(goods) do
			sql:queryExec("INSERT INTO ??_market (Hall, Good, Stock, Average) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE Stock = VALUES(Stock), Average = VALUES(Average)",
				sql:getPrefix(), hall, good, entry.Stock, entry.Average)
		end
	end
end

-- Fiyat ----------------------------------------------------------------------

function Market:getTarget()
	local now, count = getRealTime().timestamp, 0
	for id, last in pairs(self.m_Traders) do
		if now - last < 2 * 3600 then count = count + 1 else self.m_Traders[id] = nil end
	end
	return MARKET_STOCK_TARGET * math.max(1, count)
end

function Market:getEquilibrium(hall, good)
	local definition = MARKET_HALLS[hall]
	local ratio = table.find(definition.cheap, good) and 1.6 or table.find(definition.expensive, good) and 0.45 or 1
	return ratio * MARKET_STOCK_TARGET
end

function Market:getEventFactor(good)
	local now, factor = getRealTime().timestamp, 1
	for _, event in ipairs(self.m_Events) do
		if event.good == good and now >= event.start and now < event.stop then factor = factor * event.factor end
	end
	return factor
end

-- Stok aktif tüccar sayısına göre ölçeklenir: kalabalıkta aynı mal fiyatı daha az oynatır.
function Market:getPrice(hall, good, shift)
	local scale = self:getTarget() / MARKET_STOCK_TARGET
	local ratio = math.max(0, self.m_Halls[hall][good].Stock + (shift or 0) / scale) / MARKET_STOCK_TARGET
	-- Olay da taban fiyatın %65-%150 sınırını aşamaz.
	local factor = math.max(MARKET_PRICE_MIN, math.min(MARKET_PRICE_MAX, getMarketPriceFactor(ratio) * self:getEventFactor(good)))
	return MARKET_GOODS[good].base * factor
end

-- amount birimin toplam bedeli. Her birim fiyatı oynattığı için tek tek toplanır.
function Market:getTotal(hall, good, amount, buying)
	local total = 0
	for i = 1, amount do total = total + self:getPrice(hall, good, buying and -(i - 0.5) or i - 0.5) end
	return math.floor(buying and total or total * MARKET_SELL_RATIO)
end

function Market:changeStock(hall, good, difference)
	local entry = self.m_Halls[hall][good]
	entry.Stock = math.max(0, math.min(MARKET_STOCK_TARGET * 3, entry.Stock + difference * MARKET_STOCK_TARGET / self:getTarget()))
end

-- Mesleklerin ürettiği mal hale girer.
function Market.supply(good, amount, hall)
	if Market:isInstantiated() then Market:getSingleton():changeStock(hall, good, amount) end
end

function Market:hourly()
	for hall, goods in pairs(self.m_Halls) do
		for good, entry in pairs(goods) do
			entry.Stock = entry.Stock + (self:getEquilibrium(hall, good) - entry.Stock) * 0.12
			entry.Average = entry.Average + (self:getPrice(hall, good) - entry.Average) / (7 * 24)
		end
	end
	local now = getRealTime().timestamp
	for i = #self.m_Events, 1, -1 do
		if self.m_Events[i].stop <= now then table.remove(self.m_Events, i) end
	end
	if #self.m_Events < 2 and chance(25) then self:startEvent() end
	self:save()
end

-- Olay bir saat sonra başlar; o arada yalnız hal panosunda söylenti olarak görünür.
function Market:startEvent()
	local good = MARKET_ORDER[math.random(#MARKET_ORDER)]
	for _, event in ipairs(self.m_Events) do if event.good == good then return end end
	local cheap = chance(40)
	local name = MARKET_GOODS[good].name
	local start = getRealTime().timestamp + 3600
	local reasons = cheap and {"Bol ürün geldi", "Limana toplu sevkiyat indi", "Büyük alıcı siparişini iptal etti"} or {"Kötü hasat", "Liman grevi", "Festival talebi"}
	table.insert(self.m_Events, {good = good, factor = cheap and 0.7 or math.random(135, 150) / 100, start = start, stop = start + math.random(4, 10) * 3600,
		text = ("%s: %s %s"):format(reasons[math.random(#reasons)], name:lower(), cheap and "ucuzlayacak" or "pahalanacak")})
end

-- Ekranlar --------------------------------------------------------------------

function Market:isNear(player, hall)
	return not player:isDead() and player:getInterior() == 0 and player:getDimension() == 0 and (player:getPosition() - self.m_Npcs[hall]:getPosition()).length < RANGE
end

function Market:open(player, hall, tab)
	self:recordPrices(player, hall)
	local vehicle = Cargo.findVehicle(player, self.m_Npcs[hall]:getPosition(), RANGE)
	if vehicle then player.m_LastCargoVehicle = vehicle end
	local buy, sell, board = {}, {}, {}
	local discount = self:getDiscount(player, hall)
	for _, good in ipairs(MARKET_ORDER) do
		local definition, price = MARKET_GOODS[good], self:getPrice(hall, good)
		local entry = self.m_Halls[hall][good]
		local details = {metin = definition.spoil and ("%d günde bozulur."):format(definition.spoil) or nil,
			degerler = {{"7 günlük ortalama", toMoneyString(entry.Average)}, {"Stok", ("%d birim"):format(entry.Stock)}, {"Araçta yer", vehicle and ("%d birim"):format(Cargo.getRoom(vehicle, good)) or "araç yok"}}}
		table.insert(buy, {id = good, ik = good, ad = definition.name, sag = ("%s / birim"):format(toMoneyString(price * (1 - discount))),
			kapali = not vehicle and "Yük aracı ister" or Cargo.getRoom(vehicle, good) < 1 and "Yer yok" or entry.Stock < 1 and "Stok yok" or nil, ayrinti = details})
		local loaded = vehicle and Cargo.getAmount(vehicle, good) or 0
		if loaded > 0 then
			table.insert(sell, {id = good, ik = good, ad = definition.name, alt = ("Araçta %d birim"):format(loaded), sag = ("%s / birim"):format(toMoneyString(price * MARKET_SELL_RATIO)),
				ayrinti = {degerler = {{"Hepsi", toMoneyString(self:getTotal(hall, good, loaded, false))}, {"7 günlük ortalama", toMoneyString(entry.Average)}}}})
		end
	end
	for i, event in ipairs(self.m_Events) do
		table.insert(board, {id = "olay" .. i, ik = "haber", ad = event.text, alt = getRealTime().timestamp < event.start and "Söylenti" or ("%d saat daha sürer"):format(math.ceil((event.stop - getRealTime().timestamp) / 3600))})
	end
	table.insert(board, {id = "pazarlik", ik = "el", ad = "Pazarlık et", alt = discount > 0 and ("Bu seferki indirimin %%%d"):format(discount * 100) or "Alışta en çok %3 indirim", kapali = player.m_Bargain and player.m_Bargain.hall == hall and "Bu sefer denendi" or nil})
	table.insert(board, {id = "kirala", ik = "kamyonet", ad = "Kamyonet kirala", alt = ("%d birim taşır"):format(CARGO_CAPACITY[MARKET_RENTAL_MODEL]), sag = toMoneyString(MARKET_RENTAL_PRICE)})
	table.insert(board, {id = "defter", ik = "defter", ad = "Fiyat defteri", alt = "Gezdiğin hallerin fiyatları"})
	for _, row in ipairs(self:getOrderRows()) do table.insert(board, row) end

	ScreenManager:getSingleton():open(player, "liste", {ad = "hal", yer = "orta", baslik = MARKET_HALLS[hall].name, alt = vehicle and ("%s: %d birim boş"):format(vehicle:getName(), Cargo.getFree(vehicle)) or "Yakında yük aracın yok",
		sekmeler = {{ad = "Al", satirlar = buy, tuslar = {{k = "Enter", e = "Satın al", is = "al"}}, miktar = {1, 320}},
			{ad = "Sat", satirlar = sell, bos = "Araçta satılacak mal yok.", tuslar = {{k = "Enter", e = "Sat", is = "sat"}}, miktar = {1, 320}},
			{ad = "Pano", satirlar = board, tuslar = {{k = "Enter", e = "Seç", is = "pano"}}}}, sekme = tab},
		function(player, action, data) self:onAction(player, hall, action, data) end)
end

function Market:onAction(player, hall, action, data)
	if not self:isNear(player, hall) then return end
	if action == "al" then
		local amount = ScreenManager.amount(data, 1000)
		if amount and MARKET_GOODS[data.id] then self:buy(player, hall, data.id, amount) end
	elseif action == "sat" then
		local amount = ScreenManager.amount(data, 1000)
		if amount and MARKET_GOODS[data.id] then self:sell(player, hall, data.id, amount) end
	elseif action == "pano" then
		if data.id == "pazarlik" then self:bargain(player, hall)
		elseif data.id == "kirala" then self:rent(player, hall)
		elseif data.id == "defter" then self:openBook(player) end
	end
end

-- Alım satım -------------------------------------------------------------------

function Market:checkTrader(player, hall)
	if not player:hasPermit("ticaret") then
		player:sendError("Halden alım satım için ticaret ruhsatı gerekiyor. Belediyenin önündeki ruhsat bürosundan alabilirsin.")
		return
	end
	local vehicle = Cargo.findVehicle(player, self.m_Npcs[hall]:getPosition(), RANGE)
	if not vehicle then player:sendError("Yük aracını görevlinin yanına getir.") end
	return vehicle
end

function Market:buy(player, hall, good, amount)
	local vehicle = self:checkTrader(player, hall)
	if not vehicle then return end
	amount = math.min(amount, Cargo.getRoom(vehicle, good), math.floor(self.m_Halls[hall][good].Stock * self:getTarget() / MARKET_STOCK_TARGET))
	if amount < 1 then player:sendError("Araçta yer ya da halde stok yok.") return end
	local total = math.floor(self:getTotal(hall, good, amount, true) * (1 - self:getDiscount(player, hall)))
	if not player:transferBankMoney(self.m_Bank, total, ("%d birim %s"):format(amount, MARKET_GOODS[good].name), "Market", "Buy") then
		player:sendError(("Bankanda %s olmalı."):format(toMoneyString(total)))
		return
	end
	Cargo.change(vehicle, good, amount)
	self:changeStock(hall, good, -amount)
	-- Kâr hesabı ve XP için malın nereden, kaça alındığı araçta tutulur.
	vehicle.m_CargoOrigin = vehicle.m_CargoOrigin or {}
	vehicle.m_CargoOrigin[good] = hall
	self.m_Traders[player:getId()] = getRealTime().timestamp
	player:sendSuccess(("%d birim %s yüklendi: %s"):format(amount, MARKET_GOODS[good].name:lower(), toMoneyString(total)))
	self:open(player, hall, 1)
	return amount, total
end

function Market:sell(player, hall, good, amount)
	local vehicle = self:checkTrader(player, hall)
	if not vehicle then return end
	amount = math.min(amount, Cargo.getAmount(vehicle, good))
	if amount < 1 then return end
	local total = math.floor(self:getTotal(hall, good, amount, false) * getJobLevelFactor(player:getJobXPLevel("tuccar")) ^ 0.25)
	Cargo.change(vehicle, good, -amount)
	self:changeStock(hall, good, amount)
	self.m_Bank:transferMoney({player, true}, total, ("%d birim %s satışı"):format(amount, MARKET_GOODS[good].name), "Market", "Sell")
	self:rewardTrip(player, vehicle, good, amount, hall, total)
	player:sendSuccess(("%d birim %s satıldı: %s"):format(amount, MARKET_GOODS[good].name:lower(), toMoneyString(total)))
	self:open(player, hall, 2)
	return total
end

-- XP yalnız başka halden getirilen mal için, 200 birimlik sefer 30 XP olacak şekilde
function Market:rewardTrip(player, vehicle, good, amount, destination, value)
	local origin = vehicle.m_CargoOrigin and vehicle.m_CargoOrigin[good]
	if Cargo.getAmount(vehicle, good) == 0 and vehicle.m_CargoOrigin then vehicle.m_CargoOrigin[good] = nil end
	self.m_Traders[player:getId()] = getRealTime().timestamp
	player.m_Bargain = nil
	if origin == destination then return end
	local units = amount * (MARKET_GOODS[good].weight or 1)
	player:giveJobXP("tuccar", JOBS.tuccar.xp * math.min(1.5, units / 200))
	if units >= MARKET_MIN_TRIP then PlayerEconomy.workDone(player, "tuccar", value * 0.1) end
end

-- Pazarlık: ne kadar çok istersen o kadar zor. Bir seferde tek hak.
function Market:getDiscount(player, hall)
	return player.m_Bargain and player.m_Bargain.hall == hall and player.m_Bargain.discount or 0
end

function Market:bargain(player, hall)
	if player.m_Bargain and player.m_Bargain.hall == hall then return end
	local level = player:getJobXPLevel("tuccar")
	local rows = {}
	for i, odds in ipairs({80, 50, 25}) do
		rows[i] = {id = i, ik = "el", ad = ("%%%d indirim iste"):format(i), sag = ("%%%d ihtimal"):format(math.min(95, odds + level * 2))}
	end
	ScreenManager:getSingleton():open(player, "liste", {ad = "pazarlik", yer = "orta", baslik = "Pazarlık", alt = "Reddederse bu seferki hakkın biter", satirlar = rows, tuslar = {{k = "Enter", e = "Teklif et", is = "teklif"}}},
		function(player, action, data)
			local ask = tonumber(data.id)
			local odds = ask and ({80, 50, 25})[ask]
			if action ~= "teklif" or not odds or not self:isNear(player, hall) or (player.m_Bargain and player.m_Bargain.hall == hall) then return end
			local accepted = chance(math.min(95, odds + level * 2))
			player.m_Bargain = {hall = hall, discount = accepted and ask / 100 or 0}
			ScreenManager:getSingleton():close(player, "pazarlik")
			if accepted then player:sendSuccess(("Görevli %%%d indirimi kabul etti."):format(ask)) else player:sendWarning("Görevli kabul etmedi, fiyat listesi geçerli.") end
			self:open(player, hall, 1)
		end)
end

function Market:rent(player, hall)
	if not player:hasDrivingLicense() then player:sendError("Kiralamak için otomobil ehliyeti gerekiyor.") return end
	if isElement(player.m_CargoRental) then player:sendError("Zaten kiralık bir kamyonetin var.") return end
	if not player:transferBankMoney(self.m_Bank, MARKET_RENTAL_PRICE, "Kiralık kamyonet", "Market", "Rent") then
		player:sendError(("Bankanda %s olmalı."):format(toMoneyString(MARKET_RENTAL_PRICE)))
		return
	end
	local position = MARKET_HALLS[hall]
	local vehicle = TemporaryVehicle.create(MARKET_RENTAL_MODEL, position.x + 6, position.y + 6, position.z + 0.5, 0)
	vehicle.m_CargoRenter = player
	vehicle:setColor(220, 220, 220)
	vehicle:addCountdownDestroy(15 * 60)
	addEventHandler("onVehicleStartEnter", vehicle, function(entering, seat)
		if seat == 0 and entering ~= player then cancelEvent() end
	end)
	player.m_CargoRental = vehicle
	player:sendInfo("Kamyonetin yanında. 15 dakika boş kalırsa yüküyle birlikte geri alınır.")
	self:open(player, hall, 1)
end

-- Fiyat defteri ----------------------------------------------------------------

function Market:recordPrices(player, hall)
	local prices = {}
	for good in pairs(MARKET_GOODS) do prices[good] = math.floor(self:getPrice(hall, good) * 10 + 0.5) / 10 end
	self:writeBook(player:getId(), hall, prices, getRealTime().timestamp)
end

function Market:writeBook(playerId, hall, prices, time)
	sql:queryExec("INSERT INTO ??_price_book (PlayerId, Hall, Prices, Time) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE Prices = IF(VALUES(Time) > Time, VALUES(Prices), Prices), Time = GREATEST(Time, VALUES(Time))",
		sql:getPrefix(), playerId, hall, toJSON(prices, true), time)
end

function Market:getBook(playerId)
	local book = {}
	for _, row in ipairs(sql:queryFetch("SELECT * FROM ??_price_book WHERE PlayerId = ?", sql:getPrefix(), playerId)) do
		if MARKET_HALLS[row.Hall] then book[row.Hall] = {prices = fromJSON(row.Prices) or {}, time = row.Time} end
	end
	return book
end

-- Defterdeki fiyatlarla en kârlı güzergâhlar. capacity: araçtaki yer
function Market:getRoutes(book, capacity)
	local routes = {}
	for from, source in pairs(book) do
		for to, target in pairs(book) do
			if from ~= to then
				local a, b = MARKET_HALLS[from], MARKET_HALLS[to]
				local fuel = getDistanceBetweenPoints2D(a.x, a.y, b.x, b.y) * MARKET_FUEL_COST
				local best
				for good, definition in pairs(MARKET_GOODS) do
					if source.prices[good] and target.prices[good] then
						local units = math.floor(capacity / (definition.weight or 1))
						-- Alış pahalanır, satış ucuzlar: birim başına fiyat hareketinin yarısı iki uçta da düşülür.
						local slip = definition.base * 0.5 * units / MARKET_STOCK_TARGET
						local profit = units * (target.prices[good] * MARKET_SELL_RATIO - source.prices[good] - slip) - fuel
						if profit > 0 and (not best or profit > best.profit) then
							best = {from = from, to = to, good = good, units = units, profit = profit, time = math.min(source.time, target.time), buy = source.prices[good], sell = target.prices[good]}
						end
					end
				end
				if best then table.insert(routes, best) end
			end
		end
	end
	table.sort(routes, function(a, b) return a.profit > b.profit end)
	return routes
end

function Market:openBook(player)
	local book, now = self:getBook(player:getId()), getRealTime().timestamp
	local vehicle = Cargo.findVehicle(player, player:getPosition(), RANGE)
	local capacity = vehicle and Cargo.getCapacity(vehicle) or CARGO_CAPACITY[MARKET_RENTAL_MODEL]
	local routes, halls, share = {}, {}, {}
	for i, route in ipairs(self:getRoutes(book, capacity)) do
		if i > 10 then break end
		local age = now - route.time
		routes[i] = {id = i, ik = route.good, ad = ("%s: %s - %s"):format(MARKET_GOODS[route.good].name, MARKET_HALLS[route.from].name, MARKET_HALLS[route.to].name), alt = Market.getAge(age), sag = "+" .. toMoneyString(route.profit),
			soluk = age > 6 * 3600, ayrinti = {metin = "Tahmin; fiyatlar defterdeki kayıttan gelir, yakıt düşülmüştür.", degerler = {{"Alış", toMoneyString(route.buy)}, {"Satış", toMoneyString(route.sell)}, {"Miktar", ("%d birim"):format(route.units)}}}}
	end
	for _, hall in ipairs(MARKET_HALL_ORDER) do
		local entry = book[hall]
		local values = {}
		if entry then
			for _, good in ipairs(MARKET_ORDER) do if entry.prices[good] then table.insert(values, {MARKET_GOODS[good].name, toMoneyString(entry.prices[good])}) end end
		end
		table.insert(halls, {id = hall, ik = "hal", ad = MARKET_HALLS[hall].name, alt = entry and Market.getAge(now - entry.time) or "Henüz gidilmedi", soluk = not entry or now - entry.time > 6 * 3600, ayrinti = {degerler = values}})
	end
	for _, other in ipairs(getElementsWithinRange(player:getPosition(), 8, "player")) do
		if other ~= player and other:isLoggedIn() then table.insert(share, {id = other:getId(), ik = "kisi", ad = other:getName()}) end
	end
	ScreenManager:getSingleton():open(player, "liste", {ad = "defter", yer = "orta", baslik = "Fiyat defteri", alt = ("%d birim yük için"):format(capacity),
		sekmeler = {{ad = "Güzergâhlar", satirlar = routes, bos = "Karşılaştırma için en az iki hali gez.", tuslar = {{k = "Enter", e = "Haritada göster", is = "yol"}}},
			{ad = "Haller", satirlar = halls, tuslar = {{k = "Enter", e = "Haritada göster", is = "yol"}}},
			{ad = "Paylaş", satirlar = share, bos = "Yakında kimse yok.", tuslar = {{k = "Enter", e = "Bu fiyata öner", is = "paylas"}}, miktar = {0, 5000}}}},
		function(player, action, data)
			if action == "yol" then
				local hall = MARKET_HALLS[data.id] or (routes[tonumber(data.id)] and MARKET_HALLS[self:getRouteStart(player, capacity, tonumber(data.id))])
				if hall then player:startNavigationTo(Vector3(hall.x, hall.y, hall.z)) end
			elseif action == "paylas" then
				self:offerBook(player, tonumber(data.id), math.floor(tonumber(data.miktar) or 0))
			end
		end)
end

function Market:getRouteStart(player, capacity, index)
	local route = self:getRoutes(self:getBook(player:getId()), capacity)[index]
	return route and route.from
end

function Market.getAge(seconds)
	if seconds < 3600 then return ("%d dakika önce"):format(math.max(1, math.floor(seconds / 60))) end
	if seconds < 86400 then return ("%d saat önce"):format(math.floor(seconds / 3600)) end
	return ("%d gün önce"):format(math.floor(seconds / 86400))
end

-- Fiyat bilgisini satma: alan kabul edince defterdeki kayıtlar karşıya kopyalanır.
function Market:offerBook(player, targetId, price)
	local target = targetId and DatabasePlayer.Map[targetId]
	if not isElement(target) or isNan(price) or price < 0 or price > 5000 or (target:getPosition() - player:getPosition()).length > 10 then return end
	QuestionBox:new(target, ("%s sana fiyat defterini %s karşılığında veriyor. Kabul ediyor musun?"):format(player:getName(), price > 0 and toMoneyString(price) or "ücretsiz"), function()
		if not isElement(player) or not isElement(target) then return end
		if price > 0 and not target:transferMoney({player, false}, price, "Fiyat defteri", "Market", "Book") then
			target:sendError("Üstünde yeterli nakit yok.")
			return
		end
		for hall, entry in pairs(self:getBook(player:getId())) do self:writeBook(target:getId(), hall, entry.prices, entry.time) end
		target:sendSuccess("Fiyatlar defterine işlendi. /defter ile açabilirsin.")
		player:sendSuccess(("%s defterini aldı."):format(target:getName()))
	end, function() if isElement(player) then player:sendInfo("Teklifin kabul edilmedi.") end end, player, 10)
	player:sendInfo("Teklifin iletildi.")
end

-- Sipariş panosu ----------------------------------------------------------------

function Market:getOrders()
	return sql:queryFetch("SELECT * FROM ??_supply_orders ORDER BY Price DESC LIMIT 20", sql:getPrefix())
end

function Market:getOrderRows()
	local rows = {}
	for _, order in ipairs(self:getOrders()) do
		local shop = ShopManager:getSingleton():getFromId(order.ShopId)
		if shop and MARKET_GOODS[order.Good] then
			table.insert(rows, {id = "siparis" .. order.Id, ik = order.Good, ad = ("%d birim %s: %s"):format(order.Amount, MARKET_GOODS[order.Good].name:lower(), shop:getName()), alt = "Aracınla kapısına götür, /teslim yaz", sag = ("%s / birim"):format(toMoneyString(order.Price))})
		end
	end
	return rows
end
