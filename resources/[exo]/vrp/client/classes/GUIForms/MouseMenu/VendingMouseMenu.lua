-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/MouseMenu/VendingMouseMenu.lua
-- *  PURPOSE:     Vending machine mouse menu class
-- *
-- ****************************************************************************
VendingMouseMenu = inherit(GUIMouseMenu)

function VendingMouseMenu:constructor(posX, posY, element)
	GUIMouseMenu.constructor(self, posX, posY, 300, 1) -- height doesn't matter as it will be set automatically

	local snackString = ""
	if element:getModel() == 1775 then
		self:addItem(_"Sprunk otomatı"):setTextColor(Color.Red)
		snackString = "İçecek al (20$)"
	elseif element:getModel() == 1776 then
		self:addItem(_"Şekerleme otomatı"):setTextColor(Color.Red)
		snackString = "Atıştırmalık al (20$)"
	elseif element:getModel() == 1209 then
		self:addItem(_"Gazoz otomatı"):setTextColor(Color.Red)
		snackString = "İçecek al (20$)"
	end

	self:addItem(_(snackString),
		function()
			if self:getElement() then
				triggerServerEvent("vendingBuySnack", self:getElement())
			end
		end
	)
	self:addItem(_"Soy",
		function()
			if self:getElement() then
				QuestionBox:new(_("Otomatı soymak istediğine emin misin? Bunun için 1 aranma seviyesi alırsın!"),
					function() 	triggerServerEvent("vendingRob", self:getElement()) end,
					nil,
					element
				)
			end
		end
	)
end
