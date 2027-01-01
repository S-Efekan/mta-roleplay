-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/GroupGUI.lua
-- *  PURPOSE:     Group GUI class
-- *
-- ****************************************************************************
GroupGUI = inherit(GUIForm)
inherit(Singleton, GroupGUI)
addRemoteEvents{"groupRetrieveInfo", "groupRetriveBusinessInfo"}

function GroupGUI:constructor()
	GUIForm.constructor(self, screenWidth/2-312.5, screenHeight/2-230, 625, 460)

	self.m_TabPanel = GUITabPanel:new(0, 0, self.m_Width, self.m_Height, self)
	self.m_CloseButton = GUIButton:new(self.m_Width-30, 0, 30, 30, FontAwesomeSymbols.Close, self):setFont(FontAwesome(20)):setBarEnabled(false):setBackgroundColor(Color.Clear):setBackgroundHoverColor(Color.Red):setHoverColor(Color.White):setFontSize(1)
	self.m_CloseButton.onLeftClick = function() self:close() end

	self.m_BackButton = GUIButton:new(self.m_Width-60, 0, 30, 30, FontAwesomeSymbols.Left, self):setFont(FontAwesome(20)):setBarEnabled(false):setBackgroundColor(Color.Clear):setBackgroundHoverColor(Color.Accent):setHoverColor(Color.White):setFontSize(1)
	self.m_BackButton.onLeftClick = function() self:close() SelfGUI:getSingleton():show() Cursor:show() end

	-- Tab: Groups
	local tabGroups = self.m_TabPanel:addTab(_"Allgemein")
	self.m_TabGroups = tabGroups
	self.m_TypeLabel = GUILabel:new(self.m_Width*0.02, self.m_Height*0.02, self.m_Width*0.25, self.m_Height*0.06, _"Firma / çete:", tabGroups)
	self.m_GroupsNameLabel = GUILabel:new(self.m_Width*0.3, self.m_Height*0.02, self.m_Width*0.4, self.m_Height*0.06, "", tabGroups)
	self.m_GroupsNameChangeLabel = GUILabel:new(self.m_Width*0.3, self.m_Height*0.02, self.m_Width*0.1, self.m_Height*0.06, _"(değiştir)", tabGroups):setColor(Color.Accent)
	self.m_GroupsNameChangeLabel.onLeftClick = function()
		InputBox:new(_"Adı değiştir", _("Firman / çeten için yeni bir ad gir! Bunun ücreti %d$!", GROUP_RENAME_COSTS), function (name) triggerServerEvent("groupChangeName", root, name) end)
		WarningBox:new(_"Dikkat: Ad yalnızca 30 günde bir değiştirilebilir!")
	end
	self.m_GroupsNameChangeLabel.onHover = function () self.m_GroupsNameChangeLabel:setColor(Color.White) end
	self.m_GroupsNameChangeLabel.onUnhover = function () self.m_GroupsNameChangeLabel:setColor(Color.Accent) end
	self.m_GroupsNameChangeLabel:setVisible(false)

	GUILabel:new(self.m_Width*0.02, self.m_Height*0.1, self.m_Width*0.25, self.m_Height*0.06, _"Rütben:", tabGroups)
	self.m_GroupsRankLabel = GUILabel:new(self.m_Width*0.3, self.m_Height*0.1, self.m_Width*0.4, self.m_Height*0.06, "", tabGroups)
	self.m_GroupQuitButton = GUIButton:new(self.m_Width*0.65, self.m_Height*0.02, self.m_Width*0.3, self.m_Height*0.07, _"Çık", tabGroups):setBackgroundColor(Color.Red):setBarEnabled(true)
	self.m_GroupDeleteButton = GUIButton:new(self.m_Width*0.65, self.m_Height*0.1, self.m_Width*0.3, self.m_Height*0.07, _"Sil", tabGroups):setBackgroundColor(Color.Red):setBarEnabled(true)
	self.m_GroupDeleteButton:setVisible(false)
	self.m_GroupLogsButton = GUIButton:new(self.m_Width*0.65, self.m_Height*0.2, self.m_Width*0.3, self.m_Height*0.07, _"Grup kayıtları", tabGroups):setBarEnabled(true)

	GUILabel:new(self.m_Width*0.02, self.m_Height*0.23, self.m_Width*0.25, self.m_Height*0.1, _"Kasa:", tabGroups)
	GUILabel:new(self.m_Width*0.02, self.m_Height*0.33, self.m_Width*0.25, self.m_Height*0.06, _"İçerik:", tabGroups)
	self.m_GroupMoneyLabel = GUILabel:new(self.m_Width*0.3, self.m_Height*0.33, self.m_Width*0.25, self.m_Height*0.06, "", tabGroups)

	GUILabel:new(self.m_Width*0.02, self.m_Height*0.43, self.m_Width*0.25, self.m_Height*0.06, _"Payday:", tabGroups)
	self.m_GroupPayDayLabel = GUILabel:new(self.m_Width*0.3, self.m_Height*0.43, self.m_Width*0.25, self.m_Height*0.06, "", tabGroups)

	self.m_ActionLabel = GUILabel:new(self.m_Width*0.02, self.m_Height*0.5, self.m_Width*0.25, self.m_Height*0.1, _"Eylem:", tabGroups)
	self.m_HousRobLabel = GUILabel:new(self.m_Width*0.02, self.m_Height*0.6, self.m_Width*0.25, self.m_Height*0.06, _"Ev soygunu durumu:", tabGroups)
	self.m_GroupNextHouseRobLabel = GUILabel:new(self.m_Width*0.3, self.m_Height*0.6, self.m_Width*0.7, self.m_Height*0.06, "", tabGroups)
	self.m_ShopRobLabel = GUILabel:new(self.m_Width*0.02, self.m_Height*0.7, self.m_Width*0.25, self.m_Height*0.06, _"Dükkân soygunu durumu:", tabGroups)
	self.m_GroupNextShopRobLabel = GUILabel:new(self.m_Width*0.3, self.m_Height*0.7, self.m_Width*0.7, self.m_Height*0.06, "", tabGroups)
	self.m_ShopVehicleRobLabel = GUILabel:new(self.m_Width*0.02, self.m_Height*0.8, self.m_Width*0.25, self.m_Height*0.06, _"Galeri aracı soygunu durumu:", tabGroups)
	self.m_GroupNextShopVehicleRobLabel = GUILabel:new(self.m_Width*0.3, self.m_Height*0.8, self.m_Width*0.7, self.m_Height*0.06, "", tabGroups)

	local tabMitglieder = self.m_TabPanel:addTab(_"Üyeler")
	self.m_tabMitglieder = tabMitglieder

	
	self.m_GroupPlayersGrid = GUIGridList:new(self.m_Width*0.02, self.m_Height*0.05, self.m_Width*0.6, self.m_Height*0.8, tabMitglieder)
	self.m_GroupPlayersGrid:addColumn(_"", 0.06)
	self.m_GroupPlayersGrid:addColumn(_"Spieler", 0.44)
	self.m_GroupPlayersGrid:addColumn(_"Rütbe", 0.18)
	self.m_GroupPlayersGrid:addColumn(_"Etkinlik", 0.27)
	self.m_GroupPlayersGrid:setSortable{"Spieler", "Rütbe", "Etkinlik"}
	self.m_GroupPlayersGrid:setSortColumn(_"Rütbe", "down")

	self.m_GroupAddPlayerButton = GUIButton:new(self.m_Width*0.64, self.m_Height*0.05, self.m_Width*0.3, self.m_Height*0.07, _"Oyuncu ekle", tabMitglieder):setBackgroundColor(Color.Green):setBarEnabled(true)
	self.m_GroupRemovePlayerButton = GUIButton:new(self.m_Width*0.64, self.m_Height*0.15, self.m_Width*0.3, self.m_Height*0.07, _"Oyuncuyu çıkar", tabMitglieder):setBackgroundColor(Color.Red):setBarEnabled(true)
	self.m_GroupRankUpButton = GUIButton:new(self.m_Width*0.64, self.m_Height*0.25, self.m_Width*0.3, self.m_Height*0.07, _"Rütbe yükselt", tabMitglieder):setBarEnabled(true)
	self.m_GroupRankDownButton = GUIButton:new(self.m_Width*0.64, self.m_Height*0.35, self.m_Width*0.3, self.m_Height*0.07, _"Rütbe düşür", tabMitglieder):setBarEnabled(true)
	self.m_GroupToggleLoanButton = GUIButton:new(self.m_Width*0.64, self.m_Height*0.45, self.m_Width*0.3, self.m_Height*0.07, _"Maaşı kapat", tabMitglieder):setBarEnabled(true)
	self.m_GroupPlayerPermissionsButton = GUIButton:new(self.m_Width*0.64, self.m_Height*0.75, self.m_Width*0.3, self.m_Height*0.07, _"İzinleri düzenle", tabMitglieder):setBarEnabled(true)
	self.m_GroupAddPlayerButton:setEnabled(false)
	self.m_GroupRemovePlayerButton:setEnabled(false)
	self.m_GroupRankUpButton:setEnabled(false)
	self.m_GroupRankDownButton:setEnabled(false)
	self.m_GroupToggleLoanButton:setEnabled(false)
	self.m_GroupPlayerPermissionsButton:setEnabled(false)

	self.m_TabPanel.onTabChanged = bind(self.TabPanel_TabChanged, self)
	self.m_GroupQuitButton.onLeftClick = bind(self.GroupQuitButton_Click, self)
	self.m_GroupDeleteButton.onLeftClick = bind(self.GroupDeleteButton_Click, self)
	self.m_GroupAddPlayerButton.onLeftClick = bind(self.GroupAddPlayerButton_Click, self)
	self.m_GroupRemovePlayerButton.onLeftClick = bind(self.GroupRemovePlayerButton_Click, self)
	self.m_GroupRankUpButton.onLeftClick = bind(self.GroupRankUpButton_Click, self)
	self.m_GroupRankDownButton.onLeftClick = bind(self.GroupRankDownButton_Click, self)
	self.m_GroupToggleLoanButton.onLeftClick = bind(self.GroupToggleLoanButton_Click, self)
	self.m_GroupLogsButton.onLeftClick = bind(self.ShowLogs, self)
	self.m_GroupPlayerPermissionsButton.onLeftClick = bind(self.groupPlayerPermissionsButton_Click, self)

	local tabVehicles = self.m_TabPanel:addTab(_"Fahrzeuge")
	self.m_TabVehicles = tabVehicles
	GUILabel:new(self.m_Width*0.02, self.m_Height*0.02, self.m_Width*0.25, self.m_Height*0.06, _"Araçlar:", tabVehicles)
	self.m_VehiclesGrid = GUIGridList:new(self.m_Width*0.02, self.m_Height*0.09, self.m_Width*0.65, self.m_Height*0.4, tabVehicles)
	self.m_VehiclesGrid:addColumn(_"Name", 0.3)
	self.m_VehiclesGrid:addColumn(_"Konum", 0.5)
	self.m_VehiclesGrid:addColumn(_"Vergi", 0.2)

	GUILabel:new(self.m_Width*0.695, self.m_Height*0.09, self.m_Width*0.28, self.m_Height*0.06, _"Seçenekler:", tabVehicles):setColor(Color.Accent)
	self.m_VehicleLocateButton = GUIButton:new(self.m_Width*0.695, self.m_Height*0.16, self.m_Width*0.28, self.m_Height*0.07, _"Konumunu bul", tabVehicles):setBarEnabled(true)
	self.m_VehicleRespawnButton = GUIButton:new(self.m_Width*0.695, self.m_Height*0.25, self.m_Width*0.17, self.m_Height*0.07, _"Respawn", tabVehicles):setBackgroundColor(Color.Orange):setBarEnabled(true)
	self.m_VehicleLocateButton.onLeftClick = bind(self.VehicleLocateButton_Click, self)
	self.m_VehicleRespawnButton.onLeftClick = bind(self.VehicleRespawnButton_Click, self)
	self.m_VehicleRespawnAllToggle = GUICheckbox:new(self.m_Width*0.875, self.m_Height*0.26, self.m_Width*0.10, self.m_Height*0.05, "hepsi", tabVehicles):setFont(VRPFont(25)):setFontSize(1)
	self.m_VehicleRemoveFromGroup = GUIButton:new(self.m_Width*0.695, self.m_Height*0.34, self.m_Width*0.28, self.m_Height*0.14, _"Aracı özel mülke al", tabVehicles):setBarEnabled(true)
	self.m_VehicleRemoveFromGroup:setFont(VRPFont(25)):setFontSize(1)
	self.m_VehicleRemoveFromGroup.onLeftClick = bind(self.VehicleRemoveFromGroupButton_Click, self)

	GUILabel:new(self.m_Width*0.02, self.m_Height*0.53, self.m_Width*0.25, self.m_Height*0.06, _"Özel araçlar:", tabVehicles)
	self.m_PrivateVehiclesGrid = GUIGridList:new(self.m_Width*0.02, self.m_Height*0.6, self.m_Width*0.65, self.m_Height*0.31, tabVehicles)
	self.m_PrivateVehiclesGrid:addColumn(_"Name", 0.3)
	self.m_PrivateVehiclesGrid:addColumn(_"Konum", 0.5)
	self.m_PrivateVehiclesGrid:addColumn(_"Vergi", 0.2)

	GUILabel:new(self.m_Width*0.695, self.m_Height*0.6, self.m_Width*0.28, self.m_Height*0.06, _"Seçenekler:", tabVehicles):setColor(Color.Accent)
	self.m_VehicleConvertToGroupButton = GUIButton:new(self.m_Width*0.695, self.m_Height*0.67, self.m_Width*0.28, self.m_Height*0.14, _"Aracı \nfirmaya/çeteye ekle", tabVehicles):setBarEnabled(true)
	self.m_VehicleConvertToGroupButton:setFont(VRPFont(25)):setFontSize(1)
	self.m_VehicleConvertToGroupButton.onLeftClick = bind(self.VehicleConvertToGroupButton_Click, self)

	local tabBusiness = self.m_TabPanel:addTab(_"İşletmeler")
	self.m_TabBusiness = tabBusiness
	GUILabel:new(self.m_Width*0.02, self.m_Height*0.02, self.m_Width*0.25, self.m_Height*0.06, _"İşletmeler:", tabBusiness)
	self.m_ShopsGrid = GUIGridList:new(self.m_Width*0.02, self.m_Height*0.09, self.m_Width*0.65, self.m_Height*0.78, tabBusiness)
	self.m_ShopsGrid:addColumn(_"Name", 0.4)
	self.m_ShopsGrid:addColumn(_"Konum", 0.4)
	self.m_ShopsGrid:addColumn(_"Kasa", 0.2)
	tabBusiness:setEnabled(false)

	GUIRectangle:new(self.m_Width*0.02, self.m_Height*0.87, self.m_Width*0.65, self.m_Height*0.005, Color.Accent, tabBusiness)
	GUILabel:new(self.m_Width*0.02, self.m_Height*0.875, self.m_Width*0.25, self.m_Height*0.06, _"Kasalar toplamı:", tabBusiness)
	self.m_ShopsMoneyLabel = GUILabel:new(self.m_Width*0.56, self.m_Height*0.875, self.m_Width*0.11, self.m_Height*0.06, _"0$", tabBusiness)
	GUILabel:new(self.m_Width*0.695, self.m_Height*0.09, self.m_Width*0.28, self.m_Height*0.06, _"Seçenekler:", tabBusiness):setColor(Color.Accent)
	self.m_ShopsLocate = GUIButton:new(self.m_Width*0.695, self.m_Height*0.16, self.m_Width*0.28, self.m_Height*0.07, _"Haritada göster", tabBusiness):setBarEnabled(true)
	self.m_ShopsLocate.onLeftClick = bind(self.ShopLocateButton_Click, self)

	GUILabel:new(self.m_Width*0.695, self.m_Height*0.3, self.m_Width*0.28, self.m_Height*0.06, _"Bilgiler:", tabBusiness):setColor(Color.Accent)
	GUILabel:new(self.m_Width*0.695, self.m_Height*0.36, self.m_Width*0.28, self.m_Height*0.06, _"Name:", tabBusiness)
	self.m_ShopsNameLabel = GUILabel:new(self.m_Width*0.715, self.m_Height*0.42, self.m_Width*0.28, self.m_Height*0.06, "-", tabBusiness)
	GUILabel:new(self.m_Width*0.695, self.m_Height*0.49, self.m_Width*0.28, self.m_Height*0.06, _"Konum:", tabBusiness)
	self.m_ShopsPositionLabel = GUILabel:new(self.m_Width*0.715, self.m_Height*0.55, self.m_Width*0.28, self.m_Height*0.06, "-", tabBusiness)
	GUILabel:new(self.m_Width*0.695, self.m_Height*0.61, self.m_Width*0.28, self.m_Height*0.06, _"Son soygun:", tabBusiness)
	self.m_ShopsRobLabel = GUILabel:new(self.m_Width*0.715, self.m_Height*0.67, self.m_Width*0.28, self.m_Height*0.06, "-", tabBusiness)

	--self.m_TabLogs = self.m_TabPanel:addTab(_"Logs")
	self.m_LeaderTab = false

	addEventHandler("groupRetrieveInfo", root, bind(self.Event_groupRetrieveInfo, self))
	addEventHandler("vehicleRetrieveInfo", root, bind(self.Event_vehicleRetrieveInfo, self))
	addEventHandler("groupRetriveBusinessInfo", root, bind(self.Event_retriveBusinessInfo, self))
end

function GroupGUI:onShow()
	self:TabPanel_TabChanged()

	SelfGUI:getSingleton():addWindow(self)
end

function GroupGUI:onHide()
	SelfGUI:getSingleton():removeWindow(self)
end

function GroupGUI:TabPanel_TabChanged(tabId)
	if tabId == self.m_TabBusiness.TabIndex then
		triggerServerEvent("groupRequestBusinessInfo", root)
	--[[elseif tabId == self.m_TabLogs.TabIndex then
		local url = (INGAME_WEB_PATH .. "/ingame/logs/groupLogs.php?groupType=%s&groupId=%d"):format("group", self.m_Id)
		if not self.m_LogGUI then
			self.m_LogGUI = LogGUI:new(self.m_TabLogs, url)
		else
			self.m_LogGUI:updateLog()
		end]]
	else
		triggerLatentServerEvent("groupRequestInfo", root)
	end
end

function GroupGUI:ShowLogs()
	if self.m_LogGUI then delete(self.m_LogGUI) end
	self:close()
	local url = (INGAME_WEB_PATH .. "/ingame/logs/groupLogs.php?groupType=%s&groupId=%d"):format("group", self.m_Id)
	self.m_LogGUI = LogGUI:new(false, url)
	self.m_LogGUI:addBackButton(function() GroupGUI:getSingleton():show() end)
end

function GroupGUI:Event_groupRetrieveInfo(id, name, rank, money, playTime, players, type, vehicles, canVehiclesBeModified, actionStatus, rankNames, rankLoans)
	if not id then
		delete(self)
		return
	end

	local nextPayDay = 60 - (playTime % 60)
	local x, y = self.m_GroupsNameLabel:getPosition()

	self.m_Id = id
	self.m_GroupsNameChangeLabel:setPosition(x + dxGetTextWidth(name, self.m_GroupsNameLabel:getFontSize(), self.m_GroupsNameLabel:getFont()) + 10, y)
	self.m_GroupsNameLabel:setText(name)
	self.m_GroupsRankLabel:setText(rankNames[tostring(rank)])
	self.m_GroupMoneyLabel:setText(toMoneyString(money))
	self.m_GroupPayDayLabel:setText(_("%s dakika sonra", nextPayDay))
	self.m_TypeLabel:setText(type..":")
	self.m_VehicleConvertToGroupButton:setText(_("Aracı\nekle: %s", type))

		self.m_ActionLabel:setVisible(localPlayer:getGroupType() == "Gang" and true or false)
		self.m_HousRobLabel:setVisible(localPlayer:getGroupType() == "Gang" and true or false)
		self.m_GroupNextHouseRobLabel:setVisible(localPlayer:getGroupType() == "Gang" and true or false)
		self.m_ShopRobLabel:setVisible(localPlayer:getGroupType() == "Gang" and true or false)
		self.m_GroupNextShopRobLabel:setVisible(localPlayer:getGroupType() == "Gang" and true or false)
		self.m_ShopVehicleRobLabel:setVisible(localPlayer:getGroupType() == "Gang" and true or false)
		self.m_GroupNextShopVehicleRobLabel:setVisible(localPlayer:getGroupType() == "Gang" and true or false)

		if getRealTime().timestamp > actionStatus["shopRob"] then
			self.m_GroupNextShopRobLabel:setText(_"şimdiden mümkün")
			self.m_GroupNextShopRobLabel:setColor(Color.Green)
		else
			self.m_GroupNextShopRobLabel:setText(_("saat %s'de mümkün", getRealTime(actionStatus["shopRob"]).hour..":"..getRealTime(actionStatus["shopRob"]).minute))
			self.m_GroupNextShopRobLabel:setColor(Color.Red)
		end
		if getRealTime().timestamp > actionStatus["houseRob"] then
			self.m_GroupNextHouseRobLabel:setText(_"şimdiden mümkün")
			self.m_GroupNextHouseRobLabel:setColor(Color.Green)
		else
			self.m_GroupNextHouseRobLabel:setText(_("saat %s'de mümkün", getRealTime(actionStatus["houseRob"]).hour..":"..getRealTime(actionStatus["houseRob"]).minute))
			self.m_GroupNextHouseRobLabel:setColor(Color.Red)
		end
		if getRealTime().timestamp > actionStatus["shopVehicleRob"][1] and actionStatus["shopVehicleRob"][2]then
			self.m_GroupNextShopVehicleRobLabel:setText(_"şimdiden mümkün")
			self.m_GroupNextShopVehicleRobLabel:setColor(Color.Green)
		elseif not actionStatus["shopVehicleRob"][2] then
			self.m_GroupNextShopVehicleRobLabel:setText(_"Soygun sürüyor")
			self.m_GroupNextShopVehicleRobLabel:setColor(Color.Red)
		else
			self.m_GroupNextShopVehicleRobLabel:setText(_("saat %s'de mümkün", getRealTime(actionStatus["shopVehicleRob"][1]).hour..":"..getRealTime(actionStatus["shopVehicleRob"][1]).minute))
			self.m_GroupNextShopVehicleRobLabel:setColor(Color.Red)
		end

	self.m_GroupPlayersGrid:clear()
	for playerId, info in pairs(players) do
		local activitySymbol = info.loanEnabled == 1 and FontAwesomeSymbols.Calender_Check or FontAwesomeSymbols.Calender_Time
		local item = self.m_GroupPlayersGrid:addItem(activitySymbol, info.name, info.rank, tostring(info.activity).." h")
		item:setColumnFont(1, FontAwesome(20), 1):setColumnColor(1, info.loanEnabled == 1 and Color.Green or Color.Red)
		item:setColumnColor(2, getPlayerFromName(info.name) and Color.Accent or Color.White)
		item.Id = playerId
		item.Rank = info.rank

		item.onLeftClick =
		function()
			self.m_GroupToggleLoanButton:setText(("Maaşı %saç"):format(info.loanEnabled == 1 and "de" or ""))
		end
	end

	if rank >= GroupRank.Manager or PermissionsManager:getSingleton():hasPlayerPermissionsTo("group", "editLoan") or PermissionsManager:getSingleton():hasPlayerPermissionsTo("group", "changeGroupType") or PermissionsManager:getSingleton():hasPlayerPermissionsTo("group", "changeRankNames") then

		self.m_RankNames = rankNames
		self.m_RankLoans = rankLoans
		self:addLeaderTab()

		-- Update options
		self.m_TypeLabelLeader:setText(type)
		local x, y = self.m_TypeLabelLeader:getPosition()
		self.m_TypeChange:setPosition(x + dxGetTextWidth(type, self.m_TypeLabelLeader:getFontSize(), self.m_TypeLabelLeader:getFont()) + 10, y)
	end
	
	self.m_GroupAddPlayerButton:setEnabled(PermissionsManager:getSingleton():hasPlayerPermissionsTo("group", "invite"))
	self.m_GroupRemovePlayerButton:setEnabled(PermissionsManager:getSingleton():hasPlayerPermissionsTo("group", "uninvite"))
	self.m_GroupRankUpButton:setEnabled(PermissionsManager:getSingleton():hasPlayerPermissionsTo("group", "changeRank"))
	self.m_GroupRankDownButton:setEnabled(PermissionsManager:getSingleton():hasPlayerPermissionsTo("group", "changeRank"))
	self.m_GroupToggleLoanButton:setEnabled(PermissionsManager:getSingleton():hasPlayerPermissionsTo("group", "toggleLoan"))
	self.m_GroupDeleteButton:setVisible(PermissionsManager:getSingleton():hasPlayerPermissionsTo("group", "deleteGroup"))
	self.m_GroupsNameChangeLabel:setVisible(PermissionsManager:getSingleton():hasPlayerPermissionsTo("group", "renameGroup"))
	self.m_GroupPlayerPermissionsButton:setEnabled(PermissionsManager:getSingleton():hasPlayerPermissionsTo("group", "changePermissions"))

	-- Group Vehicles
	self.m_VehiclesGrid:clear()
	if vehicles then
		for vehId, vehicleInfo  in pairs(vehicles) do
			local element, positionType = unpack(vehicleInfo)
			local position = _"Unbekannt"

			if positionType == VehiclePositionType.World then
				local x, y, z = getElementPosition(element)
				position = getZoneName(x, y, z, false)
			elseif positionType == VehiclePositionType.Mechanic then
				position = "Araç parkı"
			end

			local item = self.m_VehiclesGrid:addItem(element:getName(), position, ("%d$"):format(math.floor(element:getTax()) or 0))

			item.VehicleElement = element
			item.PositionType = positionType
		end
	end

	-- Enabled for private companies the business tab
	if type == "Firma" then
		self.m_TabBusiness:setEnabled(true)
	end
end

function GroupGUI:Event_vehicleRetrieveInfo(vehiclesInfo)
	if vehiclesInfo then
		self.m_PrivateVehiclesGrid:clear()
		local vehInfo = {}
		for vehicleId, vehicleInfo in pairs(vehiclesInfo) do
			table.insert(vehInfo, {vehicleId, vehicleInfo})
		end
		table.sort(vehInfo, function (a, b) return (a[2][2] < b[2][2]) end)
		for i, vehicleInfo in ipairs(vehInfo) do
			local vehicleId, vehicleInfo = unpack(vehicleInfo)
			local element, positionType = unpack(vehicleInfo)
			local x, y, z = getElementPosition(element)
			if VehiclePositionTypeName[positionType] then
				if VehiclePositionTypeName[positionType] == VehiclePositionTypeName[0] then
					positionType = getZoneName(x, y, z, false)
				else
					positionType =VehiclePositionTypeName[positionType]
				end
			else
				positionType = _"Unbekannt"
			end
			local item = self.m_PrivateVehiclesGrid:addItem(element:getName(), positionType, ("%d$"):format(element:getTax() or 0))
			item.VehicleId = vehicleId
			item.VehicleElement = element
			item.PositionType = vehicleInfo[2]
		end
	end
end

function GroupGUI:GroupQuitButton_Click()
	QuestionBox:new(_"Firmandan/çetenden ayrılmak istediğine emin misin?", function()
		triggerServerEvent("groupQuit", root)
	end)
end

function GroupGUI:GroupDeleteButton_Click()
	QuestionBox:new(_"Firmanı/çeteni silmek istediğine emin misin?\n Ödediğin para iade edilmez!", function()
		triggerServerEvent("groupDelete", root)
	end)
end

function GroupGUI:GroupAddPlayerButton_Click()
	InviteGUI:new(
		function(player)
			triggerServerEvent("groupAddPlayer", root, player)
		end,"group"
	)
end

function GroupGUI:GroupRemovePlayerButton_Click()
	local selectedItem = self.m_GroupPlayersGrid:getSelectedItem()
	if selectedItem and selectedItem.Id then
		triggerServerEvent("groupDeleteMember", root, selectedItem.Id)
	else
		ErrorBox:new(_"Bu oyuncu (artık) çevrimiçi değil")
	end
end

function GroupGUI:GroupRankUpButton_Click()
	local selectedItem = self.m_GroupPlayersGrid:getSelectedItem()
	if selectedItem and selectedItem.Id then
		triggerServerEvent("groupRankUp", root, selectedItem.Id)
	end
end

function GroupGUI:GroupRankDownButton_Click()
	local selectedItem = self.m_GroupPlayersGrid:getSelectedItem()
	if selectedItem and selectedItem.Id then
		triggerServerEvent("groupRankDown", root, selectedItem.Id)
	end
end

function GroupGUI:addLeaderTab()
	if self.m_LeaderTab == false then
		local tabLeader = self.m_TabPanel:addTab(_"Leader")
		self.m_TabLeader = tabLeader
		self.m_FactionRangGrid = GUIGridList:new(self.m_Width*0.02, self.m_Height*0.05, self.m_Width*0.4, self.m_Height*0.6, tabLeader)
		self.m_FactionRangGrid:addColumn(_"Rütbe", 0.2)
		self.m_FactionRangGrid:addColumn(_"Name", 0.8)

		GUILabel:new(self.m_Width*0.45, self.m_Height*0.05, self.m_Width*0.4, self.m_Height*0.06, _"Rütbe adı:", tabLeader):setFont(VRPFont(30)):setColor(Color.Accent)
		self.m_LeaderRankName = GUIEdit:new(self.m_Width*0.45, self.m_Height*0.12, self.m_Width*0.4, self.m_Height*0.06, tabLeader)
		self.m_LeaderRankName:setVisible(false)
		GUILabel:new(self.m_Width*0.45, self.m_Height*0.2, self.m_Width*0.4, self.m_Height*0.06, _"Maaş: ($)", tabLeader):setFont(VRPFont(30)):setColor(Color.Accent)
		self.m_LeaderLoan = GUIEdit:new(self.m_Width*0.45, self.m_Height*0.28, self.m_Width*0.1, self.m_Height*0.06, tabLeader)
		self.m_LeaderLoan:setNumeric(true, true)
		self.m_LeaderLoan:setVisible(false)

		self.m_SaveRank = GUIButton:new(self.m_Width*0.02, self.m_Height*0.66, self.m_Width*0.4, self.m_Height*0.07, _"Rütbeyi kaydet", tabLeader):setBarEnabled(true)
		self.m_SaveRank.onLeftClick = bind(self.saveRank, self)
		self.m_SaveRank:setEnabled(false)

		self.m_ChangePermissions = GUIButton:new(self.m_Width*0.02, self.m_Height*0.75, self.m_Width*0.4, self.m_Height*0.07, _"İzin yönetimi", tabLeader):setBarEnabled(true)
		self.m_ChangePermissions.onLeftClick = bind(self.openPermissionsGUI, self)
		self.m_ChangePermissions:setEnabled(false)

		self.m_ChangeActionPermissions = GUIButton:new(self.m_Width*0.02, self.m_Height*0.845, self.m_Width*0.4, self.m_Height*0.07, _"Eylem başlatma izinleri", self.m_TabLeader):setBarEnabled(true)
		self.m_ChangeActionPermissions.onLeftClick = bind(self.openPermissionsGUI, self)
		self.m_ChangeActionPermissions:setEnabled(false)

		GUIRectangle:new(self.m_Width*0.45, self.m_Height*0.46, self.m_Width*0.525, 2, Color.Accent, tabLeader)
		GUILabel:new(self.m_Width*0.45, self.m_Height*0.48, self.m_Width*0.4, self.m_Height*0.09, _"Seçenekler:", tabLeader):setColor(Color.Accent)

		GUILabel:new(self.m_Width*0.45, self.m_Height*0.58, self.m_Width*0.4, self.m_Height*0.06, _"Tür:", tabLeader)
		self.m_TypeLabelLeader = GUILabel:new(self.m_Width*0.7, self.m_Height*0.58, self.m_Width*0.4, self.m_Height*0.06, "", tabLeader)
		self.m_TypeChange = GUILabel:new(self.m_Width*0.7, self.m_Height*0.58, self.m_Width*0.4, self.m_Height*0.06, _"(değiştir)", tabLeader):setColor(Color.Accent)
		self.m_TypeChange.onLeftClick = function ()
			local newType = localPlayer:getGroupType() == "Firma" and "Gang" or "Firma"
			QuestionBox:new(_("%s türünü %s türüne dönüştürmek istediğine emin misin? Ücret: 20.000$", localPlayer:getGroupType(), newType),
			    function() 	triggerServerEvent("groupChangeType", root) end
			)
		end
		self.m_TypeChange.onHover = function () self.m_TypeChange:setColor(Color.White) end
		self.m_TypeChange.onUnhover = function () self.m_TypeChange:setColor(Color.Accent) end
		self.m_TypeChange:setVisible(false)

		self.m_BindButton = GUIButton:new(self.m_Width*0.45, self.m_Height*62, self.m_Width*0.3, self.m_Height*0.07, _"Kısayolları yönet", tabLeader):setBarEnabled(true)
		self.m_BindButton.onLeftClick = function()
			if self.m_BindManageGUI then delete(self.m_BindManageGUI) end
			self:close()
			self.m_BindManageGUI = BindManageGUI:new("group")
			self.m_BindManageGUI:addBackButton(function() GroupGUI:getSingleton():show() end)
		end

		self:refreshLeaderTab()
		self.m_LeaderTab = true
	else
		self:refreshLeaderTab()
	end
end

function GroupGUI:refreshLeaderTab()
	self.m_LeaderLoan:setVisible(PermissionsManager:getSingleton():hasPlayerPermissionsTo("group", "editLoan"))
	self.m_LeaderRankName:setVisible(PermissionsManager:getSingleton():hasPlayerPermissionsTo("group", "changeRankNames"))
	self.m_TypeChange:setVisible(PermissionsManager:getSingleton():hasPlayerPermissionsTo("group", "changeGroupType"))
	self.m_ChangePermissions:setEnabled(PermissionsManager:getSingleton():hasPlayerPermissionsTo("group", "changePermissions"))

	self:refreshRankGrid()
end

function GroupGUI:saveRank()
	if self.m_SelectedRank then
		triggerServerEvent("groupSaveRank",localPlayer,self.m_SelectedRank,self.m_LeaderRankName:getText(),self.m_LeaderLoan:getText())
	end
end

function GroupGUI:refreshRankGrid()
	self.m_FactionRangGrid:clear()
	-- Todo: tempfix
	local tab = {}
	for i, v in pairs(self.m_RankNames) do
		tab[tonumber(i)+1] = v
	end
	for rank, name in ipairs(tab) do
		local rank = rank - 1

		local item = self.m_FactionRangGrid:addItem(rank, name)
		item.Id = rank
		item.onLeftClick = function()
			self.m_SelectedRank = rank
			self:onSelectRank(name,rank)
		end

		if rank == self.m_SelectedRank then
			self.m_FactionRangGrid:onInternalSelectItem(item)
			item.onLeftClick()
		end
	end
end

function GroupGUI:onSelectRank(name,rank)
	self.m_LeaderRankName:setText(tostring(self.m_RankNames[tostring(rank)]))
	self.m_LeaderLoan:setText(tostring(self.m_RankLoans[tostring(rank)]))
	self.m_SaveRank:setEnabled(true)
end

function GroupGUI:VehicleRespawnButton_Click()
	local respawnAll = self.m_VehicleRespawnAllToggle:isChecked()
	if respawnAll then
		QuestionBox:new(_("Tüm araçları yenilemek istediğine emin misin? Bu, firmana/çetene %s tutar!", toMoneyString(self.m_VehiclesGrid:getItemCount()*100)), function()
			triggerServerEvent("groupRespawnAllVehicles", localPlayer)
		end)
	else
		local item = self.m_VehiclesGrid:getSelectedItem()
		if not item then
			ErrorBox:new(_"Lütfen bir araç seç!")
			return
		end
		triggerServerEvent("vehicleRespawn", item.VehicleElement)
	end
end

function GroupGUI:VehicleConvertToGroupButton_Click()
	local item = self.m_PrivateVehiclesGrid:getSelectedItem()
	if not item then
		ErrorBox:new(_"Lütfen bir araç seç!")
		return
	end
	if item.PositionType == VehiclePositionType.Garage then
		ErrorBox:new(_"Araç garajda olmamalı!")
		return
	end
	if item.PositionType == VehiclePositionType.Mechanic then
		ErrorBox:new(_"Araç çekici otoparkında olmamalı!")
		return
	end

	QuestionBox:new(_"Aracı firmaya geçirmek istediğine emin misin?", function()
		triggerServerEvent("groupConvertVehicle", localPlayer, item.VehicleElement)
	end)
end

function GroupGUI:VehicleRemoveFromGroupButton_Click()
	local item = self.m_VehiclesGrid:getSelectedItem()
	if not item then
		ErrorBox:new(_"Lütfen bir araç seç!")
		return
	end
	if item.PositionType == VehiclePositionType.Garage then
		ErrorBox:new(_"Araç garajda olmamalı!")
		return
	end
	if item.PositionType == VehiclePositionType.Mechanic then
		ErrorBox:new(_"Araç çekici otoparkında olmamalı!")
		return
	end

	QuestionBox:new(_"Aracı firmadan çıkarmak istediğine emin misin?",
		function()
			triggerServerEvent("groupRemoveVehicle", localPlayer, item.VehicleElement)
		end
	)
end

function GroupGUI:VehicleLocateButton_Click()
	local item = self.m_VehiclesGrid:getSelectedItem()
	if not item then
		ErrorBox:new(_"Lütfen bir araç seç!")
		return
	end

	if item.PositionType == VehiclePositionType.World then
		local x, y, z = getElementPosition(item.VehicleElement)
		local blip = Blip:new("Marker.png", x, y, 9999, {200, 0, 0})
		local marker = createMarker(x, y, z + 2, "arrow", .6, 60, 255, 130)
		blip:setZ(z)
		--[[if localPlayer has Item:'Find.dat.Car+' then]] -- TODO: add this item!
		ShortMessage:new(_("Bu araç şurada: %s!\n(Haritadaki işarete bak)\n(İşareti silmek için buraya tıkla!)", getZoneName(x, y, z, false)), "Araç bulma", Color.DarkLightBlue, -1)
		.m_Callback =
			function (this)
				if blip then delete(blip) end
				if isElement(marker) then marker:destroy() end
				delete(this)
			end
	elseif item.PositionType == VehiclePositionType.Mechanic then
		ShortMessage:new(_"Bu araç çekici otoparkında (tamirci üssü)!", "Araç bulma", Color.DarkLightBlue)
	else
		ErrorBox:new(_"Bir iç hata oluştu!")
	end
end

function GroupGUI:Event_retriveBusinessInfo(info)
	self.m_ShopsGrid:clear()
	self.m_ShopsNameLabel:setText("-")
	self.m_ShopsPositionLabel:setText("-")
	self.m_ShopsRobLabel:setText("-")

	local compMoney = 0
	for i, shop in pairs(info) do
		local item = self.m_ShopsGrid:addItem(shop.name, getZoneName(Vector3(shop.position)), toMoneyString(shop.money))
		item.ShopId = shop.id
		item.ShopName = shop.name
		item.LastRob = shop.lastRob
		item.Position = Vector3(shop.position)
		item.onLeftClick = function(item)
			self.m_ShopsNameLabel:setText(_(item.ShopName))
			self.m_ShopsPositionLabel:setText(_(getZoneName(item.Position)))
			self.m_ShopsRobLabel:setText(item.LastRob > 0 and getOpticalTimestamp(item.LastRob) or "-")
		end

		compMoney = compMoney + shop.money
	end

	self.m_ShopsMoneyLabel:setText(toMoneyString(compMoney))
end

function GroupGUI:ShopLocateButton_Click()
	local item = self.m_ShopsGrid:getSelectedItem()
	if not item then
		ErrorBox:new(_"Lütfen bir işletme seç!")
		return
	end

	local x, y, z = item.Position.x, item.Position.y, item.Position.z
	local blip = Blip:new("Marker.png", x, y, 9999, {200, 0, 0})
	blip:setZ(z)
	ShortMessage:new(_("İşletme şurada: %s!\n(Haritadaki işarete bak)\n(İşareti silmek için buraya tıkla!)", getZoneName(x, y, z, false)), item.ShopName, Color.DarkLightBlue, -1)
	.m_Callback = function (this)
		if blip then
			delete(blip)
		end
		delete(this)
	end
end

function GroupGUI:GroupToggleLoanButton_Click()
	local selectedItem = self.m_GroupPlayersGrid:getSelectedItem()
	if selectedItem and selectedItem.Id then
		triggerServerEvent("groupToggleLoan", root, selectedItem.Id)
	end
end

function GroupGUI:openPermissionsGUI()
	RankPermissionsGUI:new("permission", "group")
end

function GroupGUI:groupPlayerPermissionsButton_Click()
	local selectedItem = self.m_GroupPlayersGrid:getSelectedItem()
	if selectedItem and selectedItem.Id then

		self.m_PermissionsManagmentGUI = GUIButtonMenu:new(_("İzin yönetimi"))
		if PermissionsManager:getSingleton():hasPlayerPermissionsTo("group", "changePermissions") then
		self.m_PermissionsManagmentGUI:addItem(_"İzinleri düzenle", Color.Accent,
			function()
				PlayerPermissionsGUI:new("permission", selectedItem.Rank, "group", selectedItem.Id)
			end)
		end
	end
end