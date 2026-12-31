-- Araçtaki toptan mal. Kalıcı araçların yükü veritabanında durur.
Cargo = {}

function Cargo.getCapacity(vehicle)
	return CARGO_CAPACITY[vehicle:getModel()] or 0
end

function Cargo.get(vehicle)
	if not vehicle.m_Cargo then
		vehicle.m_Cargo = {}
		if vehicle.isPermanent and vehicle:isPermanent() then
			local row = sql:queryFetchSingle("SELECT Cargo FROM ??_vehicle_cargo WHERE VehicleId = ?", sql:getPrefix(), vehicle:getId())
			vehicle.m_Cargo = row and fromJSON(row.Cargo) or {}
		end
	end
	return vehicle.m_Cargo
end

function Cargo.getAmount(vehicle, good)
	return Cargo.get(vehicle)[good] or 0
end

function Cargo.getFree(vehicle)
	local used = 0
	for good, amount in pairs(Cargo.get(vehicle)) do used = used + amount * (MARKET_GOODS[good].weight or 1) end
	return math.max(0, Cargo.getCapacity(vehicle) - used)
end

-- Bu maldan daha kaç birim sığar
function Cargo.getRoom(vehicle, good)
	return math.floor(Cargo.getFree(vehicle) / (MARKET_GOODS[good].weight or 1) + 0.001)
end

function Cargo.change(vehicle, good, difference)
	local cargo = Cargo.get(vehicle)
	local amount = (cargo[good] or 0) + difference
	if amount < 0 or (difference > 0 and difference > Cargo.getRoom(vehicle, good)) then return false end
	cargo[good] = amount > 0 and amount or nil
	if vehicle.isPermanent and vehicle:isPermanent() then
		if next(cargo) then
			sql:queryExec("INSERT INTO ??_vehicle_cargo (VehicleId, Cargo) VALUES (?, ?) ON DUPLICATE KEY UPDATE Cargo = VALUES(Cargo)", sql:getPrefix(), vehicle:getId(), toJSON(cargo, true))
		else
			sql:queryExec("DELETE FROM ??_vehicle_cargo WHERE VehicleId = ?", sql:getPrefix(), vehicle:getId())
		end
	end
	return true
end

-- Oyuncunun kullandığı ya da yanında durduğu, kendine ait yük aracı
function Cargo.findVehicle(player, position, range)
	local function usable(vehicle)
		if not isElement(vehicle) or Cargo.getCapacity(vehicle) == 0 or (vehicle:getPosition() - position).length > range then return false end
		return vehicle.m_CargoRenter == player or (vehicle.hasKey and vehicle:hasKey(player))
	end
	if player.vehicle and usable(player.vehicle) then return player.vehicle end
	if isElement(player.m_LastCargoVehicle) and usable(player.m_LastCargoVehicle) then return player.m_LastCargoVehicle end
	for _, vehicle in ipairs(getElementsWithinRange(position, range, "vehicle")) do
		if usable(vehicle) then return vehicle end
	end
end
