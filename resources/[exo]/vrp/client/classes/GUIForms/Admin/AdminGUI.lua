-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/AdminGUI.lua
-- *  PURPOSE:     Admin GUI class
-- *
-- ****************************************************************************

AdminGUI = inherit(GUIForm)
inherit(Singleton, AdminGUI)
AdminGUI.playerFunctions = {"gethere", "goto", "rkick", "prison", "unprison", "freeze", "warn", "timeban", "permaban", "setCompany", "setFaction", "showVehicles", "showGroupVehicles", "unban", "spect", "nickchange", "modsBan", "removeModsBan"}

for i, v in pairs(AdminGUI.playerFunctions) do
	AdminGUI.playerFunctions[v] = i
end

addRemoteEvents{"showAdminMenu", "adminReceiveSeachedPlayers", "adminReceiveSeachedPlayerInfo", "adminRefreshEventMoney", "adminReceiveOfflineWarns"}

function AdminGUI:constructor(money)
	GUIForm.constructor(self, screenWidth/2-400, screenHeight/2-540/2, 800, 580)

	self.m_adminButton = {}

	self.m_TabPanel = GUITabPanel:new(0, 0, self.m_Width, self.m_Height, self)
	self.m_TabPanel.onTabChanged = bind(self.TabPanel_TabChanged, self)

	self.m_CloseButton = GUIButton:new(self.m_Width-30, 0, 30, 30, FontAwesomeSymbols.Close, self):setFont(FontAwesome(20)):setBackgroundColor(Color.Clear):setBackgroundHoverColor(Color.Red):setHoverColor(Color.White):setFontSize(1)
	self.m_CloseButton.onLeftClick = function() self:delete() end

	self.m_BackButton = GUIButton:new(self.m_Width-60, 0, 30, 30, FontAwesomeSymbols.Left, self):setFont(FontAwesome(20)):setBackgroundColor(Color.Clear):setBackgroundHoverColor(Color.Accent):setHoverColor(Color.White):setFontSize(1)
	self.m_BackButton.onLeftClick = function() self:close() SelfGUI:getSingleton():show() Cursor:show() end

	local tabAllgemein = self.m_TabPanel:addTab(_"Allgemein")

	GUILabel:new(10, 10, 150, 30, _"Admin duyurusu:", tabAllgemein):setColor(Color.White)
	self.m_AdminAnnounceText = GUIEdit:new(150, 10, 330, 30,tabAllgemein)

	--Column 1
	self.m_RespawnRadius = GUIEdit:new(10, 180, 60, 30, tabAllgemein)
	self.m_RespawnRadius:setNumeric(true, true)
	self.m_RespawnRadius:setText("50")

	self:addAdminButton("adminAnnounce", "senden", self.onGeneralButtonClick, 490, 10, 100, 30, Color.Orange, tabAllgemein)
	self:addAdminButton("aduty", "Destek kipini aç/kapat", self.onGeneralButtonClick, 10, 50, 250, 30, Color.Green, tabAllgemein)
	self:addAdminButton("respawnFaction", "Birlik araçlarını yenile", self.onGeneralButtonClick, 10, 100, 250, 30, Color.Accent, tabAllgemein)
	self:addAdminButton("respawnCompany", "Şirket araçlarını yenile", self.onGeneralButtonClick, 10, 140, 250, 30, Color.Accent, tabAllgemein)
	self:addAdminButton("respawnRadius", "çevredekileri yenile", self.onGeneralButtonClick, 75, 180, 185, 30, Color.Accent, tabAllgemein)
	self:addAdminButton("clearchat", "Sohbeti temizle", self.onGeneralButtonClick, 10, 220, 250, 30, Color.Red, tabAllgemein)
	self:addAdminButton("clearAd", "Reklamı gizle", self.onGeneralButtonClick, 10, 260, 250, 30, Color.Red, tabAllgemein)
	self:addAdminButton("resetAction", "Eylem yasağını sıfırla", self.onGeneralButtonClick, 10, 300, 250, 30, Color.Orange, tabAllgemein)
	self:addAdminButton("vehicleTexture", "Araç kaplama menüsü", self.onGeneralButtonClick, 10, 340, 250, 30, Color.Accent, tabAllgemein)

	GUILabel:new(10, 370, 250, 30, _"Koordinata ışınlan: (x,y,z)", tabAllgemein):setColor(Color.Accent)
	self.m_EditPosX = GUIEdit:new(10, 400, 80, 25, tabAllgemein):setNumeric(true, false)
	self.m_EditPosY = GUIEdit:new(95, 400, 80, 25, tabAllgemein):setNumeric(true, false)
	self.m_EditPosZ = GUIEdit:new(180, 400, 80, 25, tabAllgemein):setNumeric(true, false)
	self:addAdminButton("gotocords", "koordinata ışınlan", self.onGeneralButtonClick, 10, 430, 250, 30, Color.Orange, tabAllgemein)

	--Column 2
	GUILabel:new(340, 50, 200, 40, _"Etkinlik kasası:", tabAllgemein):setColor(Color.Accent)
	self.m_EventCurrentMoney = GUILabel:new(340, 80, 200, 25, _("Şu an: %d$", money or 0), tabAllgemein)
	GUILabel:new(340, 110, 60, 30, _"Tutar:", tabAllgemein)
	self.m_EventMoneyEdit = GUIEdit:new(410, 110, 140, 30, tabAllgemein):setNumeric(true, true)
	GUILabel:new(340, 150, 60, 30, _"Neden:", tabAllgemein)
	self.m_EventReasonEdit = GUIEdit:new(410, 150, 140, 30, tabAllgemein)
	self:addAdminButton("eventMoneyDeposit", "Yatır", self.onGeneralButtonClick, 340, 190, 100, 30, Color.Green, tabAllgemein)
	self:addAdminButton("eventMoneyWithdraw", "Çek", self.onGeneralButtonClick, 450, 190, 100, 30, Color.Red, tabAllgemein)
	self:addAdminButton("event", "Etkinlik menüsü", self.onGeneralButtonClick, 340, 230, 210, 30, Color.Accent, tabAllgemein)
	self:addAdminButton("checkOverlappingVehicles", "Üst üste binen araçlar", self.onGeneralButtonClick, 340, 310, 210, 30, Color.Red, tabAllgemein)
	self:addAdminButton("pedMenu", "Karakter menüsü", self.onGeneralButtonClick, 340, 350, 210, 30, Color.Accent, tabAllgemein)
	self:addAdminButton("playerHistory", "Oyuncu dosyaları", self.onGeneralButtonClick, 340, 390, 210, 30, Color.Accent, tabAllgemein)
	self:addAdminButton("eventGangwarMenu", "Çete savaşı menüsü", self.onGeneralButtonClick, 340, 430, 210, 30, Color.Accent, tabAllgemein)
	self:addAdminButton("fireMenu", "Yangın menüsü", self.onGeneralButtonClick, 340, 470, 210, 30, Color.Accent, tabAllgemein)

	--Column 3
	GUILabel:new(self.m_Width-150, 50, 140, 20, _"ışınlan:", tabAllgemein):setColor(Color.White):setAlignX("right")
	self.m_portNorth = GUIButton:new(self.m_Width-105, 75, 30, 30, _"↑",  tabAllgemein):setBarEnabled(false)
	self.m_portNorth.onLeftClick = function () self:portAdmin("F") end
	self.m_portEast = GUIButton:new(self.m_Width-70, 110, 30, 30, _"→",  tabAllgemein):setBarEnabled(false)
	self.m_portEast.onLeftClick = function () self:portAdmin("R") end
	self.m_portSouth = GUIButton:new(self.m_Width-105, 145, 30, 30, _"↓",  tabAllgemein):setBarEnabled(false)
	self.m_portSouth.onLeftClick = function () self:portAdmin("B") end
	self.m_portWest = GUIButton:new(self.m_Width-140, 110, 30, 30, _"←",  tabAllgemein):setBarEnabled(false)
	self.m_portWest.onLeftClick = function () self:portAdmin("L") end
	self.m_portUp = GUIButton:new(self.m_Width-70, 75, 60, 30, _"Yukarı",  tabAllgemein):setBarEnabled(false)
	self.m_portUp.onLeftClick = function () self:portAdmin("U") end
	self.m_portDown = GUIButton:new(self.m_Width-70, 145, 60, 30, _"Aşağı",  tabAllgemein):setBarEnabled(false)
	self.m_portDown.onLeftClick = function () self:portAdmin("D") end

	self.m_PlayerID = GUIEdit:new(self.m_Width-225,  230, 200, 30, tabAllgemein):setNumeric(true):setCaption(_"Oyuncu ID'si")
	self:addAdminButton("loginFix", "Login-Fix", self.onGeneralButtonClick, self.m_Width-225, 265, 200, 30, Color.Orange, tabAllgemein)

	self:addAdminButton("syncForum", "Forum grupları", self.onGeneralButtonClick, self.m_Width-225, 310, 200, 30, Color.Orange, tabAllgemein)
	self:addAdminButton("vehicleMenu", "Araç menüsü", self.onGeneralButtonClick, self.m_Width-225, 350, 200, 30, Color.Accent, tabAllgemein)
	self:addAdminButton("transactionMenu", "İşlem menüsü", self.onGeneralButtonClick, self.m_Width-225, 390, 200, 30, Color.Accent, tabAllgemein)
	self:addAdminButton("multiAccountMenu", "Multi-Accounts", self.onGeneralButtonClick, self.m_Width-225, 430, 200, 30, Color.Accent, tabAllgemein)
	self:addAdminButton("serialAccountMenu", "Seri no - hesap eşleşmeleri", self.onGeneralButtonClick, self.m_Width-225, 470, 200, 30, Color.Accent, tabAllgemein)
	self:addAdminButton("leaderBanMenu", "Lider yasağı menüsü", self.onGeneralButtonClick, self.m_Width-225, 510, 200, 30, Color.Accent, tabAllgemein)

	local tabSpieler = self.m_TabPanel:addTab(_"Spieler")
	self.m_TabSpieler = tabSpieler
	self.m_PlayerSearch = GUIEdit:new(10, 30, 200, 30, tabSpieler)
	self.m_PlayerSearch.onChange = function () self:searchPlayer() end

	GUILabel:new(10, 10, 200, 20, "Ara:", tabSpieler)
	self.m_PlayersGrid = GUIGridList:new(10, 70, 200, 440, tabSpieler)
	self.m_PlayersGrid:addColumn(_"Spieler", 1)
	self.m_RefreshButton = GUIButton:new(10, 515, 30, 30, FontAwesomeSymbols.Refresh, tabSpieler):setBarEnabled(false):setFont(FontAwesome(15))
	self.m_RefreshButton.onLeftClick = function ()
		self:refreshOnlinePlayers()
	end

	self.m_PlayerNameLabel = GUILabel:new(220, 10, 180, 20, _"Oyuncu: -", tabSpieler)
	self.m_PlayerTimeLabel = GUILabel:new(220, 35, 180, 20, _"Oyun süresi: -", tabSpieler)
	self.m_PlayerJobLabel = GUILabel:new(220, 60, 180, 20, _"Meslek: -", tabSpieler)
	self.m_PlayerMoneyLabel = GUILabel:new(220, 85, 180, 20, _"Nakit: -", tabSpieler)
	self.m_PlayerBankMoneyLabel = GUILabel:new(410, 85, 180, 20, _"Banka: -", tabSpieler)
	self.m_PlayerFactionLabel = GUILabel:new(410, 10, 180, 20, _"Birlik: -", tabSpieler)
	self.m_PlayerCompanyLabel = GUILabel:new(410, 35, 180, 20, _"Şirket: -", tabSpieler)
	self.m_PlayerGroupLabel = GUILabel:new(410, 60, 180, 20, _"Çete/firma: -", tabSpieler)

	GUILabel:new(220, 130, 160, 30, _"Cezalar:", tabSpieler)
	self:addAdminButton("rkick", "oyundan at", self.onPlayerButtonClick, 220, 170, 160, 30, Color.Orange, tabSpieler)
	self:addAdminButton("prison", "hapse at", self.onPlayerButtonClick, 220, 210, 160, 30, Color.Orange, tabSpieler)
	self:addAdminButton("unprison", "admin hapsinden çıkar", self.onPlayerButtonClick, 220, 250, 160, 30, Color.Orange, tabSpieler)
	self:addAdminButton("timeban", "Timeban", self.onPlayerButtonClick, 220, 290, 160, 30, Color.Red, tabSpieler)
	self:addAdminButton("permaban", "Permaban", self.onPlayerButtonClick, 220, 330, 160, 30, Color.Red, tabSpieler)
	self:addAdminButton("modsBan", "Modları yasakla", self.onPlayerButtonClick, 220, 370, 160, 30, Color.Red, tabSpieler)
	self:addAdminButton("removeModsBan", "Modlara izin ver ", self.onPlayerButtonClick, 220, 410, 160, 30, Color.Red, tabSpieler)

	GUILabel:new(440, 130, 160, 30, _"Diğer:", tabSpieler)
	self:addAdminButton("spect", "specten", self.onPlayerButtonClick, 440, 170, 160, 30, Color.LightRed, tabSpieler)
	self:addAdminButton("freeze", "ent/freezen", self.onPlayerButtonClick, 440, 210, 160, 30, Color.LightRed, tabSpieler)
	self:addAdminButton("goto", "yanına ışınlan", self.onPlayerButtonClick, 440, 250, 160, 30, Color.Green, tabSpieler)
	self:addAdminButton("gethere", "yanına çek", self.onPlayerButtonClick, 440, 290, 160, 30, Color.Green, tabSpieler)
	self:addAdminButton("nickchange", "Adı değiştir", self.onPlayerButtonClick, 440, 330, 160, 30, Color.Orange, tabSpieler)

	self:addAdminButton("showGroupVehicles", "Firma/çete araçları", self.onPlayerButtonClick, 610, 170, 160, 30, Color.Accent, tabSpieler)
	self:addAdminButton("showVehicles", "Araçları göster", self.onPlayerButtonClick, 610, 210, 160, 30, Color.Accent, tabSpieler)
	self:addAdminButton("warn", "Uyarıları yönet", self.onPlayerButtonClick, 610, 250, 160, 30, Color.Orange, tabSpieler)
	self:addAdminButton("setFaction", "birliğe al", self.onPlayerButtonClick, 610, 290, 160, 30, Color.Accent, tabSpieler)
	self:addAdminButton("setCompany", "şirkete al", self.onPlayerButtonClick, 610, 330, 160, 30, Color.Accent, tabSpieler)

	local tabOffline = self.m_TabPanel:addTab(_"Çevrimdışı")
	GUILabel:new(10, 10, 200, 20, "Ara:", tabOffline)
	self.m_SeachText = GUIEdit:new(10, 30, 170, 30, tabOffline)
	self.m_SeachButton = GUIButton:new(180, 30, 30, 30, FontAwesomeSymbols.Search, tabOffline):setBarEnabled(false):setFont(FontAwesome(15))
	self.m_SeachButton.onLeftClick = function ()
		if #self.m_SeachText:getText() >= 3 then
			triggerServerEvent("adminSeachPlayer", localPlayer, self.m_SeachText:getText())
		else
			ErrorBox:new(_"Lütfen en az 3 karakter gir!")
		end
	end

	self.m_PlayersOfflineGrid = GUIGridList:new(10, 70, 200, 470, tabOffline)
	self.m_PlayersOfflineGrid:addColumn(_"Spieler", 1)
	self.m_PlayerOfflineLabel = {}
	self.m_PlayerOfflineLabel["Name"] = GUILabel:new(220, 10, 180, 20, _"Oyuncu: -", tabOffline)
	self.m_PlayerOfflineLabel["Playtime"] = GUILabel:new(220, 35, 180, 20, _"Oyun süresi: -", tabOffline)
	self.m_PlayerOfflineLabel["Job"] = GUILabel:new(220, 60, 180, 20, _"Meslek: -", tabOffline)
	self.m_PlayerOfflineLabel["Money"] = GUILabel:new(220, 85, 180, 20, _"Nakit: -", tabOffline)
	self.m_PlayerOfflineLabel["BankMoney"] = GUILabel:new(410, 85, 180, 20, _"Banka: -", tabOffline)
	self.m_PlayerOfflineLabel["Faction"] = GUILabel:new(410, 10, 180, 20, _"Birlik: -", tabOffline)
	self.m_PlayerOfflineLabel["Company"] = GUILabel:new(410, 35, 180, 20, _"Şirket: -", tabOffline)
	self.m_PlayerOfflineLabel["Group"] = GUILabel:new(410, 60, 180, 20, _"Çete/firma: -", tabOffline)
	self.m_PlayerOfflineLabel["Ban"] = GUILabel:new(410, 110, 180, 20, _"Yasak: -", tabOffline)
	self.m_PlayerOfflineLabel["Prison"] = GUILabel:new(410, 135, 180, 20, _"Admin hapsi: -", tabOffline)
	self.m_PlayerOfflineLabel["ModsBan"] = GUILabel:new(410, 160, 180, 20, _"Mod yasağı: -", tabOffline)

	self:addAdminButton("offlineTimeban", "Timeban", self.onOfflineButtonClick, 220, 290, 180, 30, Color.Red, tabOffline)
	self:addAdminButton("offlinePermaban", "Permaban", self.onOfflineButtonClick, 410, 290, 180, 30, Color.Red, tabOffline)
	self:addAdminButton("offlineUnban", "Unban", self.onOfflineButtonClick, 220, 330, 180, 30, Color.Accent, tabOffline)
	self:addAdminButton("offlineNickchange", "NickChange", self.onOfflineButtonClick, 410, 330, 180, 30, Color.Orange, tabOffline)
	self:addAdminButton("offlineWarn", "Uyarıları yönet", self.onOfflineButtonClick, 220, 370, 180, 30, Color.Orange, tabOffline)
	self:addAdminButton("offlinePrison", "hapse at", self.onOfflineButtonClick, 220, 410, 180, 30, Color.Orange, tabOffline)
	self:addAdminButton("offlineUnPrison", "admin hapsinden çıkar", self.onOfflineButtonClick, 410, 410, 180, 30, Color.Orange, tabOffline)
	self:addAdminButton("offlineModsBan", "Modları yasakla", self.onOfflineButtonClick, 220, 450, 180, 30, Color.Red, tabOffline)
	self:addAdminButton("offlineRemoveModsBan", "Modlara izin ver ", self.onOfflineButtonClick, 410, 450, 180, 30, Color.Red, tabOffline)

	self:refreshOnlinePlayers()

	addEventHandler("adminReceiveSeachedPlayers", root,
		function(resultPlayers)
			self:insertSearchResult(resultPlayers)
		end
	)
	addEventHandler("adminReceiveSeachedPlayerInfo", root,
		function(data)
			self:onOfflinePlayerInfo(data)
		end
	)

	addEventHandler("adminRefreshEventMoney", root,
		function(money)
			self.m_EventCurrentMoney:setText(_("Şu an: %d$", money or 0))
		end
	)


	self:refreshButtons()
end

function AdminGUI:onShow()
	AntiClickSpam:getSingleton():setEnabled(false)
	self:refreshButtons()
	self:refreshOnlinePlayers()

	SelfGUI:getSingleton():addWindow(self)
end

function AdminGUI:onHide()
	AntiClickSpam:getSingleton():setEnabled(true)
	self.m_SelectedPlayer = nil

	SelfGUI:getSingleton():removeWindow(self)
end

function AdminGUI:TabPanel_TabChanged(tabId)
	if tabId == self.m_TabSpieler.TabIndex then
		self:refreshOnlinePlayers()
	end
end

function AdminGUI:searchPlayer()
	self:refreshOnlinePlayers()
end

function AdminGUI:refreshOnlinePlayers()
	local players = getElementsByType("player")
	table.sort(players, function(a, b) return a.name < b.name  end)

	self.m_PlayersGrid:clear()
	for key, playeritem in ipairs(players) do
		if #self.m_PlayerSearch:getText() < 3 or string.find(string.lower(playeritem:getName()), string.lower(self.m_PlayerSearch:getText())) then
			local item = self.m_PlayersGrid:addItem(playeritem:getName())
			item.player = playeritem
			item.onLeftClick = function()
				self:onSelectPlayer(playeritem)
			end
		end
	end
end

function AdminGUI:addAdminButton(name, text, func, x, y, width, height, color, parent)
	self.m_adminButton[name] = GUIButton:new(x, y, width, height, _(text),  parent):setBackgroundColor(color)
	self.m_adminButton[name].func = name
	self.m_adminButton[name].onLeftClick = bind(func, self, name)
	if text:len() > 18 then
		self.m_adminButton[name]:setFontSize(0.8)
	end
	if AdminGUI.playerFunctions[name] then
		self.m_adminButton[name]:setEnabled(false)
	end
end

function AdminGUI:insertSearchResult(resultPlayers)
	self.m_PlayersOfflineGrid:clear()
	for index, pname in pairs(resultPlayers) do
		local item = self.m_PlayersOfflineGrid:addItem(pname)
		item.name = pname
		item.onLeftClick = function ()
			self:onOfflinePlayerInfo() -- Reset
			triggerServerEvent("adminSeachPlayerInfo", root, index, pname)
		end
	end
end

function AdminGUI:onOfflinePlayerInfo(info)
	local info = info
	if not info then
		info = {
			Name = false;
			PlayTime = 0;
			Faction = false;
			Company = false;
			Group = false;
			Job = false;
			Money = false;
			BankMoney = false;
			Ban = true;
			PrisonTime = 0;
			ModsBan = true;
		}
	end

	self.m_PlayerOfflineLabel["Name"]:setText(_("Oyuncu: %s", info.Name or "-"))
	local hours, minutes = math.floor(info.PlayTime/60), (info.PlayTime - math.floor(info.PlayTime/60)*60)
	self.m_PlayerOfflineLabel["Playtime"]:setText(_("Oyun süresi: %s:%s sa", hours, minutes))
	self.m_PlayerOfflineLabel["Faction"]:setText(_("Birlik: %s", info.Faction or _"-"))
	self.m_PlayerOfflineLabel["Company"]:setText(_("Şirket: %s", info.Company or _"-"))
	self.m_PlayerOfflineLabel["Group"]:setText(_("Çete/firma: %s", info.Group or _"-"))
	self.m_PlayerOfflineLabel["Job"]:setText(_("Meslek: %s", info.Job and JobManager:getSingleton():getFromId(info.Job):getName() or _"-"))
	self.m_PlayerOfflineLabel["Money"]:setText(_("Nakit: %s$", info.Money or "-"))
	self.m_PlayerOfflineLabel["BankMoney"]:setText(_("Banka: %s$", info.BankMoney or "-"))
	local banString = "Hayır"
	if info.Ban == true or tonumber(info.Warn) >= 3 then
		banString = "Evet"
	end
	self.m_PlayerOfflineLabel["Ban"]:setText(_("Yasak: %s",  banString))
	self.m_PlayerOfflineLabel["Prison"]:setText(_("Admin hapsi: %s", math.floor(info.PrisonTime/60).."min" or "-"))
	self.m_PlayerOfflineLabel["ModsBan"]:setText(_("Mod yasağı: %s", info.ModsBan and "Evet" or "Hayır"))
end

function AdminGUI:onSelectPlayer(player)
	if not isElement(player) then
		ErrorBox:new(_"Oyuncu artık çevrimiçi değil!")
		return
	end

	if not player:getPublicSync("Money") then
		ErrorBox:new(_"Oyuncu giriş yapmamış!")
		return
	end

	self.m_PlayerNameLabel:setText(_("Oyuncu: %s", player:getName()))
	local hours, minutes = math.floor(player:getPlayTime()/60), (player:getPlayTime() - math.floor(player:getPlayTime()/60)*60)
	self.m_PlayerTimeLabel:setText(_("Oyun süresi: %s:%s sa", hours, minutes))
	self.m_PlayerFactionLabel:setText(_("Birlik: %s", player:getFaction() and player:getFaction():getShortName() or "- Yok -"))
	self.m_PlayerCompanyLabel:setText(_("Şirket: %s", player:getCompany() and player:getCompany():getShortName() or "- Yok -"))
	self.m_PlayerGroupLabel:setText(_("Çete/firma: %s", player:getGroupName()))
	self.m_PlayerJobLabel:setText(_("Meslek: %s", player:getJobName()))
	self.m_PlayerMoneyLabel:setText(_("Nakit: %d$", player:getPublicSync("Money") or 0))
	self.m_PlayerBankMoneyLabel:setText(_("Banka: %d$", player:getPublicSync("BankMoney") or 0))

	self.m_SelectedPlayer = player
	self:refreshButtons()
end

function AdminGUI:portAdmin(direction)
	if localPlayer:getRank() < ADMIN_RANK_PERMISSION["direction"] then
		ErrorBox:new(_"Bunun için yetkin yok!")
		return false
	end

	local element = localPlayer

	if localPlayer:getOccupiedVehicle() then element = localPlayer:getOccupiedVehicle()	end
	element:setPosition(
		switch(direction) {
			case "F" (element.position + element.matrix.forward);
			case "B" (element.position - element.matrix.forward);
			case "R" (element.position + element.matrix.right);
			case "L" (element.position - element.matrix.right);
			case "U" (element.position + Vector3(0, 0, 1));
			case "D" (element.position - Vector3(0, 0, 1));
		}
	)
end

function AdminGUI:refreshButtons()
	for index, btn in pairs(self.m_adminButton) do
		if localPlayer:getRank() < ADMIN_RANK_PERMISSION[btn.func] then
			btn:setEnabled(false)
		else
			if AdminGUI.playerFunctions[btn.func] then
				if self.m_SelectedPlayer then
					btn:setEnabled(true)
				else
					btn:setEnabled(false)
				end
			else
				btn:setEnabled(true)
			end
		end
	end
end

function AdminGUI:onOfflineButtonClick(func)
	if not self.m_PlayersOfflineGrid:getSelectedItem() or not self.m_PlayersOfflineGrid:getSelectedItem().name then
		ErrorBox:new(_"Oyuncu seçilmedi!")
		return
	end
	local selectedPlayer = self.m_PlayersOfflineGrid:getSelectedItem().name

	if func == "offlineTimeban" then
		AdminInputBox:new(
			_("%s adlı oyuncuyu süreli yasakla", selectedPlayer),
			_"Süre (saat):",
			function (reason, duration)
				triggerServerEvent("adminOfflinePlayerFunction", root, func, selectedPlayer, reason, duration)
			end)
	elseif func == "offlinePermaban" then
		InputBox:new(_("%s adlı oyuncuyu kalıcı yasakla", selectedPlayer),
				_("%s adlı oyuncuyu hangi nedenle kalıcı yasaklamak istiyorsun?", selectedPlayer),
				function (reason)
					triggerServerEvent("adminOfflinePlayerFunction", root, func, selectedPlayer, reason)
				end)
	elseif func == "offlineUnban" then
		InputBox:new(
				_("%s adlı oyuncunun yasağını kaldır", selectedPlayer),
				_("%s adlı oyuncunun yasağını hangi nedenle kaldırmak istiyorsun?", selectedPlayer),
				function (reason)
					triggerServerEvent("adminOfflinePlayerFunction", root, func, selectedPlayer, reason)
				end)
	elseif func == "offlineNickchange" then
		InputBox:new(_("%s adlı oyuncunun adını değiştir", selectedPlayer),
				_("%s adlı oyuncuya hangi adı vermek istiyorsun?", selectedPlayer),
				function (newName)
					if newName then
						triggerServerEvent("adminOfflinePlayerFunction", root, func, selectedPlayer, newName)
					end
				end)
	elseif func == "offlineWarn" then
		WarnManagement:new(selectedPlayer, "offline", self)
		self:close()
	elseif func == "offlinePrison" then
		AdminInputBox:new(
			_("%s adlı oyuncuyu çevrimdışıyken admin hapsine gönder", selectedPlayer),
			_"Süre (dakika):",
			function (reason, duration)
				if reason and duration then
					triggerServerEvent("adminOfflinePlayerFunction", root, func, selectedPlayer, reason, duration)
				else
					ErrorBox:new("Neden veya süre girilmedi!")
				end
			end)
	elseif func == "offlineUnPrison" then
		QuestionBox:new(
			_("%s adlı oyuncu çevrimdışıyken admin hapsinden çıkarılsın mı?", selectedPlayer),
			function ()
				triggerServerEvent("adminOfflinePlayerFunction", root, func, selectedPlayer)
			end)
	elseif func == "offlineModsBan" then
		AdminInputBox:new(
			_("%s adlı oyuncunun modlarını yasakla", selectedPlayer),
			_"Süre (gün): (0 = kalıcı)",
			function (reason, duration)
				if reason and duration then
					triggerServerEvent("adminOfflinePlayerFunction", root, func, selectedPlayer, reason, duration)
				else
					ErrorBox:new("Neden veya süre girilmedi!")
				end
			end)
	elseif func == "offlineRemoveModsBan" then
		InputBox:new(
			_("%s adlı oyuncunun mod yasağını kaldır", selectedPlayer),
			_("%s için modlara hangi nedenle yeniden izin vermek istiyorsun?", selectedPlayer),
			function (reason)
				if reason then
					triggerServerEvent("adminOfflinePlayerFunction", root, func, selectedPlayer, reason)
				else
					ErrorBox:new("Süre girilmedi!")
				end
			end)	
		
	end
end

function AdminGUI:onPlayerButtonClick(func)
	if not self.m_SelectedPlayer then
		ErrorBox:new(_"Oyuncu seçilmedi!")
		return
	end

	if func == "showVehicles" then
		AdminVehicleGUI:new(self.m_SelectedPlayer, self)
		self:close()
	elseif func == "showGroupVehicles" then
		AdminVehicleGUI:new(self.m_SelectedPlayer, self, true)
		self:close()
	elseif func == "gethere" or func == "goto" or func == "spect" or func == "freeze" then
		triggerServerEvent("adminPlayerFunction", root, func, self.m_SelectedPlayer)
	elseif func == "rkick" then
		InputBox:new(_("%s adlı oyuncuyu at", self.m_SelectedPlayer:getName()),
				_("%s adlı oyuncuyu sunucudan hangi nedenle atmak istiyorsun?", self.m_SelectedPlayer:getName()),
				function (reason)
					if reason then
						triggerServerEvent("adminPlayerFunction", root, func, self.m_SelectedPlayer, reason)
					else
						ErrorBox:new("Neden girilmedi!")
					end
				end)
	elseif func == "prison" then
		AdminInputBox:new(
				_("%s adlı oyuncuyu admin hapsine gönder", self.m_SelectedPlayer:getName()),
				_"Süre (dakika):",
				function (reason, duration)
					if reason and duration then
						triggerServerEvent("adminPlayerFunction", root, func, self.m_SelectedPlayer, reason, duration)
					else
						ErrorBox:new("Neden veya süre girilmedi!")
					end
				end)
	elseif func == "unprison" then
		QuestionBox:new(
				_("%s adlı oyuncu admin hapsinden çıkarılsın mı?", self.m_SelectedPlayer:getName()),
				function ()
					triggerServerEvent("adminPlayerFunction", root, func, self.m_SelectedPlayer)
				end)
	elseif func == "timeban" then
		AdminInputBox:new(
				_("%s adlı oyuncuyu süreli yasakla", self.m_SelectedPlayer:getName()),
				_"Süre (saat):",
				function (reason, duration)
					if reason and duration then
						triggerServerEvent("adminPlayerFunction", root, func, self.m_SelectedPlayer, reason, duration)
					else
						ErrorBox:new("Neden veya süre girilmedi!")
					end
				end)
	elseif func == "warn" then
				WarnManagement:new(self.m_SelectedPlayer, "online", self)
				self:close()
	elseif func == "permaban" then
		InputBox:new(_("%s adlı oyuncuyu kalıcı yasakla", self.m_SelectedPlayer:getName()),
				_("%s adlı oyuncuyu hangi nedenle kalıcı yasaklamak istiyorsun?", self.m_SelectedPlayer:getName()),
				function (reason)
					if reason then
						triggerServerEvent("adminPlayerFunction", root, func, self.m_SelectedPlayer, reason)
					end
				end)
	elseif func == "setCompany" then
		local companyTable = {[0] = "Şirket yok", [1] = "Fahrschule", [2] = "Mech & Tow", [3] = "San News", [4] = "Public Transport"}
		ChangerBoxWithCheck:new(_"Şirket ata",
				_"Lütfen istediğin şirketi seç:",companyTable, {0, 1, 2, 3, 4, 5}, "Birlik geçmişine işlensin mi?",
				function (companyId, rank, state)
					if state then
						HistoryUninviteGUI:new(function(internal, external)
							triggerServerEvent("adminSetPlayerCompany", root, self.m_SelectedPlayer, companyId, rank, internal, external)
						end)
					else
						triggerServerEvent("adminSetPlayerCompany", root, self.m_SelectedPlayer, companyId, rank)
					end
				end)
	elseif func == "setFaction" then
		local factionTable = FactionManager:getSingleton():getFactionNames()
		factionTable[0] = "Birlik yok"
		ChangerBoxWithCheck:new(_"Birlik ata",
				_"Lütfen istediğin birliği seç:",factionTable, {0, 1, 2, 3, 4, 5, 6}, "Birlik geçmişine işlensin mi?",
				function (factionId, rank, state)
					if state then
						HistoryUninviteGUI:new(function(internal, external)
							triggerServerEvent("adminSetPlayerFaction", root, self.m_SelectedPlayer, factionId, rank, internal, external)
						end)
					else
						triggerServerEvent("adminSetPlayerFaction", root, self.m_SelectedPlayer, factionId, rank)
					end
				end)
	elseif func == "nickchange" then
		InputBox:new(_("%s adlı oyuncunun adını değiştir", self.m_SelectedPlayer:getName()),
				_("%s adlı oyuncuya hangi adı vermek istiyorsun?", self.m_SelectedPlayer:getName()),
				function (newName)
					if newName then
						triggerServerEvent("adminPlayerFunction", root, func, self.m_SelectedPlayer, newName)
					end
				end)
	elseif func == "modsBan" then
		AdminInputBox:new(
				_("%s adlı oyuncunun modlarını yasakla", self.m_SelectedPlayer:getName()),
				_"Süre (gün): (0 = kalıcı)",
				function (reason, duration)
					if reason and duration then
						triggerServerEvent("adminPlayerFunction", root, func, self.m_SelectedPlayer, reason, duration)
					else
						ErrorBox:new("Neden veya süre girilmedi!")
					end
				end)
	elseif func == "removeModsBan" then
		InputBox:new(_("%s adlı oyuncunun mod yasağını kaldır", self.m_SelectedPlayer:getName()),
				_("%s için modlara hangi nedenle yeniden izin vermek istiyorsun?", self.m_SelectedPlayer:getName()),	
				function (reason)
					if reason then
						triggerServerEvent("adminPlayerFunction", root, func, self.m_SelectedPlayer, reason)
					else
						ErrorBox:new("Süre girilmedi!")
					end
				end)	
		
	end
end

function AdminGUI:onGeneralButtonClick(func)
	if func == "respawnCompany" then
		local companyTable = {[1] = "Fahrschule", [2] = "Mech & Tow", [3] = "San News", [4] = "Public Transport"}
		ChangerBox:new(_"Şirket araçlarını yenile",
				_"Lütfen istediğin şirketi seç:",companyTable,
				function (companyId)
					triggerServerEvent("adminRespawnCompanyVehicles", root, companyId)
				end)
	elseif func == "respawnFaction" then
		local factionTable = FactionManager:getSingleton():getFactionNames()
		ChangerBox:new(_"Birlik araçlarını yenile",
				_"Lütfen istediğin birliği seç:",factionTable,
				function (factionId)
					triggerServerEvent("adminRespawnFactionVehicles", root, factionId)
				end)
	elseif func == "syncForum" then
		ForumPermissionsGUI:new()
	elseif func == "aduty" or func == "smode" or func == "clearchat" or func == "clearAd" or func == "resetAction" then
		triggerServerEvent("adminTriggerFunction", root, func)
	elseif func == "loginFix" then
		triggerServerEvent("adminLoginFix", localPlayer, self.m_PlayerID:getText())
	elseif func == "vehicleMenu" then
		self:close()
		VehicleTuningTemplateGUI:getSingleton():open()
	elseif func == "transactionMenu" then
		self:close()
		AdminTransactionGUI:new()
	elseif func == "multiAccountMenu" then
		self:close()
		MultiAccountWindow:new()
	elseif func == "serialAccountMenu" then
		self:close()
		SerialAccountsGUI:new()
	elseif func == "respawnRadius" then
		local radius = self.m_RespawnRadius:getText()
		if radius and tonumber(radius) and tonumber(radius) > 0 then
			triggerServerEvent("adminTriggerFunction", root, func, radius)
		else
			ErrorBox:new(_"Lütfen geçerli bir değer gir!")
		end
	elseif func == "adminAnnounce" then
		local announceString = self.m_AdminAnnounceText:getText()
		if announceString ~= "" and #announceString > 0 then
			QuestionBox:new(
					_"Admin duyurusu gönderilsin mi?",
					function ()
						triggerServerEvent("adminTriggerFunction", root, func, announceString)
						self.m_AdminAnnounceText:setText(" ")
					end)
		else
			ErrorBox:new(_"Lütfen geçerli bir değer gir!")
		end
	elseif func == "eventMoneyDeposit" or func == "eventMoneyWithdraw" then
		local reason = self.m_EventReasonEdit:getText()
		local amount = tonumber(self.m_EventMoneyEdit:getText())
		if reason and string.len(reason) >= 3 and amount and amount > 0 then
			triggerServerEvent("adminTriggerFunction", root, func, amount, reason)
		else
			ErrorBox:new("Neden veya tutar girilmedi!")
		end
	elseif func == "event" then
		self:close()
		AdminEventGUI:getSingleton():open()
	elseif func == "pedMenu" then
		self:close()
		AdminPedGUI:getSingleton():open()
	elseif func == "playerHistory" then
		self:close()
		HistoryPlayerGUI:new(AdminGUI)
	elseif func == "eventGangwarMenu" then
		self:close()
		GangwarDebugGUI:new(AdminGUI)
	elseif func == "fireMenu" then
		self:close()
		AdminFireGUI:getSingleton():open()
	elseif func == "vehicleTexture" then
		self:close()
		TexturePreviewGUI:getSingleton():openAdmin()
	elseif func == "checkOverlappingVehicles" then
		triggerServerEvent("checkOverlappingVehicles", localPlayer)
	elseif func == "gotocords" then
		local x, y, z = self.m_EditPosX:getText(), self.m_EditPosY:getText(), self.m_EditPosZ:getText()
		if x and y and z and tonumber(x) and tonumber(y) and tonumber(z) then
			local pos = {x, y, z}
			triggerServerEvent("adminTriggerFunction", root, func, pos)
		else
			ErrorBox:new("Geçersiz koordinat")
		end
	elseif func == "leaderBanMenu" then
		self:close()
		AdminLeaderBanGUI:new()
	end
end

addEventHandler("showAdminMenu", root,
	function(...)
		--if AdminGUI:getSingleton() then delete(AdminGUI:getSingleton()) end
		AdminGUI:getSingleton(...):show()
	end
)

AdminInputBox = inherit(GUIForm)

function AdminInputBox:constructor(title, durationText, callback)
	GUIForm.constructor(self, screenWidth/2 - screenWidth*0.4/2, screenHeight/2 - screenHeight*0.2/2, screenWidth*0.4, screenHeight*0.2)

	self.m_Window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, title, true, true, self)
	GUILabel:new(self.m_Width*0.01, self.m_Height*0.24, self.m_Width*0.5, self.m_Height*0.17, durationText, self.m_Window)
	self.m_DurationBox = GUIEdit:new(self.m_Width*0.5, self.m_Height*0.24, self.m_Width*0.45, self.m_Height*0.2, self.m_Window)
	self.m_DurationBox:setNumeric(true, true)
	GUILabel:new(self.m_Width*0.01, self.m_Height*0.46, self.m_Width*0.5, self.m_Height*0.17, _"Neden:", self.m_Window)
	self.m_ReasonBox = GUIEdit:new(self.m_Width*0.5, self.m_Height*0.46, self.m_Width*0.45, self.m_Height*0.2, self.m_Window)
	self.m_SubmitButton = GUIButton:new(self.m_Width*0.5, self.m_Height*0.75, self.m_Width*0.45, self.m_Height*0.2, _"Onayla", self.m_Window):setBackgroundColor(Color.Green):setBarEnabled(true)

	self.m_SubmitButton.onLeftClick =
	function()
		if callback then
			callback(self.m_ReasonBox:getText(), tonumber(self.m_DurationBox:getText()))
		end
		delete(self)
	end
end

AdminVehicleGUI = inherit(GUIForm)

function AdminVehicleGUI:constructor(player, adminGui, isGroup)
	self.m_Player = player
	self.m_AdminGui = adminGui
	GUIForm.constructor(self, screenWidth/2-500/2, screenHeight/2-300/2, 500, 300)
	self.m_Window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, _("%s adlı oyuncunun araçları", isGroup and (player:getGroupName() and player:getGroupName() or "-") or player:getName()), true, true, self)
	self.m_Window:addBackButton(function () AdminGUI:getSingleton():show() end)
	self.m_VehiclesGrid = GUIGridList:new(10, 40, 300, 250, self.m_Window)
	self.m_VehiclesGrid:addColumn(_"Name", 0.5)
	self.m_VehiclesGrid:addColumn(_"Konum", 0.5)

	self.m_portHere = GUIButton:new(320, 40, 170, 30, _"Aracı yanıma getir",  self):setBackgroundColor(Color.Orange):setFontSize(1)
	self.m_portTo = GUIButton:new(320, 80, 170, 30, _"araca ışınlan",  self):setBackgroundColor(Color.Orange):setFontSize(1)
	self.m_portHere.onLeftClick = function()
		if not self.m_VehiclesGrid:getSelectedItem() then
			ErrorBox:new(_"Araç seçilmedi!")
			return
		end
		triggerServerEvent("adminPortVehicle", localPlayer, self.m_VehiclesGrid:getSelectedItem().VehicleElement)
	end
	self.m_portTo.onLeftClick = function()
		if not self.m_VehiclesGrid:getSelectedItem() then
			ErrorBox:new(_"Araç seçilmedi!")
			return
		end
		triggerServerEvent("adminPortToVehicle", localPlayer, self.m_VehiclesGrid:getSelectedItem().VehicleElement)
	end

	addRemoteEvents{"adminVehicleRetrieveInfo"}
	addEventHandler("adminVehicleRetrieveInfo", root, bind(self.Event_vehicleRetrieveInfo, self))

	triggerServerEvent("adminGetPlayerVehicles", localPlayer, player, isGroup)
end

function AdminVehicleGUI:Event_vehicleRetrieveInfo(vehiclesInfo)
	if vehiclesInfo then
		self.m_VehiclesGrid:clear()
		for vehicleId, vehicleInfo in pairs(vehiclesInfo) do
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
			local item = self.m_VehiclesGrid:addItem(element:getName(), positionType)
			item.VehicleId = vehicleId
			item.VehicleElement = element
			item.PositionType = vehicleInfo[2]
		end
	end
end


WarnManagement = inherit(GUIForm)

function WarnManagement:constructor(player, type, adminGui)
	self.m_Player = player
	self.m_Name = isElement(player) and player:getName() or player
	self.m_AdminGui = adminGui or false
	GUIForm.constructor(self, screenWidth/2-750/2, screenHeight/2-270/2, 750, 270)
	self.m_Window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, _("%s adlı oyuncunun uyarıları", isElement(player) and player:getName() or player), true, true, self)
	self.m_Window:deleteOnClose(true)
	self.m_Type = type

	if self.m_AdminGui then
		self.m_Window:addBackButton(function () AdminGUI:getSingleton():show() end)
		self.m_addWarn = GUIButton:new(10, 235, self.m_Width/2-15, 30, _"Uyar",  self):setBackgroundColor(Color.Orange):setFontSize(1)
		self.m_addWarn.onLeftClick = bind(self.addWarn, self)
		self.m_removeWarn = GUIButton:new(self.m_Width/2+5, 235, self.m_Width/2-15, 30, _"Uyarıyı sil",  self):setBackgroundColor(Color.Red):setFontSize(1)
		self.m_removeWarn.onLeftClick = bind(self.removeWarn, self)
	else
		self.m_Window:addBackButton(function () SelfGUI:getSingleton():show() end)
	end

	if type == "online" then
		self:loadWarns()
	else
		self.m_loadOfflineWarns = bind(self.loadWarns, self)
		addEventHandler("adminReceiveOfflineWarns", root, self.m_loadOfflineWarns)
		triggerServerEvent("adminGetOfflineWarns", localPlayer, player)
	end


end

function WarnManagement:destructor()
	GUIForm.destructor(self)
	if self.m_Type == "offline" then
		removeEventHandler("adminReceiveOfflineWarns", root, self.m_loadOfflineWarns)
	end
end

function WarnManagement:removeWarn()
	if not self.m_WarnGrid:getSelectedItem() then
		ErrorBox:new(_"Uyarı seçilmedi!")
		return
	end
	if self.m_Type == "online" then
		triggerServerEvent("adminPlayerFunction", root, "removeWarn", self.m_Player, self.m_WarnGrid:getSelectedItem().Id)
		setTimer(function()
			self:loadWarns()
		end	,500, 1)
	elseif self.m_Type == "offline" then
		triggerServerEvent("adminOfflinePlayerFunction", root, "removeOfflineWarn", self.m_Player, self.m_WarnGrid:getSelectedItem().Id)
		triggerServerEvent("adminGetOfflineWarns", localPlayer, self.m_Player)
	end
end

function WarnManagement:addWarn()
	AdminInputBox:new(
		_("%s adlı oyuncuyu uyar", self.m_Name),
		_"Süre (gün):",
		function (reason, duration)
			if reason and duration then
				if self.m_Type == "online" then
					triggerServerEvent("adminPlayerFunction", root, "warn", self.m_Player, reason, duration)
					setTimer(function()
						self:loadWarns()
					end	,500, 1)
				elseif self.m_Type == "offline" then
					triggerServerEvent("adminOfflinePlayerFunction", root, "offlineWarn", self.m_Player, reason, duration)
					triggerServerEvent("adminGetOfflineWarns", localPlayer, self.m_Player)
				end
			else
				ErrorBox:new("Geçersiz süre veya neden!")
			end
		end)
end


function WarnManagement:loadWarns(result)
	if self.m_WarnGrid then delete(self.m_WarnGrid) end
	if self.m_NoWarnLabel then delete(self.m_NoWarnLabel) end

	if result or #self.m_Player:getPublicSync("Warns") > 0 then
		self.m_WarnGrid = GUIGridList:new(10, 40, self.m_Width-20, 180, self)
		self.m_WarnGrid:addColumn(_"Neden", 0.25)
		self.m_WarnGrid:addColumn(_"Admin", 0.25)
		self.m_WarnGrid:addColumn(_"Tarih", 0.25)
		self.m_WarnGrid:addColumn(_"Bitiş", 0.25)
		local item
		for index, row in pairs(result or self.m_Player:getPublicSync("Warns")) do
			item = self.m_WarnGrid:addItem(row.reason, row.adminName, getOpticalTimestamp(row.created), getOpticalTimestamp(row.expires))
			item.Id = row.Id
		end
		if self.m_AdminGui then
			self.m_removeWarn:setEnabled(true)
		end
	else
		self.m_NoWarnLabel = GUILabel:new(10,115,self.m_Width-20,30, _("%s adlı oyuncunun uyarısı yok!", self.m_Name), self):setAlignX("center")
		if self.m_AdminGui then
			self.m_removeWarn:setEnabled(false)
		end
	end
end

function WarnManagement:onShow()
	SelfGUI:getSingleton():addWindow(self)
end

function WarnManagement:onHide()
	SelfGUI:getSingleton():removeWindow(self)
end
