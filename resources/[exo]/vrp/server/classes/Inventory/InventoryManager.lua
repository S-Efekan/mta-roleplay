-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        server/classes/Inventory/InventoryManager.lua
-- *  PURPOSE:     InventoryManager Class
-- *
-- ****************************************************************************
InventoryManager = inherit(Singleton)

function InventoryManager:constructor()

	self.m_Slots={
		["Items"] = 21,
		["Objekte"] = 5,
		["Essen"] = 6,
		["Drogen"] = 7,
	}

	self.m_ItemData = {}
	self.m_ItemData = self:loadItems()
	self.Map = {}

	addRemoteEvents{"onPlayerItemUseServer", "onPlayerSecondaryItemUseServer", "throwItem", "refreshInventory",
	"requestTrade", "acceptItemTrade", "acceptWeaponTrade", "declineTrade"}

	addEventHandler("onPlayerItemUseServer", root, bind(self.Event_onItemUse, self))
	addEventHandler("onPlayerSecondaryItemUseServer", root, bind(self.Event_onItemSecondaryUse, self))
	addEventHandler("throwItem", root, bind(self.Event_throwItem, self))
	addEventHandler("refreshInventory", root, bind(self.Event_refreshInventory, self))
	addEventHandler("requestTrade", root, bind(self.Event_requestTrade, self))
	addEventHandler("acceptItemTrade", root, bind(self.Event_acceptItemTrade, self))
	addEventHandler("acceptWeaponTrade", root, bind(self.Event_acceptWeaponTrade, self))
	addEventHandler("declineTrade", root, bind(self.Event_declineTrade, self))

	WearableManager:new()
end

function InventoryManager:destructor()

end

function InventoryManager:getItemDataForItem(itemName)
	return self.m_ItemData[itemName]
end

function InventoryManager:loadItems()
	local result = sql:queryFetch("SELECT * FROM ??_inventory_items", sql:getPrefix())
	local itemData = {}
	local itemName
	for i, row in ipairs(result) do
		itemName = row["Objektname"]
		itemData[itemName] = {}
		itemData[itemName]["Name"] = itemName
		itemData[itemName]["Info"] = utf8.escape(row["Info"])
		itemData[itemName]["Tasche"] = row["Tasche"]
		itemData[itemName]["Icon"] = row["Icon"]
		itemData[itemName]["Item_Max"] = tonumber(row["max_items"])
		itemData[itemName]["Wegwerf"] = tonumber(row["wegwerfen"])
		itemData[itemName]["Handel"] = tonumber(row["Handel"])
		itemData[itemName]["Stack_max"] = tonumber(row["stack_max"])
		itemData[itemName]["Verbraucht"] = tonumber(row["verbraucht"])
		itemData[itemName]["ModelID"] = tonumber(row["ModelID"])
		itemData[itemName]["MaxWear"] = tonumber(row["MaxWear"]) or nil
	end

	return itemData
end

function InventoryManager:loadInventory(player)
	if not self.Map[player] then
		local instance = Inventory:new(player, self.m_Slots, self.m_ItemData, ItemManager:getSingleton():getClassItems())
		self.Map[player] = instance
		return instance
	end
end

function InventoryManager:deleteInventory(player)
	self.Map[player] = nil
end

function InventoryManager:Event_onItemUse(itemid, bag, itemName, place, delete)
	client:getInventory():useItem(itemid, bag, itemName, place, delete)
end

function InventoryManager:Event_onItemSecondaryUse(itemid, bag, itemName, place)
	client:getInventory():useItemSecondary(itemid, bag, itemName, place)
end

function InventoryManager:Event_throwItem(item, bag, id, place, name)
	client:getInventory():throwItem(item, bag, id, place, name)
end

function InventoryManager:Event_refreshInventory()
	client:getInventory():syncClient()
end

function InventoryManager:Event_requestTrade(type, target, item, amount, money, value)
	if (client:getPosition() - target:getPosition()).length > 10 then
		client:sendError(_("%s adlı oyuncudan çok uzaktasın!", client, target.name))
		return false
	end

	if not money then money = 0 end
	local amount = math.abs(amount)
	local money = math.abs(money)

	if type == "Item" then
		client.sendRequest = {target = target, item = item, amount = amount, money = money, itemValue = value}
		target.receiveRequest = {target = client, item = item, amount = amount, money = money, itemValue = value}

		if client:getInventory():getItemAmount(item) >= amount then
			local text = _("%s sana %d %s hediye etmek istiyor! Kabul ediyor musun?", target, client.name, amount, item)
			if money and money > 0 then
				text = _("%s sana %d %s satmak istiyor, fiyat: %d$! Kabul ediyor musun?", target, client.name, amount, item, money)
			end
			ShortMessageQuestion:new(client, target, text, "acceptItemTrade", "declineTrade", nil, client, target, item, amount, money)
		else
			client:sendError(_("Yeterli %s yok!", client, item))
		end
	elseif type == "Weapon" then
		if client:hasTemporaryStorage() then client:sendError(_("Şu anda silah ticareti yapamazsın!", client)) return end
		if target:hasTemporaryStorage() then client:sendError(_("Oyuncu şu anda silah ticareti yapamaz!", client)) return end

		if client:getFaction() and (not client:getFaction():isEvilFaction()) and client:isFactionDuty() then
			client:sendError(_("Görevdeyken silah veremezsin!", client))
			return
		end

		if target:getWeaponLevel() < MIN_WEAPON_LEVELS[item] then
			client:sendError(_("%s adlı oyuncunun silah seviyesi çok düşük! (Gereken: %i)", client, target.name, MIN_WEAPON_LEVELS[item]))
			target:sendError(_("Silah seviyen çok düşük! (Gereken: %i)", target, MIN_WEAPON_LEVELS[item]))
			return
		end

		client.sendRequest = {target = target, item = item, amount = amount, money = money}
		target.receiveRequest = {target = client, item = item, amount = amount, money = money}

		local text = _("%s sana %s ve %d mermi hediye etmek istiyor! Kabul ediyor musun?", target, client.name, WEAPON_NAMES[item], amount)
		if money and money > 0 then
			text = _("%s sana %s ve %d mermi satmak istiyor, fiyat: %d$! Kabul ediyor musun?", target, client.name, WEAPON_NAMES[item], amount, money)
		end
		ShortMessageQuestion:new(client, target, text, "acceptWeaponTrade", "declineTrade", nil, client, target, item, amount, money)
	end
end

function InventoryManager:validateTrading(player, target, playerClient)
	--if playerClient ~= target then return false end
	if not player.sendRequest or not target.receiveRequest then return false end
	if player.sendRequest.target ~= target or target.receiveRequest.target ~= player then return false end

	return true
end

function InventoryManager:Event_declineTrade(player, target)
	if not self:validateTrading(player, target, client) then return end -- Todo: Report possible cheat attempt

	target:sendError(_("%s adlı oyuncunun teklifini reddettin!", target, player:getName()))
	player:sendError(_("%s ticareti reddetti!", player, target:getName()))

	player.sendRequest = nil
	target.receiveRequest = nil
end

function InventoryManager:Event_acceptItemTrade(player, target)
	if not self:validateTrading(player, target, client) then return end -- Todo: Report possible cheat attempt

	local item = player.sendRequest.item
	local amount = player.sendRequest.amount
	local money = player.sendRequest.money
	local value = player.sendRequest.itemValue

	if item == "Kleidung" then
		if not SkinInfo[tonumber(value)] then
			player:sendError(_("Bu görünümün ticaretini yapamazsın!", player))
			return false
		end
	end

	if (player:getPosition() - target:getPosition()).length > 10 then
		player:sendError(_("%s adlı oyuncudan çok uzaktasın!", player, target.name))
		target:sendError(_("%s adlı oyuncudan çok uzaktasın!", target, player.name))
		return false
	end
	if (player:getFaction() and player:getFaction():isStateFaction() and player:isFactionDuty()) then
		if (not player:getFaction():isStateFaction()) or (not player:isFactionDuty()) then
			if ArmsDealer:getSingleton():getItemData(item) then
				player:sendError(_("Görevdeyken bu eşyayı sivillere veremezsin!", player))
				return false
			end
		end
	end
	if player:getInventory():getItemAmount(item) >= amount then
		if target:getMoney() >= money then
			if target:getInventory():giveItem(item, amount, value) then
				player:sendInfo(_("%s ticareti kabul etti!", player, target:getName()))
				target:sendInfo(_("%s adlı oyuncunun teklifini kabul ettin, aldığın: %d %s, fiyat: %d$!", target, player:getName(), amount, item, money))
				if amount <= 10 then
					player:meChat(true, _("%s adlı kişiye bir torba veriyor!", player, target:getName()))
				elseif amount <= 25 then
					player:meChat(true, _("%s adlı kişiye küçük bir paket veriyor!", player, target:getName()))
				else
				player:meChat(true, _("%s adlı kişiye bir paket veriyor!", player, target:getName()))
				end
				player:getInventory():removeItem(item, amount, value)
				WearableManager:getSingleton():removeWearable( player, item, value )
				if money > 0 then
					target:transferMoney(player, money, "Handel", "Gameplay", "Trade")
				end
				StatisticsLogger:getSingleton():itemTradeLogs( player, target, item, money, amount)

				if item == "Osterei" and money == 0 then
					target:giveAchievement(91) -- Verschenke ein Osterei
				end
				if item == "Clubkarte" then
					player:setData("PlayHouse:clubcard", false, true)
					target:setData("PlayHouse:clubcard", true, true)
				end
				if player:getThrowingObject() then
					player:getThrowingObject():delete()
					player:setThrowingObject(nil)
				end
			else
				target:sendError(_("Bu eşya için yeterli yerin yok!", player))
				player:sendError(_("%s adlı oyuncunun bu eşya için yeterli yeri yok!", player, target:getName()))
			end
		else
			player:sendError(_("%s adlı oyuncunun yeterli parası yok (%d$)!", player, target:getName(), money))
			target:sendError(_("Yeterli paran yok (%d$)!", target, money))
		end
	else
		target:sendError(_("%s adlı oyuncuda artık yeterli %s yok!", target, player:getName(), item))
		player:sendError(_("Artık yeterli %s yok!", player, item))
	end
end

function InventoryManager:Event_acceptWeaponTrade(player, target)
	if not self:validateTrading(player, target) then return end -- Todo: Report possible cheat attempt

	local weaponId = player.sendRequest.item
	local amount = player.sendRequest.amount
	local money = player.sendRequest.money

	if (player:getPosition() - target:getPosition()).length > 10 then
		player:sendError(_("%s adlı oyuncudan çok uzaktasın!", player, target.name))
		target:sendError(_("%s adlı oyuncudan çok uzaktasın!", target, player.name))
		return false
	end

	if player:getFaction() and player:getFaction():isStateFaction() and player:isFactionDuty() then
		player:sendError(_("Görevdeyken silah veremezsin!", player))
		return
	end

	if player:hasTemporaryStorage() then player:sendError(_("Şu anda silah ticareti yapamazsın!", player)) return end
	if target:hasTemporaryStorage() then player:sendError(_("Oyuncu şu anda silah ticareti yapamaz!", player)) return end

	local weaponSlot = getSlotFromWeapon(weaponId)
	if player:getWeapon(weaponSlot) == weaponId then
		if player:getTotalAmmo(weaponSlot) >= amount then
			if target:getMoney() >= money then
				player:sendInfo(_("%s ticareti kabul etti!", player, target:getName()))
				target:sendInfo(_("%s adlı oyuncunun teklifini kabul ettin, aldığın: %s ve %d mermi, fiyat: %d$!", target, player:getName(), WEAPON_NAMES[weaponId], amount, money))
				takeWeapon(player, weaponId)
				if money > 0 then
					target:transferMoney(player, money, "Silah ticareti", "Gameplay", "WeaponTrade")
				end
				if target:getFaction() and target:getFaction():isStateFaction() and target:isFactionDuty() then
					StateEvidence:getSingleton():addWeaponWithMunitionToEvidence(target, weaponId, amount)
					return
				end
				giveWeapon(target, weaponId, amount)
			else
				player:sendError(_("%s adlı oyuncunun yeterli parası yok (%d$)!", player, target:getName(), money))
				target:sendError(_("Yeterli paran yok (%d$)!", target, money))
			end
		else
			target:sendError(_("%s adlı oyuncunun artık yeterli mermisi yok!", target, player:getName()))
			player:sendError(_("Artık yeterli mermin yok!", player))
		end
	else
		target:sendError(_("Silah artık %s adlı oyuncuda değil!", target, player:getName()))
		player:sendError(_("Silah artık sende değil!", player))
	end
end
