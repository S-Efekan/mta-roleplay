-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        server/classes/Jobs/JobPizzaDelivery.lua
-- *  PURPOSE:     Pizza-Delivery Job class
-- *
-- ****************************************************************************

JobPizza = inherit(Job)
addRemoteEvents{"onPizzaDelivered", "onPizzaPickup"}

local SHOP = Vector3(2098.50, -1808.93, 13.07)
local MAX_SPEED = 45			-- m/sn; bundan hızlı varış ışınlanmadır
local HOT_SPEED = 14			-- m/sn; bu ortalamayla varan pizza sıcaktır
local AVERAGE_DISTANCE = 1000

function JobPizza:constructor()
	Job.constructor(self)
	self.m_Orders = {}

	self.m_VehicleSpawner = VehicleSpawner:new(2102.41, -1785.12, 12.39, {509,448}, 90, bind(Job.requireVehicle, self))
	self.m_VehicleSpawner.m_Hook:register(bind(self.onVehicleSpawn,self))
	self.m_VehicleSpawner:disable()

	addEventHandler("onPizzaDelivered", root, function() self:onDelivered(client) end)
	addEventHandler("onPizzaPickup", root, function() self:onPickup(client) end)
end

function JobPizza:start(player)
	player:sendInfo("İşe alındın! Kırmızı işaretten motorunu al.")
	player.m_LastJobAction = getRealTime().timestamp
	self.m_VehicleSpawner:toggleForPlayer(player, true)
end

function JobPizza:stop(player)
	self.m_Orders[player] = nil
	self:destroyJobVehicle(player)
	self.m_VehicleSpawner:toggleForPlayer(player, false)
end

function JobPizza:onVehicleSpawn(player, vehicleModel, vehicle)
	self:registerJobVehicle(player, vehicle, true, true)
	nextframe(function() if isElement(player) and player:getJob() == self then self:prepareOrder(player) end end)
end

-- Yaklaşık üç siparişte bir pizzayı fırından oyuncu çıkarır.
function JobPizza:prepareOrder(player)
	local function give(player, score)
		if player:getJob() == self then self:giveOrder(player, score) end
	end
	if not chance(33) or not JobMinigame:getSingleton():start(player, "firin", {title = "Pizzayı çıkar", hint = "Tam kıvamında boşluğa bas", job = "pizza"}, give) then
		give(player, nil)
	end
end

function JobPizza:giveOrder(player, ovenScore)
	local x, y, z = unpack(CITY_ADDRESSES[math.random(#CITY_ADDRESSES)])
	local special = PlayerEconomy.rollSpecial(player, "pizza")
	self.m_Orders[player] = {position = Vector3(x, y, z), distance = getDistanceBetweenPoints2D(SHOP.x, SHOP.y, x, y), start = getTickCount(), score = ovenScore, special = special}
	player:triggerEvent("nextPizzaDelivery", x, y, z)
	player:sendInfo(special and ("%s! Bu teslimat x%s öder."):format(special.name, special.text) or "Pizza hazır, sıcakken yetiştir!")
end

function JobPizza:onDelivered(player)
	local order = self.m_Orders[player]
	if not order or order.done or player:getJob() ~= self or not player.vehicle or player.vehicle ~= player.jobVehicle then return end
	local seconds = (getTickCount() - order.start) / 1000
	if (player:getPosition() - order.position).length > 25 or seconds < order.distance / MAX_SPEED then return end
	order.done = true

	-- Sıcaklık: 14 m/sn ortalamayla tam puan, üç katı sürede sıfır
	local expected = order.distance / HOT_SPEED + 10
	local heat = math.max(0, math.min(1, 1.5 - seconds / expected / 2))
	local score = order.score and (order.score + heat) / 2 or heat
	local factor = math.max(0.7, math.min(1.5, order.distance / AVERAGE_DISTANCE)) * (order.special and order.special.factor or 1)
	self:pay(player, {score = score, factor = factor, reason = heat > 0.8 and "Sıcak teslimat" or "Teslimat"}, "jobPizzaDelivery", chance(30) and 1 or 0)
	player:triggerEvent("pizzaReturn", SHOP.x, SHOP.y, SHOP.z)
end

function JobPizza:onPickup(player)
	local order = self.m_Orders[player]
	if not order or not order.done or player:getJob() ~= self or (player:getPosition() - SHOP).length > 25 then return end
	self.m_Orders[player] = nil
	self:prepareOrder(player)
end
