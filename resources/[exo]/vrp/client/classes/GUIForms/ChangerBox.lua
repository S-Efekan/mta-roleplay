-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/ChangerBox.lua
-- *  PURPOSE:     Generic ChangerBox class
-- *
-- ****************************************************************************
ChangerBox = inherit(GUIForm)

function ChangerBox:constructor(title, text, items, callback)
	GUIForm.constructor(self, screenWidth/2 - 240, screenHeight/2 - 90, 480, 180)

	self.m_Window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, title, true, true, self)
	GUILabel:new(16, 42, 448, 28, text, self.m_Window):setFont(VRPFont(25))
	self.m_Changer = GUIChanger:new(16, 78, 448, 34, self.m_Window)
	local item
	self.m_itemTable = {}
	for index, v in pairs(items) do
		item = self.m_Changer:addItem(v)
		self.m_itemTable[v] = index
	end
	self.m_SubmitButton = GUIButton:new(16, 128, 218, 36, _"Bestätigen", self.m_Window):setFont(VRPFont(27)):setBackgroundColor(Color.Green):setBarEnabled(true)

	self.m_SubmitButton.onLeftClick = function()
		if callback then

			callback(self:getSelectedIndex())
		end
		delete(self)
	end
end

function ChangerBox:getSelectedIndex()
	local name = self.m_Changer:getIndex()
	return self.m_itemTable[name]
end
