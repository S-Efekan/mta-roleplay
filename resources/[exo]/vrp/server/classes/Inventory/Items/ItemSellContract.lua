-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        server/classes/Inventory/ItemSellContract.lua
-- *  PURPOSE:     SellContract Item Class
-- *
-- ****************************************************************************
ItemSellContract = inherit(Item)
addRemoteEvents{"VehicleSell_requestSell", "VehicleSell_tradeCar"}

function ItemSellContract:constructor()
	addEventHandler("VehicleSell_requestSell", root, bind( self.Event_OnSellRequest, self))
	addEventHandler("VehicleSell_tradeCar", root, bind( self.Event_OnTradeSuceed, self))
end

function ItemSellContract:destructor()

end

function ItemSellContract:Event_OnSellRequest( player, price, veh )
	player = getPlayerFromName(player)
	if isElement( player ) then
		local car = getPedOccupiedVehicle(client)
		if car == veh then
			if car.m_Premium then
				client:sendError(_("Bu bir Premium araç, satılamaz!", client))
				return
			end

			if car:getOwner() ~= client:getId() then
				client:sendError(_("Araç sana ait değil.", client))
				return
			end 

			if #player:getVehicles() >= math.floor(MAX_VEHICLES_PER_LEVEL*player:getVehicleLevel()) then
				client:sendError(_("Oyuncunun araç yerleri dolu!", client))
				return
			end

			if tonumber(price) > 0 then
				client.lastContract = player
				client:triggerEvent("closeVehicleContract")
				player:triggerEvent("vehicleConfirmSell", player, price, car, client)
				client:sendInfo(_("Satın alma isteği gönderildi!", client))
			else
				client:sendError(_("Geçersiz tutar!", client))
			end
		else client:sendError(_("Araçta oturmuyorsun!", client))
		end
	end
end

function ItemSellContract:Event_OnTradeSuceed( player, price, car )
	if isElement( player ) then
		local money = client:getMoney()
		price = tonumber( price )
		if price > 0 then
			if player ~= client then
				if player.lastContract == client then
					if car.m_Premium then
						client:sendError(_("Bu bir Premium araç, satılamaz!", client))
						return
					end
					if car:getOwner() ~= player:getId() then
						player:sendError(_("Araç sana ait değil.", player))
						return
					end 
					if client:transferBankMoney({"player", player:getId(), true}, price, "Araç ticareti", "Gameplay", "VehicleTrade") then
						client:triggerEvent("closeVehicleAccept")
						client:sendInfo(_("Ticaret tamamlandı!", client))
						player:sendInfo(_("Ticaret tamamlandı!", player))
						VehicleManager:getSingleton():removeRef( car, false)
						car:setOwner( client )
						car:setData("OwnerName", client.name, true)
						VehicleManager:getSingleton():addRef( car, false)
						car.m_Keys = {}
						setElementData(car, "VehicleKeys", car.m_Keys)
						VehicleManager:getSingleton():syncVehicleInfo( player )
						VehicleManager:getSingleton():syncVehicleInfo( client )
						player:getInventory():removeItem("Handelsvertrag", 1)
						StatisticsLogger:getSingleton():addVehicleTradeLog(car, player, client, price, "player")
					else
						client:sendError(_("Yeterince paran yok!", client))
						player:sendInfo(_("Alıcının parası yetmiyor!", player))
					end
				else client:sendError(_("Sözleşmenin süresi doldu!", client))
				end
			else player:sendError(_("Kendi aracını satın alamazsın!", player))
			end
		else player:sendError(_("Geçersiz tutar!", player))
		end
	end
end

function ItemSellContract:use(player)
	local veh = getPedOccupiedVehicle( player )
	if veh then
		if veh:getOwner() == player:getId() then
			if veh:isPermanent() then
				local time = getRealTime()
				local dataTable = { time.monthday, time.month, time.year}
				triggerClientEvent("vehicleStartSell", player,dataTable )
			else player:sendError(_("Geçersiz araç!", player))
			end
		else player:sendError(_("Bu senin aracın değil!", player))
		end
	else player:sendError(_("Bir araçta oturmalısın!", player))
	end
end

