-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/JobGUI.lua
-- *  PURPOSE:     Job GUI
-- *
-- ****************************************************************************
JobGUI = inherit(GUIForm)
inherit(Singleton, JobGUI)

function JobGUI:constructor()
	GUIForm.constructor(self, screenWidth/2-300, screenHeight/2-230, 600, 460)

	self.m_Window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, "Meslek", true, true, self)
	self.m_Header = GUIImage:new(16, 46, 568, 138, "files/images/Jobs/HeaderTrashman.png", self.m_Window)
	self.m_InfoArea = GUIScrollableText:new(16, 200, 568, 190, "", 23, self.m_Window)

	self.m_AcceptButton = GUIButton:new(16, 408, 276, 36, "İşe başla", self.m_Window):setFont(VRPFont(27)):setBarEnabled(false):setBackgroundColor(Color.Secili):setColor(Color.SeciliYazi)
	self.m_AcceptButton.onLeftClick = bind(self.AcceptButton_Click, self)
	self.m_DeclineButton = GUIButton:new(308, 408, 276, 36, "Vazgeç", self.m_Window):setFont(VRPFont(27))
	self.m_DeclineButton.onLeftClick = bind(self.DeclineButton_Click, self)
end

-- Çalıştığı mesleğe bakıyorsa düğmeler işten ayrılmaya döner
function JobGUI:setJob(job)
	local calisiyor = localPlayer:getJob() == job
	self.m_Window:setTitleBarText(job:getName())
	self.m_AcceptButton:setText(calisiyor and "Çalışmaya devam et" or "İşe başla")
	self.m_DeclineButton:setText(calisiyor and "İşten ayrıl" or "Vazgeç"):setBackgroundColor(calisiyor and Color.Red or Color.Accent)
end

function JobGUI:setDescription(text)
	self.m_InfoArea:setText(metniDuzle(text))
end

function JobGUI:setHeaderImage(imgPath)
	self.m_Header:setImage(imgPath)
end

function JobGUI:setAcceptCallback(func)
	self.m_AcceptCallback = func
end

function JobGUI:setDeclineCallback(func)
	self.m_DeclineCallback = func
end

function JobGUI:AcceptButton_Click()
	if self.m_AcceptCallback then
		self.m_AcceptCallback()
	end
	self:close()
end

function JobGUI:DeclineButton_Click()
	if self.m_DeclineCallback then
		self.m_DeclineCallback()
	end
	self:close()
end
