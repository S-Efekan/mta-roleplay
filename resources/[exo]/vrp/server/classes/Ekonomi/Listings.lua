-- Oyuncudan oyuncuya iş yeri ve arsa satışı. RealEstate sınıfının devamı.
-- Sahibi ilanı emlak bürosunda verir (devlet %5 alır) ya da bir emlak ofisinin portföyüne girer (ofis %3 alır).
local KINDS = {r = "restaurant", p = "plot"}

function RealEstate:loadListings()
	self.m_Listings = {restaurant = {}, plot = {}}
	for _, row in ipairs(sql:queryFetch("SELECT * FROM ??_listings", sql:getPrefix())) do
		if self.m_Listings[row.Type] then self.m_Listings[row.Type][row.Id] = {price = row.Price, office = row.Office} end
	end
end

-- Mülkün şu anki sahibi ve tanıtımı
function RealEstate:getProperty(type, id)
	if type == "plot" then
		local plot = self.m_Plots[id]
		if not plot then return end
		return {type = type, id = id, owner = plot.OwnerId, name = PLOTS[id].name, info = ("Arsa, %d parça"):format(Building:getSingleton():countObjects("plot", id)), position = Vector3(PLOTS[id].x, PLOTS[id].y, PLOTS[id].z)}
	end
	local restaurant = RestaurantManager:getSingleton().m_Restaurants[id]
	if not restaurant then return end
	return {type = type, id = id, owner = restaurant.m_OwnerId, name = restaurant:getName(), info = ("%s, %d koltuk, bugünkü ciro %s"):format(restaurant.m_Type.name, restaurant.m_Type.seats, toMoneyString(restaurant:getDailyTurnover())), position = restaurant.m_Shop.m_Position, restaurant = restaurant}
end

function RealEstate:getProperties(ownerId)
	local list = {}
	for id, restaurant in pairs(RestaurantManager:getSingleton().m_Restaurants) do if restaurant.m_OwnerId == ownerId then table.insert(list, self:getProperty("restaurant", id)) end end
	local plotId = self:getOwnedPlot(ownerId)
	if plotId then table.insert(list, self:getProperty("plot", plotId)) end
	return list
end

function RealEstate:hasDebt(property)
	if property.restaurant then return property.restaurant.m_Unpaid > 0 end
	return sql:queryFetchSingle("SELECT Missed FROM ??_property_tax WHERE Type = 'plot' AND Id = ?", sql:getPrefix(), property.id) and true or false
end

function RealEstate:addListing(type, id, price, office)
	price = math.floor(math.max(LISTING_MIN, math.min(LISTING_MAX, price)))
	self.m_Listings[type][id] = {price = price, office = office or 0}
	sql:queryExec("INSERT INTO ??_listings (Type, Id, Price, Office) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE Price = VALUES(Price), Office = VALUES(Office)", sql:getPrefix(), type, id, price, office or 0)
	return price
end

function RealEstate:removeListing(type, id)
	if not self.m_Listings or not self.m_Listings[type][id] then return end
	self.m_Listings[type][id] = nil
	sql:queryExec("DELETE FROM ??_listings WHERE Type = ? AND Id = ?", sql:getPrefix(), type, id)
end

function RealEstate:buyListing(player, type, id, price)
	local listing, property = self.m_Listings[type][id], self:getProperty(type, id)
	if not listing or not property then player:sendError("Bu ilan kalkmış.") return end
	if price ~= listing.price then player:sendError("İlanın fiyatı değişti.") return end
	if property.owner == player:getId() then player:sendError("Bu mülk zaten senin.") return end
	if type == "plot" and self:getOwnedPlot(player:getId()) then player:sendError("Zaten bir arsan var.") return end
	if type == "restaurant" and #RestaurantManager:getSingleton():getOwned(player:getId()) >= 2 then player:sendError("En çok iki mekân işletebilirsin.") return end
	if self:hasDebt(property) then player:sendError("Bu mülkün ödenmemiş borcu var, önce sahibi kapatmalı.") return end
	if not player:transferBankMoney(self.m_Bank, price, "Mülk: " .. property.name, "Building", "Listing") then player:sendError(("Bankanda %s olmalı."):format(toMoneyString(price))) return end

	local office = Mastery:getSingleton().m_Businesses[listing.office]
	if office and office.job ~= "emlakci" then office = nil end
	local fee = math.floor(price * (office and LISTING_OFFICE_FEE or LISTING_FEE))
	self.m_Bank:transferMoney({"player", property.owner, true}, price - fee, "Mülk satışı: " .. property.name, "Building", "Listing")
	if office then
		office.till = office.till + fee
		Mastery:getSingleton():notify(office, ("%s satıldı, kasaya %s pay girdi."):format(property.name, toMoneyString(fee)))
		Mastery:getSingleton():save(office)
	end
	Mastery:getSingleton():notify(property, ("%s satıldı, bankana %s yattı."):format(property.name, toMoneyString(price - fee)))
	self:removeListing(type, id)
	if type == "plot" then
		self:emptyPlotHouse(id)
		local plot = self.m_Plots[id]
		plot.OwnerId, plot.Friends = player:getId(), {}
		plot.save()
	else
		local restaurant = property.restaurant
		local till = restaurant:getTill()
		if till:getMoney() > 0 then till:transferMoney({"player", property.owner, true}, till:getMoney(), "Mekân kasası", "Restaurant", "Sell") end
		restaurant.m_OwnerId, restaurant.m_Workers = player:getId(), {}
		restaurant.m_LastOpen = getRealTime().timestamp
		-- Eski sahibin cirosu yeni sahibin aklama sınırına sayılmaz.
		restaurant.m_Turnover = {day = Restaurant.getDay(), amount = 0, guests = 0}
		restaurant:save()
	end
	player:startNavigationTo(property.position)
	player:sendSuccess(("%s artık senin."):format(property.name))
	return true
end

-- Emlak bürosunun "İş yerleri" sekmesi
function RealEstate:getListingRows(player)
	local rows = {}
	for _, property in ipairs(self:getProperties(player:getId())) do
		local listing, key = self.m_Listings[property.type][property.id], property.type:sub(1, 1) .. property.id
		table.insert(rows, {id = (listing and "geri" or "sat") .. key, ik = "sat", ad = ("%s (senin)"):format(property.name), alt = listing and ("İlanda: %s"):format(toMoneyString(listing.price)) or property.info, sag = listing and "İlandan çek" or "Satışa çıkar"})
	end
	for type, listings in pairs(self.m_Listings) do
		for id, listing in pairs(listings) do
			local property = self:getProperty(type, id)
			if property and property.owner ~= player:getId() then
				local office = Mastery:getSingleton().m_Businesses[listing.office]
				table.insert(rows, {id = "ilan" .. type:sub(1, 1) .. id, ik = type == "plot" and "arsa" or "isletme", ad = property.name, alt = property.info .. (office and ". " .. office.name or ". Sahibinden"), sag = toMoneyString(listing.price)})
			end
		end
	end
	for id, shop in pairs(ShopManager.Map) do
		local definition = RESTAURANT_TYPES[RESTAURANT_SHOP_TYPES[shop.m_RestaurantType or 0]]
		if definition and not RESTAURANT_EXCLUDED[id] and not RestaurantManager:getSingleton():getFromShop(shop) then
			table.insert(rows, {id = "yerr" .. id, ik = "isletme", ad = shop:getName(), alt = ("Devletten %s, %s"):format(definition.name:lower(), getZoneName(shop.m_Position)), sag = toMoneyString(definition.price)})
		end
	end
	return rows
end

function RealEstate:onListingSelect(player, kind, id)
	local action, type = kind:sub(1, -2), KINDS[kind:sub(-1)]
	if not type then return end
	local property = self:getProperty(type, id)
	if action == "yer" and type == "restaurant" and ShopManager.Map[id] then
		player:startNavigationTo(ShopManager.Map[id].m_Position)
	elseif action == "geri" and property and property.owner == player:getId() then
		self:removeListing(type, id)
		self:open(player, 3)
	elseif action == "sat" and property and property.owner == player:getId() then
		RestaurantManager:getSingleton():askNumber(player, property.name, {{id = "fiyat", ad = ("Satış fiyatı ($), %%%d büro payı"):format(LISTING_FEE * 100), tur = "sayi", deger = type == "plot" and PLOT_PRICE or property.restaurant.m_Type.price}}, function(price)
			local current = self:getProperty(type, id)
			if not current or current.owner ~= player:getId() then return end
			player:sendSuccess(("İlan verildi: %s, %s"):format(current.name, toMoneyString(self:addListing(type, id, price))))
			self:open(player, 3)
		end)
	elseif action == "ilan" and property and self.m_Listings[type][id] then
		local price = self.m_Listings[type][id].price
		player:startNavigationTo(property.position)
		ScreenManager:getSingleton():open(player, "onay", {ad = "ilanAl", baslik = property.name, metin = ("%s. Fiyatı %s. Yolu haritanda işaretlendi; önce gidip görebilirsin."):format(property.info, toMoneyString(price)), evet = "Satın al"}, function(player, answer)
			ScreenManager:getSingleton():close(player, "ilanAl")
			if answer == "evet" and ServiceNPC.isNear(player, self.m_Npc) and self:buyListing(player, type, id, price) then ScreenManager:getSingleton():close(player, "emlak") end
		end)
	end
end

-- Emlak ofisi: müşterinin mülkünü portföye alma. Fiyatı ofis yazar, mülk sahibi onaylar.
function RealEstate:openPortfolio(player, target, business)
	local rows = {}
	for _, property in ipairs(self:getProperties(target:getId())) do table.insert(rows, {id = property.type:sub(1, 1) .. property.id, ik = "ev", ad = property.name, alt = property.info}) end
	ScreenManager:getSingleton():open(player, "liste", {ad = "portfoy", yer = "orta", baslik = "Portföye al", alt = target:getName(), satirlar = rows, bos = "Bu kişinin arsası ya da iş yeri yok.", tuslar = {{k = "Enter", e = "Fiyat yaz", is = "sec"}}}, function(player, action, data)
		local type, id = KINDS[tostring(data.id):sub(1, 1)], tonumber(tostring(data.id):sub(2))
		local property = action == "sec" and type and id and self:getProperty(type, id)
		if not property or not isElement(target) or property.owner ~= target:getId() then return end
		RestaurantManager:getSingleton():askNumber(player, property.name, {{id = "fiyat", ad = "Satış fiyatı ($)", tur = "sayi", deger = type == "plot" and PLOT_PRICE or property.restaurant.m_Type.price}}, function(price)
			if not isElement(target) then return end
			price = math.floor(math.max(LISTING_MIN, math.min(LISTING_MAX, price)))
			ScreenManager:getSingleton():close(player, "portfoy")
			QuestionBox:new(target, ("%s, %s adlı mülkünü %s fiyatla satışa çıkarmak istiyor. Satılınca ofis %%%d pay alır. Kabul ediyor musun?"):format(business.name, property.name, toMoneyString(price), LISTING_OFFICE_FEE * 100), function()
				local current = self:getProperty(type, id)
				if not isElement(target) or not current or current.owner ~= target:getId() or Mastery:getSingleton().m_Businesses[business.owner] ~= business then return end
				self:addListing(type, id, price, business.owner)
				if isElement(player) then player:sendSuccess(("%s portföyüne girdi."):format(property.name)) end
			end, function() if isElement(player) then player:sendInfo("Teklifin kabul edilmedi.") end end, player, 12)
		end)
	end)
end
