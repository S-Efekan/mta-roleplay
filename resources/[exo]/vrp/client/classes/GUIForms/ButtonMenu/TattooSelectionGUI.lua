-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/TattooSelectionGUI.lua
-- *  PURPOSE:     TattooSelectionGUI
-- *
-- ****************************************************************************
TattooSelectionGUI = inherit(GUIButtonMenu)

TattooSelectionGUI.Values = {
	[4] = "Sol üst kol",
	[5] = "Sol ön kol",
	[6] = "Sağ üst kol",
	[7] = "Sağ ön kol",
	[8] = "Sırt",
	[9] = "Sol göğüs",
	[10] = "Sağ göğüs",
	[11] = "Karın",
	[12] = "Bel"
}

inherit(Singleton, TattooSelectionGUI)

addRemoteEvents{"showTattooSelectionGUI"}

function TattooSelectionGUI:constructor(shopId)
	GUIButtonMenu.constructor(self, _("Dövme seçimi"), 300, 450, false, false, localPlayer.position)

	self.m_ShopId = shopId

	self:addItems()

	-- Events
	--addEventHandler("updateTattooSelectionGUI", root, bind(self.Event_updateTattooSelectionGUI, self))
	addEventHandler("shopCloseManageGUI", root, bind(self.Event_close, self))
end

function TattooSelectionGUI:addItems()
	for id, name in pairs(TattooSelectionGUI.Values) do
		self:addItem(name, Color.Accent, bind(self.itemCallback, self, id))
	end
end

function TattooSelectionGUI:itemCallback(type)
	triggerServerEvent("shopOnTattooSelection", root, self.m_ShopId, type)
	delete(self)
end

function TattooSelectionGUI:Event_close()
	if self.m_StreamGUI then
		delete(self.m_StreamGUI)
	end
	delete(self)
end

addEventHandler("showTattooSelectionGUI", root,
		function(shopId)
			if TattooSelectionGUI:isInstantiated() then
				delete(TattooSelectionGUI:getSingleton())
			end
			TattooSelectionGUI:new(shopId)
		end
	)
