-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUI/GUIButton.lua
-- *  PURPOSE:     GUI button class
-- *
-- ****************************************************************************
GUIButton = inherit(GUIElement)
inherit(GUIFontContainer, GUIButton)

local GUI_BUTTON_BORDER_MARGIN = 5

function GUIButton:constructor(posX, posY, width, height, text, parent, lineColor, hoverColor)
	checkArgs("GUIButton:constructor", "number", "number", "number", "number", "string")

	GUIElement.constructor(self, posX, posY, width, height, parent)
	GUIFontContainer.constructor(self, text, 1, VRPFont(height*.8))

	self.m_NormalColor = Color.White

	self.m_HoverColor = hoverColor or Color.Black
	self.m_BackgroundNormalColor = Color.Accent
	self.m_BackgroundHoverColor = Color.White
	self.m_Color = self.m_NormalColor
	self.m_BackgroundColor = self.m_BackgroundNormalColor
	self.m_Enabled = true
	self.m_BarActivated = true
	self.m_Blood = true --halloween

	if EVENT_HALLOWEEN and math.random(1, 2) == 1 and core:get("Event", "HalloweenBlood", true) then
		self.m_BackgroundImage = ("files/images/Events/Halloween/ButtonSplatter%d.png"):format(math.random(1,4))
	end
	-- Create a dummy gui element for animation
	self.m_AnimatedBar = DxRectangle:new(0, 0, 0, 2, lineColor or Color.White, self) -- artık çizilmiyor, eski ekranlar rengini ayarlıyor
end

function GUIButton:setAlign(x, y)
	self.m_AlignX = x or "center"
	self.m_AlignY = y or "center"
	return self
end

function GUIButton:drawThis()
	dxSetBlendMode("modulate_add")

	-- Üstüne gelinen düğme beyaz olur. Rengi olan düğmede (Sat, Sil…) renk solda ince bir şerittir.
	local x, y, w, h, r = self.m_AbsoluteX, self.m_AbsoluteY, self.m_Width, self.m_Height, math.min(6, self.m_Height / 5)
	local sade, yazi = Color.ayni(self.m_BackgroundColor, Color.Accent), self.m_Color
	if self.m_BarActivated then
		local alfa = self.m_Alpha or 255
		local ustunde = self.m_Enabled and self.m_Ustunde
		local govde = Color.changeAlpha(ustunde and Color.Secili or self.m_AlternateColor or Color.Dugme, alfa)
		if ustunde then yazi = Color.changeAlpha(Color.SeciliYazi, alfa) end
		if sade or bitExtract(self.m_BackgroundColor, 24, 8) == 0 then
			dxKutu(x, y, w, h, govde, r)
		else
			dxKutu(x, y, 5, h, Color.changeAlpha(self.m_BackgroundColor, alfa), r, "sol")
			dxKutu(x + 5, y, w - 5, h, govde, r, "sag")
		end
	else
		dxKutu(x, y, w, h, sade and Color.changeAlpha(Color.Dugme, bitExtract(self.m_BackgroundColor, 24, 8)) or self.m_BackgroundColor, r)
	end

	if self.m_BackgroundImage then
		dxDrawImage(self.m_AbsoluteX, self.m_AbsoluteY, self.m_Width, self.m_Height, self.m_BackgroundImage)
	end

	dxDrawText(self:getText(), self.m_AbsoluteX, self.m_AbsoluteY, self.m_AbsoluteX + self.m_Width, self.m_AbsoluteY + self.m_Height, yazi, self:getFontSize(), self:getFont(), self.m_AlignX or "center", self.m_AlignY or "center", false, true)

	dxSetBlendMode("blend")
end

function GUIButton:performChecks(...)
	-- Only perform checks if enabled
	if self.m_Enabled then
		GUIElement.performChecks(self, ...)
	end
end

function GUIButton:onInternalHover(cx, cy)
	if self.m_Enabled then
		if not self.m_BarActivated then
			self.m_Color = self.m_HoverColor
			self.m_BackgroundColor = self.m_BackgroundHoverColor
			self:anyChange()
			return
		end

		self.m_Ustunde = true
		self:anyChange()
	end
end

function GUIButton:onInternalUnhover()
	if self.m_Enabled then
		if not self.m_BarActivated then
			self.m_Color = self.m_NormalColor
			self.m_BackgroundColor = self.m_BackgroundNormalColor
			self:anyChange()
			return
		end

	end
	self.m_Ustunde = false
	self:anyChange()
end

function GUIButton:setColor(color)
	self.m_NormalColor = color
	if not self:isHovered() then
		self.m_Color = color
	end
	self:anyChange()
	return self
end

function GUIButton:setAlpha(alpha)
	self.m_Alpha = alpha
	self.m_Color = bitReplace(self.m_Color, alpha, 24, 8)
	self.m_BackgroundColor = bitReplace(self.m_BackgroundColor, alpha, 24, 8)

	self:anyChange()
	return self
end


function GUIButton:setHoverColor(color)
	self.m_HoverColor = color
	self:anyChange()
	return self
end

function GUIButton:setBackgroundHoverColor(color)
	self.m_BackgroundHoverColor = color
	self:anyChange()
	return self
end

function GUIButton:setBackgroundColor(color)
	self.m_BackgroundColor = color
	self.m_BackgroundNormalColor = color
	self:anyChange()
	return self
end

function GUIButton:setAlternativeColor(color) 
	self.m_AlternateColor = color 
	self:anyChange()
	return self
end

function GUIButton:setBarEnabled(activate)
	self.m_BarActivated = activate
	self:anyChange()
	return self
end


function GUIButton:setEnabled(state, tabButton)
	if state == true then
		self:setAlpha(255)
		if tabButton then
			self:setColor(Color.White)
		end
	else
		if not tabButton then
			self:setBackgroundColor(self.m_BackgroundNormalColor)
			self:setAlpha(100)
		else
			self:setBackgroundColor(self.m_BackgroundNormalColor)
			self:setColor(Color.LightGrey)
		end
	end
	self.m_Enabled = state
	self:anyChange()
	return self
end

function GUIButton:isEnabled()
	return self.m_Enabled
end
