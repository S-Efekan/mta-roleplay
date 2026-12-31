-- Oyuncunun işlettiği yemek mekânı. Dükkânın kendisi (kapı, tezgâh, kasa) eXo'nun Shop nesnesidir.
Restaurant = inherit(Object)

function Restaurant:constructor(shop, ownerId, data, lastRent, lastOpen)
	self.m_Shop = shop
	self.m_OwnerId = ownerId
	self.m_Type = RESTAURANT_TYPES[RESTAURANT_SHOP_TYPES[shop.m_RestaurantType]]
	self.m_LastRent, self.m_LastOpen = lastRent, lastOpen
	data = data or {}
	self.m_Menu = data.menu or {}				-- [yemek] = fiyat
	self.m_Stock = data.stock or {}				-- [mal] = {{miktar, zaman}, ...} eskiden yeniye
	self.m_Standing = data.standing or {}		-- [mal] = {amount, price}: depoda hep bu kadar bulunsun
	self.m_Workers = data.workers or {}			-- {{id, ad}, ...}
	self.m_Turnover = data.turnover or {day = 0, amount = 0, guests = 0}
	self.m_Service = data.service or 0.5		-- son siparişlerin ortalama puanı
	self.m_Staff, self.m_Driver, self.m_Open = data.staff or false, data.driver or false, data.open ~= false
	self.m_Unpaid = data.unpaid or 0
	self.m_Guests = {}							-- [koltuk] = misafir
end

function Restaurant:destructor()
	for seat, guest in pairs(self.m_Guests) do self:removeGuest(seat) end
end

function Restaurant:save()
	sql:queryExec("INSERT INTO ??_restaurants (ShopId, OwnerId, Data, LastRent, LastOpen) VALUES (?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE OwnerId = VALUES(OwnerId), Data = VALUES(Data), LastRent = VALUES(LastRent), LastOpen = VALUES(LastOpen)",
		sql:getPrefix(), self.m_Shop:getId(), self.m_OwnerId, toJSON({menu = self.m_Menu, stock = self.m_Stock, standing = self.m_Standing, workers = self.m_Workers, turnover = self.m_Turnover,
			service = self.m_Service, staff = self.m_Staff, driver = self.m_Driver, open = self.m_Open, unpaid = self.m_Unpaid}, true), self.m_LastRent, self.m_LastOpen)
end

function Restaurant:getName() return self.m_Shop:getName() end
function Restaurant:getTill() return self.m_Shop.m_BankAccount end
function Restaurant:isOwner(player) return player:getId() == self.m_OwnerId end

function Restaurant:isWorker(player)
	for _, worker in ipairs(self.m_Workers) do if worker[1] == player:getId() then return true end end
	return false
end

-- Depo --------------------------------------------------------------------------

function Restaurant:getStock(good)
	local total = 0
	for _, batch in ipairs(self.m_Stock[good] or {}) do total = total + batch[1] end
	return total
end

function Restaurant:getStoredUnits()
	local total = 0
	for good in pairs(self.m_Stock) do total = total + self:getStock(good) end
	return total
end

function Restaurant:addStock(good, amount)
	amount = math.min(amount, math.floor(self.m_Type.storage - self:getStoredUnits()))
	if amount <= 0 then return 0 end
	self.m_Stock[good] = self.m_Stock[good] or {}
	table.insert(self.m_Stock[good], {amount, getRealTime().timestamp})
	return amount
end

function Restaurant:takeStock(good, amount)
	if self:getStock(good) + 0.0001 < amount then return false end
	local batches = self.m_Stock[good]
	while amount > 0.0001 do
		local taken = math.min(batches[1][1], amount)
		batches[1][1] = math.floor((batches[1][1] - taken) * 1000 + 0.5) / 1000
		amount = amount - taken
		if batches[1][1] <= 0 then table.remove(batches, 1) end
	end
	return true
end

-- Süresi geçen et, sebze ve balığı atar; atılan miktarı döndürür.
function Restaurant:spoil(now)
	local lost = 0
	for good, batches in pairs(self.m_Stock) do
		local days = MARKET_GOODS[good].spoil
		while days and batches[1] and now - batches[1][2] > days * 86400 do
			lost = lost + batches[1][1]
			table.remove(batches, 1)
		end
	end
	return lost
end

function Restaurant:canCook(dish)
	for good, amount in pairs(RESTAURANT_DISHES[dish].recipe) do
		if self:getStock(good) < amount then return false end
	end
	return true
end

function Restaurant:cook(dish)
	if not self:canCook(dish) then return false end
	for good, amount in pairs(RESTAURANT_DISHES[dish].recipe) do self:takeStock(good, amount) end
	return true
end

-- Puan --------------------------------------------------------------------------

function Restaurant:getDecor()
	return Building and Building:isInstantiated() and Building:getSingleton():countObjects("restaurant", self.m_Shop:getId()) or 0
end

-- 0-100: fiyat 30, çeşit 20, dekor 15, stok 20, servis 15
function Restaurant:getRating()
	local dishes, ready, prices = 0, 0, 0
	for dish, price in pairs(self.m_Menu) do
		dishes = dishes + 1
		prices = prices + price / RESTAURANT_DISHES[dish].price
		if self:canCook(dish) then ready = ready + 1 end
	end
	if ready == 0 then return 0 end
	local price = math.max(0, math.min(1, 1.5 - prices / dishes))	-- yarı fiyatta tam, bir buçuk katında sıfır
	return 30 * price + 20 * math.min(1, dishes / self.m_Type.dishes) + 15 * math.min(1, self:getDecor() / 10) + 20 * ready / dishes + 15 * self.m_Service
end

function Restaurant:rateService(score)
	self.m_Service = math.max(0, math.min(1, self.m_Service * 0.9 + score * 0.1))
end

-- Mekân açık mı: sahibi ya da bir çalışan içeride olmalı.
function Restaurant:getPresent()
	local present = {}
	for _, player in ipairs(getElementsByType("player")) do
		if player:isLoggedIn() and player:getDimension() == self.m_Shop.m_Dimension and player:getInterior() == self.m_Shop.m_Interior
			and (self:isOwner(player) or self:isWorker(player)) and not player:isDead() and not player.m_isAFK then
			table.insert(present, player)
		end
	end
	return present
end

-- Ciro --------------------------------------------------------------------------

function Restaurant.getDay()
	local time = getRealTime()
	return (time.year + 1900) * 10000 + (time.month + 1) * 100 + time.monthday
end

function Restaurant:addTurnover(amount)
	local day = Restaurant.getDay()
	if self.m_Turnover.day ~= day then self.m_Turnover = {day = day, amount = 0, guests = 0, last = self.m_Turnover.amount} end
	self.m_Turnover.amount = self.m_Turnover.amount + amount
	self.m_Turnover.guests = self.m_Turnover.guests + 1
end

function Restaurant:getDailyTurnover()
	return self.m_Turnover.day == Restaurant.getDay() and self.m_Turnover.amount or 0
end

-- Misafir ------------------------------------------------------------------------

function Restaurant:getSeats()
	local seats = {}
	if Building and Building:isInstantiated() then
		for _, object in ipairs(Building:getSingleton():getObjects("restaurant", self.m_Shop:getId())) do
			local chair = Chair.Map[object:getModel()]
			for i = 1, chair and chair.seats or 0 do
				if #seats < self.m_Type.seats then
					table.insert(seats, {position = Chair:getPosition(object:getModel(), object:getPosition(), object:getRotation(), i), rotation = object:getRotation().z + (chair.rotationOffset or 180), sit = true})
				end
			end
		end
	end
	-- Sandalyesi yetmeyen mekânda misafir tezgâhın önünde ayakta bekler.
	local from, to = self.m_Shop.m_EntryPosition, self.m_Shop.m_Marker:getPosition()
	local direction = Vector3(to.x - from.x, to.y - from.y, 0)
	local side = Vector3(-direction.y, direction.x, 0) / direction.length * 0.8
	for i = #seats + 1, self.m_Type.seats do
		local position = from + direction * (0.3 + 0.55 * (i - 1) / self.m_Type.seats) + (i % 2 == 0 and side or side * -1)
		table.insert(seats, {position = position, rotation = findRotation(from.x, from.y, to.x, to.y), sit = false})
	end
	return seats
end

function Restaurant:pickDishes()
	local mains, drinks, total = {}, {}, 0
	for dish, price in pairs(self.m_Menu) do
		if self:canCook(dish) then
			if RESTAURANT_DISHES[dish].drink then
				table.insert(drinks, dish)
			else
				-- Pahalı yemek daha az seçilir.
				local weight = (RESTAURANT_DISHES[dish].price / price) ^ 2
				total = total + weight
				table.insert(mains, {dish, weight})
			end
		end
	end
	local order = {}
	local roll = math.random() * total
	for i, main in ipairs(mains) do
		roll = roll - main[2]
		if roll <= 0 or i == #mains then order[1] = main[1] break end
	end
	if #drinks > 0 and (#order == 0 or chance(50)) then table.insert(order, drinks[math.random(#drinks)]) end
	-- Çok pahalı bulan misafir sipariş vermeden döner.
	local bill, normal = 0, 0
	for _, dish in ipairs(order) do bill, normal = bill + self.m_Menu[dish], normal + RESTAURANT_DISHES[dish].price end
	if #order == 0 or (bill > normal and chance((bill / normal - 1) * 120)) then return end
	return order, bill
end

function Restaurant:addGuest()
	local order, bill = self:pickDishes()
	if not order then return false end
	local seats, free = self:getSeats(), {}
	for i in ipairs(seats) do if not self.m_Guests[i] then table.insert(free, i) end end
	if #free == 0 then return false end
	local index = free[1]
	local seat = seats[index]
	for _, dish in ipairs(order) do self:cook(dish) end

	local guest = {order = order, bill = bill}
	guest.ped = createPed(RestaurantManager.GuestSkins[math.random(#RestaurantManager.GuestSkins)], seat.position, seat.rotation)
	guest.ped:setInterior(self.m_Shop.m_Interior)
	guest.ped:setDimension(self.m_Shop.m_Dimension)
	guest.ped:setData("NPC:Immortal", true, true)
	setElementFrozen(guest.ped, true)
	if seat.sit then setPedAnimation(guest.ped, "PED", "SEAT_down", -1, false, false, false, true) end
	self.m_Guests[index] = guest
	guest.timer = setTimer(function() self:onOrderTimeout(index) end, RESTAURANT_ORDER_WAIT * 1000, 1)
	for _, player in ipairs(self:getPresent()) do player:sendShortMessage(("Yeni sipariş: %s"):format(self:getOrderText(guest)), self:getName()) end
	return index
end

function Restaurant:getOrderText(guest)
	local names = {}
	for i, dish in ipairs(guest.order) do names[i] = RESTAURANT_DISHES[dish].name end
	return table.concat(names, ", ")
end

function Restaurant:getWaiting()
	local first
	for index, guest in pairs(self.m_Guests) do
		if not guest.served and not guest.cook and (not first or index < first) then first = index end
	end
	return first
end

-- Kimse hazırlamadı: NPC personel servis yapar, yoksa misafir gider.
function Restaurant:onOrderTimeout(index)
	local guest = self.m_Guests[index]
	if not guest or guest.served or guest.cook then return end
	if self.m_Staff then
		self:serve(index, 0.5)
	else
		self:rateService(0)
		self:removeGuest(index)
	end
end

-- Çalışan siparişi minigame ile hazırlar.
function Restaurant:prepare(player)
	local index = self:getWaiting()
	if not index then player:sendInfo("Bekleyen sipariş yok.") return end
	local guest = self.m_Guests[index]
	if not JobMinigame:getSingleton():start(player, "siparis", {title = self:getOrderText(guest), hint = "Sırayı aklında tut, aynı sırayla koy", job = "esnaf"}, function(player, score)
		if self.m_Guests[index] == guest then
			guest.cook = nil
			self:serve(index, score, player)
		end
	end) then return end
	guest.cook = player
end

function Restaurant:serve(index, score, player)
	local guest = self.m_Guests[index]
	if not guest or guest.served then return end
	guest.served = true
	local bill = math.floor(guest.bill * (player and 0.9 + 0.3 * score or 1))
	RestaurantManager:getSingleton().m_GuestBank:transferMoney(self:getTill(), math.floor(bill * (1 - JOB_INCOME_TAX)), "Misafir hesabı", "Restaurant", "Guest")
	self:addTurnover(bill)
	self:rateService(score)
	if player then
		player:giveJobXP("esnaf", JOBS.esnaf.xp)
		if not self:isOwner(player) then
			self:getTill():transferMoney({player, true}, math.floor(bill * RESTAURANT_WORKER_SHARE), "Lokanta çalışan payı", "Restaurant", "Worker")
		end
		PlayerEconomy.workDone(player, "esnaf", bill)
		player:sendSuccess(("Sipariş tamam: %s"):format(toMoneyString(bill)))
	else
		self:getTill():transferMoney(RestaurantManager:getSingleton().m_GuestBank, RESTAURANT_STAFF_FEE, "Personel ücreti", "Restaurant", "Staff")
	end
	setPedAnimation(guest.ped, "FOOD", "EAT_Burger", -1, true, false, false)
	guest.timer = setTimer(function() self:removeGuest(index) end, 90 * 1000, 1)
end

function Restaurant:removeGuest(index)
	local guest = self.m_Guests[index]
	if not guest then return end
	self.m_Guests[index] = nil
	if isTimer(guest.timer) then killTimer(guest.timer) end
	if isElement(guest.ped) then guest.ped:destroy() end
end

-- Oyuncu müşteri
function Restaurant:sellToPlayer(player, dish)
	local price = self.m_Menu[dish]
	if not price then return end
	if not self:canCook(dish) then player:sendError("Malzeme bitti.") return end
	if player:getMoney() < price then player:sendError("Üstünde yeterli nakit yok.") return end
	player:transferMoney(self:getTill(), price, "Yemek: " .. RESTAURANT_DISHES[dish].name, "Restaurant", "Player")
	self:cook(dish)
	self:addTurnover(price)
	player:setHealth(math.min(100, player:getHealth() + RESTAURANT_DISHES[dish].health))
	player:sendInfo(("Afiyet olsun: %s"):format(RESTAURANT_DISHES[dish].name))
end

-- Günlük kira: açıldığı günler tam, hiç açılmadığı günler dörtte bir. Üç kez ödenmezse mekân elden gider.
function Restaurant:chargeRent(now)
	if now - self.m_LastRent < 86400 then return true end
	local opened = self.m_LastOpen > self.m_LastRent
	self.m_LastRent = now
	local rent = opened and self.m_Type.rent or math.floor(self.m_Type.rent / 4)
	local bank = RestaurantManager:getSingleton().m_GuestBank
	if self:getTill():transferMoney(bank, rent, "Mekân kirası", "Restaurant", "Rent") then
		self.m_Unpaid = 0
	else
		local owner, offline = DatabasePlayer.get(self.m_OwnerId)
		if offline then owner:load(true) end
		local paid = owner:transferBankMoney(bank, rent, "Mekân kirası", "Restaurant", "Rent")
		if offline then delete(owner) end
		self.m_Unpaid = paid and 0 or self.m_Unpaid + 1
	end
	return self.m_Unpaid < 3
end
