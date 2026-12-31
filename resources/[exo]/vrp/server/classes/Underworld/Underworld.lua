-- Yeraltı: aynı haritanın ayrı boyuttaki kopyası. Kapılar, açılış saatleri, geçiş şartları ve baskın.
Underworld = inherit(Singleton)

function Underworld:constructor()
	self.m_Settings = {}
	for _, row in ipairs(sql:queryFetch("SELECT * FROM ??_illegal_settings", sql:getPrefix()) or {}) do
		self.m_Settings[row.Name] = row.Value
	end
	self.m_WasOpen = self:isOpen()
	setTimer(bind(self.pulse, self), 10000, 0)
	Illegal.onUse(10, bind(self.useGate, self))
	-- Yeraltında çıkan oyuncu kapalıyken ya da legal olarak girerse şehirde doğar
	addEventHandler("onPlayerSpawn", root, function()
		local player = source
		nextframe(function()
			if isElement(player) and player:isInUnderworld() and (not player:isIllegal() or not self:isOpen()) then
				setElementDimension(player, 0)
			end
		end)
	end)
	addCommandHandler("yeralti", bind(self.command, self))
end

function Underworld:setSetting(name, value)
	self.m_Settings[name] = tostring(value)
	sql:queryExec("REPLACE INTO ??_illegal_settings (Name, Value) VALUES (?, ?)", sql:getPrefix(), name, tostring(value))
end

function Underworld:getSetting(name) return self.m_Settings[name] end

function Underworld:isOpen()
	local mode = self.m_Settings.yeralti or "oto"
	if mode ~= "oto" then return mode == "acik" end
	if self.m_Settings.surekli == "1" or self:isWarActive() then return true end
	local hour = getRealTime().hour
	return hour >= UNDERWORLD_OPEN_HOUR and hour < UNDERWORLD_CLOSE_HOUR
end

function Underworld:isWarActive()
	return Turf:isInstantiated() and Turf:getSingleton().m_Active ~= nil
end

-- Haftanın açık kapıları; sıra hafta numarasından çıktığı için yeniden başlatınca değişmez
function Underworld:getGates()
	local week = Illegal.week()
	if self.m_GateWeek ~= week then
		self.m_GateWeek = week
		local seed, order = week, {}
		for i = 1, #UNDERWORLD_GATES do order[i] = i end
		for i = #order, 2, -1 do
			seed = (seed * 1103 + 12347) % 65521
			local j = seed % i + 1
			order[i], order[j] = order[j], order[i]
		end
		self.m_Gates = {}
		for i = 1, UNDERWORLD_ACTIVE_GATES do
			local g = UNDERWORLD_GATES[order[i]]
			self.m_Gates[i] = {x = g[1], y = g[2], z = g[3], name = g[4]}
		end
	end
	return self.m_Gates
end

function Underworld:getNearestGate(player)
	local best, bestDistance
	for _, gate in ipairs(self:getGates()) do
		local distance = Illegal.distance(player, gate.x, gate.y, gate.z)
		if not bestDistance or distance < bestDistance then best, bestDistance = gate, distance end
	end
	return best, bestDistance
end

function Underworld:isRaider(player)
	return self.m_Raid ~= nil and self.m_Raid.players[player] == true
end

function Underworld:getProblem(player)
	if self:isRaider(player) then return end
	if not player:isIllegal() then return "Burada bir şey yok." end
	if player:isFactionDuty() then return "Görevdeyken geçemezsin." end
	if not player:isInUnderworld() and not self:isOpen() then
		return ("Yeraltı %02d.00 ile %02d.00 arasında açık."):format(UNDERWORLD_OPEN_HOUR, UNDERWORLD_CLOSE_HOUR)
	end
	if player:getWanteds() > 0 then return "Aranırken kapılar sana kapalı." end
	if player:isStateCuffed() or player:getData("isTied") then return "Ellerin bağlı." end
	local wait = UNDERWORLD_COMBAT_WAIT - (getTickCount() - (player.m_LastCombat or -1e9)) / 1000
	if wait > 0 then return ("Çatışmadan yeni çıktın, %d dakika bekle."):format(math.ceil(wait / 60)) end
end

function Underworld:useGate(player)
	if getElementInterior(player) ~= 0 or (getElementDimension(player) ~= 0 and not player:isInUnderworld()) then return end
	if not player:isIllegal() and not self:isRaider(player) then return end
	local gate, distance = self:getNearestGate(player)
	if distance > 6 then return end
	local vehicle = player.vehicle
	local travellers = {player}
	if vehicle then
		if getVehicleOccupant(vehicle) ~= player then return end
		travellers = {}
		for _, occupant in pairs(getVehicleOccupants(vehicle)) do travellers[#travellers + 1] = occupant end
	end
	for _, traveller in ipairs(travellers) do
		local problem = self:getProblem(traveller)
		if problem then
			player:sendError(traveller == player and problem or ("%s geçemiyor: %s"):format(traveller:getName(), problem))
			return true
		end
	end
	self:move(travellers, vehicle, player:isInUnderworld() and 0 or UNDERWORLD_DIMENSION)
	return true
end

function Underworld:move(players, vehicle, dimension)
	if vehicle then
		setElementDimension(vehicle, dimension)
		local trailer = getVehicleTowedByVehicle(vehicle)
		if trailer then setElementDimension(trailer, dimension) end
	end
	for _, player in ipairs(players) do
		setElementDimension(player, dimension)
		if dimension == UNDERWORLD_DIMENSION then player:sendInfo("Yeraltındasın.") end
	end
end

-- Kapı kapanınca, baskın bitince ya da taraf değişince şehre çıkarır
function Underworld:removePlayer(player)
	if not player:isInUnderworld() then return end
	local gate = self:getNearestGate(player)
	local vehicle = player.vehicle
	if vehicle and getVehicleOccupant(vehicle) == player then
		local occupants = {}
		for _, occupant in pairs(getVehicleOccupants(vehicle)) do occupants[#occupants + 1] = occupant end
		setElementVelocity(vehicle, 0, 0, 0)
		setElementPosition(vehicle, gate.x + math.random(-4, 4), gate.y + math.random(-4, 4), gate.z + 1)
		self:move(occupants, vehicle, 0)
	else
		if vehicle then removePedFromVehicle(player) end
		setElementDimension(player, 0)
		setElementPosition(player, gate.x + math.random(-2, 2), gate.y + math.random(-2, 2), gate.z + 0.5)
	end
	player:sendInfo("Şehre çıktın.")
end

function Underworld:clear()
	for _, player in ipairs(getElementsByType("player")) do
		if Illegal.isPlayer(player) and player:isInUnderworld() then self:removePlayer(player) end
	end
	for _, vehicle in ipairs(getElementsByType("vehicle")) do
		if getElementDimension(vehicle) == UNDERWORLD_DIMENSION and not next(getVehicleOccupants(vehicle) or {}) then
			if vehicle.isPermanent and vehicle:isPermanent() then
				setElementDimension(vehicle, 0)
				vehicle:respawn()
			else
				destroyElement(vehicle)
			end
		end
	end
end

function Underworld:pulse()
	if self.m_Settings.surekli ~= "1" then
		local count = 0
		for _, player in ipairs(getElementsByType("player")) do
			if Illegal.isPlayer(player) and player:isIllegal() then count = count + 1 end
		end
		if count >= UNDERWORLD_ALWAYS_OPEN_PLAYERS then self:setSetting("surekli", "1") end
	end
	if self.m_Raid and Illegal.now() >= self.m_Raid.ends then self:endRaid() end

	local open = self:isOpen()
	if open ~= self.m_WasOpen then
		self.m_WasOpen = open
		if not open then self:clear() end
		self:syncAll()
		self:broadcast(open and "Yeraltı açıldı." or "Yeraltı kapandı.")
	elseif open and not self.m_ClosingWarned and self.m_Settings.surekli ~= "1" and (self.m_Settings.yeralti or "oto") == "oto" then
		local time = getRealTime()
		if time.hour == UNDERWORLD_CLOSE_HOUR - 1 and time.minute >= 50 then
			self.m_ClosingWarned = true
			self:broadcast("Yeraltı 10 dakika sonra kapanıyor.")
			setTimer(function() self.m_ClosingWarned = nil end, 30 * 60000, 1)
		end
	end
	if self.m_GateWeek ~= Illegal.week() then self:syncAll() end
end

function Underworld:broadcast(text)
	for _, player in ipairs(getElementsByType("player")) do
		if Illegal.isPlayer(player) and player:isIllegal() then player:sendShortMessage(text, "Yeraltı", {90, 40, 110}, 10000) end
	end
end

--[[ Baskın. Savcı onayı ve delil puanı polis kodundadır; burada yalnız geçiş ve süre var. ]]
function Underworld:openRaid(players, minutes)
	if self.m_Raid or self:isWarActive() or not self:isOpen() then return false end
	self.m_Raid = {players = {}, ends = Illegal.now() + (minutes or UNDERWORLD_RAID_MINUTES) * 60}
	for _, player in ipairs(players) do
		self.m_Raid.players[player] = true
		self:sync(player)
		player:sendInfo("Kapıların yeri haritanda. E tuşuyla geç.")
	end
	self:broadcast("Polis yeraltına baskın yapıyor.")
	return true
end

function Underworld:endRaid()
	local raid = self.m_Raid
	self.m_Raid = nil
	for player in pairs(raid.players) do
		if isElement(player) then
			self:removePlayer(player)
			self:sync(player)
			player:sendInfo("Baskın süresi doldu.")
		end
	end
	self:broadcast("Baskın bitti.")
end

--[[ Eşitleme. Legal oyuncuya yalnız boş durum gider, veri hiç gönderilmez. ]]
function Underworld:sync(player)
	if not Illegal.isPlayer(player) then return end
	if not player:isIllegal() and not self:isRaider(player) then
		return player:triggerEvent("underworldState", false)
	end
	local state = {open = self:isOpen(), gates = self:getGates()}
	if player:isIllegal() then
		state.zones = Turf:getSingleton():getState()
		state.war = Turf:getSingleton():getWarState()
		state.bases = GangBase:getSingleton():getState()
		local gang = Illegal.gangOf(player)
		state.gang = gang and gang:getId() or false
	end
	player:triggerEvent("underworldState", state)
end

function Underworld:syncAll()
	for _, player in ipairs(getElementsByType("player")) do
		if Illegal.isPlayer(player) and (player:isIllegal() or self:isRaider(player)) then self:sync(player) end
	end
end

function Underworld:command(player, _, mode)
	if player:getRank() < RANK.Administrator then return end
	local modes = {acik = true, kapali = true, oto = true}
	if not modes[mode] then return player:sendInfo("Kullanım: /yeralti acik|kapali|oto") end
	self:setSetting("yeralti", mode)
	self:pulse()
	player:sendSuccess(("Yeraltı: %s"):format(mode))
end
