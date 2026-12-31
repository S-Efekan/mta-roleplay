-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        TODO
-- *  PURPOSE:     TODO
-- *
-- ****************************************************************************
FisherStatisticsGUI = inherit(GUIForm)
inherit(Singleton, FisherStatisticsGUI)

addRemoteEvents{"openFisherStatisticsGUI"}

function FisherStatisticsGUI:constructor(Statistics)
	GUIForm.constructor(self, screenWidth/2-580/2, screenHeight/2-400/2, 580, 400)
	self.m_Window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, "Fischer Statistiken", true, true, self)

	GUILabel:new(10, 30, self.m_Width - 20, 30, "Ich update mich stündlich!", self.m_Window)

	self.m_Statistics = GUIGridList:new(10, 60, self.m_Width-20, self.m_Height-70, self.m_Window)
	self.m_Statistics:addColumn(_"Spieler", .6)
	self.m_Statistics:addColumn(_"Gefangene Fische", .4)

	for _, data in ipairs(Statistics) do
		self.m_Statistics:addItem(data.Name, data.FishCaught)
	end
end

addEventHandler("openFisherStatisticsGUI", root,
	function(...)
		FisherStatisticsGUI:new(...)
	end
)
----------------------------------------------------------------------------------------------------------------------
FishingInformationGUI = inherit(GUIForm)
inherit(Singleton, FishingInformationGUI)

function FishingInformationGUI:constructor()
	GUIForm.constructor(self, screenWidth/2-580/2, screenHeight/2-400/2, 580, 400)

	self.m_Window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, "Informationen zum Angeln", true, true, self)

	GUILabel:new(10, 35, self.m_Width - 20, 24,
		[[Hallo du!
		Wenn du möchtest erkläre ich dir in mehreren Schritten wie du Angeln kannst.

		1) Verhalten der Fische (1:30 Minuten)


		2) Fangen der Fische (1:30 Minuten)
		]]
		--3) Handeln mit Fische (todo)
		, self.m_Window)

	local cutscene1 = GUIButton:new(10, 140, 150, 25, "Anschauen!", self.m_Window):setBackgroundColor(Color.Red)
	local cutscene2 = GUIButton:new(10, 220, 150, 25, "Anschauen!", self.m_Window):setBackgroundColor(Color.Red)
	local cutscene3 = GUIButton:new(10, 300, 150, 25, "Anschauen!", self.m_Window):setBackgroundColor(Color.Red):hide()

	cutscene1.onLeftClick =
		function()
			self:delete()

			CutscenePlayer:getSingleton():playCutscene("FishingBehavior",
				function()
					fadeCamera(true)
					nextframe(setCameraTarget, localPlayer)
				end, 0)
		end

	cutscene2.onLeftClick =
		function()
			self:delete()
			CutscenePlayer:getSingleton():playCutscene("FishingCatch",
				function()
					fadeCamera(true)
					nextframe(setCameraTarget, localPlayer)
				end, 0)
		end

	cutscene3.onLeftClick =
		function()
			self:delete()
		end
end

----------------------------------------------------------------------------------------------------------------------
FishingPedGUI = inherit(GUIButtonMenu)
inherit(Singleton, FishingPedGUI)

function FishingPedGUI:constructor(name)
	GUIButtonMenu.constructor(self, name)
	self:addItem(_"Shop", Color.Accent,
		function()
			triggerServerEvent("shopOpenGUI", localPlayer, 80)
			self:delete()
		end
	)
	self:addItem(_"Preistabelle ansehen", Color.Accent,
		function()
			triggerServerEvent("clientRequestFishPricing", localPlayer)
			self:delete()
		end
	)
	self:addItem(_"Fische verkaufen", Color.Accent,
		function()
			triggerServerEvent("clientRequestFishTrading", localPlayer)
			self:delete()
		end
	)
	self:addItem(_"Statistiken", Color.Accent,
		function()
			triggerServerEvent("clientRequestFishStatistics", localPlayer)
			self:delete()
		end
	)
	self:addItem(_"Mehr informationen", Color.Accent,
		function()
			FishingInformationGUI:new()
			self:delete()
		end
	)
end

----------------------------------------------------------------------------------------------------------------------
FishingRodGUI = inherit(GUIForm)
inherit(Singleton, FishingRodGUI)

addRemoteEvents{"showFishingRodGUI"}

function FishingRodGUI:constructor(fishingRodName, equipments)
	GUIWindow.updateGrid()
	self.m_Width = grid("x", 8)
	self.m_Height = grid("y", 3)

	GUIForm.constructor(self, screenWidth/2-self.m_Width/2, screenHeight/2-self.m_Width/2, 300, 150)
	local window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, fishingRodName, true, true, self)
	local infoLabel = GUIGridLabel:new(1, 3, 8, 1, "", window):setFont(VRPFont(22)):setFontSize(1):setAlign("center", "center")

	for i, equipment in ipairs(equipments) do
		local slot = GUIGridRectangle:new((i-1)*2+1, 1, 2, 2, Inventory.Color.ItemBackground, window)

		if equipment then
			local itemIcon = Inventory:getSingleton():getItemData()[equipment].Icon
			local itemAmount = Inventory:getSingleton():getItemAmount(equipment)
			local amountText = itemAmount > 1 and itemAmount or ""
			local textWidth = VRPTextWidth(amountText, 22) + 10

			GUIImage:new(5, 5, slot.m_Width - 10, slot.m_Height - 10, "files/images/Inventory/items/" .. itemIcon, slot)

			if itemAmount > 1 then
				GUIRectangle:new(slot.m_Width - textWidth, slot.m_Height-15, textWidth, 15, Color.Background, slot)
				GUILabel:new(0, slot.m_Height - 15, slot.m_Width - 5, 15, amountText, slot):setAlign("right", "center"):setFont(VRPFont(22)):setFontSize(1):setColor(Color.Orange)
			end

			slot.onHover =
				function()
					slot:setColor(Inventory.Color.ItemBackgroundHover)
					infoLabel:setText(equipment)
				end

			slot.onUnhover =
				function()
					slot:setColor(Inventory.Color.ItemBackground)
					infoLabel:setText("")
				end

			slot.onLeftClick =
				function()
					triggerServerEvent("clientRemoveFishingRodEquipment", localPlayer, fishingRodName, equipment)
					self:delete()
				end
		end
	end


end

addEventHandler("showFishingRodGUI", root,
	function(...)
		if not FishingRodGUI:isInstantiated() then
			FishingRodGUI:new(...)
		end
	end
)

----------------------------------------------------------------------------------------------------------------------
EquipmentSelectionGUI = inherit(GUIForm)
inherit(Singleton, EquipmentSelectionGUI)

addRemoteEvents{"showEquipmentSelectionGUI"}

function EquipmentSelectionGUI:constructor(fishingRods, equipmentName, equipmentAmount)
	GUIWindow.updateGrid()
	self.m_Width = grid("x", 10)
	self.m_Height = grid("y", 2 + #fishingRods)

	GUIForm.constructor(self, screenWidth/2-self.m_Width/2, screenHeight/2-self.m_Height/2, self.m_Width, self.m_Height)
	local window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, _("%s (%s)", equipmentName, equipmentAmount), true, true, self)
	self.m_Combobox = GUIGridCombobox:new(1, 1, 6, 1, "Angelrute auswählen", window)

	for _, fishingRod in pairs(fishingRods) do
		local item = self.m_Combobox:addItem(fishingRod)
		item.fishingRodName = fishingRod
	end

	local button = GUIGridButton:new(7, 1, 3, 1, "Hinzufügen", window)
	button.onLeftClick =
		function()
			if not self.m_Combobox:getSelectedItem() then return end
			local selectedFishingRod = self.m_Combobox:getSelectedItem().fishingRodName
			if selectedFishingRod then
				triggerServerEvent("clientAddFishingRodEquipment", localPlayer, selectedFishingRod, equipmentName)
				self:delete()
			end
		end
end

addEventHandler("showEquipmentSelectionGUI", root,
	function(...)
		if not EquipmentSelectionGUI:isInstantiated() then
			EquipmentSelectionGUI:new(...)
		end
	end
)

----------------------------------------------------------------------------------------------------------------------
FishEncyclopedia = inherit(GUIForm)
inherit(Singleton, FishEncyclopedia)

addRemoteEvents{"receiveCaughtFishSpecies"}

function FishEncyclopedia:constructor(fishList, fishSpecies)
	GUIWindow.updateGrid()
	self.m_Width = grid("x", 19)
	self.m_Height = grid("y", 19)

	GUIForm.constructor(self, screenWidth/2-self.m_Width/2, screenHeight/2-self.m_Height/2, self.m_Width, self.m_Height)
	local window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, "Fischlexikon", true, true, self)

	local row = 0
	for i, fish in ipairs(fishList) do
		local i = i - 9*row

		local path = ("files/images/Fishing/Fish/%s.png"):format(fish.Id)
		path = fileExists(path) and path or false
		local background = GUIGridRectangle:new(1 + 2*(i-1), row*2 + 1, 2, 2, fishSpecies[fish.Id] and tocolor(229, 218, 185) or Color.LightGrey, window)
		GUIImage:new(5, 5, background.m_Width - 5, background.m_Height - 5, path or "files/images/Fishing/Fish.png", background):setColor(path and (fishSpecies[fish.Id] and Color.White or Color.Black) or Color.Clear)

		if fishSpecies[fish.Id] then
			background.onLeftClick =
			function()
				self:hide()
				FishSpeciesGUI:new(fish, fishSpecies[fish.Id])
			end

			GUIRectangle:new(0, background.m_Height - 15, background.m_Width, 15, Color.Background, background)
			GUILabel:new(0, background.m_Height - 15, background.m_Width, 15, fish.Name_DE:len() > 8 and ("%s.."):format(fish.Name_DE:sub(0, 8)) or fish.Name_DE, background):setAlign("center", "center"):setFontSize(1):setFont(VRPFont(20)):setTooltip(fish.Name_DE, "bottom")
		end

		if i%9 == 0 then row = row + 1 end
	end
end

addEventHandler("receiveCaughtFishSpecies", root,
	function(...)
		if FishEncyclopedia:isInstantiated() then
			delete(FishEncyclopedia:getSingleton())
		end

		FishEncyclopedia:new(...)
	end
)

----------------------------------------------------------------------------------------------------------------------
FishSpeciesGUI = inherit(GUIForm)
inherit(Singleton, FishSpeciesGUI)

function FishSpeciesGUI:constructor(fish, speciesData)
	GUIWindow.updateGrid()
	self.m_Width = grid("x", 12)
	self.m_Height = grid("y", 6)

	GUIForm.constructor(self, screenWidth/2-self.m_Width/2, screenHeight/2-self.m_Height/2, self.m_Width, self.m_Height)
	local window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, fish.Name_DE, true, true, self)

	window:addBackButton(
		function()
			delete(self)
			FishEncyclopedia:getSingleton():show()
		end
	)

	local path = ("files/images/Fishing/Fish/%s.png"):format(fish.Id)
	path = fileExists(path) and path or false

	local fishImage = GUIGridRectangle:new(8, 1, 4, 5, Color.White, window)
	GUIRectangle:new(10, 10, fishImage.m_Width - 20, fishImage.m_Width - 20, tocolor(229, 218, 185), fishImage)
	GUIImage:new(15, 15, fishImage.m_Width - 30, fishImage.m_Width - 30, path or "files/images/Fishing/Fish.png", fishImage):setColor(path and Color.White or Color.Clear)
	GUILabel:new(10, fishImage.m_Width, fishImage.m_Width, fishImage.m_Height - fishImage.m_Width, speciesData[3] and getOpticalTimestamp(speciesData[3]) or "-", fishImage):setAlignY("center"):setFont(VRPFont(40, Fonts.JennaSue), 1):setColor(Color.Black)

	local caughtCount = speciesData[1]
	local recordCaughtSize = speciesData[2] and ("%s cm"):format(speciesData[2]) or "-"

	GUIGridLabel:new(1, 1, 6, 1, "Statistiken", window):setAlign("left", "top"):setFont(VRPFont(grid(1), false, true))
	GUIGridLabel:new(1, 2, 5, 1, "Fischname:\nAnzahl gefangen:\nRekord Größe:", window):setAlign("left", "top")
	GUIGridLabel:new(5, 2, 5, 1, ("%s\n"):rep(3):format(fish.Name_DE, caughtCount, recordCaughtSize), window):setAlign("left", "top")

	--local infoLabel, count = self:getInfos(caughtCount)
	--GUIGridLabel:new(1, 1, 6, 1, "Über den Fisch", window):setAlign("left", "top"):setFont(VRPFont(grid(1), false, true))
end

local informations = {
	{minCaughtCount = 2, text = "Orte"},
	{minCaughtCount = 10, text = "Wetter:"},
	{minCaughtCount = 15, text = "Jahreszeit:"},
	{minCaughtCount = 20, text = "Uhrzeit:"},
}
function FishSpeciesGUI:getInfos(caughtCount)
	local infos = {}

	for _, infoData in pairs(informations) do
		if caughtCount >= infoData.minCaughtCount then
			table.insert(infos, infoData.text)
		end
	end

	return table.concat(infos, "\n"), #infos
end
