-- Tıklanınca işlem açan görevli: ServiceNPC.create(skin, konum, açı, ad, function(player) end, {name = blip adı, category = ...})
ServiceNPC = {}

function ServiceNPC.create(skin, position, rotation, name, onClick, blip)
	local npc = NPC:new(skin, position.x, position.y, position.z, rotation)
	npc:setImmortal(true)
	setElementFrozen(npc, true)
	npc:setData("clickable", true, true)
	npc:setData("SnapToGround", true, true)
	ElementInfo:new(npc, name, 1.3)
	addEventHandler("onElementClicked", npc, function(button, state, player)
		if button ~= "left" or state ~= "down" or not ServiceNPC.isNear(player, npc) then return end
		onClick(player)
	end)
	if blip then
		local mapBlip = Blip:new("Marker.png", position.x, position.y, root, 400, blip.color or {120, 190, 255})
		mapBlip:setDisplayText(blip.name or name, blip.category or BLIP_CATEGORY.Other)
	end
	return npc
end

function ServiceNPC.isNear(player, npc, range)
	return not player:isDead() and player:getInterior() == npc:getInterior() and player:getDimension() == npc:getDimension()
		and (player:getPosition() - npc:getPosition()).length < (range or 6)
end
