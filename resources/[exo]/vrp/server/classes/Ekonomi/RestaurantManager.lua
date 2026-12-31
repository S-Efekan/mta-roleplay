-- Lokantaların satışı, misafir dağıtımı, siparişleri ve NPC sürücüsü.
-- /mekan: içinde bulunulan mekânın ekranı, /teslim: kapıdaki araçtan mal teslimi
RestaurantManager = inherit(Singleton)
RestaurantManager.GuestSkins = {7, 9, 12, 14, 15, 17, 20, 21, 24, 28, 37, 40, 43, 46, 55, 56, 60, 69, 76, 91, 93, 148, 150, 170, 185, 187}

local DELIVERY_RANGE = 40

function RestaurantManager:constructor()
	self.m_GuestBank = BankServer.get("server.restaurant")
	self.m_Restaurants = {}
	self.m_Runs = {}			-- NPC sürücünün yoldaki yükleri
	self.m_GuestDebt = 0
	for _, row in ipairs(sql:queryFetch("SELECT * FROM ??_restaurants", sql:getPrefix())) do
		local shop = ShopManager:getSingleton():getFromId(row.ShopId)
		if shop and shop.m_RestaurantType then
			self.m_Restaurants[row.ShopId] = Restaurant:new(shop, row.OwnerId, fromJSON(row.Data), row.LastRent, row.LastOpen)
		end
	end
	self.m_MinuteTimer = setTimer(bind(self.minute, self), 60 * 1000, 0)
	self.m_HourTimer = setTimer(bind(self.hourly, self), 60 * 60 * 1000, 0)
	addCommandHandler("mekan", function(player) if player:isLoggedIn() then self:openHere(player) end end)
	addCommandHandler("teslim", function(player) if player:isLoggedIn() then self:openDelivery(player) end end)
	-- F1 menüsündeki "İşlerim" sayfası
	addRemoteEvents{"businessCommand"}
	addEventHandler("businessCommand", root, function(action)
		if not client or not client:isLoggedIn() or client:isDead() then return end
		if action == "mekan" then self:openHere(client)
		elseif action == "teslim" then self:openDelivery(client)
		elseif action == "isletme" then Mastery:getSingleton():open(client)
		elseif action == "insa" then Building:getSingleton():startHere(client)
		elseif action == "defter" then Market:getSingleton():openBook(client) end
	end)
end

function RestaurantManager:destructor()
	for _, run in ipairs(self.m_Runs) do self:finishRun(run) end
	for _, restaurant in pairs(self.m_Restaurants) do
		restaurant:save()
		delete(restaurant)
	end
end

function RestaurantManager:getFromShop(shop) return self.m_Restaurants[shop:getId()] end

function RestaurantManager:getOwned(playerId)
	local owned = {}
	for _, restaurant in pairs(self.m_Restaurants) do if restaurant.m_OwnerId == playerId then table.insert(owned, restaurant) end end
	return owned
end

-- Sahibin mekânlarının bugünkü gerçek cirosu; paravan aklama sınırı bunu kullanır.
function RestaurantManager:getDailyTurnover(player)
	local total = 0
	for _, restaurant in ipairs(self:getOwned(player:getId())) do total = total + restaurant:getDailyTurnover() end
	return total
end

-- Zaman ------------------------------------------------------------------------

function RestaurantManager:minute()
	local now, open, visible = getRealTime().timestamp, {}, 0
	for _, restaurant in pairs(self.m_Restaurants) do
		for _ in pairs(restaurant.m_Guests) do visible = visible + 1 end
		if restaurant.m_Open and #restaurant:getPresent() > 0 then
			restaurant.m_LastOpen = now
			local rating = restaurant:getRating()
			if rating > 0 then table.insert(open, {restaurant, rating}) end
		end
	end
	for i = #self.m_Runs, 1, -1 do
		if now >= self.m_Runs[i].arrive then
			local run = table.remove(self.m_Runs, i)
			self:finishRun(run)
			self:placeOrders(run.restaurant)
		end
	end
	if #open == 0 then self.m_GuestDebt = 0 return end

	-- Havuz mekân sayısıyla büyümez: misafirler puana göre dağılır.
	self.m_GuestDebt = self.m_GuestDebt + math.max(RESTAURANT_GUESTS_MIN, #getElementsByType("player") * RESTAURANT_GUESTS_PER_PLAYER) / 60
	while self.m_GuestDebt >= 1 do
		self.m_GuestDebt = self.m_GuestDebt - 1
		if visible < RESTAURANT_NPC_LIMIT then
			local restaurant = RestaurantManager.pick(open)
			if restaurant:addGuest() then visible = visible + 1 end
		end
	end
end

function RestaurantManager.pick(open)
	local total = 0
	for _, entry in ipairs(open) do total = total + entry[2] end
	local roll = math.random() * total
	for i, entry in ipairs(open) do
		roll = roll - entry[2]
		if roll <= 0 or i == #open then return entry[1] end
	end
end

function RestaurantManager:hourly()
	local now = getRealTime().timestamp
	for shopId, restaurant in pairs(self.m_Restaurants) do
		local lost = restaurant:spoil(now)
		if lost >= 1 then self:notifyOwner(restaurant, ("%s: %d birim malzeme bozuldu."):format(restaurant:getName(), lost)) end
		if not restaurant:chargeRent(now) then
			self:close(restaurant, "kirası ödenmediği için")
		elseif now - restaurant.m_LastOpen > RESTAURANT_IDLE_DAYS * 86400 then
			self:close(restaurant, ("%d gün açılmadığı için"):format(RESTAURANT_IDLE_DAYS))
		else
			self:placeOrders(restaurant)
			restaurant:save()
		end
	end
end

function RestaurantManager:notifyOwner(restaurant, text)
	local owner, offline = DatabasePlayer.get(restaurant.m_OwnerId)
	if offline then
		owner:addOfflineMessage(text)
		delete(owner)
	else
		owner:sendInfo(text)
	end
end

-- Alım, satım ---------------------------------------------------------------------

function RestaurantManager:getShopAround(player)
	for _, shop in pairs(ShopManager.Map) do
		if shop.m_RestaurantType and shop.m_Interior == player:getInterior() and shop.m_Dimension == player:getDimension() and player:getInterior() > 0 then return shop end
	end
end

function RestaurantManager:openHere(player)
	local shop = self:getShopAround(player)
	if shop then
		local restaurant = self:getFromShop(shop)
		if not restaurant then self:openSale(player, shop)
		elseif restaurant:isOwner(player) then self:openManage(player, restaurant)
		else self:openCounter(player, shop) end
		return
	end
	local rows = {}
	for _, restaurant in ipairs(self:getOwned(player:getId())) do
		table.insert(rows, {id = restaurant.m_Shop:getId(), ik = "lokanta", ad = restaurant:getName(), alt = ("Bugün %d misafir, ciro %s"):format(restaurant.m_Turnover.day == Restaurant.getDay() and restaurant.m_Turnover.guests or 0, toMoneyString(restaurant:getDailyTurnover())),
			sag = toMoneyString(restaurant:getTill():getMoney())})
	end
	if #rows == 0 then player:sendInfo("Yemek dükkânlarının içindeyken /mekan yazarak mekânı satın alabilirsin.") return end
	ScreenManager:getSingleton():open(player, "liste", {ad = "mekan", yer = "orta", baslik = "Mekânların", satirlar = rows, tuslar = {{k = "Enter", e = "Haritada göster", is = "yol"}}}, function(player, action, data)
		local restaurant = self.m_Restaurants[tonumber(data.id)]
		if action == "yol" and restaurant then player:startNavigationTo(restaurant.m_Shop.m_Position) end
	end)
end

function RestaurantManager:openSale(player, shop)
	local definition = RESTAURANT_TYPES[RESTAURANT_SHOP_TYPES[shop.m_RestaurantType]]
	if RESTAURANT_EXCLUDED[shop:getId()] then player:sendInfo("Bu mekân satılık değil.") return end
	ScreenManager:getSingleton():open(player, "onay", {ad = "mekanAl", baslik = shop:getName(), metin = ("%s, %d koltuk, %d yemeklik menü, %d birim depo. Fiyatı %s, günlük kirası %s. Misafir yalnız sen ya da çalışanın içerideyken gelir."):format(
		definition.name, definition.seats, definition.dishes, definition.storage, toMoneyString(definition.price), toMoneyString(definition.rent)), evet = "Satın al"},
		function(player, action)
			ScreenManager:getSingleton():close(player, "mekanAl")
			if action == "evet" then self:buy(player, shop) end
		end)
end

function RestaurantManager:buy(player, shop)
	local definition = RESTAURANT_TYPES[RESTAURANT_SHOP_TYPES[shop.m_RestaurantType]]
	if self:getFromShop(shop) or RESTAURANT_EXCLUDED[shop:getId()] then player:sendError("Bu mekân satılık değil.") return end
	if #self:getOwned(player:getId()) >= 2 then player:sendError("En çok iki mekân işletebilirsin.") return end
	if not player:transferBankMoney(self.m_GuestBank, definition.price, "Mekân: " .. shop:getName(), "Restaurant", "Buy") then
		player:sendError(("Bankanda %s olmalı."):format(toMoneyString(definition.price)))
		return
	end
	-- Önceki kasada kalan para yeni sahibe geçmez.
	if shop.m_BankAccount:getMoney() > 0 then shop.m_BankAccount:transferMoney(self.m_GuestBank, shop.m_BankAccount:getMoney(), "Devir", "Restaurant", "Buy") end
	local now = getRealTime().timestamp
	local restaurant = Restaurant:new(shop, player:getId(), nil, now, now)
	restaurant.m_Menu = {tost = RESTAURANT_DISHES.tost.price, mesrubat = RESTAURANT_DISHES.mesrubat.price}
	restaurant:addStock("un", 20)
	restaurant:addStock("et", 10)
	restaurant:addStock("icecek", 10)
	self.m_Restaurants[shop:getId()] = restaurant
	restaurant:save()
	player:sendSuccess(("%s artık senin. Depoda açılış malzemesi var; /mekan ile yönetirsin."):format(shop:getName()))
	return restaurant
end

function RestaurantManager:close(restaurant, reason)
	local shopId, owner = restaurant.m_Shop:getId(), restaurant.m_OwnerId
	local refund = math.floor(restaurant.m_Type.price / 2)
	local till = restaurant:getTill():getMoney()
	if till > 0 then restaurant:getTill():transferMoney({"player", owner, true}, till, "Mekân kasası", "Restaurant", "Sell") end
	self.m_GuestBank:transferMoney({"player", owner, true}, refund, "Mekân devri", "Restaurant", "Sell")
	if reason then self:notifyOwner(restaurant, ("%s %s kapandı. Kasası ve %s banka hesabına yattı."):format(restaurant:getName(), reason, toMoneyString(refund))) end
	for i = #self.m_Runs, 1, -1 do if self.m_Runs[i].restaurant == restaurant then table.remove(self.m_Runs, i) end end
	sql:queryExec("DELETE FROM ??_restaurants WHERE ShopId = ?", sql:getPrefix(), shopId)
	sql:queryExec("DELETE FROM ??_supply_orders WHERE ShopId = ?", sql:getPrefix(), shopId)
	if Building:isInstantiated() then Building:getSingleton():removeAll("restaurant", shopId) end
	self.m_Restaurants[shopId] = nil
	RealEstate:getSingleton():removeListing("restaurant", shopId)
	delete(restaurant)
end

-- Ekranlar --------------------------------------------------------------------------

-- Tezgâha tıklayınca. Sahipsiz dükkânda false döner, eXo'nun menüsü açılır.
function RestaurantManager:openCounter(player, shop)
	local restaurant = shop.m_RestaurantType and self:getFromShop(shop)
	if not restaurant then return false end
	local rows = {}
	local staff = restaurant:isOwner(player) or restaurant:isWorker(player)
	if staff then
		local waiting = 0
		for _, guest in pairs(restaurant.m_Guests) do if not guest.served and not guest.cook then waiting = waiting + 1 end end
		table.insert(rows, {id = "hazirla", ik = "ocak", ad = "Sipariş hazırla", alt = ("%d misafir bekliyor"):format(waiting), kapali = waiting == 0 and "Bekleyen yok" or nil})
	end
	if restaurant:isOwner(player) then table.insert(rows, {id = "yonet", ik = "ayar", ad = "Mekânı yönet"}) end
	for _, dish in ipairs(RESTAURANT_DISH_ORDER) do
		if restaurant.m_Menu[dish] then
			table.insert(rows, {id = dish, ik = "yemek", ad = RESTAURANT_DISHES[dish].name, alt = ("+%d can"):format(RESTAURANT_DISHES[dish].health), sag = toMoneyString(restaurant.m_Menu[dish]), kapali = not restaurant:canCook(dish) and "Malzeme yok" or nil})
		end
	end
	ScreenManager:getSingleton():open(player, "liste", {ad = "tezgah", yer = "sag", baslik = restaurant:getName(), satirlar = rows, bos = "Menü boş.", tuslar = {{k = "Enter", e = "Seç", is = "sec"}}}, function(player, action, data)
		if action ~= "sec" or self:getShopAround(player) ~= shop or self:getFromShop(shop) ~= restaurant then return end
		if data.id == "hazirla" and staff then
			ScreenManager:getSingleton():close(player, "tezgah")
			restaurant:prepare(player)
		elseif data.id == "yonet" and restaurant:isOwner(player) then
			ScreenManager:getSingleton():close(player, "tezgah")
			self:openManage(player, restaurant)
		elseif RESTAURANT_DISHES[data.id] then
			restaurant:sellToPlayer(player, data.id)
		end
	end)
	return true
end

function RestaurantManager:openManage(player, restaurant, tab)
	local general, menu, stock, staff = {}, {}, {}, {}
	general[1] = {id = "acik", ik = "kapi", ad = restaurant.m_Open and "Açık" or "Kapalı", alt = "Misafir kabul durumunu değiştir"}
	general[2] = {id = "cek", ik = "para", ad = "Kasadan çek", sag = toMoneyString(restaurant:getTill():getMoney())}
	general[3] = {id = "yatir", ik = "para", ad = "Kasaya koy"}
	general[4] = {id = "dekor", ik = "sandalye", ad = "Düzenle", alt = ("%d dekor parçası; sandalye koyarsan misafir oturur"):format(restaurant:getDecor())}
	general[5] = {id = "devret", ik = "sat", ad = "Mekânı devret", alt = ("Fiyatının yarısı geri ödenir: %s"):format(toMoneyString(restaurant.m_Type.price / 2))}
	local dishes = 0
	for _ in pairs(restaurant.m_Menu) do dishes = dishes + 1 end
	for _, dish in ipairs(RESTAURANT_DISH_ORDER) do
		local definition, recipe, cost = RESTAURANT_DISHES[dish], {}, 0
		for _, good in ipairs(RESTAURANT_GOODS) do
			if definition.recipe[good] then
				table.insert(recipe, {MARKET_GOODS[good].name, (tostring(definition.recipe[good]):gsub("%.", ","))})
				cost = cost + definition.recipe[good] * MARKET_GOODS[good].base
			end
		end
		table.insert(menu, {id = dish, ik = "yemek", ad = definition.name, alt = restaurant.m_Menu[dish] and "Menüde" or "Menüde değil", sag = restaurant.m_Menu[dish] and toMoneyString(restaurant.m_Menu[dish]) or nil,
			ayrinti = {metin = ("Misafir %s fiyatı normal bulur, malzemesi yaklaşık %s."):format(toMoneyString(definition.price), toMoneyString(cost)), degerler = recipe}})
	end
	for _, good in ipairs(RESTAURANT_GOODS) do
		local standing = restaurant.m_Standing[good]
		table.insert(stock, {id = good, ik = good, ad = MARKET_GOODS[good].name, alt = standing and ("Hep %d birim bulunsun, birimi %s"):format(standing.amount, toMoneyString(standing.price)) or "Düzenli sipariş yok", sag = ("%d birim"):format(restaurant:getStock(good))})
	end
	staff[1] = {id = "personel", ik = "kisi", ad = "NPC personel", alt = ("Misafir başına %d $; bekleyen siparişi o hazırlar"):format(RESTAURANT_STAFF_FEE), sag = restaurant.m_Staff and "Çalışıyor" or "Yok"}
	staff[2] = {id = "surucu", ik = "kamyonet", ad = "NPC sürücü", alt = "Düzenli siparişi halden getirir; yükün %15'i, en az 300 $", sag = restaurant.m_Driver and "Çalışıyor" or "Yok"}
	for _, worker in ipairs(restaurant.m_Workers) do table.insert(staff, {id = "cikar" .. worker[1], ik = "kisi", ad = worker[2], alt = "Çalışan: hazırladığı hesabın %15'i. Seçersen işten çıkarırsın."}) end
	for _, other in ipairs(getElementsWithinRange(player:getPosition(), 10, "player")) do
		if other ~= player and other:getDimension() == player:getDimension() and other:isLoggedIn() and not restaurant:isWorker(other) then table.insert(staff, {id = "al" .. other:getId(), ik = "kisi", ad = ("%s: işe al"):format(other:getName())}) end
	end
	local select = {{k = "Enter", e = "Seç", is = "sec"}}
	ScreenManager:getSingleton():open(player, "liste", {ad = "yonet", yer = "orta", baslik = restaurant:getName(), alt = ("Puan %d / 100, bugünkü ciro %s, depo %d / %d"):format(restaurant:getRating(), toMoneyString(restaurant:getDailyTurnover()), restaurant:getStoredUnits(), restaurant.m_Type.storage),
		sekmeler = {{ad = "Genel", satirlar = general, tuslar = select}, {ad = "Menü", satirlar = menu, tuslar = {{k = "Enter", e = "Fiyat ver", is = "fiyat"}, {k = "Delete", e = "Menüden çıkar", is = "sil"}}},
			{ad = "Depo", satirlar = stock, tuslar = {{k = "Enter", e = "Düzenli sipariş", is = "siparis"}}}, {ad = "Kadro", satirlar = staff, tuslar = select}}, sekme = tab},
		function(player, action, data) if self.m_Restaurants[restaurant.m_Shop:getId()] == restaurant and restaurant:isOwner(player) then self:onManage(player, restaurant, action, data, dishes) end end)
end

function RestaurantManager:askNumber(player, title, fields, callback)
	ScreenManager:getSingleton():open(player, "form", {ad = "sayi", baslik = title, alanlar = fields, gonder = "Kaydet"}, function(player, action, data)
		if action ~= "gonder" then return end
		ScreenManager:getSingleton():close(player, "sayi")
		local values = {}
		for i, field in ipairs(fields) do
			local value = tonumber(data[field.id] or (type(data.alanlar) == "table" and data.alanlar[field.id]))
			if not value or isNan(value) or value < 0 or value > 10000000 then player:sendError("Geçerli bir sayı yaz.") return end
			values[i] = math.floor(value)
		end
		callback(unpack(values))
	end)
end

function RestaurantManager:onManage(player, restaurant, action, data, dishes)
	local id = tostring(data.id)
	if action == "fiyat" and RESTAURANT_DISHES[id] then
		if not restaurant.m_Menu[id] and dishes >= restaurant.m_Type.dishes then player:sendError(("Menüde en çok %d yemek olabilir."):format(restaurant.m_Type.dishes)) return end
		self:askNumber(player, RESTAURANT_DISHES[id].name, {{id = "fiyat", ad = "Fiyat ($)", tur = "sayi", deger = restaurant.m_Menu[id] or RESTAURANT_DISHES[id].price}}, function(price)
			local normal = RESTAURANT_DISHES[id].price
			restaurant.m_Menu[id] = math.floor(math.max(normal * RESTAURANT_PRICE_MIN, math.min(normal * RESTAURANT_PRICE_MAX, price)))
			if restaurant.m_Menu[id] ~= price then player:sendInfo(("Fiyat %s olarak sınırlandı."):format(toMoneyString(restaurant.m_Menu[id]))) end
			restaurant:save()
			self:openManage(player, restaurant, 2)
		end)
	elseif action == "sil" and restaurant.m_Menu[id] then
		restaurant.m_Menu[id] = nil
		restaurant:save()
		self:openManage(player, restaurant, 2)
	elseif action == "siparis" and table.find(RESTAURANT_GOODS, id) then
		local standing = restaurant.m_Standing[id] or {amount = 40, price = math.ceil(MARKET_GOODS[id].base * 1.25)}
		self:askNumber(player, MARKET_GOODS[id].name, {{id = "miktar", ad = "Depoda hep bulunsun (birim)", tur = "sayi", deger = standing.amount}, {id = "fiyat", ad = "Birimine verdiğin ($)", tur = "sayi", deger = standing.price}}, function(amount, price)
			restaurant.m_Standing[id] = amount > 0 and {amount = math.min(amount, restaurant.m_Type.storage), price = math.max(1, math.min(500, price))} or nil
			self:placeOrders(restaurant)
			restaurant:save()
			self:openManage(player, restaurant, 3)
		end)
	elseif action == "sec" then
		if id == "acik" then restaurant.m_Open = not restaurant.m_Open
		elseif id == "personel" then restaurant.m_Staff = not restaurant.m_Staff
		elseif id == "surucu" then restaurant.m_Driver = not restaurant.m_Driver
		elseif id == "cek" then
			self:askNumber(player, "Kasadan çek", {{id = "tutar", ad = "Tutar ($)", tur = "sayi", deger = restaurant:getTill():getMoney()}}, function(amount)
				if amount > 0 and not restaurant:getTill():transferMoney({player, true}, amount, "Mekân kasası", "Restaurant", "Withdraw") then player:sendError("Kasada bu kadar para yok.") end
			end)
			return
		elseif id == "yatir" then
			self:askNumber(player, "Kasaya koy", {{id = "tutar", ad = "Tutar ($)", tur = "sayi", deger = 1000}}, function(amount)
				if amount > 0 and not player:transferBankMoney(restaurant:getTill(), amount, "Mekân kasası", "Restaurant", "Deposit") then player:sendError("Bankanda bu kadar para yok.") end
			end)
			return
		elseif id == "dekor" then
			ScreenManager:getSingleton():close(player, "yonet")
			Building:getSingleton():start(player, "restaurant", restaurant.m_Shop:getId())
			return
		elseif id == "devret" then
			ScreenManager:getSingleton():open(player, "onay", {ad = "devret", baslik = "Mekânı devret", metin = ("%s devlete geçer; kasadaki para ve %s banka hesabına yatar. Depodaki mal ve dekor gider."):format(restaurant:getName(), toMoneyString(restaurant.m_Type.price / 2)), evet = "Devret"}, function(player, answer)
				ScreenManager:getSingleton():close(player, "devret")
				if answer == "evet" and self.m_Restaurants[restaurant.m_Shop:getId()] == restaurant then
					ScreenManager:getSingleton():close(player, "yonet")
					self:close(restaurant)
				end
			end)
			return
		elseif id:sub(1, 5) == "cikar" then
			for i, worker in ipairs(restaurant.m_Workers) do if worker[1] == tonumber(id:sub(6)) then table.remove(restaurant.m_Workers, i) break end end
		elseif id:sub(1, 2) == "al" then
			self:hire(player, restaurant, tonumber(id:sub(3)))
			return
		else
			return
		end
		restaurant:save()
		self:openManage(player, restaurant, (id == "personel" or id == "surucu" or id:sub(1, 5) == "cikar") and 4 or 1)
	end
end

function RestaurantManager:hire(player, restaurant, targetId)
	local target = targetId and DatabasePlayer.Map[targetId]
	if not isElement(target) or (target:getPosition() - player:getPosition()).length > 12 or target:getDimension() ~= player:getDimension() then return end
	if #restaurant.m_Workers >= 5 then player:sendError("En çok beş çalışan alabilirsin.") return end
	QuestionBox:new(target, ("%s seni %s için işe almak istiyor. Hazırladığın hesabın %%15'ini alırsın. Kabul ediyor musun?"):format(player:getName(), restaurant:getName()), function()
		if not isElement(target) or restaurant:isWorker(target) or #restaurant.m_Workers >= 5 then return end
		table.insert(restaurant.m_Workers, {target:getId(), target:getName()})
		restaurant:save()
		target:sendSuccess("İşe girdin. Tezgâha tıklayıp sipariş hazırlayabilirsin.")
		if isElement(player) then player:sendSuccess(("%s işe girdi."):format(target:getName())) end
	end, function() if isElement(player) then player:sendInfo("Teklifin kabul edilmedi.") end end, player, 12)
end

-- Malzeme ---------------------------------------------------------------------------

-- Düzenli siparişin eksiğini panoya yazar; sürücüsü olan mekânın eksiğini NPC getirir.
function RestaurantManager:placeOrders(restaurant)
	local shopId = restaurant.m_Shop:getId()
	sql:queryExec("DELETE FROM ??_supply_orders WHERE ShopId = ?", sql:getPrefix(), shopId)
	local incoming = 0 -- yoldaki ve sipariş edilen mal da depoda yer tutar
	for _, good in ipairs(RESTAURANT_GOODS) do incoming = incoming + self:getOnTheWay(restaurant, good) end
	for good, standing in pairs(restaurant.m_Standing) do
		local missing = standing.amount - math.floor(restaurant:getStock(good)) - self:getOnTheWay(restaurant, good)
		missing = math.min(missing, math.floor(restaurant.m_Type.storage - restaurant:getStoredUnits() - incoming))
		if missing >= math.max(5, standing.amount * 0.2) then
			incoming = incoming + missing
			if restaurant.m_Driver then
				self:startRun(restaurant, good, missing)
			else
				sql:queryExec("INSERT INTO ??_supply_orders (ShopId, Good, Amount, Price) VALUES (?, ?, ?, ?)", sql:getPrefix(), shopId, good, missing, standing.price)
			end
		end
	end
end

function RestaurantManager:getOnTheWay(restaurant, good)
	local amount = 0
	for _, run in ipairs(self.m_Runs) do if run.restaurant == restaurant and run.good == good then amount = amount + run.amount end end
	return amount
end

-- NPC sürücü: en ucuz halden alır, ücreti kasadan çıkar, oyuncudan bir buçuk kat uzun sürede gelir.
function RestaurantManager:startRun(restaurant, good, amount)
	for _, run in ipairs(self.m_Runs) do if run.restaurant == restaurant then return false end end -- mekân başına bir sürücü
	local market, best, price = Market:getSingleton(), nil, math.huge
	for _, hall in ipairs(MARKET_HALL_ORDER) do
		if market.m_Halls[hall][good].Stock >= amount then
			local total = market:getTotal(hall, good, amount, true)
			if total < price then best, price = hall, total end
		end
	end
	if not best then return false end
	local fee = math.max(RESTAURANT_DRIVER_MIN, math.floor(price * RESTAURANT_DRIVER_RATE))
	if restaurant:getTill():getMoney() < price + fee then
		self:notifyOwner(restaurant, ("%s: kasada sürücünün %s alacak parası yok."):format(restaurant:getName(), MARKET_GOODS[good].name:lower()))
		return false
	end
	restaurant:getTill():transferMoney(self.m_GuestBank, price + fee, "NPC sürücü: " .. MARKET_GOODS[good].name, "Restaurant", "Driver")
	market:changeStock(best, good, -amount)
	local hall, target = MARKET_HALLS[best], restaurant.m_Shop.m_Position
	local distance = getDistanceBetweenPoints2D(hall.x, hall.y, target.x, target.y)
	local run = {restaurant = restaurant, good = good, amount = amount, value = price, arrive = getRealTime().timestamp + math.floor(180 + distance * 1.4 / 20 * 1.5)}
	-- Yükleme sırasında araç halde görünür; soygun yalnız bu üç dakikada mümkündür.
	run.vehicle = TemporaryVehicle.create(482, hall.x - 7, hall.y - 7, hall.z + 0.5, 0)
	setElementFrozen(run.vehicle, true)
	setVehicleLocked(run.vehicle, true)
	run.driver = createPed(27, hall.x - 7, hall.y - 7, hall.z + 2)
	warpPedIntoVehicle(run.driver, run.vehicle)
	run.driver:setData("NPC:Immortal", true, true)
	run.vehicle.m_SupplyRun = run
	run.driver:setData("clickable", true, true)
	addEventHandler("onElementClicked", run.driver, function(button, state, player)
		if button == "left" and state == "down" and (player:getPosition() - run.vehicle:getPosition()).length < 6 then self:tryRobRun(player, run) end
	end)
	run.timer = setTimer(function() self:hideRun(run) end, 180 * 1000, 1)
	table.insert(self.m_Runs, run)
	return true
end

function RestaurantManager:hideRun(run)
	if isTimer(run.timer) then killTimer(run.timer) end
	if isElement(run.driver) then run.driver:destroy() end
	if isElement(run.vehicle) then run.vehicle:destroy() end
end

function RestaurantManager:finishRun(run)
	self:hideRun(run)
	run.restaurant:addStock(run.good, run.amount)
	self:notifyOwner(run.restaurant, ("%s: sürücü %d birim %s getirdi."):format(run.restaurant:getName(), run.amount, MARKET_GOODS[run.good].name:lower()))
end

-- Yalnız illegal taraf soyabilir; mekân sahibi ve çalışanı kendi sürücüsünü soyup sigorta alamaz.
function RestaurantManager:tryRobRun(player, run)
	if not player:isIllegal() then return end
	if player:isNewbieProtected() then player:sendError("İlk 5 saatte suç işleyemezsin.") return end
	if player.vehicle or isElement(run.robber) and JobMinigame:getSingleton():isPlaying(run.robber) or run.restaurant:isOwner(player) or run.restaurant:isWorker(player) then return end
	if JobMinigame:getSingleton():start(player, "kilit", {title = "Kamyonetin kasası", hint = "Kilidi sessizce aç", difficulty = 3, job = "suc"}, function(player, score)
		run.robber = nil
		if not isElement(run.vehicle) or (player:getPosition() - run.vehicle:getPosition()).length > 10 then return end
		local position = run.vehicle:getPosition()
		Illegal.wanted(player, 2, "Mal kamyoneti soygunu")
		Illegal.alertPolice("Bir mal kamyoneti soyuluyor.", position.x, position.y, position.z)
		if score < 0.5 then player:sendError("Kasa açılmadı, sürücü polisi aradı.") return end
		local value = self:robRun(run.vehicle)
		if value then player:payForJob("suc", {base = value * 0.4, xp = 15, score = score, reason = "Mal kamyoneti"}) end
	end) then run.robber = player end
end

-- Soyulan yükün değerini döndürür; sahibi sigortadan %70'ini alır. vehicle.m_SupplyRun olan araç.
function RestaurantManager:robRun(vehicle)
	local run = vehicle.m_SupplyRun
	local index = run and table.find(self.m_Runs, run)
	if not index then return false end
	table.remove(self.m_Runs, index)
	self:hideRun(run)
	self.m_GuestBank:transferMoney(run.restaurant:getTill(), math.floor(run.value * RESTAURANT_INSURANCE), "Sigorta", "Restaurant", "Insurance")
	self:notifyOwner(run.restaurant, ("%s: sürücün soyuldu, sigorta %s ödedi."):format(run.restaurant:getName(), toMoneyString(run.value * RESTAURANT_INSURANCE)))
	return run.value, run.good, run.amount
end

-- Kapıdaki araçtan teslim: tüccar panodaki siparişi doldurur, sahibi kendi malını depoya koyar.
function RestaurantManager:getDeliveryTarget(player)
	if player:getInterior() ~= 0 or player:getDimension() ~= 0 then return end
	for _, restaurant in pairs(self.m_Restaurants) do
		if (restaurant.m_Shop.m_Position - player:getPosition()).length < DELIVERY_RANGE then
			return restaurant, Cargo.findVehicle(player, player:getPosition(), 15)
		end
	end
end

function RestaurantManager:openDelivery(player)
	if RealEstate:getSingleton():deliverWood(player) then return end
	local restaurant, vehicle = self:getDeliveryTarget(player)
	if not restaurant then player:sendInfo("Teslim için malı bir lokantanın kapısına götür.") return end
	if not vehicle then player:sendError("Yük aracın yanında değil.") return end
	local rows = {}
	if restaurant:isOwner(player) then
		for _, good in ipairs(RESTAURANT_GOODS) do
			local loaded = Cargo.getAmount(vehicle, good)
			if loaded > 0 then table.insert(rows, {id = "depo:" .. good, ik = good, ad = MARKET_GOODS[good].name, alt = ("Araçta %d birim"):format(loaded), sag = "Depoya koy"}) end
		end
	else
		for _, order in ipairs(sql:queryFetch("SELECT * FROM ??_supply_orders WHERE ShopId = ?", sql:getPrefix(), restaurant.m_Shop:getId())) do
			local loaded = Cargo.getAmount(vehicle, order.Good)
			table.insert(rows, {id = order.Id, ik = order.Good, ad = ("%d birim %s"):format(order.Amount, MARKET_GOODS[order.Good].name:lower()), alt = ("Araçta %d birim"):format(loaded), sag = ("%s / birim"):format(toMoneyString(order.Price)), kapali = loaded == 0 and "Araçta yok" or nil})
		end
	end
	ScreenManager:getSingleton():open(player, "liste", {ad = "teslim", yer = "sag", baslik = restaurant:getName(), alt = "Teslimat", satirlar = rows, bos = "Teslim edilecek bir şey yok.", tuslar = {{k = "Enter", e = "Teslim et", is = "teslim"}}}, function(player, action, data)
		if action == "teslim" then self:deliver(player, data.id) end
	end)
end

function RestaurantManager:deliver(player, id)
	local restaurant, vehicle = self:getDeliveryTarget(player)
	if not restaurant or not vehicle then return end
	local good = type(id) == "string" and id:match("^depo:(%a+)$")
	if good and restaurant:isOwner(player) then
		if not table.find(RESTAURANT_GOODS, good) then return end
		local added = restaurant:addStock(good, Cargo.getAmount(vehicle, good))
		if added == 0 then player:sendError("Depoda yer yok.") return end
		Cargo.change(vehicle, good, -added)
		player:sendSuccess(("%d birim %s depoya kondu."):format(added, MARKET_GOODS[good].name:lower()))
		restaurant:save()
	else
		local order = tonumber(id) and sql:queryFetchSingle("SELECT * FROM ??_supply_orders WHERE Id = ? AND ShopId = ?", sql:getPrefix(), tonumber(id), restaurant.m_Shop:getId())
		if not order then return end
		if not player:hasPermit("ticaret") then player:sendError("Sipariş teslimi için ticaret ruhsatı gerekiyor.") return end
		local till = restaurant:getTill()
		local amount = math.min(order.Amount, Cargo.getAmount(vehicle, order.Good), math.floor(till:getMoney() / order.Price), math.floor(restaurant.m_Type.storage - restaurant:getStoredUnits()))
		if amount < 1 then player:sendError("Mekânın kasasında para ya da depoda yer yok.") return end
		till:transferMoney({player, true}, amount * order.Price, ("%d birim %s"):format(amount, MARKET_GOODS[order.Good].name), "Restaurant", "Supply")
		Cargo.change(vehicle, order.Good, -amount)
		restaurant:addStock(order.Good, amount)
		if amount >= order.Amount then sql:queryExec("DELETE FROM ??_supply_orders WHERE Id = ?", sql:getPrefix(), order.Id)
		else sql:queryExec("UPDATE ??_supply_orders SET Amount = Amount - ? WHERE Id = ?", sql:getPrefix(), amount, order.Id) end
		Market:getSingleton():rewardTrip(player, vehicle, order.Good, amount, restaurant.m_Shop:getId(), amount * order.Price)
		player:sendSuccess(("Teslim edildi: %d birim, %s"):format(amount, toMoneyString(amount * order.Price)))
		self:notifyOwner(restaurant, ("%s: %d birim %s teslim alındı."):format(restaurant:getName(), amount, MARKET_GOODS[order.Good].name:lower()))
		restaurant:save()
	end
	self:openDelivery(player)
end
