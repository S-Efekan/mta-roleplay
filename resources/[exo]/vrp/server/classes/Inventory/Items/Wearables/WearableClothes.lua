-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        server/classes/Inventory/Items/Wearables/WearableShirt.lua
-- *  PURPOSE:     Wearable Clotes
-- *
-- ****************************************************************************
WearableClothes = inherit( Item )

function WearableClothes:constructor()

end

function WearableClothes:destructor()

end

function WearableClothes:use(player, itemId, bag, place, itemName)
	local inventory = player:getInventory()
	local value = inventory:getItemValueByBag( bag, place)
	if value then
		local skinID = tonumber(value)
		if skinID then
			if player:getData("isInDeathMatch") then
				player:sendError(_("Ölüm maçı odasındayken kıyafet değiştiremezsin!", player))
				return false
			end
			if not player:isFactionDuty() then
				player:setSkin(skinID, true)
				player:meChat(true, "üstünü değiştiriyor.")
			else
				if player:getFaction():isEvilFaction() then
					player:sendError(_("Birliğinin renklerini giymelisin!", player))
				else
					player:sendError(_("Görevdeyken kıyafet değiştiremezsin!", player))
				end
			end
		end
	end
end
