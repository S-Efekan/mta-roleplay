-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/TourGUI.lua
-- *  PURPOSE:     ServerTour Client
-- *
-- ****************************************************************************
TourGUI = inherit(GUIForm)
inherit(Singleton, TourGUI)

function TourGUI:constructor(title, description)
	local en, satir = 480, 22
	local yazi = getVRPFont(VRPFont(satir))
	local metin = math.max(1, math.ceil(dxGetTextWidth(tostring(description or ""), 1, yazi) / (en - 60))) * satir
	GUIForm.constructor(self, screenWidth/2 - en/2, 20, en, 88 + metin, false)
	GUIRectangle:new(0, 0, self.m_Width, self.m_Height, tocolor(22, 25, 28, 235), self)
	GUILabel:new(20, 12, en - 40, 30, title, self):setColor(tocolor(243, 243, 240))
	GUILabel:new(20, 46, en - 40, metin + satir, description, self):setFont(VRPFont(satir)):setFontSize(1):setMultiline(true):setColor(tocolor(200, 204, 208))
	GUILabel:new(20, self.m_Height - 28, en - 40, 20, "F6  adımı geç ya da turu bitir", self):setFont(VRPFont(20)):setFontSize(1):setColor(tocolor(164, 170, 176))
	self:setVisible(false)
	GUIForm.fadeIn(self, 750)
end
