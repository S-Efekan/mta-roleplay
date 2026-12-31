-- Araç kaçırma: kilidi aç, düz kontak yap, parçacıya götür. Ortak şehirde geçer.
CarTheft = inherit(Singleton)

CarTheft.NPC_PAY, CarTheft.PLAYER_PAY = 4800, 6000
CarTheft.PLAYER_DAILY = 2
CarTheft.RETURN_TIME = 2 * 3600
CarTheft.NPC_COUNT = 9
CarTheft.MODELS = {400, 401, 404, 405, 410, 419, 421, 426, 436, 445, 466, 474, 479, 491, 492, 496, 500, 507, 516, 518, 527, 529, 540, 542, 546, 550, 551, 560, 565, 580, 585}
CarTheft.SPOTS = {
	{2305.6, -1665.9, 14.5, 94}, {1418.7, -2132.0, 13.3, 271}, {2184.7, -1392.7, 23.9, 88}, {2946.7, -1416.3, 10.6, 1}, {2905.1, -1021.5, 11.0, 1},
	{1902.0, -1334.2, 13.5, 89}, {1181.9, -1133.2, 23.8, 89}, {827.1, -1335.4, 13.5, 90}, {1398.7, -1864.2, 13.5, 90}, {1089.9, -1625.2, 13.6, 270},
	{1333.6, -1387.4, 13.5, 180}, {486.3, -1501.3, 20.2, 182}, {914.6, -974.9, 38.0, 268}, {1867.5, -2102.3, 13.4, 268}, {2346.9, -2010.5, 13.4, 267},
	{2613.2, -1049.2, 69.3, 269}, {767.9, -1813.2, 12.9, 86}, {254.8, -1731.5, 3.8, 91},
}
CarTheft.SHOPS = {
	{"Hafız", 309, 1782.3, -2346.7, 13.45, 232, {1785.3, -2351.0, 13.2}},
	{"Osman", 50, 2316.7, 327.1, 26.8, 234, {2320.4, 324.7, 26.7}},
}

function CarTheft:constructor()
	self.m_Npc, self.m_Stolen = {}, {}
	Illegal.onUse(40, bind(self.use, self))
	for _, s in ipairs(CarTheft.SHOPS) do
		IllegalNpc.create(s[1], s[2], s[3], s[4], s[5], s[6], 0, true, function(player)
			player:sendPedChatMessage(s[1], "Çalıntı aracı yanıma sür, içinden inmeden E'ye bas.")
		end)
	end
	for _ = 1, CarTheft.NPC_COUNT do self:spawnNpcCar() end
	setTimer(bind(self.pulse, self), 60000, 0)
end

function CarTheft:spawnNpcCar()
	local free = {}
	for i, s in ipairs(CarTheft.SPOTS) do
		if #getElementsWithinRange(s[1], s[2], s[3], 12, "vehicle") == 0 and #getElementsWithinRange(s[1], s[2], s[3], 80, "player") == 0 then free[#free + 1] = s end
	end
	if #free == 0 then return end
	local s = free[math.random(#free)]
	local vehicle = TemporaryVehicle.create(CarTheft.MODELS[math.random(#CarTheft.MODELS)], s[1], s[2], s[3], s[4])
	vehicle:setLocked(true)
	vehicle:setEngineState(false)
	vehicle.m_DisableToggleEngine = true
	vehicle.m_NpcCar = true
	self.m_Npc[vehicle] = Illegal.now()
end

function CarTheft:isPlayerCar(vehicle)
	return instanceof(vehicle, PermanentVehicle, true) and tonumber(vehicle.m_Owner) ~= nil
end

function CarTheft:getProblem(player, vehicle)
	if player:isNewbieProtected() then return "İlk 5 saatte suç işleyemezsin." end
	if vehicle.m_NpcCar then return end
	if Illegal.police() < 2 then return "Oyuncu aracı için en az 2 polis oyunda olmalı." end
	if not Illegal.isVictimAvailable(vehicle.m_Owner) then return "Bu aracın sahibi uzun süredir yok, araca dokunma." end
	if Illegal.dailyCount(player, "arac") >= CarTheft.PLAYER_DAILY then return "Bugün yeterince araç kaçırdın." end
end

function CarTheft:use(player)
	if not player:isIllegal() or getElementDimension(player) ~= 0 or getElementInterior(player) ~= 0 then return end
	local vehicle = player.vehicle
	if vehicle then
		if getVehicleOccupant(vehicle) ~= player then return end
		local theft = self.m_Stolen[vehicle]
		if not theft then return end
		if theft.stage == 1 then self:hotwire(player, vehicle, theft) return true end
		return self:deliver(player, vehicle, theft)
	end
	local x, y, z = getElementPosition(player)
	for _, v in ipairs(getElementsWithinRange(x, y, z, 4, "vehicle", 0, 0)) do
		if isVehicleLocked(v) and v.hasKey and v:getVehicleType() == VehicleType.Automobile and (v.m_NpcCar or (self:isPlayerCar(v) and not v:hasKey(player))) then
			local problem = self:getProblem(player, v) or (Illegal.itemCount(player, "Maymuncuk") < 1 and "Maymuncuğun yok. Yeraltında satılıyor.")
			if problem then player:sendError(problem) return true end
			self:pick(player, v)
			return true
		end
	end
end

function CarTheft:pick(player, vehicle)
	Illegal.minigame(player, "kilit", "Araç kilidi", "Çizgi yeşildeyken boşluğa bas.", vehicle.m_NpcCar and 2 or 4, function(p, score, success)
		if not isElement(vehicle) or not isVehicleLocked(vehicle) or self:getProblem(p, vehicle) then return end
		local x, y, z = getElementPosition(vehicle)
		if not success then
			if math.random(2) == 1 then
				Illegal.takeItem(p, "Maymuncuk", 1)
				p:sendWarning("Maymuncuk kırıldı.")
			end
			if math.random(3) == 1 then
				Illegal.alertPolice("Bir araç alarmı çalıyor.", x, y, z)
				if self:isPlayerCar(vehicle) then Illegal.tell(vehicle.m_Owner, "Aracının alarmı çalıyor!") end
				p:sendError("Alarm çaldı.")
			else
				p:sendError("Kilit açılmadı.")
			end
			return
		end
		vehicle:setLocked(false)
		self.m_Stolen[vehicle] = {thief = p, stage = 1, score = score, time = Illegal.now()}
		p:sendInfo("Kapı açıldı. Direksiyona geç ve E'ye bas.")
	end)
end

function CarTheft:hotwire(player, vehicle, theft)
	Illegal.minigame(player, "kablo", "Düz kontak", "Aynı renkli kabloları bağla.", vehicle.m_NpcCar and 2 or 3, function(p, score, success)
		if not isElement(vehicle) or p.vehicle ~= vehicle or self.m_Stolen[vehicle] ~= theft then return end
		if not success then return p:sendError("Kıvılcım çıktı, motor çalışmadı.") end
		local problem = self:getProblem(p, vehicle)
		if problem then return p:sendError(problem) end
		if not vehicle.m_NpcCar then
			if (vehicle.m_Fuel or 1) <= 0 or vehicle:isBroken() then return p:sendError("Araç çalışacak durumda değil.") end
			Illegal.daily(p, "arac", CarTheft.PLAYER_DAILY)
			Illegal.tell(vehicle.m_Owner, ("%s plakalı aracın çalındı."):format(getVehiclePlateText(vehicle)))
		end
		theft.stage, theft.thief, theft.time = 2, p, Illegal.now()
		theft.score = (theft.score + score) / 2
		vehicle.m_DisableToggleEngine = nil
		vehicle.m_HandBrake = false
		setElementFrozen(vehicle, false)
		vehicle:setEngineState(true)
		Illegal.crime(p)
		local shop = CarTheft.SHOPS[Illegal.day() % #CarTheft.SHOPS + 1]
		theft.shop = shop
		p:triggerEvent("illegalTarget", "arac", shop[7][1], shop[7][2], shop[7][3], "Parçacı")
		p:sendInfo("Aracı parçacıya götür. Polis birazdan haber alır.")
		setTimer(function() self:report(vehicle, theft) end, 40000, 1)
	end)
end

function CarTheft:report(vehicle, theft)
	if not isElement(vehicle) or self.m_Stolen[vehicle] ~= theft then return end
	local x, y, z = getElementPosition(vehicle)
	Illegal.alertPolice(("Çalıntı araç: %s, plaka %s."):format(vehicle:getName(), getVehiclePlateText(vehicle)), x, y, z)
	if PoliceComputer and PoliceComputer.setStolen and vehicle.getId and self:isPlayerCar(vehicle) then PoliceComputer.setStolen(vehicle:getId(), true, "Çalındı") end
	if isElement(theft.thief) and theft.thief.vehicle == vehicle then Illegal.wanted(theft.thief, 1, "Araç hırsızlığı") end
end

function CarTheft:deliver(player, vehicle, theft)
	local shop
	for _, s in ipairs(CarTheft.SHOPS) do
		if Illegal.isNear(player, s[7][1], s[7][2], s[7][3], 10, 0) then shop = s end
	end
	if not shop then return end
	local average = vehicle.m_NpcCar and CarTheft.NPC_PAY * (Illegal.police() == 0 and 0.5 or 1) or CarTheft.PLAYER_PAY
	local score = (theft.score + math.max(0, math.min(1, (getElementHealth(vehicle) - 250) / 750))) / 2
	for _, occupant in pairs(getVehicleOccupants(vehicle)) do removePedFromVehicle(occupant) end
	self:release(vehicle)
	Illegal.pay(player, average, score, "Çalıntı araç", nil, 10)
	return true
end

-- Araç oyundan çekilir: NPC aracı silinir, oyuncunun aracı çekici otoparkına gider
function CarTheft:release(vehicle)
	local theft = self.m_Stolen[vehicle]
	self.m_Stolen[vehicle] = nil
	if theft and isElement(theft.thief) then theft.thief:triggerEvent("illegalTarget", "arac", false) end
	if vehicle.m_NpcCar then
		self.m_Npc[vehicle] = nil
		return destroyElement(vehicle)
	end
	if PoliceComputer and PoliceComputer.setStolen then PoliceComputer.setStolen(vehicle:getId(), false) end
	vehicle:setEngineState(false)
	vehicle:setLocked(true)
	CompanyManager:getSingleton():getFromId(CompanyStaticId.MECHANIC):respawnVehicle(vehicle)
	Illegal.tell(vehicle.m_Owner, "Çalınan aracın çekici otoparkında bulundu.")
end

function CarTheft:pulse()
	for vehicle, theft in pairs(self.m_Stolen) do
		if not isElement(vehicle) then
			self.m_Stolen[vehicle] = nil
		elseif not next(getVehicleOccupants(vehicle) or {}) then
			local limit = vehicle.m_NpcCar and 20 * 60 or theft.stage == 1 and 5 * 60 or CarTheft.RETURN_TIME
			if Illegal.now() - theft.time > limit then
				if theft.stage == 1 and not vehicle.m_NpcCar then
					vehicle:setLocked(true)
					self.m_Stolen[vehicle] = nil
				else
					self:release(vehicle)
				end
			end
		elseif not vehicle.m_NpcCar and Illegal.now() - theft.time > CarTheft.RETURN_TIME then
			for _, occupant in pairs(getVehicleOccupants(vehicle)) do removePedFromVehicle(occupant) end
			self:release(vehicle)
		end
	end
	local alive = 0
	for vehicle in pairs(self.m_Npc) do
		if not isElement(vehicle) then self.m_Npc[vehicle] = nil
		elseif isVehicleBlown(vehicle) then self.m_Npc[vehicle] = nil self.m_Stolen[vehicle] = nil destroyElement(vehicle)
		else alive = alive + 1 end
	end
	for _ = alive + 1, CarTheft.NPC_COUNT do self:spawnNpcCar() end
end
