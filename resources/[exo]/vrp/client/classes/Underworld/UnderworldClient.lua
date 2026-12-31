-- İllegal tarafın oyuncu ekranı: yeraltı haritası, kapılar, hedefler, savaş ve gürültü göstergesi, E tuşu.
UnderworldClient = inherit(Singleton)
addRemoteEvents{"underworldState", "turfWar", "illegalTarget", "illegalHold", "robNoise"}

local OWN, ENEMY, NEUTRAL = {80, 170, 110}, {200, 75, 65}, {130, 130, 135}
local BACK, TEXT, MUTED = tocolor(18, 20, 24, 215), tocolor(240, 240, 240), tocolor(170, 175, 182)

function UnderworldClient:constructor()
	self.m_State = false
	self.m_Areas, self.m_Blips, self.m_Targets = {}, {}, {}
	self.m_Hint = false
	self.m_Walls = TurfWalls:new()

	addEventHandler("underworldState", root, bind(self.setState, self))
	addEventHandler("turfWar", root, function(war) self.m_War, self.m_WarTick = war, getTickCount() end)
	addEventHandler("illegalTarget", root, bind(self.setTarget, self))
	addEventHandler("illegalHold", root, function(seconds, title)
		self.m_Hold = seconds and {start = getTickCount(), length = seconds * 1000, title = title} or nil
	end)
	addEventHandler("robNoise", root, function(noise) self.m_Noise = noise end)
	addEventHandler("onClientRender", root, bind(self.render, self))
	setTimer(bind(self.pulse, self), 500, 0)
	bindKey(ILLEGAL_USE_KEY, "down", function()
		if isChatBoxInputActive() or isConsoleActive() or isCursorShowing() or isPedDead(localPlayer) then return end
		if getTickCount() - (self.m_UseTick or 0) < 700 then return end
		self.m_UseTick = getTickCount()
		triggerServerEvent("illegalUse", localPlayer)
	end)
	self:addMenuPage()
end

function UnderworldClient:isInside()
	return getElementDimension(localPlayer) == UNDERWORLD_DIMENSION and getElementInterior(localPlayer) == 0
end

function UnderworldClient:getState() return self.m_State end

function UnderworldClient:setState(state)
	self.m_State = state
	self:refreshMap()
	self.m_Walls:setState(self:isInside() and state or false)
end

-- Bölgeler ve üsler yalnız yeraltındayken haritaya eklenir
function UnderworldClient:refreshMap()
	for _, area in ipairs(self.m_Areas) do HUDRadar:getSingleton():removeArea(area) end
	for _, blip in ipairs(self.m_Blips) do delete(blip) end
	self.m_Areas, self.m_Blips = {}, {}
	local state = self.m_State
	if not state then return end

	if state.open or self:isInside() then
		for _, gate in ipairs(state.gates or {}) do self:addBlip("Evil.png", gate.x, gate.y, {150, 110, 200}, "Yeraltı kapısı") end
	end
	if not self:isInside() or not state.zones then return end
	for id, zone in ipairs(state.zones) do
		local rect, color = TURF_ZONES[id].rect, NEUTRAL
		if zone.owner ~= 0 then color = zone.owner == state.gang and OWN or ENEMY end
		local area = HUDRadar:getSingleton():addArea(rect[1], rect[4], rect[3] - rect[1], rect[4] - rect[2], tocolor(color[1], color[2], color[3], 120))
		if state.war and state.war.zone == id then
			area.flashing = true
			if isElement(area.mtaElement) then setRadarAreaFlashing(area.mtaElement, true) end
		end
		self.m_Areas[#self.m_Areas + 1] = area
	end
	for _, base in ipairs(state.bases or {}) do
		self:addBlip("House.png", base.x, base.y, base.owner == state.gang and OWN or ENEMY, ("%s üssü"):format(base.name))
	end
end

function UnderworldClient:addBlip(image, x, y, color, text)
	local blip = Blip:new(image, x, y, 9999, color)
	blip:setDisplayText(text, BLIP_CATEGORY.Other)
	self.m_Blips[#self.m_Blips + 1] = blip
end

function UnderworldClient:setTarget(id, x, y, z, text, dimension)
	local old = self.m_Targets[id]
	if old then delete(old.blip) self.m_Targets[id] = nil end
	if not x then return end
	local blip = Blip:new("Marker.png", x, y, 9999, {235, 180, 60})
	blip:setZ(z)
	blip:setDisplayText(text, BLIP_CATEGORY.Other)
	self.m_Targets[id] = {x = x, y = y, z = z, text = text, dimension = dimension, blip = blip}
end

function UnderworldClient:pulse()
	local inside = self:isInside()
	if inside ~= self.m_Inside then
		self.m_Inside = inside
		if inside then setSkyGradient(18, 14, 28, 60, 40, 60) else resetSkyGradient() self.m_War = nil end
		self:refreshMap()
		self.m_Walls:setState(inside and self.m_State or false)
	end
	if self.m_War and getTickCount() - self.m_WarTick > 5000 then self.m_War = nil end

	self.m_Hint = false
	if isPedDead(localPlayer) or getElementInterior(localPlayer) ~= 0 then return end
	local px, py, pz = getElementPosition(localPlayer)
	for _, ped in ipairs(getElementsByType("ped", root, true)) do
		if getElementData(ped, "IllegalNpc") and getElementDimension(ped) == getElementDimension(localPlayer) then
			local x, y, z = getElementPosition(ped)
			if getDistanceBetweenPoints3D(px, py, pz, x, y, z) < 2.5 then self.m_Hint = "Konuş" return end
		end
	end
	local state = self.m_State
	if state then
		for _, gate in ipairs(state.gates or {}) do
			if getDistanceBetweenPoints3D(px, py, pz, gate.x, gate.y, gate.z) < 6 and (inside or getElementDimension(localPlayer) == 0) then
				self.m_Hint = inside and "Şehre çık" or state.open and "Yeraltına in" or "Kapı kapalı"
				return
			end
		end
	end
	for _, target in pairs(self.m_Targets) do
		if target.dimension == getElementDimension(localPlayer) and getDistanceBetweenPoints3D(px, py, pz, target.x, target.y, target.z) < 5 then
			self.m_Hint = target.text
			return
		end
	end
	if inside and not getPedOccupiedVehicle(localPlayer) then
		local wall = self.m_Walls:getNear(px, py, pz)
		if wall and state and state.gang then self.m_Hint = "Duvarı boya" return end
	end
end

local function bar(x, y, w, h, share, color)
	dxDrawRectangle(x, y, w, h, tocolor(255, 255, 255, 35))
	dxDrawRectangle(x, y, w * math.max(0, math.min(1, share)), h, tocolor(color[1], color[2], color[3]))
end

function UnderworldClient:render()
	if isPlayerMapVisible() or isPedDead(localPlayer) then return end
	local font, small = getVRPFont(VRPFont(24)), getVRPFont(VRPFont(19))
	local state = self.m_State
	local dimension = getElementDimension(localPlayer)
	if state and (dimension == 0 or self.m_Inside) and getElementInterior(localPlayer) == 0 then
		local px, py, pz = getElementPosition(localPlayer)
		for _, gate in ipairs(state.gates or {}) do
			if getDistanceBetweenPoints3D(px, py, pz, gate.x, gate.y, gate.z) < 60 then
				local color = (state.open or self.m_Inside) and tocolor(150, 110, 200, 170) or tocolor(120, 120, 120, 110)
				dxDrawCircle3D(gate.x, gate.y, gate.z - 0.85, 2.5, 24, color, 3)
			end
		end
	end
	for _, target in pairs(self.m_Targets) do
		if target.dimension == dimension then self:drawTarget(target, small) end
	end
	if self.m_War then self:drawWar(font, small) end

	local w, x, y = 300, screenWidth / 2 - 150, screenHeight * 0.8
	if self.m_Hold then
		local share = (getTickCount() - self.m_Hold.start) / self.m_Hold.length
		dxDrawRectangle(x, y, w, 48, BACK)
		dxDrawText(self.m_Hold.title, x + 12, y + 4, x + w - 12, y + 34, TEXT, 1, small, "left", "center")
		bar(x + 12, y + 36, w - 24, 4, share, {235, 180, 60})
		if share > 1.2 then self.m_Hold = nil end
	elseif self.m_Hint then
		local width = dxGetTextWidth(self.m_Hint, 1, small) + 56
		local left = screenWidth / 2 - width / 2
		dxDrawRectangle(left, y, width, 34, BACK)
		dxDrawRectangle(left + 6, y + 6, 22, 22, tocolor(240, 240, 240))
		dxDrawText(ILLEGAL_USE_KEY:upper(), left + 6, y + 6, left + 28, y + 28, tocolor(20, 20, 24), 1, small, "center", "center")
		dxDrawText(self.m_Hint, left + 38, y, left + width, y + 34, TEXT, 1, small, "left", "center")
	end
	if self.m_Noise then
		local ny = y - 50
		dxDrawRectangle(x, ny, w, 40, BACK)
		dxDrawText("Gürültü", x + 12, ny + 2, x + w, ny + 28, MUTED, 1, small, "left", "center")
		bar(x + 12, ny + 29, w - 24, 5, self.m_Noise, self.m_Noise > 0.7 and ENEMY or self.m_Noise > 0.4 and {235, 180, 60} or OWN)
	end
end

function UnderworldClient:drawTarget(target, font)
	local x, y = getScreenFromWorldPosition(target.x, target.y, target.z + 1.2, 0.05)
	if not x then return end
	local px, py, pz = getElementPosition(localPlayer)
	local text = ("%s  %d m"):format(target.text, getDistanceBetweenPoints3D(px, py, pz, target.x, target.y, target.z))
	local width = dxGetTextWidth(text, 1, font) + 20
	dxDrawRectangle(x - width / 2, y - 14, width, 28, BACK)
	dxDrawRectangle(x - width / 2, y + 12, width, 2, tocolor(235, 180, 60))
	dxDrawText(text, x - width / 2, y - 14, x + width / 2, y + 12, TEXT, 1, font, "center", "center")
end

function UnderworldClient:drawWar(font, small)
	local war = self.m_War
	local w, x, y = 420, screenWidth / 2 - 210, 24
	local left = math.max(0, war.sure - (getTickCount() - self.m_WarTick) / 1000)
	dxDrawRectangle(x, y, w, 96, BACK)
	dxDrawText(war.basladi and war.bolge or ("%s, toplanma"):format(war.bolge), x + 14, y + 4, x + w, y + 32, TEXT, 1, font, "left", "center")
	dxDrawText(("%02d:%02d"):format(left / 60, left % 60), x, y + 4, x + w - 14, y + 32, TEXT, 1, font, "right", "center")
	for i, side in ipairs({war.saldiran, war.savunan}) do
		local sy = y + 8 + i * 26
		local color = i == 1 and ENEMY or {85, 135, 210}
		dxDrawText(("%s  (%d kişi)"):format(side.ad or "", side.kisi or 0), x + 14, sy, x + w, sy + 18, TEXT, 1, small, "left", "center")
		dxDrawText(("%d / %d"):format(side.puan or 0, war.hedef), x, sy, x + w - 14, sy + 18, MUTED, 1, small, "right", "center")
		bar(x + 14, sy + 20, w - 28, 3, (side.puan or 0) / war.hedef, color)
	end
end

-- F1 menüsü varsa çete sayfasını ekler
function UnderworldClient:addMenuPage()
	if not AnaMenu or not AnaMenu.sayfaEkle then return end
	AnaMenu.sayfaEkle({ad = "yeralti", baslik = "Yeraltı", ik = "cete", sira = 30, gorunur = function() return self.m_State and true or false end,
		veri = function(ver)
			local state, rows = self.m_State, {}
			if state then
				rows[1] = {id = "cete", ad = "Çete menüsü", alt = state.gang and "Üyeler, bölgeler, üs" or "Bir çetede değilsin"}
				rows[2] = {id = "kapi", ad = "Yeraltı", alt = state.open and "Şu an açık" or "Şu an kapalı"}
				for id, zone in ipairs(state.zones or {}) do
					rows[#rows + 1] = {id = "bolge" .. id, ad = TURF_ZONES[id].name, alt = zone.owner ~= 0 and zone.name or "Sahipsiz"}
				end
			end
			ver({satirlar = rows, bos = "Şehirdeki bir aracıyla konuşmadan bu sayfa boştur."})
		end,
		eylem = function(_, data) if data and data.id == "cete" then triggerServerEvent("gangMenuRequest", localPlayer) end end})
end

function dxDrawCircle3D(x, y, z, radius, segments, color, width)
	local step = 2 * math.pi / segments
	for i = 1, segments do
		dxDrawLine3D(x + math.cos(step * i) * radius, y + math.sin(step * i) * radius, z,
			x + math.cos(step * (i + 1)) * radius, y + math.sin(step * (i + 1)) * radius, z, color, width)
	end
end
