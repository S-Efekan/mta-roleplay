-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/PublicTransportTaxiGUI.lua
-- *  PURPOSE:     State Faction Duty GUI
-- *
-- ****************************************************************************
PublicTransportTaxiGUI = inherit(GUIButtonMenu)

addRemoteEvents{"showPublicTransportTaxiGUI"}

function PublicTransportTaxiGUI:constructor(driver, player)
	GUIButtonMenu.constructor(self, "Toplu taşıma")
	if driver then
		self:addItem(_"Taksimetreyi aç", Color.Green,
			function()
				triggerServerEvent("publicTransportStartTaxi", localPlayer, player, true)
				self:delete()
			end
		)
		self:addItem(_("%s ücretsiz taşınsın", player.name),Color.Green ,
			function()
				triggerServerEvent("publicTransportStartTaxi", localPlayer, player)
				self:delete()
			end
		)
	else
		self:addItem(_"Hedefi haritada işaretle", Color.Green,
			function()
				CustomF11Map:getSingleton():setCustomClickCallback(function(posX, posY)
					triggerServerEvent("publicTransportSetTargetMap", localPlayer, posX, posY)
					return true
				end)
				self:delete()
			end
		)
		self:addItem(_"Hedefi şoföre bildir", Color.Green,
			function()
				triggerServerEvent("publicTransportSetTargetTell", localPlayer)
				self:delete()
			end
		)
	end
end

addEventHandler("showPublicTransportTaxiGUI", root,
	function(...)
		PublicTransportTaxiGUI:new(...)
	end
)
