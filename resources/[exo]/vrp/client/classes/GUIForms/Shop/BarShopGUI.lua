-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/BarShopGUI.lua
-- *  PURPOSE:     Item shop GUI class
-- *
-- ****************************************************************************
BarShopGUI = inherit(GUIButtonMenu)
inherit(Singleton, BarShopGUI)

addRemoteEvents{"showBarGUI"}
function BarShopGUI:constructor(shopId, shopName, stripperPrice, stripperCount, isOwner, timeLeft, rangeElement)
	GUIButtonMenu.constructor(self, shopName, false, false, false, false, rangeElement)

	self:addItem(_("Dükkânı aç"), Color.Accent, function()
		if ItemShopGUI:isInstantiated() then delete(ItemShopGUI:getSingleton()) end
			delete(self)
			local callback = function(shop, itemName, amount)
				triggerServerEvent("barBuyDrink", root, shop, itemName, amount)
			end
			ItemShopGUI:new(callback, shopName, rangeElement)
			triggerServerEvent("barRequestShopItems", localPlayer, shopId)
	end)
	self:addItem(_("Dansçı tut"), Color.Accent, function()
		delete(self)
		local price
		
		if timeLeft then
			InfoBox:new(_("Dansçıların %s dakikalık ücreti daha ödenmiş.", math.round(timeLeft / 1000 / 60, 1)))
		end

		if isOwner then
			price = stripperPrice / 2
			InfoBox:new(_"Barın sahibi olan firmada olduğun için yalnızca dansçıların payını ödersin.")
		else
			price = stripperPrice
		end

		InputBox:new(_("Dansçı tut"), _("Dansçıları (%d dansçı) kaç dakikalığına tutmak istiyorsun (dakikası %d$)", stripperCount, price * stripperCount), 
		function(minutes)
			if #minutes == 0 then return ErrorBox:new(_"Bir sayı gir.") end

			triggerServerEvent("barRentStrippers", localPlayer, shopId, tonumber(minutes))
		end, true)
	end)
end

addEventHandler("showBarGUI", root,
	function(shopId, name, price, count, isOwner, timeLeft, ped)
		BarShopGUI:new(shopId, name, price, count, isOwner, timeLeft, ped)
	end
)