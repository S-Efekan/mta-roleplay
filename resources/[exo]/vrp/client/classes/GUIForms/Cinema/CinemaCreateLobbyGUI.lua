-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/Cinema/CinemaCreateLobbyGUI.lua
-- *  PURPOSE:     CinemaCreateLobbyGUI class
-- *
-- ****************************************************************************

CinemaCreateLobbyGUI = inherit(GUIForm)
inherit(Singleton, CinemaCreateLobbyGUI)

function CinemaCreateLobbyGUI:constructor(position)
    GUIWindow.updateGrid()
	self.m_Width = grid("x", 8)
    self.m_Height = grid("y", 12)
    
	GUIForm.constructor(self, screenWidth/2-self.m_Width/2, screenHeight/2-self.m_Height/2, self.m_Width, self.m_Height, true, false, position)
	
	self.m_CreateLobbyWindow = GUIWindow:new(0, 0, self.m_Width, self.m_Height, _"Sinema odası oluştur", true, true, self)

    self.m_CreateLobbyNameLabel = GUIGridLabel:new(2, 1, 5, 1, _"Lobby Name:", self.m_CreateLobbyWindow)
    self.m_CreateLobbyNameEdit  = GUIGridEdit:new(2, 2, 5, 1, self.m_CreateLobbyWindow)
    self.m_CreateLobbyNameEdit:setCaption(_"Name")

    self.m_CreateLobbyPasswordLabel = GUIGridLabel:new(2, 3, 5, 1, _"Şifre:", self.m_CreateLobbyWindow)
    self.m_CreateLobbyPasswordEdit  = GUIGridEdit:new(2, 4, 5, 1, self.m_CreateLobbyWindow)
    self.m_CreateLobbyPasswordEdit:setCaption(_"Şifre")
    self.m_CreateLobbyPasswordEdit:setMasked(_"*")

    self.m_CreateLobbySetting1Label   = GUIGridLabel:new(2, 6, 5, 1, _"Video ekleme:", self.m_CreateLobbyWindow)
	self.m_CreateLobbySetting1Changer = GUIGridChanger:new(2, 7, 5, 1, self.m_CreateLobbyWindow)
    self.m_CreateLobbySetting1Changer:addItem(_"Yalnız kurucu")
    self.m_CreateLobbySetting1Changer:addItem(_"Alle")

    self.m_CreateLobbySetting2Label   = GUIGridLabel:new(2, 8, 5, 1, _"Oynatma / kaldırma:", self.m_CreateLobbyWindow)
	self.m_CreateLobbySetting2Changer = GUIGridChanger:new(2, 9, 5, 1, self.m_CreateLobbyWindow)
    self.m_CreateLobbySetting2Changer:addItem(_"Yalnız kurucu")
    self.m_CreateLobbySetting2Changer:addItem(_"Alle")

    self.m_CreateLobbyButton = GUIGridButton:new(2, 11, 5, 1, _"Oda oluştur", self.m_CreateLobbyWindow)
    self.m_CreateLobbyButton:setBackgroundColor(Color.Green)

    self.m_CreateLobbyButton.onLeftClick = 
    function() 
        local lobbyName     = self.m_CreateLobbyNameEdit:getText()
        local lobbyPassword = self.m_CreateLobbyPasswordEdit:getText()
        local settingVideoAddHostOnly = self.m_CreateLobbySetting1Changer:getIndex()
        local settingManageVideoHostOnly = self.m_CreateLobbySetting2Changer:getIndex()

        if #lobbyName > 20 then
            ErrorBox:new(_"Oda adı çok uzun!")
            return
        end

        if #lobbyPassword > 20 then    
            ErrorBox:new(_"Şifre çok uzun!")
            return
        end

        if #lobbyName == 0 then
            lobbyName = _("%s adlı oyuncunun odası", localPlayer:getName())
        end        
    
        local settingVideoAddHostOnly = (settingVideoAddHostOnly == _"Yalnız kurucu")
        local settingManageVideoHostOnly = (settingManageVideoHostOnly == _"Yalnız kurucu")
        
        CinemaManager:getSingleton():createLobby(lobbyName, lobbyPassword, settingVideoAddHostOnly, settingManageVideoHostOnly)    
        CinemaManager:getSingleton():closeGUI() 
    end
end    

function CinemaCreateLobbyGUI:destructor()
    GUIForm.destructor(self)
end