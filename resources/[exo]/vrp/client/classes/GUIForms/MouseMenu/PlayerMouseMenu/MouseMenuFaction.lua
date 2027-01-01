-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/MouseMenu/PlayerMouseMenu/MouseMenuFaction.lua
-- *  PURPOSE:     Player mouse menu - faction class
-- *
-- ****************************************************************************
PlayerMouseMenuFaction = inherit(GUIMouseMenu)

function PlayerMouseMenuFaction:constructor(posX, posY, element)
	GUIMouseMenu.constructor(self, posX, posY, 300, 1) -- height doesn't matter as it will be set automatically

	if element:getFaction() then
		local faction = element:getFaction()
		local color = faction:getColor()
		self:addItem(("Name: %s (%s)"):format(element:getName(), faction:getShortName())):setTextColor(rgb(color.r, color.g, color.b))
	else
		self:addItem(("Ad: %s"):format(element:getName())):setTextColor(Color.Red)
	end
	self:addItem(_"<<< Geri",
		function()
			if self:getElement() then
				delete(self)
				ClickHandler:getSingleton():addMouseMenu(PlayerMouseMenu:new(posX, posY, element), element)
			end
		end
	)
	if localPlayer:getFaction() and localPlayer:getFaction():isStateFaction() and localPlayer:getPublicSync("Faction:Duty") == true then
		if localPlayer:isInVehicle() then
			self:addItem(_"Birlik: araca sürükle",
				function()
					if self:getElement() then
						if Vector3(localPlayer:getPosition() - element:getPosition()):getLength() < 10 then
							triggerServerEvent("factionStateGrabPlayer", localPlayer, self:getElement())
						end
					end
				end
			):setIcon(FontAwesomeSymbols.Bolt)
			if element:isInVehicle() and element.vehicle == localPlayer.vehicle then
				self:addItem(element:getData("isTied") and "Birlik: Oyuncuyu çöz" or "Birlik: Oyuncuyu bağla",
					function()
						if self:getElement() then
							if Vector3(localPlayer:getPosition() - element:getPosition()):getLength() < 10 then
								triggerServerEvent("factionStateTie", localPlayer, self:getElement())
							end
						end
					end
				):setIcon(FontAwesomeSymbols.UserLock)
			end
		end

		self:addItem(_"Birlik: Oyuncunun üstünü ara",
			function()
				if self:getElement() then
					if Vector3(localPlayer:getPosition() - element:getPosition()):getLength() < 10 then
						triggerServerEvent("factionStateFriskPlayer", localPlayer, self:getElement())
					end
				end
			end
		):setIcon(FontAwesomeSymbols.Search)

		if element:getPublicSync("cuffed") then
			self:addItem(_"Birlik: Kelepçeyi çıkar",
				function()
					if self:getElement() then
						if Vector3(localPlayer:getPosition() - element:getPosition()):getLength() < 10 then
							triggerServerEvent("factionStateUncuff", localPlayer, self:getElement())
						end
					end
				end
				):setIcon(FontAwesomeSymbols.Hands)
		else
			self:addItem(_"Birlik: Kelepçe tak",
				function()
					if self:getElement() then
						if Vector3(localPlayer:getPosition() - element:getPosition()):getLength() < 10 then
							triggerServerEvent("factionStateCuff", localPlayer, self:getElement())
						end
					end
				end
			):setIcon(FontAwesomeSymbols.Hands)
		end

		if element:getData("VSE:IsPassenger") then
			self:addItem(_"Birlik: Araçtan indir",
				function()
					if self:getElement() then
						if element:getData("VSE:Vehicle") then
							if Vector3(localPlayer:getPosition() - element:getData("VSE:Vehicle"):getPosition()):getLength() < 10 then
								triggerServerEvent("factionStateDragFromVehicle", localPlayer, self:getElement())
							end
						end
					end
				end
			):setIcon(FontAwesomeSymbols.Hands)
		end

		self:addItem(_"Birlik: Alkol testi yap",
			function()
				if self:getElement() then
					if Vector3(localPlayer:getPosition() - element:getPosition()):getLength() < 10 then
						triggerServerEvent("factionStateStartAlcoholTest", localPlayer, self:getElement())
					end
				end
			end
		):setIcon(FontAwesomeSymbols.Beer)

		self:addItem(_"Birlik: ehliyet sor",
			function()
				if self:getElement() then
					if Vector3(localPlayer:getPosition() - element:getPosition()):getLength() < 10 then
						triggerServerEvent("factionStateShowLicenses", localPlayer, self:getElement())
					end
				end
			end
		):setIcon(FontAwesomeSymbols.IDCard)

		self:addItem(_"Birlik: yasa dışı eşyaya el koy",
			function()
				if self:getElement() then
					if Vector3(localPlayer:getPosition() - element:getPosition()):getLength() < 10 then
						triggerServerEvent("factionStateTakeDrugs", localPlayer, self:getElement())
					end
				end
			end
		):setIcon(FontAwesomeSymbols.Check)

		self:addItem(_"Birlik: Silahlara el koy",
			function()
				if self:getElement() then
					if Vector3(localPlayer:getPosition() - element:getPosition()):getLength() < 10 then
						triggerServerEvent("factionStateTakeWeapons", localPlayer, self:getElement())
					end
				end
			end
		):setIcon(FontAwesomeSymbols.Check)
		if element:getWanteds() ~= 0 and element:getWanteds() < 4 then
			self:addItem(_"Birlik: Ceza makbuzu teklif et",
			function()
				if self:getElement() then
					if Vector3(localPlayer:getPosition() - element:getPosition()):getLength() < 10 then
						triggerServerEvent("factionStateTicket", localPlayer, self:getElement())
					end
				end
			end
			):setIcon(FontAwesomeSymbols.Ticket)
		end

		if localPlayer:getFaction():getId() == 3 then
			if PermissionsManager:getSingleton():hasPlayerPermissionsTo("faction", "setPaNote") then
				self:addItem(_"Birlik: Eğitim notu ver",
					function()
						if self:getElement() then
							StateFactionNoteGUI:new(self:getElement())
						end
					end
				):setIcon(FontAwesomeSymbols.File)
			end
		elseif localPlayer:getFaction():getId() == 2 then
			self:addItem(_"Birlik: Dinleme cihazı yerleştir",
				function()
					if self:getElement() then
						if Vector3(localPlayer:getPosition() - element:getPosition()):getLength() < 10 then
							triggerServerEvent("factionStateAttachBug", self:getElement())
						end
					end
				end
			):setIcon(FontAwesomeSymbols.Bug)
		end
	end

	self:adjustWidth()
end
