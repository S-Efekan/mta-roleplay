-- Sunucunun koyduğu görevli ve yolcuları yere oturtur: zemin yüksekliğini yalnız istemci bilir.
addEventHandler("onClientElementStreamIn", root, function()
	if getElementType(source) ~= "ped" or not getElementData(source, "SnapToGround") then return end
	local ped = source
	setTimer(function()
		if not isElement(ped) or not isElementStreamedIn(ped) then return end
		local x, y, z = getElementPosition(ped)
		local hit, _, _, groundZ = processLineOfSight(x, y, z + 2, x, y, z - 4, true, false, false, true, false)
		if hit then setElementPosition(ped, x, y, groundZ + 1) end
	end, 1000, 1)
end)
