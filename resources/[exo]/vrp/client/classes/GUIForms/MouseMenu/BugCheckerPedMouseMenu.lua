-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/MouseMenu/BugCheckerPedMouseMenu.lua
-- *  PURPOSE:     BugCheckerPedMouseMenu
-- *
-- ****************************************************************************
BugCheckerPedMouseMenu = inherit(GUIMouseMenu)

function BugCheckerPedMouseMenu:constructor(posX, posY, element)
	GUIMouseMenu.constructor(self, posX, posY, 300, 1) -- height doesn't matter as it will be set automatically

	self:addItem("Tamirci Walter"):setTextColor(Color.Orange)

	self:addItem("üstümü kontrol et - 25$",
		function()
			triggerServerEvent("factionStateCheckBug", localPlayer)
		end
	)
	self:addItem("Aracı kontrol et - 50$",
		function()
			if localPlayer.vehicle then
				triggerServerEvent("factionStateCheckBug", localPlayer, localPlayer.vehicle)
			else
				ErrorBox:new(_"Bir araçta değilsin!")
			end
		end
	)
end
