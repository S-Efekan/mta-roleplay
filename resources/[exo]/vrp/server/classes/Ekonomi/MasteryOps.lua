-- İşletmelerin kendi işleri: tekne filosu, ırgat, ocak, durak taksisi, kurye, danışman, uzun dönem taşıma.
-- Mastery sınıfının devamı; ayarlar shared/constants/mastery.lua içinde.
local SCENES = { -- iş sürerken dünyada görünen NPC'ler (yalnız görüntü)
	balikci = {vehicle = 453, {2560, -2960, 0.4, 200}, {2480, -3000, 0.4, 160}, {2650, -2990, 0.4, 240}},
	ciftci = {ped = 158, {-24, 1188, 18.9, 90}, {-28, 1186, 18.9, 45}, {-32, 1188, 18.9, 270}},
}

function Mastery:loadOps(business, data)
	business.tokens, business.work = data.tokens or 0, data.work or 0
	business.units = data.units or 1
	business.jobs = data.jobs or {}			-- bitiş zamanları
	business.goods = data.goods or {}		-- işletme deposu: [mal] = birim
	business.supply = data.supply or false	-- lokantaların düzenli siparişini depodan karşıla
	business.long = data.long or false		-- {biten sefer, son gün}
	self:refreshScene(business)
end

function Mastery:getOpsData(business)
	return {tokens = business.tokens, work = math.floor(business.work), units = business.units, jobs = business.jobs, goods = business.goods, supply = business.supply, long = business.long}
end

function Mastery:getWorkerLimit(business) return MASTER_WORKER_LIMITS[business.job] or MASTER_WORKERS end

function Mastery:getDepot(business)
	local total = 0
	for _, amount in pairs(business.goods) do total = total + amount end
	return total
end

-- Ekip iş bitirdikçe çağrılır.
function Mastery:workForOps(business, amount)
	if business.long then
		business.long[1] = business.long[1] + 1
		if business.long[1] >= MASTER_LONG_TRIPS then
			business.long = false
			local reward = MASTER_LONG_REWARD + MASTER_LONG_DEPOSIT
			business.till = business.till + reward
			self:notify(business, ("%s: uzun dönem taşıma tamam, kasaya %s girdi."):format(business.name, toMoneyString(reward)))
			self:save(business)
		end
	end
	if not MASTER_OPS[business.job] then return end
	business.work = business.work + amount
	while business.work >= MASTER_TOKEN_WORK do
		business.work = business.work - MASTER_TOKEN_WORK
		business.tokens = math.min(MASTER_TOKEN_MAX, business.tokens + 1)
	end
end

function Mastery:startOp(player, business)
	local op = MASTER_OPS[business.job]
	if not op then return end
	if #business.jobs >= business.units then player:sendError(("Boşta %s yok."):format(op.unit:lower())) return end
	if business.tokens < 1 then player:sendError(("İş hakkın yok. Ekip %s daha kazanınca bir hak gelir."):format(toMoneyString(math.ceil(MASTER_TOKEN_WORK - business.work)))) return end
	if op.goods and self:getDepot(business) >= MASTER_DEPOT then player:sendError("Depo dolu, önce malı sat.") return end
	if not player:transferBankMoney(self.m_Bank, op.cost, op.name, "Job", "Mastery") then player:sendError(("Bankanda %s olmalı."):format(toMoneyString(op.cost))) return end
	business.tokens = business.tokens - 1
	table.insert(business.jobs, getRealTime().timestamp + op.minutes * 60)
	self:refreshScene(business)
	self:save(business)
	player:sendSuccess(("%s: %d dakikada döner."):format(op.unit, op.minutes))
	return true
end

function Mastery:minute()
	local now = getRealTime().timestamp
	for _, business in pairs(self.m_Businesses) do
		local finished = false
		for i = #business.jobs, 1, -1 do
			if now >= business.jobs[i] then
				table.remove(business.jobs, i)
				self:finishOp(business)
				finished = true
			end
		end
		if business.long and now > business.long[2] then
			business.long, finished = false, true
			self:notify(business, ("%s: uzun dönem taşıma süresinde bitmedi, teminat gitti."):format(business.name))
		end
		if finished then
			self:refreshScene(business)
			self:supplyRestaurants(business)
			self:save(business)
		end
	end
end

function Mastery:finishOp(business)
	local op = MASTER_OPS[business.job]
	local result = {}
	if op.goods then
		for good, range in pairs(op.goods) do
			local amount = math.min(math.random(range[1], range[2]), MASTER_DEPOT - self:getDepot(business))
			if amount > 0 then
				business.goods[good] = (business.goods[good] or 0) + amount
				table.insert(result, ("%d birim %s"):format(amount, MARKET_GOODS[good].name:lower()))
			end
		end
	else
		local pay = op.courier and self:deliverFromRestaurant(business)
		if pay then
			table.insert(result, ("lokantandan %s paket servis"):format(toMoneyString(pay)))
		elseif not op.chance or chance(op.chance) then
			pay = math.random(op.pay[1], op.pay[2])
			business.till = business.till + pay
			table.insert(result, toMoneyString(pay))
		end
	end
	self:notify(business, ("%s, %s döndü: %s."):format(business.name, op.unit:lower(), #result > 0 and table.concat(result, ", ") or "bu sefer iş çıkmadı"))
end

-- Pizzacının kuryesi: sahibin lokantasında malzeme varsa oradan satar, para mekânın kasasına girer.
function Mastery:deliverFromRestaurant(business)
	local manager = RestaurantManager:getSingleton()
	for _, restaurant in ipairs(manager:getOwned(business.owner)) do
		local dishes = {}
		for dish in pairs(restaurant.m_Menu) do table.insert(dishes, dish) end
		local bill, portions = 0, 0
		while portions < MASTER_COURIER_PORTIONS and #dishes > 0 do
			local index = math.random(#dishes)
			local dish = dishes[index]
			if restaurant:cook(dish) then
				-- Paket fiyatı normal fiyata göre; menüyü şişirmek kazandırmaz.
				bill = bill + math.min(restaurant.m_Menu[dish], RESTAURANT_DISHES[dish].price) * MASTER_COURIER_FACTOR
				portions = portions + 1
			else
				table.remove(dishes, index)
			end
		end
		if portions > 0 then
			bill = math.floor(bill)
			manager.m_GuestBank:transferMoney(restaurant:getTill(), math.floor(bill * (1 - JOB_INCOME_TAX)), "Paket servis", "Restaurant", "Guest")
			restaurant:addTurnover(bill)
			restaurant:save()
			return bill
		end
	end
end

-- Lokanta sözleşmesi: panodaki düzenli siparişler depodan karşılanır, bedeli mekânın kasasından çıkar.
function Mastery:supplyRestaurants(business)
	if not business.supply then return end
	local manager, income = RestaurantManager:getSingleton(), 0
	for good, stock in pairs(business.goods) do
		if stock >= 1 then
			for _, order in ipairs(sql:queryFetch("SELECT * FROM ??_supply_orders WHERE Good = ? ORDER BY Price DESC", sql:getPrefix(), good)) do
				local restaurant = manager.m_Restaurants[order.ShopId]
				-- Taban fiyatın altındaki siparişe gidilmez; hal daha iyi öder.
				if restaurant and order.Price >= MARKET_GOODS[good].base then
					local till = restaurant:getTill()
					local amount = math.floor(math.min(order.Amount, business.goods[good], till:getMoney() / order.Price, restaurant.m_Type.storage - restaurant:getStoredUnits()))
					if amount >= 1 and till:transferMoney(self.m_Bank, amount * order.Price, ("%d birim %s"):format(amount, MARKET_GOODS[good].name), "Restaurant", "Supply") then
						restaurant:addStock(good, amount)
						business.goods[good] = business.goods[good] - amount
						income = income + amount * order.Price
						if amount >= order.Amount then sql:queryExec("DELETE FROM ??_supply_orders WHERE Id = ?", sql:getPrefix(), order.Id)
						else sql:queryExec("UPDATE ??_supply_orders SET Amount = Amount - ? WHERE Id = ?", sql:getPrefix(), amount, order.Id) end
						restaurant:save()
					end
				end
			end
		end
	end
	if income > 0 then
		business.till = business.till + income
		self:notify(business, ("%s: lokantalara mal dağıtıldı, kasaya %s girdi."):format(business.name, toMoneyString(income)))
	end
end

-- Arsa inşaatı kereste fabrikalarından alır: satılabilecek toplam ve kasalara dağıtılan bedel.
function Mastery:getAvailable(good, amount)
	local total = 0
	for _, business in pairs(self.m_Businesses) do total = total + (business.goods[good] or 0) end
	return math.min(total, amount)
end

function Mastery:takeGoods(good, amount, price)
	local rest = amount
	for _, business in pairs(self.m_Businesses) do
		local taken = math.min(rest, business.goods[good] or 0)
		if taken > 0 then
			business.goods[good] = business.goods[good] - taken
			business.till = business.till + price * taken / amount
			rest = rest - taken
			self:save(business)
		end
	end
	return rest == 0
end

function Mastery:getSalePrice(business, hall, good)
	return math.floor(Market:getSingleton():getTotal(hall, good, business.goods[good] or 0, false) * (1 - MASTER_SALE_FREIGHT))
end

function Mastery:sellGoods(player, business, good, hall)
	local amount = business.goods[good] or 0
	if not MARKET_HALLS[hall] or amount < 1 then return end
	local price = self:getSalePrice(business, hall, good)
	Market:getSingleton():changeStock(hall, good, amount)
	business.goods[good] = 0
	business.till = business.till + price
	self:save(business)
	player:sendSuccess(("%d birim %s satıldı, kasaya %s girdi."):format(amount, MARKET_GOODS[good].name:lower(), toMoneyString(price)))
	return price
end

function Mastery:buyUnit(player, business)
	local op = MASTER_OPS[business.job]
	if not op or business.units >= op.units then return end
	if not player:transferBankMoney(self.m_Bank, op.price, op.unit, "Job", "Mastery") then player:sendError(("Bankanda %s olmalı."):format(toMoneyString(op.price))) return end
	business.units = business.units + 1
	self:save(business)
	return true
end

function Mastery:startLong(player, business)
	if business.job ~= "kamyoncu" or business.long then return end
	if not player:transferBankMoney(self.m_Bank, MASTER_LONG_DEPOSIT, "Taşıma teminatı", "Job", "Mastery") then player:sendError(("Bankanda %s teminat olmalı."):format(toMoneyString(MASTER_LONG_DEPOSIT))) return end
	business.long = {0, getRealTime().timestamp + MASTER_LONG_DAYS * 86400}
	self:save(business)
	return true
end

-- Dünyadaki görüntü: iş başına bir tekne ya da ırgat, meslek başına en çok üç.
function Mastery:refreshScene(business)
	local scene = SCENES[business.job]
	if not scene then return end
	self.m_Scenes = self.m_Scenes or {}
	local running = 0
	for _, other in pairs(self.m_Businesses) do if other.job == business.job and other.jobs then running = running + #other.jobs end end
	local elements = self.m_Scenes[business.job] or {}
	self.m_Scenes[business.job] = elements
	for i, place in ipairs(scene) do
		if i <= running and not isElement(elements[i]) then
			local x, y, z, rotation = unpack(place)
			if scene.vehicle then
				elements[i] = TemporaryVehicle.create(scene.vehicle, x, y, z, rotation)
				setVehicleLocked(elements[i], true)
			else
				elements[i] = createPed(scene.ped, x, y, z, rotation)
				elements[i]:setData("NPC:Immortal", true, true)
				setPedAnimation(elements[i], "BOMBER", "BOM_Plant_Loop", -1, true, false, false)
			end
			setElementFrozen(elements[i], true)
		elseif i > running and isElement(elements[i]) then
			elements[i]:destroy()
			elements[i] = nil
		end
	end
end

-- Ekran ------------------------------------------------------------------------------

function Mastery:openOps(player, business)
	local op, now, rows, supplies = MASTER_OPS[business.job], getRealTime().timestamp, {}, false
	if op then
		table.insert(rows, {id = "basla", ik = "isletme", ad = op.name, alt = ("%d iş hakkı. Ekibin her %s kazancı bir hak verir."):format(business.tokens, toMoneyString(MASTER_TOKEN_WORK)), sag = toMoneyString(op.cost)})
		for _, time in ipairs(business.jobs) do table.insert(rows, {id = "yolda", ik = "saat", ad = op.unit .. " çalışıyor", sag = ("%d dk"):format(math.max(1, math.ceil((time - now) / 60)))}) end
		if business.units < op.units then table.insert(rows, {id = "birim", ik = "para", ad = "Bir tane daha: " .. op.unit, alt = ("%d / %d"):format(business.units, op.units), sag = toMoneyString(op.price)}) end
		for good in pairs(op.goods or {}) do
			local amount = business.goods[good] or 0
			table.insert(rows, {id = "mal" .. good, ik = good, ad = ("Hale sat: %s"):format(MARKET_GOODS[good].name), alt = ("Depoda %d birim"):format(amount), kapali = amount < 1 and "Mal yok" or nil})
			supplies = supplies or table.find(RESTAURANT_GOODS, good)
		end
		if supplies then table.insert(rows, {id = "dagit", ik = "sozlesme", ad = "Lokantalara sözleşmeli dağıtım", alt = "Düzenli siparişler depodan karşılanır", sag = business.supply and "Açık" or "Kapalı"}) end
	end
	if business.job == "kamyoncu" then
		table.insert(rows, business.long and {id = "uzun", ik = "kamyon", ad = "Uzun dönem taşıma", alt = ("%d saat kaldı"):format(math.max(0, math.ceil((business.long[2] - now) / 3600))), sag = ("%d / %d sefer"):format(business.long[1], MASTER_LONG_TRIPS)}
			or {id = "uzunAl", ik = "kamyon", ad = "Uzun dönem taşıma al", alt = ("%d günde %d sefer, %s teminat"):format(MASTER_LONG_DAYS, MASTER_LONG_TRIPS, toMoneyString(MASTER_LONG_DEPOSIT)), sag = toMoneyString(MASTER_LONG_REWARD)})
	elseif business.job == "emlakci" then
		table.insert(rows, {id = "portfoy", ik = "ev", ad = "Yanımdakinin mülkünü portföye al", alt = ("Arsa ya da iş yeri; satılınca %%%d pay kasana girer"):format(LISTING_OFFICE_FEE * 100)})
	elseif business.job == "tuccar" then
		self:newDay(business)
		table.insert(rows, {id = "ithal", ik = "gemi", ad = "Limandaki partiyi al", alt = ("%d birim, tabandan %%30 ucuz; yük aracınla Los Santos limanında"):format(MASTER_IMPORT_AMOUNT), kapali = business.imported == business.day and "Yarın" or nil})
	end
	ScreenManager:getSingleton():open(player, "liste", {ad = "isletmeIs", yer = "orta", baslik = business.name, alt = "Özel işler", satirlar = rows, tuslar = {{k = "Enter", e = "Seç", is = "sec"}}}, function(player, action, data)
		if action == "sec" and self.m_Businesses[player:getId()] == business then self:onOp(player, business, tostring(data.id)) end
	end)
end

function Mastery:onOp(player, business, id)
	if id == "basla" then self:startOp(player, business)
	elseif id == "birim" then self:buyUnit(player, business)
	elseif id == "uzunAl" then self:startLong(player, business)
	elseif id == "ithal" then self:import(player, business) self:save(business)
	elseif id == "dagit" then
		business.supply = not business.supply
		self:supplyRestaurants(business)
		self:save(business)
	elseif id == "portfoy" then
		local target = RealEstate:getSingleton():getNearbyPlayer(player)
		if not target then player:sendError("Yanında kimse yok.") return end
		RealEstate:getSingleton():openPortfolio(player, target, business)
		return
	elseif id:sub(1, 3) == "mal" and MARKET_GOODS[id:sub(4)] then
		self:openHallChoice(player, business, id:sub(4))
		return
	else
		return
	end
	self:openOps(player, business)
end

function Mastery:openHallChoice(player, business, good)
	local rows = {}
	for _, hall in ipairs(MARKET_HALL_ORDER) do table.insert(rows, {id = hall, ik = "hal", ad = MARKET_HALLS[hall].name, price = self:getSalePrice(business, hall, good), sag = toMoneyString(self:getSalePrice(business, hall, good))}) end
	table.sort(rows, function(a, b) return a.price > b.price end)
	ScreenManager:getSingleton():open(player, "liste", {ad = "isletmeHal", yer = "orta", baslik = MARKET_GOODS[good].name, alt = ("%d birim, %%%d nakliye düşülmüş"):format(business.goods[good] or 0, MASTER_SALE_FREIGHT * 100), satirlar = rows, tuslar = {{k = "Enter", e = "Sat", is = "sat"}}}, function(player, action, data)
		if action ~= "sat" or self.m_Businesses[player:getId()] ~= business then return end
		self:sellGoods(player, business, good, tostring(data.id))
		ScreenManager:getSingleton():close(player, "isletmeHal")
		self:openOps(player, business)
	end)
end
