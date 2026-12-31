-- Havadan malzeme: haftada üç kez, savaş yokken, en az iki çete yeraltındayken bir bölgeye sandık düşer.
AirDrop = inherit(Singleton)
AirDrop.PER_WEEK, AirDrop.LOCK_TIME, AirDrop.LIFETIME = 3, 10 * 60, 30 * 60
AirDrop.MONEY = 4000

function AirDrop:constructor()
	setTimer(bind(self.pulse, self), 5 * 60000, 0)
	Illegal.onUse(25, bind(self.open, self))
	addCommandHandler("sandikdusur", function(player)
		if player:getRank() >= RANK.Administrator and not self.m_Crate then self:drop() end
	end)
end

function AirDrop:countThisWeek()
	local week, count = tostring(Underworld:getSingleton():getSetting("sandik") or ""):match("(%d+):(%d+)")
	return tonumber(week) == Illegal.week() and tonumber(count) or 0
end

function AirDrop:pulse()
	if self.m_Crate then
		if Illegal.now() - self.m_Start > AirDrop.LIFETIME then self:remove() Underworld:getSingleton():broadcast("Sandığı kimse açmadı, yok oldu.") end
		return
	end
	local world = Underworld:getSingleton()
	if self:countThisWeek() >= AirDrop.PER_WEEK or not world:isOpen() or world:isWarActive() or world.m_Raid or math.random(8) > 1 then return end
	local gangs = {}
	for _, player in ipairs(getElementsByType("player")) do
		if Illegal.isPlayer(player) and player:isInUnderworld() and Illegal.gangOf(player) then gangs[player:getGroup():getId()] = true end
	end
	if table.size(gangs) < 2 then return end
	world:setSetting("sandik", ("%d:%d"):format(Illegal.week(), self:countThisWeek() + 1))
	self:drop()
end

function AirDrop:drop()
	local zone = TURF_ZONES[math.random(#TURF_ZONES)]
	local p = zone.walls[math.random(#zone.walls)]
	self.m_Start, self.m_Point = Illegal.now(), p
	self.m_Crate = createObject(2977, p[1], p[2], p[3] + 60)
	setElementDimension(self.m_Crate, UNDERWORLD_DIMENSION)
	moveObject(self.m_Crate, 25000, p[1], p[2], p[3] - 1)
	self:show(("%s bölgesine sandık düşüyor, 10 dakika sonra açılır."):format(zone.name))
end

function AirDrop:show(text)
	for _, player in ipairs(getElementsByType("player")) do
		if Illegal.isPlayer(player) and Illegal.gangOf(player) then
			player:triggerEvent("illegalTarget", "sandik", self.m_Point[1], self.m_Point[2], self.m_Point[3], "Sandık", UNDERWORLD_DIMENSION)
			player:sendShortMessage(text, "Yeraltı", {90, 40, 110}, 12000)
		end
	end
end

function AirDrop:remove()
	if isElement(self.m_Crate) then destroyElement(self.m_Crate) end
	self.m_Crate = nil
	for _, player in ipairs(getElementsByType("player")) do
		if Illegal.isPlayer(player) then player:triggerEvent("illegalTarget", "sandik", false) end
	end
end

function AirDrop:open(player)
	local p = self.m_Crate and self.m_Point
	if not p or player.vehicle or not Illegal.isNear(player, p[1], p[2], p[3], 4, UNDERWORLD_DIMENSION) then return end
	local group = Illegal.gangOf(player)
	if not group then player:sendError("Sandık çeteler için.") return true end
	local wait = self.m_Start + AirDrop.LOCK_TIME - Illegal.now()
	if wait > 0 then player:sendInfo(("Kilit %d dakika sonra açılır."):format(math.ceil(wait / 60))) return true end
	local crate = self.m_Crate
	Illegal.hold(player, 10, "Sandık açılıyor", function(opener)
		if self.m_Crate ~= crate or Illegal.gangOf(opener) ~= group then return end
		self:remove()
		GangManager:getSingleton():changeArms(group, 2)
		opener:getInventory():giveItem("Kimyasal", 15)
		Illegal.pay(opener, AirDrop.MONEY, 0.5, "Havadan malzeme")
		Underworld:getSingleton():broadcast(("Sandığı %s aldı."):format(group:getName()))
	end)
	return true
end
