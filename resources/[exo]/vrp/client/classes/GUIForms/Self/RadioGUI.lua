-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/RadioGUI.lua
-- *  PURPOSE:     Radio UI class
-- *
-- ****************************************************************************
RadioGUI = inherit(GUIForm)
inherit(Singleton, RadioGUI)

function RadioGUI:constructor()
	GUIForm.constructor(self, screenWidth/2-220, 20, 440, 48, false, true)

	self.m_CurrentStation = 0
	self.m_ControlEnabled = true
	self.m_Volume = 1

	setPlayerHudComponentVisible("radio", false)
	setRadioChannel(0)
	addEventHandler("onClientPlayerRadioSwitch", root, cancelEvent)

	self.m_Background = GUIRectangle:new(0, 0, self.m_Width, self.m_Height, Color.Panel, self):setKose(8)
	local function dugme(x, simge)
		return GUIButton:new(x, 6, 36, 36, simge, self.m_Background):setFont(FontAwesome(30)):setFontSize(1):setBarEnabled(false):setBackgroundColor(Color.Clear):setBackgroundHoverColor(Color.Dugme):setHoverColor(Color.White)
	end
	self.m_Last = dugme(6, FontAwesomeSymbols.Left)
	self.m_ToggleSound = dugme(44, FontAwesomeSymbols.Stop)
	self.m_VolumeDown = dugme(322, FontAwesomeSymbols.SoundOff)
	self.m_VolumeUp = dugme(360, FontAwesomeSymbols.SoundOn)
	self.m_Next = dugme(398, FontAwesomeSymbols.Right)
	self.m_Radioname = GUILabel:new(86, 0, 230, self.m_Height, "", self.m_Background):setFont(VRPFont(32, Fonts.Baslik)):setAlign("center", "center"):setMultiline(false)

	-- Add click events
	self.m_Last.onLeftClick = function() self:previousStation() end
	self.m_Next.onLeftClick = function() self:nextStation() end
	self.m_VolumeUp.onLeftClick = function() self:setVolume((self:getVolume() or 0) + 0.1) end
	self.m_VolumeDown.onLeftClick = function() self:setVolume((self:getVolume() or 0.1) - 0.1) end
	self.m_ToggleSound.onLeftClick = function() self:toggle() end

	self.m_OnVehicleDestroyOrExplodeBind = bind(self.onVehicleDestroyOrExplode, self)

	-- First of all, set radio off
	self:setRadioStation(0)
	if not isPedInVehicle(localPlayer) then
		self:close()
	end

	-- Bind controls
	bindKey("radio_next", "down", function() self:nextStation() end)
	bindKey("radio_previous", "down", function() self:previousStation() end)

	addEventHandler("onClientPlayerVehicleEnter", localPlayer,
		function(veh)
			if veh:getVehicleType() ~= VehicleType.Helicopter and veh:getVehicleType() ~= VehicleType.Plane then
				self:setRadioStation(self.m_CurrentStation)
				addEventHandler("onClientElementDestroy", veh, self.m_OnVehicleDestroyOrExplodeBind, false)
				addEventHandler("onClientVehicleExplode", veh, self.m_OnVehicleDestroyOrExplodeBind)
			end
		end
	)
	addEventHandler("onClientPlayerVehicleExit", localPlayer,
		function(veh)
			self:setVisible(false)
			self:stopSound()
			removeEventHandler("onClientElementDestroy", veh, self.m_OnVehicleDestroyOrExplodeBind)
			removeEventHandler("onClientVehicleExplode", veh, self.m_OnVehicleDestroyOrExplodeBind)
		end
	)


	self:close()
end

function RadioGUI:virtual_destructor()
	self:stopSound()
end

function RadioGUI:onVehicleDestroyOrExplode()
	if source and source.getType and source:getType() == "vehicle" then
		if table.find(getVehicleOccupants(source), localPlayer) then
			self:setVisible(false)
			self:stopSound()
		end
	end
end

function RadioGUI:setRadioStation(station)
	local stations = RadioStationManager:getSingleton():getStations()
	assert(stations[station] or station == 0, "Bad argument @ RadioGUI.setRadioStation")

	self.m_CurrentStation = station

	if self.m_CurrentStation == 0 then
		removeEventHandler("onClientPlayerRadioSwitch", root, cancelEvent)
		setRadioChannel(0)
		addEventHandler("onClientPlayerRadioSwitch", root, cancelEvent)
		if self.m_Sound and isElement(self.m_Sound) then
			stopSound(self.m_Sound)
			self.m_Sound = nil
		end
		self.m_Radioname:setText("Radyo kapalı")
		self.m_ToggleSound:setText(FontAwesomeSymbols.Play)
		return true
	end

	if self.m_Sound and isElement(self.m_Sound) then
		stopSound(self.m_Sound)
		self.m_Sound = nil
	end

	local radioName, radioUrl = unpack(stations[self.m_CurrentStation])
	if type(radioUrl) == "string" then
		removeEventHandler("onClientPlayerRadioSwitch", root, cancelEvent)
		setRadioChannel(0)
		addEventHandler("onClientPlayerRadioSwitch", root, cancelEvent)
		self.m_Sound = playSound(radioUrl)
		if self.m_Sound then
			self.m_Radioname:setText(radioName)
			self.m_ToggleSound:setText(FontAwesomeSymbols.Stop)
		else
			self.m_Radioname:setText("Bu kanal şu an açılmıyor")
		end
	else
		removeEventHandler("onClientPlayerRadioSwitch", root, cancelEvent)
		setRadioChannel(radioUrl)
		addEventHandler("onClientPlayerRadioSwitch", root, cancelEvent)
		self.m_Radioname:setText(radioName)
		self.m_ToggleSound:setText(FontAwesomeSymbols.Stop)
	end

	return true
end

function RadioGUI:setVolume(volume)
	assert(type(volume) == "number", "Bad argument @ RadioGUI.setVolume (Volume is not a number)")
	if volume < 0.1 then
		volume = 0
	end

	if volume > 0.9 then
		volume = 1
	end

	self.m_Volume = volume

	if self.m_Sound then
		setSoundVolume(self.m_Sound, self.m_Volume)
	end
end

function RadioGUI:getVolume()
	if self.m_Sound then
		return getSoundVolume(self.m_Sound)
	end
	return self.m_Volume
end

function RadioGUI:nextStation()
	if localPlayer.vehicle:getVehicleType() ~= VehicleType.Helicopter and localPlayer.vehicle:getVehicleType() ~= VehicleType.Plane then
	
		-- Don't do anything if the controls have been disabled
		if not self.m_ControlEnabled then
			return
		end
	
		if isTimer(self.m_FadeOutTimer) then killTimer(self.m_FadeOutTimer) end

		self.m_CurrentStation = self.m_CurrentStation + 1
		if self.m_CurrentStation > #RadioStationManager:getSingleton():getStations() then
			self.m_CurrentStation = 0
		end
		self:setRadioStation(self.m_CurrentStation)

		if not self:isVisible() then
			self:fadeIn(1000)
		end
		self.m_FadeOutTimer = setTimer(function() self:fadeOut(1000) end, 5000, 1)
	end
end

function RadioGUI:previousStation()
	if localPlayer.vehicle:getVehicleType() ~= VehicleType.Helicopter and localPlayer.vehicle:getVehicleType() ~= VehicleType.Plane then
		-- Don't do anything if the controls have been disabled
		if not self.m_ControlEnabled then
			return
		end

		if isTimer(self.m_FadeOutTimer) then
			killTimer(self.m_FadeOutTimer)
		end

		self.m_CurrentStation = self.m_CurrentStation - 1
		if self.m_CurrentStation < 0 then
			self.m_CurrentStation = #RadioStationManager:getSingleton():getStations()
		end
		self:setRadioStation(self.m_CurrentStation)

		if not self:isVisible() then
			self:fadeIn(1000)
		end
		self.m_FadeOutTimer = setTimer(function() self:fadeOut(1000) end, 5000, 1)
	end
end

function RadioGUI:getStation()
	-- Returns: ID von der Station, Name der Station, URL der Station
	return self.m_CurrentStation, RadioStationManager:getSingleton():getStations()[self.m_CurrentStation][1], RadioStationManager:getSingleton():getStations()[self.m_CurrentStation][2]
end

function RadioGUI:toggle()
	if self.m_Sound then
		self:setRadioStation(0)
		self.m_ToggleSound:setText(FontAwesomeSymbols.Play)
	else
		self:setRadioStation(1)
		self.m_ToggleSound:setText(FontAwesomeSymbols.Stop)
	end
end

function RadioGUI:stopSound()
	if self.m_Sound and isElement(self.m_Sound) then
		destroyElement(self.m_Sound)
		self.m_Sound = nil
	end
end

function RadioGUI:setControlEnabled(controlEnabled)
	self.m_ControlEnabled = controlEnabled
end
