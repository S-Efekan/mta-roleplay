-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        server/classes/Jobs/Job.lua
-- *  PURPOSE:     Abstract job class
-- *
-- ****************************************************************************
Job = inherit(Singleton)
function Job:constructor()
	self.m_DontEndOnVehicleDestroy = false
	self.m_OnJobVehicleDestroyBind = bind(self.onJobVehicleDestroy, self)
end

function Job:getId()
	return self.m_Id
end

function Job:setId(Id)
	self.m_Id = Id
end

function Job:requireVehicle(player)
	return player:getJob() == self
end

function Job:registerJobVehicle(player, vehicle, countdown, stopJobOnDestroy)
	if isElement(player.jobVehicle) then
		destroyElement(player.jobVehicle)
	end
	player.jobVehicle = vehicle
	vehicle.jobPlayer = player
	-- 3. seviyeden sonra ve usta işletmesinin ekibinde iş aracı daha güçlüdür.
	if player:getJobXPLevel(self.m_Key) >= JOB_LEVEL_BETTER_VEHICLE or Mastery:getSingleton():getBusiness(player:getId(), self.m_Key) then
		local handling = getVehicleHandling(vehicle)
		setVehicleHandling(vehicle, "engineAcceleration", handling.engineAcceleration * 1.15)
		setVehicleHandling(vehicle, "maxVelocity", handling.maxVelocity * 1.1)
	end
	setElementData(vehicle, "JobVehicle", true)

	addEventHandler("onVehicleStartEnter",vehicle, function(vehPlayer, seat)
		if seat==0 and vehPlayer ~= player then
			vehPlayer:sendError(_("Du kannst nicht in dieses Job-Fahrzeug!", vehPlayer))
			cancelEvent()
		end
	end)

	if countdown then
		vehicle:addCountdownDestroy(10)
	end

	if stopJobOnDestroy then
		addEventHandler("onVehicleExplode", vehicle, self.m_OnJobVehicleDestroyBind)
		addEventHandler("onElementDestroy", vehicle, self.m_OnJobVehicleDestroyBind, false)
	end
end

function Job:onJobVehicleDestroy()
	for key, obj in pairs(source:getAttachedElements()) do
		if obj:getAttachedElements() then
			for key2, obj2 in pairs(obj:getAttachedElements()) do
				obj2:destroy()
			end
		end

		obj:destroy()
	end

	removeEventHandler("onElementDestroy", source, self.m_OnJobVehicleDestroyBind)
	removeEventHandler("onVehicleExplode", source, self.m_OnJobVehicleDestroyBind)
	local player = source.jobPlayer

	if not self.m_DontEndOnVehicleDestroy then
		nextframe( -- Workarround to avoid Stack Overflow
			function()
				if player and player.setJob then
					player:setJob(nil)
				end
			end
		)
	end
end

function Job:destroyJobVehicle(player)
	if player.jobVehicle and isElement(player.jobVehicle) then
		destroyElement(player.jobVehicle)
	end
end

function Job:sendMessage(message, ...)
	for k, player in pairs(getElementsByType("player")) do
		if player:getJob() == self then
			player:sendMessage(_("[JOB] ", player).._(message, player, ...), 0, 0, 255)
		end
	end
end

function Job:countPlayers()
	local count = 0
	for k, player in pairs(getElementsByType("player")) do
		if player:getJob() == self then
			count = count + 1
		end
	end

	return count
end

-- Biten işin ödemesi: ortak kazanç formülü, kayıt ve oyun puanı. options için bkz. Player:payForJob.
function Job:pay(player, options, logName, points)
	local now = getRealTime().timestamp
	local duration = now - (player.m_LastJobAction or now)
	player.m_LastJobAction = now
	options.reason = options.reason or JOBS[self.m_Key].name
	local amount, luck = player:payForJob(self.m_Key, options)
	points = math.floor((points or 0) * (JOB_EXTRA_POINT_FACTOR or 1))
	if points > 0 then player:givePoints(points) end
	StatisticsLogger:getSingleton():addJobLog(player, logName or self.m_Key, duration, amount, nil, nil, points, options.count and math.floor(options.count))
	return amount, luck
end

-- Son çağrıdan bu yana en az seconds geçtiyse true. İstemcinin art arda yolladığı "iş bitti" olaylarını keser.
function Job:cooldown(player, seconds)
	player.m_JobCooldown = player.m_JobCooldown or {}
	local last = player.m_JobCooldown[self.m_Key]
	if last and getTickCount() - last < seconds * 1000 then return false end
	player.m_JobCooldown[self.m_Key] = getTickCount()
	return true
end

-- Herkes her işe girebilir; yalnız JOBS tablosundaki şartlara bakılır (eXo tek bir "iş seviyesi" istiyordu).
function Job:meetsRequirements(player)
	local definition = JOBS[self.m_Key]
	if definition.minHours and player:getPlayTime() < definition.minHours * 60 then
		player:sendError(("%s olmak için en az %d saat oynamış olmalısın."):format(definition.name, definition.minHours))
		return false
	end
	if definition.license and not player[definition.license](player) then
		player:sendError(("Bu iş için %s ehliyeti gerekiyor. Sürücü kursundan alabilirsin."):format(definition.licenseName))
		return false
	end
	if definition.permit and not player:hasPermit(definition.permit) then
		player:sendError(("Bu iş için %s gerekiyor. Belediyenin önündeki ruhsat bürosundan alabilirsin."):format(PERMITS[definition.permit].name))
		return false
	end
	return true
end

Job.start = pure_virtual

