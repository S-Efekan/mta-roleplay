-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        server/classes/Faction/Actions/PrisonBreak/PrisonBreak.lua
-- *  PURPOSE:     Prison Break Class
-- *
-- ****************************************************************************
-- Toplu kaçış. Dışarıdakiler duvarı patlatır, içerideki iki farklı mahkûm 2 dakika içinde
-- elektrik panosunu indirir. Pano inmezse kapılar açılmaz ve kaçış biter.

PrisonBreak = inherit(Object)
PrisonBreak.OfficerCountdown = 90 * 1000

function PrisonBreak:constructor()
	self.m_Entrance = PrisonBreakManager:getSingleton().m_Entrance
	self.m_Officer = PrisonBreakManager:getSingleton().m_Officer
	self.m_WeaponBoxPlayers = {}
	self.m_OfficerCountdown = 0
	self.m_KeycardPlayers = {}
	self.m_PanelPlayers = {}
	self.m_PowerOff = false

	self.m_GetWeaponsFromBoxBind = bind(self.getWeaponsFromBox, self)
	for k, box in pairs(PrisonBreakManager:getSingleton().m_WeaponBoxes) do
		addEventHandler("onElementClicked", box, self.m_GetWeaponsFromBoxBind)
	end
	self.m_PlayerQuitOrDieFunc = bind(self.Event_PlayerQuitOrDie, self)
	PlayerManager:getSingleton():getWastedHook():register(self.m_PlayerQuitOrDieFunc)
	PlayerManager:getSingleton():getQuitHook():register(self.m_PlayerQuitOrDieFunc)

	self:start()
end

function PrisonBreak:destructor()
	if isTimer(self.m_Timer) then killTimer(self.m_Timer) end
	if isElement(self.m_Panel) then self.m_Panel:destroy() end
	for k, box in pairs(PrisonBreakManager:getSingleton().m_WeaponBoxes) do
		removeEventHandler("onElementClicked", box, self.m_GetWeaponsFromBoxBind)
	end
	for player in pairs(self.m_KeycardPlayers) do
		self:removeKeycardFromPlayer(player)
	end
	PlayerManager:getSingleton():getWastedHook():unregister(self.m_PlayerQuitOrDieFunc)
	PlayerManager:getSingleton():getQuitHook():unregister(self.m_PlayerQuitOrDieFunc)

	Jail:getSingleton():closeGates()
	Jail:getSingleton():setPrisonBreak(false)
	PrisonBreakManager:getSingleton():stop()
end

-- true dönmemeli, yoksa diğer ölüm işlemleri atlanır
function PrisonBreak:Event_PlayerQuitOrDie(player)
	self:removeKeycardFromPlayer(player)
	self.m_KeycardPlayers[player] = nil
	self.m_PanelPlayers[player] = nil
end

function PrisonBreak:start()
	PlayerManager:getSingleton():breakingNews("Hapishanede patlama! Güvenlik alarmı çalıyor.")
	Discord:getSingleton():outputBreakingNews("Hapishanede patlama! Güvenlik alarmı çalıyor.")
	FactionState:getSingleton():sendWarning("Hapishanenin duvarı patlatıldı. Bütün ekipler hapishaneye!", "Hapishane alarmı", true, {-719.92, -401.11, 7.48})

	if isElement(self.m_Entrance) then self.m_Entrance:destroy() end

	-- Hücreler açılır ama dış kapılar elektrik kesilene kadar kilitli
	Jail:getSingleton():openCells()
	self.m_Panel = createObject(2332, 2594, -1421.4, 1039.9)
	self.m_Panel:setInterior(2)
	self.m_Panel:setData("clickable", true, true)
	ElementInfo:new(self.m_Panel, "Elektrik panosu", 1)
	addEventHandler("onElementClicked", self.m_Panel, bind(self.onPanelClick, self))

	for _, player in pairs(Jail:getSingleton():getJailedPlayers()) do
		player:sendWarning(("Kaçış başladı! %d dakika içinde koridordaki elektrik panosunu iki farklı mahkûm indirmeli."):format(KACIS.panoSuresi / 60))
		player:triggerEvent("Countdown", KACIS.panoSuresi, "Elektrik panosu")
	end
	self:sendToOutside("Duvar açıldı. Gardiyanı silahla etkisiz hâle getirip kartını al, içeridekiler elektriği kesmeli.")

	self.m_Timer = setTimer(function() self:finish(false) end, KACIS.panoSuresi * 1000, 1)
end

function PrisonBreak:sendToOutside(text)
	for _, player in pairs(PrisonBreakManager:getSingleton().m_Outside or {}) do
		if isElement(player) then player:sendInfo(text) end
	end
end

function PrisonBreak:onPanelClick(button, state, player)
	if button ~= "left" or state ~= "down" or self.m_PowerOff then return end
	if not Hapis.icerideMi(player) then return player:sendError("Panoyu yalnız mahkûmlar indirebilir.") end
	if player:isDead() or getDistanceBetweenPoints3D(player:getPosition(), self.m_Panel:getPosition()) > 4 then return player:sendError("Panoya yaklaş.") end
	if self.m_PanelPlayers[player] then return player:sendInfo("İkinci şalteri başka bir mahkûm indirmeli.") end

	self.m_PanelPlayers[player] = true
	player:setAnimation("bomber", "bom_plant", 1500, false, false, false, false)
	if table.size(self.m_PanelPlayers) >= KACIS.iceride then
		self:powerOff()
	else
		for _, p in pairs(Jail:getSingleton():getJailedPlayers()) do p:sendInfo("Birinci şalter indi. İkincisini başka biri indirsin.") end
	end
end

function PrisonBreak:powerOff()
	self.m_PowerOff = true
	killTimer(self.m_Timer)
	Jail:getSingleton():setPrisonBreak(true)
	for _, player in pairs(Jail:getSingleton():getJailedPlayers()) do
		player:sendSuccess("Elektrik kesildi. Kartı olanlar kapıları açabilir.")
		player:triggerEvent("CountdownStop", "Elektrik panosu")
		player:triggerEvent("Countdown", KACIS.kapiSuresi, "Kaçış")
	end
	self:sendToOutside("Elektrik kesildi. Gardiyanın kartıyla kapıları aç.")
	self.m_Timer = setTimer(function() self:finish(true) end, KACIS.kapiSuresi * 1000, 1)
end

function PrisonBreak:PedTargetRefresh(count, startingPlayer)
	if count == 0 then return false end
	local attackers = self.m_Officer:getAttackers()
	self.m_OfficerCountdown = math.min(PrisonBreak.OfficerCountdown, self.m_OfficerCountdown + count * 1000)

	if self.m_OfficerCountdown < PrisonBreak.OfficerCountdown then
		local percent = math.floor(self.m_OfficerCountdown / PrisonBreak.OfficerCountdown * 100)
		if percent % 10 == 0 then
			for attacker in pairs(attackers) do
				if isElement(attacker) then attacker:sendShortMessage(("Gardiyan direniyor: %d%%"):format(percent)) end
			end
		end
		return
	end
	for attacker in pairs(attackers) do
		if isElement(attacker) and not self.m_KeycardPlayers[attacker] then
			self.m_KeycardPlayers[attacker] = true
			attacker:getInventory():giveItem("Keycard", 1)
			attacker:sendSuccess("Gardiyanın kartını aldın.")
		end
	end
end

function PrisonBreak:getWeaponsFromBox(button, state, player)
	if button ~= "left" or state ~= "down" then return end
	if getDistanceBetweenPoints3D(player:getPosition(), source:getPosition()) > 5 then return end
	if not PrisonBreakManager.isAllowed(player) and not Hapis.icerideMi(player) then return end

	if self.m_WeaponBoxPlayers[player:getId()] then
		player:sendError(_("Du hast bereits Waffen aus dem Lager erhalten!", player))
		return
	end

	player:giveWeapon(24, 90)
	player:giveWeapon(31, 250)
	self.m_WeaponBoxPlayers[player:getId()] = true
	player:sendSuccess(_("Du hast Waffen aus dem Lager erhalten!", player))
end

function PrisonBreak:finish(success)
	if success then
		PlayerManager:getSingleton():breakingNews("Hapishanede kapılar yeniden kapandı, alarm bitti.")
	else
		PlayerManager:getSingleton():breakingNews("Hapishanedeki kaçış girişimi önlendi.")
		self:sendToOutside("Elektrik kesilemedi, kaçış başarısız.")
	end
	Discord:getSingleton():outputBreakingNews(success and "Hapishanede kapılar yeniden kapandı." or "Hapishanedeki kaçış girişimi önlendi.")

	ActionsCheck:getSingleton():endAction()
	delete(self)

	-- İçeride kalan mahkûmlar hücreye döner
	for _, player in pairs(Jail:getSingleton():getJailedPlayers()) do
		if not player:isDead() then
			takeAllWeapons(player)
			player:setPosition(Jail.Cells[math.random(1, #Jail.Cells)])
			player:sendInfo(success and "Kapılar kapandı, hücrene döndün." or "Elektrik kesilemedi, kapılar açılmadı.")
		end
	end
end

function PrisonBreak:removeKeycardFromPlayer(player)
	if isElement(player) and player:getInventory() and (player:getInventory():getItemAmount("Keycard") or 0) > 0 then
		player:getInventory():removeAllItem("Keycard")
	end
end
