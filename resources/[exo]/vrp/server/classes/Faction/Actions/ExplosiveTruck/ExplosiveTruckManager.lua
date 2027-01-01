-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        server/classes/Faction/Actions/ExplosiveTruck/ExplosiveTruckManager.lua
-- *  PURPOSE:     C4 Truck Manager Class
-- *
-- ****************************************************************************

addRemoteEvents{"ExplosiveTruckManager:start"}

ExplosiveTruckManager = inherit(Singleton)
ExplosiveTruckManager.Active = {}

function ExplosiveTruckManager:constructor()
	addEventHandler("ExplosiveTruckManager:start", root, bind(self.start, self))
end

function ExplosiveTruckManager:destructor()
	removeEventHandler("ExplosiveTruckManager:start", root, self.start)
end

function ExplosiveTruckManager:start()
	local faction = client:getFaction()

	if not faction or not faction:isEvilFaction() then
		client:sendError(_("Yasa dışı bir birlikte değilsin!", client))

		return
	end

	local factionId = faction:getId()

	if ExplosiveTruckManager.Active[factionId] then
		client:sendError(_("Birliğinin zaten süren bir sevkiyatı var!", client))

		return
	end

	if faction:getMoney() < ExplosiveTruck.Price then
		client:sendError(_("Birliğinin yeterli parası yok!", client))

		return
	end

	if not PermissionsManager:getSingleton():isPlayerAllowedToStart(client, "faction", "ExplosiveTruck") then
		client:sendError(_("Patlayıcı satın alma yetkin yok!", client))
		return
	end

	ExplosiveTruckManager.Active[factionId] = ExplosiveTruck:new(faction, client)
end
