-- Yerleştirme aracı: fareyle yer seç, tekerlekle döndür, sol tıkla koy. Q/E yükseklik, G ızgara, Backspace katalog/çıkış.
BuildTool = inherit(Singleton)
addRemoteEvents{"buildMode"}

local GRIDS = {0.25, 1, 0}
local HELP = {
	place = "Sol tık: koy\nTekerlek: 15° döndür\nQ / E: alçalt, yükselt\nG: ızgara\nSağ tuş basılı: etrafa bak\nBackspace: bitir\n/insa: katalog",
	remove = "Sol tık: parçayı kaldır, bedelinin yarısı geri gelir\nSağ tuş basılı: etrafa bak\nBackspace: bitir\n/insa: katalog",
}

function BuildTool:constructor()
	self.m_Grid = 1
	self.m_Render = bind(self.render, self)
	self.m_Click = bind(self.click, self)
	self.m_Key = bind(self.key, self)
	addEventHandler("buildMode", root, function(model, area) self:stop() if model ~= nil then self:start(model, area) end end)
	addEventHandler("onClientElementStreamIn", root, function()
		if getElementType(source) == "object" and getElementData(source, "yapi") then setObjectBreakable(source, false) end
	end)
end

function BuildTool:start(model, area)
	self.m_Active, self.m_Model, self.m_Area = true, model, area
	self.m_Height, self.m_Rotation = 0, math.floor(getPedRotation(localPlayer) / 90 + 0.5) * 90
	if model then
		self.m_Preview = createObject(model, localPlayer:getPosition())
		setElementCollisionsEnabled(self.m_Preview, false)
		setElementInterior(self.m_Preview, localPlayer:getInterior())
		setElementDimension(self.m_Preview, localPlayer:getDimension())
		setElementAlpha(self.m_Preview, 170)
	end
	showCursor(true, false)
	ShortMessage:new(HELP[model and "place" or "remove"], "İnşa", {40, 90, 140}, 12000)
	addEventHandler("onClientPreRender", root, self.m_Render)
	addEventHandler("onClientClick", root, self.m_Click)
	addEventHandler("onClientKey", root, self.m_Key)
end

function BuildTool:stop()
	if not self.m_Active then return end
	self.m_Active = false
	if isElement(self.m_Preview) then destroyElement(self.m_Preview) end
	self.m_Preview, self.m_Target = nil, nil
	showCursor(false)
	removeEventHandler("onClientPreRender", root, self.m_Render)
	removeEventHandler("onClientClick", root, self.m_Click)
	removeEventHandler("onClientKey", root, self.m_Key)
end

function BuildTool:trace()
	if not isCursorShowing() then return end
	local _, _, worldX, worldY, worldZ = getCursorPosition()
	local cameraX, cameraY, cameraZ = getCameraMatrix()
	return processLineOfSight(cameraX, cameraY, cameraZ, worldX, worldY, worldZ, true, false, false, true, false, false, false, false, localPlayer)
end

function BuildTool:render()
	if isPedDead(localPlayer) then self:stop() triggerServerEvent("buildStop", localPlayer) return end
	if not self.m_Model then return end
	local hit, x, y, z = self:trace()
	self.m_Valid = hit and getDistanceBetweenPoints3D(x, y, z, localPlayer:getPosition()) < 25
	if not self.m_Valid then setElementAlpha(self.m_Preview, 60) return end
	setElementAlpha(self.m_Preview, 170)
	local grid = GRIDS[self.m_Grid]
	if grid > 0 then x, y = math.floor(x / grid + 0.5) * grid, math.floor(y / grid + 0.5) * grid end
	setElementPosition(self.m_Preview, x, y, z + getElementDistanceFromCentreOfMassToBaseOfModel(self.m_Preview) + self.m_Height)
	setElementRotation(self.m_Preview, 0, 0, self.m_Rotation)
end

function BuildTool:click(button, state, _, _, _, _, _, element)
	if button == "right" then showCursor(state == "up", false) return end
	if button ~= "left" or state ~= "down" then return end
	if self.m_Model then
		if not self.m_Valid then return end
		local x, y, z = getElementPosition(self.m_Preview)
		triggerServerEvent("buildPlace", localPlayer, self.m_Model, x, y, z, self.m_Rotation)
	elseif element and getElementData(element, "yapi") == self.m_Area then
		triggerServerEvent("buildRemove", localPlayer, element)
	end
end

function BuildTool:key(button, down)
	-- İmleç gizliyken onClientClick gelmez: sağ tuş bırakılınca imleci geri aç.
	if button == "mouse2" and not down then showCursor(true, false) return end
	if not down or isChatBoxInputActive() then return end
	if button == "mouse_wheel_up" then self.m_Rotation = (self.m_Rotation + 15) % 360
	elseif button == "mouse_wheel_down" then self.m_Rotation = (self.m_Rotation - 15) % 360
	elseif button == "q" then self.m_Height = math.max(-2, self.m_Height - 0.1)
	elseif button == "e" then self.m_Height = math.min(6, self.m_Height + 0.1)
	elseif button == "g" then self.m_Grid = self.m_Grid % #GRIDS + 1
	elseif button == "backspace" then self:stop() triggerServerEvent("buildStop", localPlayer)
	else return end
	cancelEvent()
end
