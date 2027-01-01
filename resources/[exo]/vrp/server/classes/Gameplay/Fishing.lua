-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        server/classes/Gameplay/Fishing.lua
-- *  PURPOSE:     Serverside Fishing Class
-- *
-- ****************************************************************************
Fishing = inherit(Singleton)
addRemoteEvents{"clientFishingRodCast", "clientFishHit", "clientRequestFishPricing", "clientRequestFishTrading", "clientRequestFishStatistics", "clientAddFishingRodEquipment", "clientRemoveFishingRodEquipment"}

function Fishing:constructor()
	self.Random = Randomizer:new()
	self.m_Players = {}

	self:loadFishDatas()
	self:createDesertWater()
	self:updateStatistics()
	self.m_BankAccountServer = BankServer.get("gameplay.fishing")

	self.m_UpdatePricingPulse = TimedPulse:new(3600000)
	self.m_UpdatePricingPulse:registerHandler(bind(Fishing.updateStatistics, self))

	addEventHandler("onPlayerQuit", root, bind(Fishing.onPlayerQuit, self))
	addEventHandler("clientFishingRodCast", root, bind(Fishing.FishingRodCast, self))
	addEventHandler("clientFishHit", root, bind(Fishing.FishHit, self))

	addEventHandler("clientRequestFishPricing", root, bind(Fishing.onFishRequestPricing, self))
	addEventHandler("clientRequestFishTrading", root, function() self:openTrade(client) end)
	addEventHandler("clientRequestFishStatistics", root, bind(Fishing.onFishRequestStatistics, self))

	addEventHandler("clientAddFishingRodEquipment", root, bind(Fishing.onAddFishingRodEquipment, self))
	addEventHandler("clientRemoveFishingRodEquipment", root, bind(Fishing.onRemoveFishingRodEquipment, self))
end

function Fishing:destructor()
end

function Fishing:loadFishDatas()
	local readFuncs = {
		["Name_DE"] = function (value) return utf8.escape(value) end,
		["Location"] = function(value) if fromJSON(value) then return fromJSON(value) else return value end end,
		["Season"] = function(value)  return fromJSON(value) end,
		["Times"] = function(value) return fromJSON(value) end,
		["Size"] = function(value) return fromJSON(value) end,
		["NeedEquipments"] = function(value) if value and fromJSON(value) then return fromJSON(value) else return value end end,
	}

	Fishing.Fish = sql:queryFetch("SELECT * FROM ??_fish_data", sql:getPrefix())
	Fishing.Statistics = sql:queryFetch("SELECT * FROM ??_fish_statistics", sql:getPrefix())

	for i, fish in pairs(Fishing.Fish) do
		for key, value in pairs(fish) do
			if readFuncs[key] then
				Fishing.Fish[i][key] = readFuncs[key](value)
			end
		end
		if type(fish.Size) ~= "table" or not tonumber(fish.Size[2]) then fish.Size = {13, 35} end -- eXo verisinde bozuk satır var
		fish.Name_DE = FISH_NAMES[fish.Id] or fish.Name_DE
	end
	self:assignTiers()
end

-- Türleri fiyat sırasına göre beş gruba ayırır.
function Fishing:assignTiers()
	local sorted = {}
	for _, fish in pairs(Fishing.Fish) do table.insert(sorted, fish) end
	table.sort(sorted, function(a, b) return a.DefaultPrice == b.DefaultPrice and a.Id < b.Id or a.DefaultPrice < b.DefaultPrice end)
	local tier, limit = 1, FISHING_TIERS[1].share
	for i, fish in ipairs(sorted) do
		while i / #sorted > limit + 0.0001 and tier < #FISHING_TIERS do
			tier = tier + 1
			limit = limit + FISHING_TIERS[tier].share
		end
		fish.Tier = tier
	end
end

-- rareBonus: nadir ve üstünün şansını büyütür (0,3 = %30 daha sık). Uygun tür yoksa bir alt gruba iner.
function Fishing:drawFish(available, rareBonus, random)
	local total, weights, byTier = 0, {}, {}
	for i, tier in ipairs(FISHING_TIERS) do
		weights[i] = tier.chance * (i >= 3 and 1 + rareBonus or 1)
		total = total + weights[i]
		byTier[i] = {}
	end
	for _, fish in ipairs(available) do table.insert(byTier[fish.Tier], fish) end
	local roll, drawn = (random or math.random)() * total, 1
	for i, weight in ipairs(weights) do
		roll = roll - weight
		if roll < 0 then drawn = i break end
	end
	for i = drawn, 1, -1 do
		if #byTier[i] > 0 then return byTier[i][math.random(#byTier[i])] end
	end
	return #byTier[2] > 0 and byTier[2][math.random(#byTier[2])] or false
end

-- Boyun türün sınırları içindeki yeri fiyatı belirler.
function Fishing:getFishPrice(fishId, size)
	local fish = Fishing.Fish[fishId]
	local price = FISHING_TIERS[fish.Tier].price
	local fraction = math.max(0, math.min(1, (size - fish.Size[1]) / (fish.Size[2] - fish.Size[1])))
	return price[1] + (price[2] - price[1]) * fraction
end

function Fishing:updateStatistics()
	self.m_Statistics = {}

	local result = sql:queryFetch("SELECT Id, FishCaught FROM ??_stats ORDER BY FishCaught DESC LIMIT 0, 10", sql:getPrefix())

	for key, value in pairs(result) do
		table.insert(self.m_Statistics, {Name = Account.getNameFromId(value.Id), FishCaught = value.FishCaught})
	end
end

function Fishing:getFish(location, timeOfDay, weather, season, playerLevel, fishingRodEquipments)
	local tmp = {}

	for _, v in pairs(Fishing.Fish) do
		local checkLocation = false
		local checkTime = false
		local checkWeather = false
		local checkSeason = false
		local checkEvent = false
		local checkPlayerLevel = false
		local checkEquipments = false

		-- Check Location
		if type(v.Location) == "table" then
			for key, value in pairs(v.Location) do
				if value == location then
					checkLocation = true
				end
			end
		elseif v.Location == location then
			checkLocation = true
		end

		-- Check Season
		if #v.Season == 1 and (v.Season[1] == season or v.Season[1] == 0) then
			checkSeason = true
		elseif type(v.Season) == "table" then
			for _, value in pairs(v.Season) do
				if value == season then
					checkSeason = true
				end
			end
		end

		-- Check time
		if #v.Times == 1 then
			checkTime = true
		else
			for i = 1, #v.Times, 2 do
				if timeOfDay >= v.Times[i] and timeOfDay <= v.Times[i+1] then
					checkTime = true
				end
			end
		end

		-- Check weather
		if v.Weather == 0 then			-- Any
			checkWeather = true
		elseif v.Weather == 1 then		-- Sunny
			if weather ~= 8 then
				checkWeather = true
			end
		elseif v.Weather == 2 then		-- Rainy
			if weather == 8 then
				checkWeather = true
			end
		end

		-- Check player level
		if v.MinLevel == 0 then
			checkPlayerLevel = true
		elseif playerLevel >= v.MinLevel then
			checkPlayerLevel = true
		end

		-- Check Equipments
		if type(v.NeedEquipments) == "table" then
			if self:checkEquipments(v.NeedEquipments, fishingRodEquipments) then
				checkEquipments = true
			end
		else
			checkEquipments = true
		end

		-- Check special event fish
		if v.Event == 0 then
			checkEvent = true
		elseif v.Event == FISHING_EVENT_ID.EASTER and EVENT_EASTER then
			checkEvent = true
		elseif v.Event == FISHING_EVENT_ID.HALLOWEEN and EVENT_HALLOWEEN then
			checkEvent = true
		elseif v.Event == FISHING_EVENT_ID.CHRISTMAS and EVENT_CHRISTMAS then
			checkEvent = true
		end

		-- Check all
		if checkLocation and checkTime and checkWeather and checkSeason and checkEvent and checkPlayerLevel and checkEquipments then
			table.insert(tmp, v)
		end
	end

	return tmp
end

function Fishing:FishingRodCast()
	if not self.m_Players[client] then return end

	self.m_Players[client].castTime = getTickCount()
	local fishingRodName = self.m_Players[client].fishingRodName
	local fishingRodEquipments = self:getFishingRodEquipments(client, fishingRodName)
	local baitName = fishingRodEquipments["bait"] or false
	local accessorieName = fishingRodEquipments["accessories"] or false

	if client:getInventory():decreaseItemWearLevel(fishingRodName) then
		client:sendWarning(_("%s kırıldı!", client, fishingRodName))
		self:inventoryUse(client)
		return
	end

	if accessorieName and client:getInventory():decreaseItemWearLevel(accessorieName) then
		client:sendWarning(_("Oltandaki %s kırıldı!", client, accessorieName))
		self:removeFishingRodEquipment(client, fishingRodName, accessorieName)
		self:updateFishingRodEquipments(client, fishingRodName)
	end

	if baitName then
		local playerInventory = client:getInventory()
		local itemAmount = playerInventory:getItemAmount(baitName)
		if itemAmount > 0 then
			playerInventory:removeItem(baitName, 1)

			if itemAmount == 1 then
				client:sendWarning(_("Bu son %s!", client, baitName))
				self:removeFishingRodEquipment(client, fishingRodName, baitName)
				self:updateFishingRodEquipments(client, fishingRodName)

				self.m_Players[client].lastBait = baitName
			end
		end
	end
end

function Fishing:FishHit(location, castPower)
	local session = self.m_Players[client]
	if not session or session.reeling then return end
	-- Her atışta bir vuruş; ilk vuruş atıştan en az 3 saniye sonra gelir.
	if not session.castTime or getTickCount() - session.castTime < 2800 then return end
	session.castTime = nil
	castPower = tonumber(castPower) or 0
	if isNan(castPower) then castPower = 0 end
	castPower = math.max(0, math.min(1, castPower))

	local time = tonumber(("%s%.2d"):format(getRealTime().hour, getRealTime().minute))
	local weather = getWeather()
	local season = getCurrentSeason()
	local playerLevel = client:getPrivateSync("FishingLevel")
	local fishingRodName = self.m_Players[client].fishingRodName
	local fishingRodEquipments = self:getFishingRodEquipments(client, fishingRodName)
	local baitName = fishingRodEquipments["bait"] or false
	local accessorieName = fishingRodEquipments["accessories"] or false

	if self.m_Players[client].lastBait then
		baitName = self.m_Players[client].lastBait
		self.m_Players[client].lastBait = nil
	end

	local available = self:getFish(location, time, weather, season, playerLevel, {baitName, accessorieName})
	local rareBonus = 0.2 * castPower + FISHING_RODS[fishingRodName].difficultyReduction / 200 + (baitName and 0.15 or 0) + (accessorieName and 0.1 or 0)
	local fish = self.Random:get(1, 20) > 1 and self:drawFish(available, rareBonus)
	if not fish then
		client:triggerEvent("onFishingBadCatch")
		local randomMessage 
		if not client:isInSewer() then 
			randomMessage = FISHING_BAD_CATCH_MESSAGES[self.Random:get(1, #FISHING_BAD_CATCH_MESSAGES)]
		else 
			local index = self.Random:get(1, #FISHING_BAD_CATCH_MESSAGES_SEWERS)
			randomMessage = FISHING_BAD_CATCH_MESSAGES_SEWERS[index]
			if randomMessage ~= "nichts" then 
				if math.random(1, 10) < 3 then 
					if FISHING_BAD_CATCH_ITEMS_SEWERS[index] then 
						client:getInventory():giveItem(FISHING_BAD_CATCH_ITEMS_SEWERS[index], 1)
					end
				else
					randomMessage = "nichts"
				end
			end
		end
		client:meChat(true, ("sudan %s çekiyor!"):format(randomMessage))
		client:increaseStatistics("FishBadCatch")
		return
	end

	session.lastFish = fish
	session.location = location
	-- Tür, çekme bitene kadar oyuncudan gizli; ekrana yalnız ağırlığı ve süresi gider.
	local tier = FISHING_TIERS[fish.Tier]
	local help = math.floor((FISHING_RODS[fishingRodName].difficultyReduction + FISHING_BAITS[baitName].difficultyReduction) / 30)
	session.reeling = JobMinigame:getSingleton():start(client, "balik", {title = "Balığı çek", hint = "Gerilimi yeşil aralıkta tut", job = "balikci",
		difficulty = tier.difficulty + 1 - help, sure = tier.reel, agirlik = fish.Tier, minTime = tier.reel * 600}, function(player, score)
		if self.m_Players[player] ~= session then return end
		session.reeling = nil
		player:triggerEvent("onFishingReeled")
		if score > 0 then self:FishCaught(player, score) else self:FishEscape(player) end
	end)
	if not session.reeling then client:triggerEvent("onFishingReeled") end
end

function Fishing:FishCaught(client, score)
	local tbl = self.m_Players[client]
	local size, isLegendary = self:getFishSize(tbl.lastFish.Id, score)
	local playerInventory = client:getInventory()
	local allBagsFull = false

	client:giveFishingSkill(size)
	client:giveJobXP("balikci", JOBS.balikci.xp * (score >= JOB_PERFECT_SCORE and JOB_PERFECT_XP_FACTOR or 1))
	PlayerEconomy.workDone(client, "balikci", self:getFishPrice(tbl.lastFish.Id, size))
	-- eXo'nun balıkçı seviyesi (ekipman ve tür kilitleri) meslek seviyesinden gelir.
	client:setFishingLevel(math.max(client:getFishingLevel(), math.floor((client:getJobXPLevel("balikci") - 1) * MAX_FISHING_LEVEL / (JOB_XP_MAX_LEVEL - 1))))
	local newFishRecord = client:addFishSpecies(tbl.lastFish.Id, size)
	client:increaseStatistics("FishCaught")

	if isLegendary then
		client:increaseStatistics("LegendaryFishCaught")
	end

	if tbl.lastFish.Id == 37 then -- Blobfisch
		client:giveAchievement(101) -- Hässlichster Fisch der Welt
	end

	if tbl.lastFish.Id == 73 or tbl.lastFish.Id == 74 then
		client:giveAchievement(104) -- Mutantenfisch
	end

	local playerSpeciesCaughtCount = #client:getFishSpeciesCaught()
	if playerSpeciesCaughtCount >= #Fishing.Fish then
		client:giveAchievement(95) -- Legendärer Angler
	elseif playerSpeciesCaughtCount >= 50 then
		client:giveAchievement(102) -- Angelmeister
	elseif playerSpeciesCaughtCount >= 24 then
		client:giveAchievement(94) -- Alter Seemann
	elseif playerSpeciesCaughtCount >= 10 then
		client:giveAchievement(93) -- Fischer
	end

	local fishCaughtCount = client:getStatistics("FishCaught")
	if fishCaughtCount >= 15000 then
		client:giveAchievement(103) -- Auf die Fische!
	elseif fishCaughtCount >= 500 then
		client:giveAchievement(97) -- Für Helene Fischer (hidden)
	elseif fishCaughtCount >= 150 then
		client:giveAchievement(96) -- Angelgott
	end

	for bagName, bagProperties in pairs(FISHING_BAGS) do
		if playerInventory:getItemAmount(bagName) > 0 then
			local place = playerInventory:getItemPlacesByName(bagName)[1][1]
			local fishId = tbl.lastFish.Id
			local fishName = tbl.lastFish.Name_DE
			local currentValue = playerInventory:getItemValueByBag(FISHING_INVENTORY_BAG, place)
			currentValue = fromJSON(currentValue) or {}

			if #currentValue < bagProperties.max then
				table.insert(currentValue, {Id = fishId, size = size, quality = self:getFishQuality(fishId, size), timestamp = getRealTime().timestamp})
				playerInventory:setItemValueByBag(FISHING_INVENTORY_BAG, place, toJSON(currentValue))

				self:increaseFishCaughtCount(fishId)

				StatisticsLogger:getSingleton():addfishCaughtLogs(client, fishName, size, tbl.location, fishId)
				client:sendInfo(("%s yakaladın! Boyu %s cm.%s"):format(fishName, size, newFishRecord and " Yeni rekorun!" or ""))
				client:meChat(true, ("%s yakaladı. Boyu %s cm %s"):format(fishName, size, newFishRecord and "(rekor)" or ""))
				return
			end

			allBagsFull = true
		end
	end

	if allBagsFull then
		client:sendError(_("Soğutucu çantaların dolu!", client))
		return
	end

	client:sendError("Balıklarını koyacak soğutucu çantan yok! Balıkçı dükkânında 50 $; yerini F1 menüsündeki Meslek sayfası gösterir.")
end

function Fishing:FishEscape(client)
	client:meChat(true, "balığı kaçırdı.")
	client:increaseStatistics("FishLost")
end

function Fishing:getFishNameFromId(fishId)
	return Fishing.Fish[fishId].Name_DE
end

-- Boyun yarıdan çoğunu çekme puanı, kalanını şans belirler.
function Fishing:getFishSize(fishId, score)
	local minSize, maxSize = unpack(Fishing.Fish[fishId].Size)
	local fraction = 0.1 + 0.6 * score + 0.35 * math.random()
	if fraction >= 1 then return maxSize, true end
	return math.max(minSize, math.floor(minSize + (maxSize - minSize) * fraction))
end

function Fishing:increaseFishCaughtCount(fishId)
	Fishing.Statistics[fishId].CaughtCount = Fishing.Statistics[fishId].CaughtCount + 1
	--sql:queryExec("UPDATE ??_fish_data SET CaughtCount = ? WHERE Id = ?", sql:getPrefix(), Fishing.Fish[fishId].CaughtCount, fishId)
	sql:queryExec("INSERT INTO ??_fish_statistics (FishId, CaughtCount, SoldCount) VALUES (?, 1, 0) ON DUPLICATE KEY UPDATE CaughtCount = CaughtCount + 1", sql:getPrefix(), fishId)
end

function Fishing:increaseFishSoldCount(fishId)
	Fishing.Statistics[fishId].SoldCount = Fishing.Statistics[fishId].SoldCount + 1
	--sql:queryExec("UPDATE ??_fish_data SET SoldCount = ? WHERE Id = ?", sql:getPrefix(), Fishing.Fish[fishId].SoldCount, fishId)
	sql:queryExec("INSERT INTO ??_fish_statistics (FishId, CaughtCount, SoldCount) VALUES (?, 0, 1) ON DUPLICATE KEY UPDATE SoldCount = SoldCount + 1", sql:getPrefix(), fishId)
end

function Fishing:onFishRequestPricing()
	local rows = {}
	for i, tier in ipairs(FISHING_TIERS) do
		table.insert(rows, {id = i, ik = "balik", ad = tier.name, sag = ("%s - %s"):format(toMoneyString(tier.price[1]), toMoneyString(tier.price[2])),
			ayrinti = {metin = "Büyük balık daha çok eder. Uzağa atış, iyi olta ve yem nadir balık şansını artırır.", degerler = {{"Yakalama şansı", ("%%%s"):format(tostring(tier.chance):gsub("%.", ","))}}}})
	end
	ScreenManager:getSingleton():open(client, "liste", {ad = "balikFiyat", yer = "sag", baslik = "Balık fiyatları", satirlar = rows})
end

function Fishing:getStoredFish(player)
	local inventory, fishes = player:getInventory(), {}
	for bagName in pairs(FISHING_BAGS) do
		if inventory:getItemAmount(bagName) > 0 then
			local place = inventory:getItemPlacesByName(bagName)[1][1]
			for _, fish in pairs(fromJSON(inventory:getItemValueByBag(FISHING_INVENTORY_BAG, place) or "") or {}) do table.insert(fishes, fish) end
		end
	end
	return fishes
end

-- Vergi ve seviye bonusu düşülmüş, oyuncunun eline geçecek tutar
function Fishing:getSellPrice(player, fish)
	return math.floor(self:getFishPrice(fish.Id, fish.size) * getJobLevelFactor(player:getJobXPLevel("balikci")) * (1 - JOB_INCOME_TAX) * (JOB_PAY_MULTIPLICATOR or 1))
end

function Fishing:openTrade(player)
	local rows, total = {}, 0
	for _, fish in ipairs(self:getStoredFish(player)) do
		local price = self:getSellPrice(player, fish)
		total = total + price
		table.insert(rows, {id = ("%d:%s"):format(fish.Id, tostring(fish.size)), ik = "balik", ad = self:getFishNameFromId(fish.Id), alt = ("%s, %s cm"):format(FISHING_TIERS[Fishing.Fish[fish.Id].Tier].name, tostring(fish.size)),
			sag = toMoneyString(price), price = price})
	end
	table.sort(rows, function(a, b) return a.price > b.price end)
	if #rows > 1 then table.insert(rows, 1, {id = "hepsi", ik = "para", ad = "Hepsini sat", alt = ("%d balık"):format(#rows), sag = toMoneyString(total)}) end
	ScreenManager:getSingleton():open(player, "liste", {ad = "balikSat", yer = "sag", baslik = "Balık sat", satirlar = rows, bos = "Soğutucu çantanda balık yok.",
		tuslar = {{k = "Enter", e = "Sat", is = "sat"}}}, function(player, action, data)
			if action == "sat" then self:sellFish(player, data.id) end
		end)
end

function Fishing:sellFish(player, id)
	if not player:hasPermit("balik") then
		player:sendError("Balık satmak için balıkçılık ruhsatı gerekiyor. Belediyenin önündeki ruhsat bürosundan alabilirsin.")
		return
	end
	local total = 0
	for _, fish in ipairs(self:getStoredFish(player)) do
		if id == "hepsi" or id == ("%d:%s"):format(fish.Id, tostring(fish.size)) then
			local price = self:getSellPrice(player, fish)
			total = total + price
			self:removeFrishFromCoolingBag(player, fish.Id, fish.size)
			self:increaseFishSoldCount(fish.Id)
			StatisticsLogger:getSingleton():addFishTradeLogs(player:getId(), 0, self:getFishNameFromId(fish.Id), fish.size, price, 1)
			if id ~= "hepsi" then break end
		end
	end
	if total > 0 then
		self.m_BankAccountServer:transferMoney(player, total, "Balık satışı", "Job", "balikci")
		self:openTrade(player)
	end
end

function Fishing:removeFrishFromCoolingBag(player, fishId, fishSize)
	local playerInventory = player:getInventory()

	for bagName in pairs(FISHING_BAGS) do
		if playerInventory:getItemAmount(bagName) > 0 then
			local place = playerInventory:getItemPlacesByName(bagName)[1][1]
			local currentValue = playerInventory:getItemValueByBag(FISHING_INVENTORY_BAG, place)
			currentValue = fromJSON(currentValue) or {}

			for index, fish in pairs(currentValue) do
				if fish.Id == fishId and fish.size == fishSize then
					table.remove(currentValue, index)
					playerInventory:setItemValueByBag(FISHING_INVENTORY_BAG, place, toJSON(currentValue))
					return
				end
			end
		end
	end
end

function Fishing:getFishQuality(fishId, size)
	local minFishSize = Fishing.Fish[fishId].Size[1]
	local maxFishSize = Fishing.Fish[fishId].Size[2]
	local thirdSpan = (maxFishSize - minFishSize)/3

	if maxFishSize == size then
		return 3 -- Legendary
	elseif size < minFishSize + thirdSpan then
		return 0
	elseif size > maxFishSize - thirdSpan then
		return 2
	else
		return 1
	end
end

function Fishing:inventoryUse(player, fishingRodName)
	if player.isTasered then return end
	if self.m_Players[player] then
		local fishingRod = self.m_Players[player].fishingRod
		if fishingRod then fishingRod:destroy() end
		self.m_Players[player] = nil

		player:triggerEvent("onFishingStop")
		return
	end

	local fishingRodEquipments = self:getFishingRodEquipments(player, fishingRodName)
	local baitName = fishingRodEquipments["bait"] or false
	local accessorieName = fishingRodEquipments["accessories"] or false
	local fishingRod = createObject(1826, player.position)
	fishingRod:setDimension(player.dimension)
	player:attachPlayerObject(fishingRod)

	local canta = false
	for ad in pairs(FISHING_BAGS) do canta = canta or player:getInventory():getItemAmount(ad) > 0 end
	if not canta then player:sendWarning("Soğutucu çantan yok, yakaladığın balığı saklayamazsın. Balıkçı dükkânında 50 $'a satılır.") end

	self.m_Players[player] = {
		fishingRod = fishingRod,
		fishingRodName = fishingRodName,
		baitName = baitName,
	}

	player:triggerEvent("onFishingStart", fishingRod, fishingRodName, baitName, accessorieName)
end

function Fishing:onPlayerQuit()
	if self.m_Players[source] then
		local fishingRod = self.m_Players[source].fishingRod
		if fishingRod then fishingRod:destroy() end
	end
end

function Fishing:onFishRequestStatistics()
	client:triggerEvent("openFisherStatisticsGUI", self.m_Statistics)
end

function Fishing:checkEquipments(needEquipments, fishingRodEquipments)
	for _, needEquipment in pairs(needEquipments) do
		for _, rodEquipment in pairs(fishingRodEquipments) do
			if needEquipment == rodEquipment then
				return true
			end
		end
	end
end

--- EQUIPMENT HANDLING (bait, accessories)
function Fishing:updateFishingRodEquipments(player, fishingRodName)
	local fishingRodEquipments = self:getFishingRodEquipments(player, fishingRodName)
	local baitName = fishingRodEquipments["bait"] or false
	local accessorieName = fishingRodEquipments["accessories"] or false
	player:triggerEvent("onFishingUpdateEquipments", baitName, accessorieName)
end

function Fishing:onAddFishingRodEquipment(fishingRod, equipmentName)
	if not (fishingRod and equipmentName) then return end

	if self:addFishingRodEquipment(client, fishingRod, equipmentName) then
		if self.m_Players[client] then
			self:updateFishingRodEquipments(client, fishingRod)
		end
	end
end

function Fishing:onRemoveFishingRodEquipment(fishingRod, equipmentName)
	if not (fishingRod and equipmentName) then return end

	if self:removeFishingRodEquipment(client, fishingRod, equipmentName) then
		if self.m_Players[client] then
			self:updateFishingRodEquipments(client, fishingRod)
		end
	end
end

function Fishing:getFishingRodEquipments(player, fishingRodName)
	local equipmentSlots = {["baitSlots"] = "bait", ["accessorieSlots"] = "accessories"}
	local equipements = {}

	for key, valueName in pairs(equipmentSlots) do
		if FISHING_RODS[fishingRodName][key] > 0 then
			local playerInventory = player:getInventory()
			local place = playerInventory:getItemPlacesByName(fishingRodName)[1][1]
			local fishingRodValue = playerInventory:getItemValueByBag(FISHING_INVENTORY_BAG, place)
			fishingRodValue = fromJSON(fishingRodValue) or {}

			local equipment = fishingRodValue[valueName]
			if FISHING_EQUIPMENT[equipment] and playerInventory:getItemAmount(equipment) > 0 then
				equipements[valueName] = equipment
			else
				equipements[valueName] = false
			end
		end
	end

	return equipements
end

function Fishing:isPlayerFishing(player) return self.m_Players[player] end

function Fishing:addFishingRodEquipment(player, fishingRodName, equipment)
	local playerInventory = player:getInventory()
	if playerInventory:getItemAmount(fishingRodName) > 0 and playerInventory:getItemAmount(equipment) > 0 then
		local savingTable = FISHING_BAITS[equipment] and "bait" or "accessories"
		local place = playerInventory:getItemPlacesByName(fishingRodName)[1][1]
		local fishingRodValue = playerInventory:getItemValueByBag(FISHING_INVENTORY_BAG, place)
		fishingRodValue = fromJSON(fishingRodValue) or {}
		fishingRodValue[savingTable] = equipment

		playerInventory:setItemValueByBag(FISHING_INVENTORY_BAG, place, toJSON(fishingRodValue))
		player:sendInfo(_("%s takıldı: %s!", player, equipment, fishingRodName))

		return true
	end
end

function Fishing:removeFishingRodEquipment(player, fishingRodName, equipment)
	local playerInventory = player:getInventory()
	if playerInventory:getItemAmount(fishingRodName) > 0 then
		local savingTable = FISHING_BAITS[equipment] and "bait" or "accessories"
		local place = playerInventory:getItemPlacesByName(fishingRodName)[1][1]
		local fishingRodValue = playerInventory:getItemValueByBag(FISHING_INVENTORY_BAG, place)
		fishingRodValue = fromJSON(fishingRodValue) or {}
		fishingRodValue[savingTable] = nil

		playerInventory:setItemValueByBag(FISHING_INVENTORY_BAG, place, toJSON(fishingRodValue))

		return true
	end
end

--- Create water areas
function Fishing:createDesertWater()
	for _, position in pairs(FISHING_DESERT_WATER) do
		createWater(position.l, position.d, FISHING_DESERT_WATERHEIGHT, position.r, position.d, FISHING_DESERT_WATERHEIGHT, position.l, position.u, FISHING_DESERT_WATERHEIGHT, position.r, position.u, FISHING_DESERT_WATERHEIGHT)
	end

	for _, position in pairs(FISHING_CAVE_WATER) do
		createWater(position.l, position.d, FISHING_CAVE_WATERHEIGHT, position.r, position.d, FISHING_CAVE_WATERHEIGHT, position.l, position.u, FISHING_CAVE_WATERHEIGHT, position.r, position.u, FISHING_CAVE_WATERHEIGHT)
	end
end

function convertFishSpeciesCaught(target)
	local st = getTickCount()
	local prefix = sql:getPrefix()
	local result = sqlLogs:queryFetch("SELECT PlayerId, FishId, COUNT(*) AS Count, MAX(FishSize) AS MaxFishSize, UNIX_TIMESTAMP(MAX(Date)) AS LastCaught FROM vrpLogs_fishCaught GROUP BY PlayerId, FishId")

	local dataTable = {}
	for _, data in pairs(result) do
		if not dataTable[data.PlayerId] then dataTable[data.PlayerId] = {} end
		if data.FishId then
			dataTable[data.PlayerId][data.FishId] = {data.Count or 1, data.MaxFishSize or false, data.LastCaught or false}
		end
	end

	for playerId, data in pairs(dataTable) do
		sql:queryExec("UPDATE ??_character SET FishSpeciesCaught = ? WHERE Id = ?", prefix, toJSON(data), playerId)
	end

	outputConsole(("Operation done (%s ms)"):format(getTickCount()-st))
end

--[[
addCommandHandler("testFish",
	function(player, cmd, location, weather, season, level, bait, accessorie)
		local fish = Fishing:getSingleton()
		outputConsole(("Location: %s\nWeather: %s\nSeason: %s\nLevel: %s\nBait: %s\nAccessorie: %s"):format(location, weather, season, level, tostring(bait and bait or "keine"), tostring(accessorie and accessorie or "keine")))
		outputConsole("Uhrzeit, Anzahl")
		for i = 1, 24 do
			local time = tonumber(("%s%.2d"):format(i, 0))
			local count = fish:getFish(location, time, weather, tonumber(season), tonumber(level), {bait and bait or false, accessorie and accessorie or false})
			outputConsole(("%s, %s"):format(time, count))
		end
	end
)]]
