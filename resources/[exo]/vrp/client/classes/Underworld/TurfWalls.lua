-- Bölge duvarlarındaki çete yazıları. Yazının oturacağı duvar yaklaşınca ışınla bulunur; bulunamazsa eXo'nun panosu konur.
TurfWalls = inherit(Object)
TurfWalls.STREAM = 90

function TurfWalls:constructor()
	self.m_Walls = {}
	self.m_Active = false
	self.m_Textures = {}
	for id, zone in ipairs(TURF_ZONES) do
		for i, p in ipairs(zone.walls) do self.m_Walls[#self.m_Walls + 1] = {zone = id, index = i, x = p[1], y = p[2], z = p[3]} end
	end
	addEventHandler("onClientRender", root, bind(self.render, self))
	addEventHandler("onClientRestore", root, function(cleared) if cleared then self:clearTextures() end end)
	setTimer(bind(self.search, self), 1000, 0)
end

function TurfWalls:setState(state)
	self.m_Active = state and state.zones and true or false
	self.m_Gang = state and state.gang
	for _, wall in ipairs(self.m_Walls) do
		local owner = self.m_Active and state.zones[wall.zone].walls[wall.index]
		wall.owner, wall.name = owner and owner.id or 0, owner and owner.name or ""
		if not self.m_Active then
			if isElement(wall.board) then destroyElement(wall.board) end
			wall.board, wall.near = nil, false
		end
	end
	self:clearTextures()
end

function TurfWalls:clearTextures()
	for _, texture in pairs(self.m_Textures) do if isElement(texture) then destroyElement(texture) end end
	self.m_Textures = {}
end

function TurfWalls:getNear(px, py, pz)
	for _, wall in ipairs(self.m_Walls) do
		if getDistanceBetweenPoints3D(px, py, pz, wall.x, wall.y, wall.z) < TURF_WALL_RANGE then return wall end
	end
end

-- Çarpışma verisi yalnız oyuncunun çevresinde yüklü olduğu için aramak yakına gelmeyi bekler
function TurfWalls:search()
	if not self.m_Active then return end
	local px, py, pz = getElementPosition(localPlayer)
	for _, wall in ipairs(self.m_Walls) do
		local distance = getDistanceBetweenPoints3D(px, py, pz, wall.x, wall.y, wall.z)
		wall.near = distance < TurfWalls.STREAM
		if wall.near and distance < 50 and not wall.face then self:findFace(wall) end
		if wall.near and wall.face and wall.face.board and not isElement(wall.board) then
			wall.board = createObject(7921, wall.x, wall.y, wall.z)
			setElementDimension(wall.board, UNDERWORLD_DIMENSION)
			setElementCollisionsEnabled(wall.board, false)
		elseif not wall.near and isElement(wall.board) then
			destroyElement(wall.board)
			wall.board = nil
		end
	end
end

function TurfWalls:findFace(wall)
	local best
	for i = 0, 23 do
		local angle = i * math.pi / 12
		local hit, x, y, z, _, nx, ny, nz = processLineOfSight(wall.x, wall.y, wall.z, wall.x + math.cos(angle) * TURF_WALL_RANGE,
			wall.y + math.sin(angle) * TURF_WALL_RANGE, wall.z, true, false, false, false, false)
		if hit and math.abs(nz) < 0.2 then
			local distance = getDistanceBetweenPoints2D(wall.x, wall.y, x, y)
			if not best or distance < best.distance then best = {distance = distance, x = x + nx * 0.04, y = y + ny * 0.04, z = z, nx = nx, ny = ny} end
		end
	end
	-- 7921 panosunun yazı yüzü +x tarafındadır (eXo SprayWall ile aynı ölçü)
	wall.face = best or {board = true, x = wall.x + 1.1, y = wall.y, z = wall.z + 0.1, nx = 1, ny = 0}
end

function TurfWalls:getTexture(wall)
	if self.m_Textures[wall] then return self.m_Textures[wall] end
	local texture = dxCreateRenderTarget(512, 256, true)
	if not texture then return end
	local color = wall.owner == 0 and tocolor(200, 200, 200, 90) or wall.owner == self.m_Gang and tocolor(110, 215, 145) or tocolor(235, 85, 75)
	dxSetRenderTarget(texture, true)
	dxSetBlendMode("modulate_add")
	dxDrawText(wall.owner == 0 and "BOŞ" or wall.name, 10, 10, 502, 246, color, 1, getVRPFont(VRPFont(120, Fonts.Ghetto)), "center", "center", false, true)
	dxSetBlendMode("blend")
	dxSetRenderTarget()
	self.m_Textures[wall] = texture
	return texture
end

function TurfWalls:render()
	if not self.m_Active then return end
	for _, wall in ipairs(self.m_Walls) do
		local face = wall.face
		if wall.near and face then
			local texture = self:getTexture(wall)
			if texture then
				dxDrawMaterialLine3D(face.x, face.y, face.z + 0.9, face.x, face.y, face.z - 0.9, texture, 3.6, tocolor(255, 255, 255, 235),
					face.x + face.nx, face.y + face.ny, face.z)
			end
		end
	end
end
