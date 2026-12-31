-- Serbest taksici: yapay yolcu taşır; araca binen gerçek oyuncu taksimetreyle öder.
JobTaxi = inherit(Job)

local STAND = Vector3(1742.69, -1861.11, 12.57)
local AVERAGE_DISTANCE = 1400
local MAX_SPEED = 60
local NORMAL_SPEED = 15			-- m/sn; bu ortalama bahşişi düşürmez
local FARE_START, FARE_PER_METER = 50, 0.2
local PASSENGER_SKINS = {7, 9, 12, 14, 15, 17, 20, 21, 24, 28, 37, 40, 43, 46, 55, 56, 60, 69, 76, 91, 93, 148, 150, 170, 185, 187}

function JobTaxi:constructor()
	Job.constructor(self)
	self.m_Key = "taksi"
	self.m_Rides = {}
	self.m_VehicleSpawner = VehicleSpawner:new(STAND.x, STAND.y, STAND.z, {420, 438}, 90, bind(Job.requireVehicle, self))
	self.m_VehicleSpawner.m_Hook:register(bind(self.onVehicleSpawn, self))
	self.m_VehicleSpawner:disable()
	self.m_OnDamage = bind(self.onVehicleDamage, self)
	PlayerManager:getSingleton():getQuitHook():register(bind(self.endPassengerRide, self))
end

function JobTaxi:start(player)
	self.m_VehicleSpawner:toggleForPlayer(player, true)
	player:startNavigationTo(STAND)
	player:sendInfo("Kırmızı işaretten taksini al. Yolcular telsizden gelir.")
end

function JobTaxi:stop(player)
	self:clearRide(player)
	self:destroyJobVehicle(player)
	self.m_VehicleSpawner:toggleForPlayer(player, false)
end

function JobTaxi:onVehicleSpawn(player, model, vehicle)
	self:registerJobVehicle(player, vehicle, true, true)
	vehicle.m_TaxiDriver = player
	addEventHandler("onVehicleDamage", vehicle, self.m_OnDamage)
	addEventHandler("onVehicleEnter", vehicle, function(passenger, seat)
		if seat > 0 and passenger:getType() == "player" then self:startPassengerRide(vehicle, passenger) end
	end)
	addEventHandler("onVehicleExit", vehicle, function(passenger)
		if passenger:getType() == "player" then self:endPassengerRide(passenger) end
	end)
	setTimer(function() if isElement(player) and player:getJob() == self then self:nextCustomer(player) end end, 3000, 1)
end

function JobTaxi:onVehicleDamage(loss)
	local ride = self.m_Rides[source.m_TaxiDriver]
	if ride then ride.damage = ride.damage + loss end
end

function JobTaxi:clearRide(player)
	local ride = self.m_Rides[player]
	if not ride then return end
	self.m_Rides[player] = nil
	if isElement(ride.ped) then ride.ped:destroy() end
	if isElement(ride.marker) then ride.marker:destroy() end
	if ride.blip then delete(ride.blip) end
end

function JobTaxi:setTarget(player, ride, position, text)
	if isElement(ride.marker) then ride.marker:destroy() end
	if ride.blip then delete(ride.blip) end
	ride.target = position
	ride.legStart = getTickCount()
	ride.legDistance = (player:getPosition() - position).length
	ride.marker = createMarker(position, "checkpoint", 4, 230, 180, 40, 200)
	setElementVisibleTo(ride.marker, root, false)
	setElementVisibleTo(ride.marker, player, true)
	ride.blip = Blip:new("Marker.png", position.x, position.y, player, 9999, BLIP_COLOR_CONSTANTS.Yellow)
	ride.blip:setDisplayText(text)
	player:startNavigationTo(position)
	addEventHandler("onMarkerHit", ride.marker, function(element, dim)
		if element == player and dim then self:waitForStop(player, ride) end
	end)
end

-- Araç durunca devam eder; oyuncu işaretten çıkarsa yeniden girmesi gerekir.
function JobTaxi:waitForStop(player, ride)
	if isTimer(ride.stopTimer) then return end
	ride.stopTimer = setTimer(function()
		if not isElement(player) or self.m_Rides[player] ~= ride or not isElement(ride.marker) or not player.vehicle or player.vehicle ~= player.jobVehicle
			or (player:getPosition() - ride.target).length > 12 then
			killTimer(ride.stopTimer)
			return
		end
		if player.vehicle.velocity.length > 0.02 then return end
		killTimer(ride.stopTimer)
		if ride.ped then self:pickUp(player, ride) else self:finish(player, ride) end
	end, 400, 0)
end

function JobTaxi:nextCustomer(player)
	if self.m_Rides[player] or not isElement(player.jobVehicle) then return end
	-- Yakındaki 25 adresten biri: boş gidiş uzun sürmesin.
	local near = {}
	for _, address in ipairs(CITY_ADDRESSES) do
		local position = Vector3(unpack(address))
		local distance = (player:getPosition() - position).length
		if distance > 60 then table.insert(near, {position, distance}) end
	end
	table.sort(near, function(a, b) return a[2] < b[2] end)
	local position = near[math.random(math.min(25, #near))][1]
	local ride = {damage = 0, special = PlayerEconomy.rollSpecial(player, "taksi")}
	self.m_Rides[player] = ride
	ride.ped = createPed(PASSENGER_SKINS[math.random(#PASSENGER_SKINS)], position + Vector3(1.5, 1.5, 0.8))
	ride.ped:setData("NPC:Immortal", true, true)
	ride.ped:setData("SnapToGround", true, true)
	setElementFrozen(ride.ped, true)
	self:setTarget(player, ride, position, "Yolcu")
	player:sendInfo(ride.special and ("%s bekliyor: bu yolculuk x%s öder."):format(ride.special.name, ride.special.text) or "Yeni yolcu haritada işaretli.")
end

function JobTaxi:pickUp(player, ride)
	local vehicle = player.jobVehicle
	local seat
	for i = getVehicleMaxPassengers(vehicle), 1, -1 do
		if not getVehicleOccupant(vehicle, i) then seat = i break end
	end
	if not seat then
		player:sendWarning("Takside boş yer yok.")
		return
	end
	setElementFrozen(ride.ped, false)
	warpPedIntoVehicle(ride.ped, vehicle, seat)
	ride.passenger, ride.ped = ride.ped, nil
	local position
	for _ = 1, 20 do
		position = Vector3(unpack(CITY_ADDRESSES[math.random(#CITY_ADDRESSES)]))
		if (position - player:getPosition()).length > 500 then break end
	end
	ride.damage = 0
	self:setTarget(player, ride, position, "Yolcunun adresi")
	player:sendInfo(("Yolcu %s tarafına gidiyor."):format(getZoneName(position)))
end

function JobTaxi:finish(player, ride)
	local seconds = (getTickCount() - ride.legStart) / 1000
	local distance, special, damage = ride.legDistance, ride.special, ride.damage
	if isElement(ride.passenger) then ride.passenger:destroy() end
	self:clearRide(player)
	if seconds >= distance / MAX_SPEED then
		-- Sürüş puanı: yarısı çarpma, yarısı süre
		local care = math.max(0, 1 - damage / 200)
		local speed = math.max(0, math.min(1, 1.5 - seconds / (distance / NORMAL_SPEED + 15) / 2))
		self:pay(player, {score = (care + speed) / 2, factor = math.max(0.6, math.min(1.6, distance / AVERAGE_DISTANCE)) * (special and special.factor or 1),
			reason = care > 0.9 and "Yolculuk (memnun müşteri)" or "Yolculuk"}, "jobTaxi", 1)
	end
	setTimer(function() if isElement(player) and player:getJob() == self then self:nextCustomer(player) end end, 4000, 1)
end

-- Gerçek yolcu ----------------------------------------------------------------

function JobTaxi:startPassengerRide(vehicle, passenger)
	local driver = vehicle.controller
	if driver ~= vehicle.m_TaxiDriver or driver:getJob() ~= self then return end
	passenger.m_TaxiRide = {driver = driver, vehicle = vehicle, mileage = vehicle:getMileage()}
	passenger:sendInfo(("Taksimetre açıldı: açılış %d $, km başı %d $. İnince ödersin."):format(FARE_START, FARE_PER_METER * 1000))
	driver:sendInfo(("%s taksine bindi."):format(passenger:getName()))
end

function JobTaxi.getFare(meters)
	return math.floor(FARE_START + meters * FARE_PER_METER)
end

function JobTaxi:endPassengerRide(passenger)
	local ride = passenger.m_TaxiRide
	passenger.m_TaxiRide = nil
	if not ride or not isElement(ride.vehicle) or not isElement(ride.driver) then return end
	local meters = ride.vehicle:getMileage() - ride.mileage
	if meters < 100 then return end
	local fare = JobTaxi.getFare(meters)
	-- Parası yetmeyen elindekini öder.
	local paid = passenger:transferBankMoney({ride.driver, true}, fare, "Taksi ücreti", "Job", "taksi")
	if not paid then
		fare = math.min(fare, passenger:getMoney())
		paid = fare > 0 and passenger:transferMoney({ride.driver, true}, fare, "Taksi ücreti", "Job", "taksi")
	end
	if paid and meters > 400 then
		-- Aynı iki kişi tur atıp XP toplamasın.
		ride.driver.m_TaxiPassengers = ride.driver.m_TaxiPassengers or {}
		local last = ride.driver.m_TaxiPassengers[passenger:getId()]
		if not last or getTickCount() - last > 15 * 60000 then
			ride.driver.m_TaxiPassengers[passenger:getId()] = getTickCount()
			ride.driver:giveJobXP("taksi", JOBS.taksi.xp)
			PlayerEconomy.workDone(ride.driver, "taksi", fare)
		end
	end
end
