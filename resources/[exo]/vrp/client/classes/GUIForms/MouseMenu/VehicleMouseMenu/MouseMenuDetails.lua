-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/MouseMenu/VehicleMouseMenu/VehicleMouseMenuDetails.lua
-- *  PURPOSE:     Player mouse menu - faction class
-- *
-- ****************************************************************************
VehicleMouseMenuDetails = inherit(GUIMouseMenu)

function VehicleMouseMenuDetails:constructor(posX, posY, element)
	GUIMouseMenu.constructor(self, posX, posY, 300, 1) -- height doesn't matter as it will be set automatically
	self:addItem(_"<<< Geri",
		function()
			if self:getElement() then
				delete(self)
				ClickHandler:getSingleton():addMouseMenu(VehicleMouseMenu:new(posX, posY, element), element)
			end
		end
	)
	self:addItem(_"Modifiyeleri göster",
		function()
			if self:getElement() then
				triggerServerEvent("vehicleGetTuningList", self:getElement())
			end
		end
	):setIcon(FontAwesomeSymbols.Search)

	--[[self:addItem(_"Fahrzeug-Performance",
		function()
			if self:getElement() then
				if VehiclePerformanceGUI.Map[self:getElement()]  then
					VehiclePerformanceGUI.Map[self:getElement()]:delete()
				end
				VehiclePerformanceGUI.Map[self:getElement()] = VehiclePerformanceGUI:new(self:getElement(), false)
			end
		end
	):setIcon(FontAwesomeSymbols.Search)]]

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

	self:addItem(_("Şasi no: %s", element:getData("ID") or -1)):setTextColor(Color.White)
	self:addItem(_("Kategori: %s", element:getCategoryName())):setTextColor(Color.White)
	self:addItem(_("Vergi: %s $ / maaş günü", element:getTax())):setTextColor(Color.White)
	self:addItem(_("Yakıt türü: %s", FUEL_NAME[element:getFuelType()])):setTextColor(Color.White)
	self:addItem(_("Depo hacmi: %s litre", element:getFuelTankSize())):setTextColor(Color.White)
	self:addItem(_("Azami hız (üretici): %s km/s", element:getMaxVelocityShopInfo())):setTextColor(Color.White)
	if DEBUG then
		self:addItem(_("Yakıt: %s  litre (%s%%)",element:getFuel()/100*element:getFuelTankSize(), element:getFuel())):setTextColor(Color.White)
		self:addItem(_("Tüketim çarpanı: %s",element:getFuelConsumptionMultiplicator())):setTextColor(Color.White)
	end
	
	self:adjustWidth()
end
