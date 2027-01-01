-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        server/classes/Inventory/ItemTaser.lua
-- *  PURPOSE:     Taser Item class
-- *
-- ****************************************************************************
ItemTaser = inherit(Item)

function ItemTaser:constructor()
	self.m_PlayerSecondWeapon = {}
end

function ItemTaser:destructor()

end

function ItemTaser:use(player)
	if player:getFaction() and player:getFaction():isStateFaction() and player:isFactionDuty() then
		local weapon = getPedWeapon(player, 2)
		local ammo = getPedTotalAmmo(player, 2)
		if not player.m_LastTaserSwitch then
			player.m_LastTaserSwitch = 0
		end
		if getTickCount() - player.m_LastTaserSwitch < 1500 then return end
		if weapon == 23 then
		 	player:takeWeapon(23)
			player:meChat(true, "şok tabancasını yerine koyuyor.")
			player.m_LastTaserSwitch = getTickCount()
			if self.m_PlayerSecondWeapon[player] then
				player:giveWeapon(unpack(self.m_PlayerSecondWeapon[player]))
				self.m_PlayerSecondWeapon[player] = nil
			end
		else
			player:giveWeapon(23, 9999)
			self.m_PlayerSecondWeapon[player] = {weapon, ammo}
			player:meChat(true, "şok tabancasını çekiyor.")
			player.m_LastTaserSwitch = getTickCount()
		end
	else
		player:sendError(_("Yetkin yok! Eşya senden alındı!", player))
		player:getInventory():removeAllItem(self:getName())
	end
end
