-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        TODO
-- *  PURPOSE:     TODO
-- *
-- ****************************************************************************
Fishing = {}
addRemoteEvents{"onFishingReeled", "onFishingStart", "onFishingStop", "onFishingBadCatch", "onFishingUpdateEquipments"}

function Fishing.load()
	--LS
	local ped = Ped.create(161, Vector3(393.03, -1905.04, 7.87), 0)

	ped:setData("NPC:Immortal", true)
	ped:setFrozen(true)
	ped.SpeakBubble = SpeakBubble3D:new(ped, "Balıkçı Kemal", "Olta ve soğutucu satarım, balığını alırım!")
	setElementData(ped, "clickable", true)

	ped:setData("onClickEvent",
		function()
			FishingPedGUI:new("Balıkçı Kemal")
		end
	)

	--Bayside
	local ped = Ped.create(161, Vector3(-2058.39, -2463.71, 31.18), 145)

	ped:setData("NPC:Immortal", true)
	ped:setFrozen(true)
	ped.SpeakBubble = SpeakBubble3D:new(ped, "Balıkçı Temel", "Olta ve soğutucu satarım, balığını alırım!", 0, 1.3)
	setElementData(ped, "clickable", true)

	ped:setData("onClickEvent",
		function()
			FishingPedGUI:new("Balıkçı Temel")
		end
	)
	--Tierra Robada
	local ped = Ped.create(161, Vector3(-1353.93, 2056.65, 53.12), 270)

	ped:setData("NPC:Immortal", true)
	ped:setFrozen(true)
	ped.SpeakBubble = SpeakBubble3D:new(ped, "Balıkçı Rıza", "Olta ve soğutucu satarım, balığını alırım!", 0, 1.3)
	setElementData(ped, "clickable", true)

	ped:setData("onClickEvent",
		function()
			FishingPedGUI:new("Balıkçı Rıza")
		end
	)
	--Angler Insel
	local ped = Ped.create(161, Vector3(673.34, -3117.46, 3.31), 90)

	ped:setData("NPC:Immortal", true)
	ped:setFrozen(true)
	ped.SpeakBubble = SpeakBubble3D:new(ped, "Balıkçı Cemal", "Olta ve soğutucu satarım, balığını alırım!", 0, 1.3)
	setElementData(ped, "clickable", true)

	ped:setData("onClickEvent",
		function()
			FishingPedGUI:new("Balıkçı Cemal")
		end
	)
end

function Fishing.start(...)
	if not FishingRod:isInstantiated() then
		FishingRod:new(...)

		localPlayer:setWeaponSlot(0)
		toggleControl("next_weapon", false)
		toggleControl("previous_weapon", false)
	end
end
addEventHandler("onFishingStart", root, Fishing.start)

function Fishing.stop()
	if FishingRod:isInstantiated() then delete(FishingRod:getSingleton()) end

	toggleControl("next_weapon", true)
	toggleControl("previous_weapon", true)
end
addEventHandler("onFishingStop", root, Fishing.stop)

function Fishing.BadCatch()
	nextframe(
		function()
			if FishingRod:isInstantiated() then
				FishingRod:getSingleton():reset()
				FishingRod:getSingleton().Sound:play("caught")
			end
		end
	)
end
addEventHandler("onFishingBadCatch", root, Fishing.BadCatch)
addEventHandler("onFishingReeled", root, Fishing.BadCatch)

function Fishing.updateEquipments(...)
		if FishingRod:isInstantiated() then
			FishingRod:getSingleton():updateEquipments(...)
		end
end
addEventHandler("onFishingUpdateEquipments", root, Fishing.updateEquipments)
