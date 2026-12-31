-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/DrivingSchoolTheoryGUI.lua
-- *  PURPOSE:     DrivingSchoolTheoryGUI
-- *
-- ****************************************************************************
DrivingSchoolTheoryGUI = inherit(GUIForm)
inherit(Singleton, DrivingSchoolTheoryGUI)

addRemoteEvents{"showDrivingSchoolTest"}

--// CONSTANTS //
local width,height = screenWidth*0.4,screenHeight*0.4
local TEXT_INFO = "B sınıfı ehliyetin teori sınavına hoş geldin.\nSana 10 soru sorulacak. Yanlış cevaplar hata puanı yazar; 10 hata puanını geçersen kalırsın. Sonucu sınav bitince hemen görürsün."
-- soru, dört cevap, hata puanı, doğru cevabın sırası
local QUESTIONS =
{
	{"Los Santos içinde en çok kaç km/sa hızla gidebilirsin?","30 km/sa","50 km/sa","80 km/sa","120 km/sa",3,3},
	{"Sağdan sollama ne zaman serbesttir?","Otoyolda","Şehir içinde çok şeritli yolda","Her yerde","Şehir dışında",3,2},
	{"Hangi durumda araç kullanabilirsin?","Alkollüyken","Ayıkken","Uyuşturucu etkisindeyken",nil,3,2},
	{"Işığı ve levhası olmayan kavşakta kim önce geçer?","İlk gelen","En hızlı gelen","Sağdan gelen","Korna çalan",5,3},
	{"Aracını nereye park edebilirsin?","Yolun ortasına","Bina girişlerinin önüne","Kural yok, istediğin yere","Park yerlerine",4,4},
	{"Trafikte en çok kime dikkat etmelisin?","Kamyon şoförlerine","Otomobil sürücülerine","Yayalara",nil,5,3},
	{"Hava karardığında ne yapmalısın?","İyi bir kahvaltı","Aracın farlarını açmak","Uyanık kalmak için yüksek sesle müzik dinlemek","Hızlı gitmek",3,2},
	{"Aracında insan taşırken hangisi yasaktır?","Tavanda ya da kaputta taşımak","Koltukta taşımak",nil,nil,5,1},
	{"Tehlikeli bir kavşaktan nasıl geçersin?","Hızla","Yavaş ve dikkatli","Durmadan korna çalarak","Kavşaklara hiç girmem",4,2},
	{"Hangisi trafikte yasaktır?","Sağa dönmek","Sakin sürmek","Korna çalmak","Patinaj çekmek",4,4},
	{"Kaza yaparsan ne yaparsın?","Durur, olayı karşı tarafla çözerim","Yoluma devam ederim","Karşı tarafa söverim",nil,4,1},
	{"Polis aracı dur işareti verirse ne yaparsın?","Yavaşça devam ederim","Hızlanırım","Sağa çekip dururum","Görmezden gelirim",4,3},
	{"Trafik kontrolünde nasıl davranırsın?","Memura saygılı davranırım","Hakaret ederim","Silah çekerim","Kaçarım",4,1},
	{"Memur ehliyetini görmek isterse ne yaparsın?","Vermem","Ehliyetimi gösteririm",nil,nil,4,2},
}

function DrivingSchoolTheoryGUI:constructor(type, ped)
	GUIForm.constructor(self, screenWidth/2-width/2, screenHeight/2 - height/2, width,height, false, false, ped)
	self.m_Window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, "Teori sınavı", true, true, self)
	self.m_Window:toggleMoving(false)
	self.m_Window:deleteOnClose(true)
	self.m_Text = GUILabel:new( self.m_Width*0.05, self.m_Height*0.2, self.m_Width*0.9,self.m_Height, TEXT_INFO, self):setFont(VRPFont(24))
	self.m_Text:setAlignX( "left" )
	self.m_Text:setAlignY( "top" )
	self.m_StartButton = GUIButton:new( self.m_Width*0.3, self.m_Height*0.7 , self.m_Width*0.4,self.m_Height*0.1, "Başla", self)
	self.m_StartButton.onLeftClick = function()

		self.m_Text:delete(); self.m_StartButton:delete(); self:nextQuestion();
	end
	self.m_QuestionsDone = {}
	self.m_QuestionCounter = 0
	self.m_ErrPoints = 0

end

function DrivingSchoolTheoryGUI:destructor()
	GUIForm.destructor(self)
	if not self.m_Success then
		triggerServerEvent("drivingSchoolPassTheory",localPlayer, false)
	end
end

function DrivingSchoolTheoryGUI:submitQuestion( pQuestion )
	self.m_QuestionsDone[pQuestion] = true
	local iAnswer = QUESTIONS[pQuestion][7]
	local iChecked
	for i = 1,4 do
		if self.m_QuestionButtons[i] and self.m_QuestionButtons[i]:isChecked() then
			iChecked = i
			break
		end
	end
	if iAnswer ~= iChecked then
		self.m_ErrPoints = self.m_ErrPoints + QUESTIONS[pQuestion][6]
	end
	if self.m_QuestionCounter < 10 then
		self:nextQuestion()
	else
		self:showResult()
	end
end

function DrivingSchoolTheoryGUI:nextQuestion()
	if not self.m_SubmitButton then
		self.m_SubmitButton = GUIButton:new( self.m_Width*0.3, self.m_Height*0.9 , self.m_Width*0.4,self.m_Height*0.08, "Devam", self)
	end
	if self.m_QuestionText then
		self.m_QuestionText:delete()
		self.m_QuestionPoints:delete()
		self.m_RBGroup:delete()
	end
	local randomInt = math.random( 1,#QUESTIONS )
	if not self.m_QuestionsDone[randomInt] then
		self.m_QuestionButtons = {	}
		self.m_QuestionCounter = self.m_QuestionCounter + 1
		local question = QUESTIONS[randomInt][1]
		self.m_QuestionPoints = GUILabel:new( self.m_Width*0.025, self.m_Height*0.15, 50, 2, QUESTIONS[randomInt][6].." puan" ,self.m_Window):setFont(VRPFont(22))
		self.m_QuestionPoints:setAlignX( "left" )
		self.m_QuestionPoints:setAlignY( "top" )
		self.m_QuestionText = GUILabel:new( self.m_Width*0.05, self.m_Height*0.2, self.m_Width*0.9, 28, self.m_QuestionCounter..". "..question ,self.m_Window):setFont(VRPFont(28))
		self.m_QuestionText:setAlignX( "center" )
		self.m_QuestionText:setAlignY( "top" )
		self.m_RBGroup = GUIRadioButtonGroup:new(self.m_Width*0.1, self.m_Height*0.4, self.m_Width*0.09, self.m_Height*0.4 ,self)
		for i =1,4 do
			if QUESTIONS[randomInt][1+i] then
				self.m_QuestionButtons[i] = GUIRadioButton:new(0, self.m_Height*0.11*(i-1), self.m_Width*0.9,  self.m_Height*0.1,QUESTIONS[randomInt][1+i]  , self.m_RBGroup)
			end
		end
		self.m_SubmitButton.onLeftClick = function() self:submitQuestion( randomInt ) end
	else return self:nextQuestion()
	end
end

function DrivingSchoolTheoryGUI:showResult()
	if self.m_SubmitButton then
		self.m_SubmitButton:delete()
	end
	if self.m_QuestionText then
		self.m_QuestionText:delete()
		self.m_RBGroup:delete()
	end
	if self.m_ErrPoints <= 10 then
		self.m_ResultText = GUILabel:new( self.m_Width*0.05, self.m_Height*0, self.m_Width*0.9,self.m_Height,"Tebrikler, geçtin! Hata puanı: "..self.m_ErrPoints,self):setFont(VRPFont(30))
		self.m_ResultText:setAlignX( "center" )
		self.m_ResultText:setAlignY( "center" )
		self.m_ResultText:setColor(Color.Green)
		triggerServerEvent("drivingSchoolPassTheory",localPlayer, true)
		self.m_Success = true
	else
		self.m_ResultText = GUILabel:new( self.m_Width*0.05, self.m_Height*0, self.m_Width*0.9,self.m_Height,"Kaldın! Hata puanı: "..self.m_ErrPoints,self ):setFont(VRPFont(30))
		self.m_ResultText:setAlignX( "center" )
		self.m_ResultText:setAlignY( "center" )
		self.m_ResultText:setColor(Color.Red)
		triggerServerEvent("drivingSchoolPassTheory",localPlayer, false)
	end
end


addEventHandler("showDrivingSchoolTest", localPlayer,
	function(type, ped)
		DrivingSchoolTheoryGUI:new(type, ped)
	end
)

addEventHandler("hideDrivingSchoolTheoryGUI", localPlayer,
	function()
		DrivingSchoolTheoryGUI:getSingleton():delete()
	end
)
