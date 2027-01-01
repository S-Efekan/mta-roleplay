-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/DrivingSchoolChooseLicenseGUI.lua
-- *  PURPOSE:     House GUI class
-- *
-- ****************************************************************************
DrivingSchoolChooseLicenseGUI = inherit(GUIButtonMenu)

function DrivingSchoolChooseLicenseGUI:constructor(target)
	self.m_Target = target
	GUIButtonMenu.constructor(self, "Ehliyet seç")

	self:addItem(_"Otomobil ehliyeti",Color.Green ,
		function()
			triggerServerEvent("drivingSchoolStartLessionQuestion", localPlayer, self.m_Target, "car")
			self:delete()
		end
	)
	self:addItem(_"Motosiklet ehliyeti",Color.Blue ,
		function()
			triggerServerEvent("drivingSchoolStartLessionQuestion", localPlayer, self.m_Target, "bike")
			self:delete()
		end
	)
	self:addItem(_"Kamyon ehliyeti",Color.LightRed ,
		function()
			triggerServerEvent("drivingSchoolStartLessionQuestion", localPlayer, self.m_Target, "truck")
			self:delete()
		end
	)
	--self:addItem(_"Helikopterschein",Color.Orange ,
	--	function()
	--		triggerServerEvent("drivingSchoolstartLessionQuestion", localPlayer, self.m_Target, "heli")
	--		self:delete()
	--	end
	--)
	self:addItem(_"Uçuş lisansı",Color.Accent ,
		function()
			triggerServerEvent("drivingSchoolStartLessionQuestion", localPlayer, self.m_Target, "plane")
			self:delete()
		end
	)
end
