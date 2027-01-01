-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        server/classes/Inventory/ItemFuelcan.lua
-- *  PURPOSE:     Fuel Can item class
-- *
-- ****************************************************************************
ItemRepairKit = inherit(Item)

function ItemFuelcan:constructor()
end

function ItemRepairKit:destructor()

end

function ItemRepairKit:use(player)
	if player.vehicle then
		if player.vehicle:getHealth() <= 310  then
			player:meChat(true, "araçtan inip motora birkaç kablo bağlıyor!")
			local irandom = math.random(1,100)
			if irandom >= 50 then
				setElementHealth(player.vehicle, 500)
				player.vehicle:setBroken(false)
				player:sendSuccess(_("Aracın yeniden idare eder durumda!", player))
				player:getInventory():removeItem(self:getName(), 1)
			else
				player:getInventory():removeItem(self:getName(), 1)
				player:meChat(true, "birkaç denemeden sonra bağladığı kabloları yakıyor!")
				player:sendInfo(_("Tamir kiti bozuldu!", player))
			end
		else
			player:sendError(_("Aracın bozuk değil!", player))
		end
	else
		player:sendError(_("Bir araçta oturmalısın!", player))
	end
end
