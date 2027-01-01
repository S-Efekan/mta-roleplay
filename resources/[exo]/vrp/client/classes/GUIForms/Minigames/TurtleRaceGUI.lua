-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        TODO
-- *  PURPOSE:     TODO
-- *
-- ****************************************************************************
TurtleRaceGUI = inherit(GUIForm)
inherit(Singleton, TurtleRaceGUI)

function TurtleRaceGUI:constructor(ped)
	GUIForm.constructor(self, screenWidth/2-270, screenHeight/2-230, 540, 395, true, false, ped)

	self.m_Window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, _"Kaplumbağa yarışı", true, true, self)

	GUILabel:new(5, 30, 540, 25, "Konu yarış ve para olunca kaplumbağalar biçilmiş kaftandır. Saatte 1,8 ile 10 km hızla denizyıldızlarından hızlıdırlar! Kabukları ağırlıklarının yaklaşık %30'udur ve tüm önemli organlarını sarar. Kaplumbağa uzmanı Diana'nın bize ödünç verdiği 6 profesyonelimiz heyecanlı bir yarışa hazır.\nNot: 23 Mayıs Dünya Kaplumbağa Günü'dür!", self.m_Window):setMultiline(true)

	self.m_Turtles = {}
	self.m_Turtles[1] = GUIImage:new(5, 200, 85, 85, "files/images/TurtleRace/Turtle.png", self.m_Window):setColor(Color.Red)
	self.m_Turtles[2] = GUIImage:new(95, 200, 85, 85, "files/images/TurtleRace/Turtle.png", self.m_Window):setColor(Color.Blue)
	self.m_Turtles[3] = GUIImage:new(185, 200, 85, 85, "files/images/TurtleRace/Turtle.png", self.m_Window):setColor(Color.Green)
	self.m_Turtles[4] = GUIImage:new(275, 200, 85, 85, "files/images/TurtleRace/Turtle.png", self.m_Window):setColor(Color.Orange)
	self.m_Turtles[5] = GUIImage:new(365, 200, 85, 85, "files/images/TurtleRace/Turtle.png", self.m_Window):setColor(Color.LightRed)
	self.m_Turtles[6] = GUIImage:new(455, 200, 85, 85, "files/images/TurtleRace/Turtle.png", self.m_Window):setColor(Color.LightBlue)

	GUIImage:new(5, 200, 85, 85, "files/images/TurtleRace/Turtle-body.png", self.m_Window)
	GUIImage:new(95, 200, 85, 85, "files/images/TurtleRace/Turtle-body.png", self.m_Window)
	GUIImage:new(185, 200, 85, 85, "files/images/TurtleRace/Turtle-body.png", self.m_Window)
	GUIImage:new(275, 200, 85, 85, "files/images/TurtleRace/Turtle-body.png", self.m_Window)
	GUIImage:new(365, 200, 85, 85, "files/images/TurtleRace/Turtle-body.png", self.m_Window)
	GUIImage:new(455, 200, 85, 85, "files/images/TurtleRace/Turtle-body.png", self.m_Window)

	GUILabel:new(0, 275, 540, 20, _"(Seçmek için bir kaplumbağaya tıkla)", self.m_Window):setAlignX("center")

	GUILabel:new(5, 300, 230, 30, _"Seçilen kaplumbağa:", self.m_Window)
	self.m_SelectedTurtleLabel = GUILabel:new(235, 300, 50, 30, "-", self.m_Window)

	GUILabel:new(5, 330, 230, 30, _"Bahsin:", self.m_Window)
	self.m_Bet = GUIEdit:new(235, 330, 100, 25, self.m_Window):setNumeric(true, true):setMaxValue(100000)

	for id, turtle in pairs(self.m_Turtles) do
		turtle.onLeftClick =
			function()
				self.m_SelectedTurtle = id
				self.m_SelectedTurtleLabel:setText(id)
			end
	end

	GUILabel:new(5, 360, 400, 30, "Olası kazanç: bahsin 6 katı!", self.m_Window)
	self.m_BetButton = GUIButton:new(self.m_Width - 155, 360, 150, 30, "Bahis yap", self.m_Window):setFontSize(1)
	self.m_BetButton.onLeftClick = bind(self.placeBet, self)
end

function TurtleRaceGUI:placeBet()
	local betMoney = self.m_Bet:getText(true)
	local selectedTurtle = self.m_SelectedTurtle

	if not betMoney then WarningBox:new("Geçersiz giriş!") return end
	if not selectedTurtle then WarningBox:new("Kaplumbağa seçmedin!") return end

	QuestionBox:new(("%s$ tutarını %d numaralı kaplumbağaya yatırmak istediğine emin misin?"):format(betMoney, selectedTurtle),
		function()
			triggerServerEvent("TurtleRaceAddBet", localPlayer, selectedTurtle, betMoney)
		end
	)

	delete(self)
end
