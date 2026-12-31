-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUITabPanel.lua
-- *  PURPOSE:     GUITabPanel class
-- *
-- ****************************************************************************
GUITabPanel = inherit(GUITabControl)

function GUITabPanel:constructor(posX, posY, width, height, parent)
	checkArgs("GUITabControl:constructor", "number", "number", "number", "number")

	GUITabControl.constructor(self, posX, posY, width, height, parent)
end

function GUITabPanel:addTab(tabName, small)
	local height = small and 20 or 30
	local tabButton = GUIButton:new(#self.m_Tabs * 110, 0, 110, height, tabName or "", self):setBarEnabled(false)

	tabButton:setColor(Color.Soluk)
	tabButton:setBackgroundColor(Color.Clear):setBackgroundHoverColor(Color.Clear):setHoverColor(Color.White)
	self.m_TabHeight = height
	tabButton:setFontSize(1)
	tabButton:setFont(VRPFont(small and 23 or 25))
	if small then tabButton:setAlign("center", "top") end

	local tabStripe = GUIRectangle:new(0, height-(small and 2 or 3), 110, small and 2 or 3, Color.Clear, tabButton)

	local id = #self.m_Tabs+1
	tabButton.onLeftClick = function()
		self:forceTab(id)
	end

	self.m_Tabs[id] = GUIElement:new(0, height, self.m_Width, self.m_Height-height, self)
	self.m_Tabs[id].TabIndex = id
	self.m_Tabs[id].TabButton = tabButton
	self.m_Tabs[id].TabAccentStripe = tabStripe
	if id ~= 1 then
		self.m_Tabs[id]:setVisible(false)
	else
		self.m_CurrentTab = 1
		tabStripe:setColor(Color.Accent)
		tabButton:setColor(Color.White)
	end

	self.m_Tabs[id].setEnabled = function(instance, enabled)
		instance.TabButton:setEnabled(enabled, true)
		if enabled then
			if self.m_Tabs[self.m_CurrentTab] ~= instance then
				instance.TabButton:setColor(Color.Soluk)
			end
		end
	end
	return self.m_Tabs[id]
end

function GUITabPanel:resizeTabs()
	local count = #self.m_Tabs
	for id, instance in pairs(self.m_Tabs) do
		self.m_Tabs[id].TabButton:setPosition(self.m_Width/count*(id-1))
		self.m_Tabs[id].TabButton:setSize(self.m_Width/count)
		self.m_Tabs[id].TabAccentStripe:setSize(self.m_Width/count)
	end
end

function GUITabPanel:drawThis()
	-- Draw the background
	-- Pencerenin içindeyken zemini pencere çizer
	if not instanceof(self.m_Parent, GUIWindow) and not instanceof(self.m_Parent, GUITabPanel) then
		dxKutu(self.m_AbsoluteX, self.m_AbsoluteY, self.m_Width, self.m_Height, Color.Panel, 8)
	end
	dxDrawRectangle(self.m_AbsoluteX, self.m_AbsoluteY + (self.m_TabHeight or 30) - 1, self.m_Width, 1, Color.Cizgi)
end

function GUITabPanel:forceTab(tabId)
	if not self.m_Tabs[tabId] then return false end
	local tab = self.m_Tabs[tabId]
	self:setTab(tabId)

	for k, v in pairs(self.m_Tabs) do
		if k == tabId then -- set active
			v.TabAccentStripe:setColor(Color.Accent)
			v.TabButton:setColor(Color.White)
		else -- set inactive
			v.TabAccentStripe:setColor(Color.Clear)
			v.TabButton:setColor(Color.Soluk)
		end
	end

	return tab
end

function GUITabPanel:updateGrid()
	grid("reset", true)
	grid("offset", 0)
end
