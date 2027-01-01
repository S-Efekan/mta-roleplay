-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/HouseEditGUI.lua
-- *  PURPOSE:     House Admin Edit GUI class
-- *
-- ****************************************************************************
HouseEditGUI = inherit(GUIForm)
inherit(Singleton, HouseEditGUI)

addRemoteEvents{"getAdminHouseData"}

function HouseEditGUI:constructor(forSale)
	GUIWindow.updateGrid()			-- initialise the grid function to use a window
	self.m_Width = grid("x", 6) 	-- width of the window
	self.m_Height = grid("y", 4) 	-- height of the window
	local int = 3

	GUIForm.constructor(self, screenWidth/2-self.m_Width/2, screenHeight/2-self.m_Height/2, self.m_Width, self.m_Height, true)
	self.m_Window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, _"Ev menüsü (admin)", true, true, self)
	
	if localPlayer:getRank() >= ADMIN_RANK_PERMISSION["endHouseSale"] then
		self.m_FreeBtn = GUIGridButton:new(1, 1, 5, 1, _"Ev satışını bitir", self.m_Window):setBackgroundColor(Color.Red):setEnabled(forSale)
		self.m_FreeBtn.onLeftClick = function()
			QuestionBox:new(_"Ev satışını bitirmek istediğine emin misin?",
				function()
					triggerServerEvent("houseAdminEndSale", localPlayer)
					delete(self)
				end
			)
		end
	end

	if localPlayer:getRank() >= ADMIN_RANK_PERMISSION["editHouseInterior"] then
		self.m_InteriorChangeBtn = GUIGridButton:new(1, 2, 5, 1, _"İç mekânı değiştir", self.m_Window):setEnabled(localPlayer:hasAdminRightTo("freeHouse"))
		self.m_InteriorChangeBtn.onLeftClick = function()
			self:close()
			HouseGUI:getSingleton():hide()
			HouseInteriorChanger:new(self.m_CurrentInterior)
		end

		triggerServerEvent("houseAdminRequestData", root)
		addEventHandler("getAdminHouseData", root, bind(self.getHouseData, self))
	end

	if localPlayer:getRank() >= ADMIN_RANK_PERMISSION["freeHouse"] then
		self.m_FreeBtn = GUIGridButton:new(1, 3, 5, 1, _"Kamulaştır", self.m_Window):setBackgroundColor(Color.Red)
		self.m_FreeBtn.onLeftClick = function()
			QuestionBox:new(_"Evi gerçekten kamulaştırmak istiyor musun? Kira sözleşmeleri ve ev kasası silinir, sahibine ödeme yapılmaz!",
				function()
					triggerServerEvent("houseAdminFree", root, tonumber(selected))
				end
			)
		end
	end
end

function HouseEditGUI:getHouseData(interior)
	self.m_CurrentInterior = interior
	self.m_InteriorChangeBtn:setText(_("İç mekânı (%d) değiştir", interior))
end

HouseInteriorChanger = inherit(GUIForm)
inherit(Singleton, HouseInteriorChanger)

function HouseInteriorChanger:constructor(current)
	GUIForm.constructor(self, screenWidth/2-(screenWidth*0.2/2)+10, screenHeight-screenHeight*0.2, screenWidth*0.2, 100, false)
	self.m_Window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, _"Interior Changer", true, true, self)
	self.m_Window:deleteOnClose( true )

	self.m_Changer = GUIChanger:new(10, 50, self.m_Width/2-15, 30, self)
	self.m_Changer.onChange = function(text, index)
		self:setInterior(tonumber(text))
	end
	for interiorId, key in ipairs(HOUSE_INTERIOR_TABLE) do
		self.m_Changer:addItem(tostring(interiorId))
	end

	self.m_Save = GUIButton:new(self.m_Width/2+10, 50, self.m_Width/2-15, 30,  _"ayarla", self)
	self.m_Save.onLeftClick = function()
		local selected = self.m_Changer:getSelectedItem()
		if selected and tonumber(selected) and tonumber(selected) > 0 then
			triggerServerEvent("houseAdminChangeInterior", root, tonumber(selected))
		else
			ErrorBox:new("Internal Error! Wrong ID")
		end
	end

	self.m_OldPosition = {localPlayer:getInterior(), localPlayer:getDimension(), localPlayer:getPosition()}

	self.m_Changer:setSelectedItem(tostring(current))
	self:setInterior(current)
end

function HouseInteriorChanger:setInterior(id)
	local int, x, y, z = unpack(HOUSE_INTERIOR_TABLE[id])
	localPlayer:setInterior(int)
	localPlayer:setPosition(x, y, z)
end

function HouseInteriorChanger:virtual_destructor()
	local int, dim, pos = unpack(self.m_OldPosition)
	localPlayer:setInterior(int)
	localPlayer:setDimension(dim)
	localPlayer:setPosition(pos)

	HouseGUI:getSingleton():show()
	HouseEditGUI:getSingleton():show()
end
