-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/QuestionBox.lua
-- *  PURPOSE:     Question box class
-- *
-- ****************************************************************************
QuestionBox = inherit(GUIForm)
inherit(Singleton, QuestionBox)

function QuestionBox:constructor(text, yesCallback, noCallback, rangeElement, range)
	local font = VRPFont(25)
	local textH = math.max(44, textHeight(text, 448, getVRPFont(font), 1) + 8)
	GUIForm.constructor(self, screenWidth/2 - 240, screenHeight/2 - (textH + 112)/2, 480, textH + 112, true, false, rangeElement, range)

	self.m_Window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, _"Soru", true, false, self)
	GUILabel:new(16, 44, 448, textH, text, self.m_Window):setFont(font)
	self.m_YesButton = GUIButton:new(16, textH + 60, 218, 36, _"Evet", self.m_Window):setFont(VRPFont(27)):setBackgroundColor(Color.Green)
	self.m_NoButton = GUIButton:new(246, textH + 60, 218, 36, _"Hayır", self.m_Window):setFont(VRPFont(27)):setBackgroundColor(Color.Red)

	self.m_YesCallBack = yesCallback
	self.m_NoCallBack = noCallback

	self.m_YesButton.onLeftClick = function() if self.m_YesCallBack then self.m_YesCallBack() end delete(self) end
	self.m_NoButton.onLeftClick = function() if self.m_NoCallBack then self.m_NoCallBack() end delete(self) end
end

function QuestionBox:destructor()
	GUIForm.destructor(self)
end

addEvent("questionBox", true)
addEventHandler("questionBox", root,
	function(id, text, rangeElement, range)
		QuestionBox:new(text,
			function()
				triggerServerEvent("questionBoxAccept", root, id)
			end,
			function()
				triggerServerEvent("questionBoxDiscard", root, id)
			end,
			rangeElement,
			range
		)
	end
)

addEvent("questionBoxClose", true)
addEventHandler("questionBoxClose", root,
	function()
		delete(QuestionBox:getSingleton())
	end
)
