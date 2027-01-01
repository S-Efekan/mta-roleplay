-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/Phone/AppNotes.lua
-- *  PURPOSE:     A nicer notes app vong nicigkeit her
-- *
-- ****************************************************************************
AppSkribble = inherit(PhoneApp)
addRemoteEvents{"skribbleReceiveLobbys"}

function AppSkribble:constructor()
	PhoneApp.constructor(self, "Skribble", "IconScribble.png")
end

function AppSkribble:onOpen(form)
	local tabPanel = GUIPhoneTabPanel:new(0, 0, form.m_Width, form.m_Height, form)

	local infoTab = tabPanel:addTab("Info", FontAwesomeSymbols.Info)
	local lobbyTab = tabPanel:addTab("Lobbys", FontAwesomeSymbols.List)
	local createTab = tabPanel:addTab("Oluştur", FontAwesomeSymbols.Plus)

	-- infoTab
	GUILabel:new(10, 10, form.m_Width-20, 50, _"Skribble", infoTab)
	GUILabel:new(10, 60, form.m_Width-20, 30, "Çizim Oyunu çok oyunculu bir çiz ve bil oyunudur. Bir oyuncu bir kelime çizerken diğerleri puan almak için kelimeyi bulmaya çalışır.\nOyun sonunda en çok puanı olan kazanır!", infoTab)

	-- lobbyTab
	GUILabel:new(10, 10, form.m_Width-20, 50, _"Lobbys", lobbyTab)
	self.m_LobbyGrid = GUIGridList:new(10, 60, form.m_Width-20, form.m_Height-120, lobbyTab)
	self.m_LobbyGrid:addColumn(_"Name", .7)
	self.m_LobbyGrid:addColumn(_"S", .1)
	self.m_LobbyGrid:addColumn(_"R", .25)

	local refreshButton = GUIButton:new(form.m_Width-40, 20, 30, 30, FontAwesomeSymbols.Refresh, lobbyTab):setFont(FontAwesome(25)):setFontSize(1):setBarEnabled(false):setBackgroundColor(Color.Primary)
	refreshButton.onLeftClick =
		function()
			triggerServerEvent("skribbleRequestLobbys", localPlayer)
		end

	local infoButton = GUIButton:new(form.m_Width-80, 20, 30, 30, FontAwesomeSymbols.Question, lobbyTab):setFont(FontAwesome(25)):setFontSize(1):setBarEnabled(false):setBackgroundColor(Color.Primary)
	infoButton:setTooltip("  Beyaz = Herkese açık oda\n  Turuncu = Özel oda\n  S = Oyuncu\n  R = Tur\n  Katılmak için çift tıkla", "bottom", true)

	-- createTab
	GUILabel:new(10, 10, form.m_Width-20, 50, _"Oda oluştur", createTab)

	GUILabel:new(10, 60, form.m_Width-20, 30, "Name:", createTab)
	GUILabel:new(10, 130, form.m_Width-20, 30, "Şifre:", createTab)
	GUILabel:new(10, 200, form.m_Width-20, 30, "Turlar:", createTab)

	self.m_Name = GUIEdit:new(10, 85, form.m_Width-20, 30, createTab):setText(("%s odası"):format(localPlayer:getName()))
	self.m_Password = GUIEdit:new(10, 155, form.m_Width-20, 30, createTab):setMasked():setTooltip("Herkese açık oda için boş bırak!", "bottom")
	self.m_Rounds = GUIChanger:new(10, 225, form.m_Width-20, 30, createTab)
	for i = 3, 10 do
		self.m_Rounds:addItem(i)
	end

	GUIButton:new(10, form.m_Height-90, form.m_Width-20, 30, "Oluştur", createTab).onLeftClick =
		function()
			if self.m_Name:getText() and self.m_Name:getText() ~= "" then
				triggerServerEvent("skribbleCreateLobby", localPlayer, self.m_Name:getText(), self.m_Password:getText(), self.m_Rounds:getSelectedItem())
			end
		end

	self.m_ReceiveLobbys = bind(AppSkribble.receiveLobbys, self)
	addEventHandler("skribbleReceiveLobbys", root, self.m_ReceiveLobbys)

	triggerServerEvent("skribbleRequestLobbys", localPlayer)
end

function AppSkribble:onClose()
	removeEventHandler("skribbleReceiveLobbys", root, self.m_ReceiveLobbys)
end

function AppSkribble:receiveLobbys(lobbys)
	self.m_LobbyGrid:clear()

	for id, lobby in pairs(lobbys) do
		local item = self.m_LobbyGrid:addItem(lobby.name, lobby.players, ("%s/%s"):format(lobby.currentRound, lobby.rounds))
		item.onLeftDoubleClick =
			function()
				if lobby.password == "" then
					triggerServerEvent("skribbleJoinLobby", localPlayer, id)
				else
					InputBox:new(_"Şifre gir", _"Bu özel bir oda, lütfen şifreyi gir:",
						function(input)
							if input == lobby.password then
								triggerServerEvent("skribbleJoinLobby", localPlayer, id)
								return
							end

							ErrorBox:new(_"Yanlış şifre!")
						end
					)
				end
			end

		if lobby.password ~= "" then
			item:setColor(Color.Orange)
		end
	end
end
