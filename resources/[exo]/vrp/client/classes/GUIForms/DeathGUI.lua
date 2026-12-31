DeathGUI = inherit(GUIForm)
inherit(Singleton, DeathGUI)

function DeathGUI:constructor(time, callback)
	GUIForm.constructor(self, screenWidth/2-190, screenHeight-140, 380, 92, false)
	GUIRectangle:new(0, 0, self.m_Width, self.m_Height, Color.Panel, self):setKose(8)
	GUILabel:new(20, 12, self.m_Width-40, 38, "Hastanedesin", self):setFont(VRPFont(44, Fonts.Baslik))
	self.m_Seconds = time/1000
	self.m_Timer = setTimer(bind(self.decreaseSeconds, self), 1000, 0)
	self.m_CountdownLabel = GUILabel:new(20, 52, self.m_Width-40, 26, ("%d saniye sonra taburcu olacaksın"):format(self.m_Seconds), self):setColor(Color.Soluk)

	if localPlayer:getInterior() > 0 then setElementInterior(localPlayer,0) end

	setCameraMatrix(1228.87, -1410.61, 43.25, 1228.11, -1410.08, 42.88)

	self.m_Callback = callback
end

function DeathGUI:destructor()
	killTimer(self.m_Timer)
	HUDUI:getSingleton():show()
	GUIForm.destructor(self)
end

function DeathGUI:decreaseSeconds()
	self.m_Seconds = self.m_Seconds-1
	self.m_CountdownLabel:setText(("%d saniye sonra taburcu olacaksın"):format(self.m_Seconds))
	if self.m_Seconds <= 0 then
		delete(self)
		if self.m_Callback then
			self.m_Callback()
		end
	end
end
