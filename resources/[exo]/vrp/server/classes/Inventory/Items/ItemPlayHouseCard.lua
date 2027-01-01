-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        server/classes/Inventory/Items/Wearables/ItemPlayHouseCard.lua
-- *  PURPOSE:     ItemPlayHouseCard
-- *
-- ****************************************************************************
ItemPlayHouseCard = inherit( Item )

function ItemPlayHouseCard:constructor()

end

function ItemPlayHouseCard:destructor()

end

function ItemPlayHouseCard:use(player, itemId, bag, place, itemName)
	local inventory = player:getInventory()
	local value = inventory:getItemValueByBag( bag, place)
	if value then
		local current = getRealTime().timestamp
		local state
		if tonumber(value) then 
			local duration = tonumber(value) - current 
			if duration > 0 then 
				state = true
			end
		end
		if state then
			player:sendShortMessage(_("Bu kart etkin, bitiş: %s!", player, getOpticalTimestamp(tonumber(value))))
		else 
			player:sendShortMessage(_("Bu kartın süresi doldu: %s!", player, getOpticalTimestamp(tonumber(value))))
		end
	end
end
