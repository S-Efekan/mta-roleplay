-- Avcı: ruhsatla av bölgesine girer, üç izi sırayla bulur, nefesini tutup nişan alır; et ve deri kazanır.
-- Tüfek yalnız av bölgesinde ve iş sürerken durur.
JobHunter = inherit(Job)

local LODGE = Vector3(-1632.5, -2239.5, 30.5)
local AREA_RADIUS = 450
local RIFLE = 33
local TRACK_COUNT = 3
local ANIMALS = {
	{name = "Tavşan", chance = 45, factor = 0.7, meat = 1, difficulty = 3},
	{name = "Geyik", chance = 35, factor = 1.1, meat = 4, difficulty = 3},
	{name = "Yaban domuzu", chance = 17, factor = 1.4, meat = 5, difficulty = 4},
	{name = "Boynuzlu geyik", chance = 3, factor = 2.5, meat = 6, difficulty = 5},
}

function JobHunter:constructor()
	Job.constructor(self)
	self.m_Key = "avci"
	self.m_Hunts = {}
	self.m_Area = createColCircle(LODGE.x, LODGE.y, AREA_RADIUS)
	addEventHandler("onColShapeHit", self.m_Area, function(player, dim)
		if dim and player:getType() == "player" and player:getJob() == self then self:enterArea(player) end
	end)
	addEventHandler("onColShapeLeave", self.m_Area, function(player)
		if player:getType() == "player" and player:getJob() == self then
			self:leaveArea(player)
			player:sendWarning("Av bölgesinden çıktın, tüfeğin alındı.")
		end
	end)
	addRemoteEvents{"hunterTrackPosition"}
	addEventHandler("hunterTrackPosition", root, function(z) if client then self:onTrackHeight(client, z) end end)
end

function JobHunter:start(player)
	if player:isWithinColShape(self.m_Area) then
		self:enterArea(player)
	else
		player:startNavigationTo(LODGE)
		player:sendInfo("Av bölgesine git; tüfeğin orada verilir.")
	end
end

function JobHunter:stop(player)
	self:leaveArea(player)
end

function JobHunter:enterArea(player)
	if self.m_Hunts[player] then return end
	giveWeapon(player, RIFLE, 10, false)
	self.m_Hunts[player] = {}
	self:nextTrack(player)
end

function JobHunter:leaveArea(player)
	local hunt = self.m_Hunts[player]
	if not hunt then return end
	self.m_Hunts[player] = nil
	takeWeapon(player, RIFLE)
	self:clearTrack(hunt)
end

function JobHunter:clearTrack(hunt)
	if isElement(hunt.marker) then hunt.marker:destroy() end
	if hunt.blip then delete(hunt.blip) hunt.blip = nil end
end

-- Yer yüksekliğini sunucu bilmez; istemci ölçüp yollar, yalnız z kabul edilir.
function JobHunter:nextTrack(player)
	local hunt = self.m_Hunts[player]
	self:clearTrack(hunt)
	hunt.step = (hunt.step or 0) + 1
	local position = player:getPosition()
	for _ = 1, 20 do
		local angle, distance = math.random() * 2 * math.pi, math.random(60, 130)
		hunt.x, hunt.y = position.x + math.cos(angle) * distance, position.y + math.sin(angle) * distance
		if getDistanceBetweenPoints2D(hunt.x, hunt.y, LODGE.x, LODGE.y) < AREA_RADIUS - 30 then break end
	end
	hunt.waiting = true
	player:triggerEvent("hunterFindGround", hunt.x, hunt.y)
end

function JobHunter:onTrackHeight(player, z)
	local hunt = self.m_Hunts[player]
	z = tonumber(z)
	if not hunt or not hunt.waiting then return end
	hunt.waiting = nil
	if not z or isNan(z) or z < 1 or z > 600 then -- su ya da yüklenmemiş yer: başka nokta dene
		hunt.step = hunt.step - 1
		setTimer(function() if isElement(player) and self.m_Hunts[player] == hunt then self:nextTrack(player) end end, 500, 1)
		return
	end
	hunt.start = getTickCount()
	hunt.marker = createMarker(hunt.x, hunt.y, z, "cylinder", 2, 140, 110, 60, 110)
	setElementVisibleTo(hunt.marker, root, false)
	setElementVisibleTo(hunt.marker, player, true)
	hunt.blip = Blip:new("Marker.png", hunt.x, hunt.y, player, 9999, BLIP_COLOR_CONSTANTS.Orange)
	hunt.blip:setDisplayText("İz")
	addEventHandler("onMarkerHit", hunt.marker, function(element, dim)
		if element == player and dim and not player.vehicle then self:onTrackFound(player, hunt) end
	end)
	player:sendShortMessage(("İz %d/%d"):format(hunt.step, TRACK_COUNT), "Avcı")
end

function JobHunter:onTrackFound(player, hunt)
	if self.m_Hunts[player] ~= hunt then return end
	if hunt.step < TRACK_COUNT then
		self:nextTrack(player)
		return
	end
	self:clearTrack(hunt)
	local animal = self:rollAnimal(player)
	JobMinigame:getSingleton():start(player, "av", {title = animal.name, hint = "Nefesini tut, ibre ortadayken ateş et", job = "avci", difficulty = animal.difficulty}, function(player, score)
		if self.m_Hunts[player] ~= hunt then return end
		if score < 0.2 then
			player:sendWarning(("%s kaçtı."):format(animal.name))
			self:pay(player, {performance = JOB_PERFORMANCE_MIN, factor = 0.5, noLuck = true, reason = "Kaçan av"}, "jobHunter")
		else
			self:pay(player, {score = score, factor = animal.factor, reason = animal.name}, "jobHunter", 1)
			Market.supply("et", animal.meat * 2, "ap")
		end
		hunt.step = 0
		self:nextTrack(player)
	end)
end

function JobHunter:rollAnimal(player)
	-- 5. seviyeden sonra büyük av daha sık çıkar.
	local roll = math.random() * 100
	if player:getJobXPLevel("avci") >= JOB_LEVEL_BIG_WORK then roll = math.min(99.99, roll + 10) end
	for _, animal in ipairs(ANIMALS) do
		roll = roll - animal.chance
		if roll < 0 then return animal end
	end
	return ANIMALS[#ANIMALS]
end
