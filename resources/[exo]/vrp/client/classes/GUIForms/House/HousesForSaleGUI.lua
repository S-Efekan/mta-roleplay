-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/HousesForSaleGUI.lua
-- *  PURPOSE:     HousesForSale GUI class
-- *
-- ****************************************************************************
HousesForSaleGUI = inherit(GUIForm)
inherit(Singleton, HousesForSaleGUI)

function HousesForSaleGUI:constructor(ped)
	GUIWindow.updateGrid()
	self.m_Width = grid("x", 25)
	self.m_Height = grid("y", 12)

	GUIForm.constructor(self, screenWidth/2-self.m_Width/2, screenHeight/2-self.m_Height/2, self.m_Width, self.m_Height, true, false, ped)
	self.m_Window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, _"Satılık evler", true, true, self)
	self.m_Grid = GUIGridGridList:new(1, 1, 24, 9, self.m_Window)
	self.m_Grid:addColumn(_"Ev no", 0.08)
	self.m_Grid:addColumn(_"Şimdiki sahibi", 0.27)	
	self.m_Grid:addColumn(_"Yer", 0.27)
	self.m_Grid:addColumn(_"Garaj", 0.10)
	self.m_Grid:addColumn(_"Taban fiyat", 0.13)
	self.m_Grid:addColumn(_"Satış fiyatı", 0.15)
	
	self.m_LocateButton = GUIGridButton:new(1, 11, 24, 1, _"Evin konumunu göster", self.m_Window)
	self.m_LocateButton.onLeftClick = bind(self.onLocateButtonClick, self)

	addRemoteEvents{"sendHousesForSale"}
	addEventHandler("sendHousesForSale", localPlayer, bind(self.recieveHouseData, self))

	triggerServerEvent("requestHousesForSale", localPlayer)
end

function HousesForSaleGUI:destructor()
	GUIForm.destructor(self)
end

function HousesForSaleGUI:recieveHouseData(houseTbl)
	for houseId, data in pairs(houseTbl) do
		local garageText = data["GarageCount"] > 0 and ("%sx"):format(data["GarageCount"]) or "Yok"
		local item = self.m_Grid:addItem("#"..houseId, data["OwnerName"], data["ZoneName"], _(garageText) , toMoneyString(data["HousePrice"]), toMoneyString(data["SalePrice"]))
		item.Id = houseId
		item.Position = data["Position"]
	end
end

function HousesForSaleGUI:onLocateButtonClick()
	if self.m_Grid:getSelectedItem() then
		local item = self.m_Grid:getSelectedItem()
		if item.Position then
			local blipPos = Vector2(item.Position.x, item.Position.y)
			ShortMessage:new("Evi haritada işaretlemek için tıkla.\n(Bir iç mekânda olmamalısın)", "Ev", false, -1, function()
				GPS:getSingleton():startNavigationTo(item.Position)
			end, false, blipPos, {{path = "Marker.png", pos = blipPos}})
		else
			ErrorBox:new(_"Hata: Evin konumu yok")
		end
	else
		WarningBox:new(_"Ev seçilmedi!")
	end
end
