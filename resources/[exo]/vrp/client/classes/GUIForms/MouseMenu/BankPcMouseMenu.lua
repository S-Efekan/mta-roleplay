-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/MouseMenu/PlayerMouseMenu.lua
-- *  PURPOSE:     Player mouse menu class
-- *
-- ****************************************************************************
BankPcMouseMenu = inherit(GUIMouseMenu)

function BankPcMouseMenu:constructor(posX, posY, element)
	GUIMouseMenu.constructor(self, posX, posY, 300, 1) -- height doesn't matter as it will be set automatically

	self:addItem(_("Bank Computer")):setTextColor(Color.Orange)

	self:addItem("Kasa kapısını aç",
		function ()
			triggerServerEvent("bankRobberyPcHack", localPlayer)
		end
	)

	self:addItem("Alarmı kapat",
		function ()
			triggerServerEvent("bankRobberyPcDisarm", localPlayer)
		end
	)
end
