-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/MouseMenu/VehicleMouseMenu/VehicleMouseMenuAdmin.lua
-- *  PURPOSE:     Player mouse menu - faction class
-- *
-- ****************************************************************************
VehicleMouseMenuAdmin = inherit(GUIMouseMenu)

function VehicleMouseMenuAdmin:constructor(posX, posY, element)
	GUIMouseMenu.constructor(self, posX, posY, 300, 1) -- height doesn't matter as it will be set automatically
	local owner = getElementData(element, "OwnerName")
	if owner then
		self:addItem(_("Sahibi: %s (Admin)", owner)):setTextColor(Color.Red)
	end

	self:addItem(_"<<< Geri",
		function()
			if self:getElement() then
				delete(self)
				ClickHandler:getSingleton():addMouseMenu(VehicleMouseMenu:new(posX, posY, element), element)
			end
		end
	)
	if getElementData(element, "OwnerType") ~= "faction" and getElementData(element, "OwnerType") ~= "company" then
		self:addItem(_"Yenile / park et >>>",
			function()
				if self:getElement() then
					delete(self)
					ClickHandler:getSingleton():addMouseMenu(VehicleMouseMenuRespawn:new(posX, posY, element), element)
				end
			end
		)
	else
		if localPlayer:getRank() >= ADMIN_RANK_PERMISSION["respawnVehicle"] then
			self:addItem(_"Yenile",
				function()
					if self:getElement() then
						triggerServerEvent("vehicleRespawn", self:getElement())
					end
				end
			)
		end
		if localPlayer:getRank() >= ADMIN_RANK_PERMISSION["parkVehicle"] then
			self:addItem(_"Park et",
				function()
					if self:getElement() then
						triggerServerEvent("vehiclePark", self:getElement())
					end
				end
			)
		end
	end

	--[[if localPlayer:getRank() >= ADMIN_RANK_PERMISSION["editVehicleHandling"] then
		self:addItem(_"Handling",
			function()
				if self:getElement() then
					if VehiclePerformanceGUI.Map[self:getElement()]  then
						VehiclePerformanceGUI.Map[self:getElement()]:delete()
					end
					VehiclePerformanceGUI.Map[self:getElement()] = VehiclePerformanceGUI:new(self:getElement(), true)
				end
			end
		)
	end]]

	if localPlayer:getRank() >= ADMIN_RANK_PERMISSION["repairVehicle"] then
		self:addItem(_"Tamir et",
			function()
				if self:getElement() then
					triggerServerEvent("vehicleRepair", self:getElement())
				end
			end
		)
	end

	if localPlayer:getRank() >= ADMIN_RANK_PERMISSION["despawnVehicle"] then
		self:addItem(_"Kaldır",
			function()
				if not self:getElement() then return end
				InputBox:new(_"Aracı kaldır", _"Aracı hangi nedenle kaldırmak istiyorsun?",
					function(reason)
						if self:getElement() then
							triggerServerEvent("adminVehicleDespawn", self:getElement(), reason)
						end
					end
				)
			end
		)
	end

	if localPlayer:getRank() >= ADMIN_RANK_PERMISSION["looseVehicleHandbrake"] then
		self:addItem(_"El frenini indir",
			function()
				if self:getElement() then
					triggerServerEvent("vehicleToggleHandbrake", self:getElement())
				end
			end
		)
	end

	if localPlayer:getRank() >= ADMIN_RANK_PERMISSION["endVehicleSale"] then
		if getElementData(element, "forSale") then
			self:addItem(_"Satışı bitir",
				function()
					if not self:getElement() then return end
					InputBox:new(_"Satışı bitir", _"Satışı hangi nedenle bitirmek istiyorsun?",
						function(reason)
							if self:getElement() then
								triggerServerEvent("adminStopVehicleForSale", self:getElement(), reason)
							end
						end
					)
				end
			)
		end
	end
	
	if localPlayer:getRank() >= ADMIN_RANK_PERMISSION["endVehicleSale"] then
		if getElementData(element, "forRent") then
			self:addItem(_"Kiralamayı bitir",
				function()
					if not self:getElement() then return end
					InputBox:new(_"Kiralamayı bitir", _"Kiralamayı hangi nedenle bitirmek istiyorsun?",
						function(reason)
							if self:getElement() then
								triggerServerEvent("adminStopVehicleForRent", self:getElement(), reason)
							end
						end
					)
				end
			)
		end
	end

	if localPlayer:getRank() >= ADMIN_RANK_PERMISSION["editVehicleGeneral"] then
		self:addItem(_"Düzenle",
			function()
				if not self:getElement() then return end
				AdminVehicleEditGUI:new(self:getElement())
			end
		)
	end

	if localPlayer:getRank() >= ADMIN_RANK_PERMISSION["deleteVehicle"] then
		self:addItem(_"Sil",
			function()
				if not self:getElement() then return end
				InputBox:new(_"Aracı sil", _"Aracı hangi nedenle silmek istiyorsun?",
					function(reason)
						if self:getElement() then
							triggerServerEvent("vehicleDelete", self:getElement(), reason)
						end
					end
				)
			end
		)
	end

	self:adjustWidth()
end
