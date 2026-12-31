-- Yüklü bir kamyonu şehirden kaçırma işi. Kaçakçılık seferi ve silah kamyonu aynı kuralla yürür.
ConvoyManager = inherit(Singleton)

ConvoyManager.POLICE, ConvoyManager.PEOPLE = 4, 3
ConvoyManager.LENGTH = 35 * 60
ConvoyManager.PICKUP_TIME = 15 * 60
ConvoyManager.WAIT = 45 * 60
ConvoyManager.TYPES = {
	kacak = {name = "Kaçakçılık seferi", model = 455, pay = 30000, crime = "Kaçakçılık", alert = "Yüklü ve plakasız bir kamyon görüldü.",
		starts = {{2862.3, -1439.8, 11.5, 0}, {-1706.0, 13.1, 4.5, 45}, {2320.4, 324.7, 27.7, 234}, {-1234.8, 1841.2, 42.0, 50}},
		ends = {{432.8, -1749.6, 9.0}, {1225.9, -2346.1, 13.4}, {797.7, -611.7, 16.8}, {1785.3, -2351.0, 13.5}}},
	silah = {name = "Silah kamyonu", model = 433, arms = 6, crime = "Silah kaçakçılığı", alert = "Ordu silah kamyonu çalındı.", locked = true, gang = true,
		starts = {{120.3, 1894.2, 19.4, 0}},
		ends = {{-1664.6, 2486.7, 87.6}, {-796.4, 1557.0, 27.6}, {1649.1, 1974.6, 11.3}, {2462.6, 2490.0, 11.0}}},
}

function ConvoyManager:constructor()
	self.m_Wait = {}
	Illegal.onUse(3, bind(self.use, self)) -- teslim noktalarının bazısı yeraltı kapısıyla aynı yerde
	setTimer(bind(self.pulse, self), 5000, 0)
	IllegalNpc.create("Kaptan", 142, 2768.4, -1628.1, 12.2, 240, UNDERWORLD_DIMENSION, true, function(player)
		IllegalMenu.open(player, {baslik = "Kaptan", alt = "Kaçakçılık", dugme = "Kabul et", satirlar = {{id = "kacak", ad = "Kaçakçılık seferi", alt = "3 kişi",
			sag = Illegal.money(ConvoyManager.TYPES.kacak.pay), kapali = self:getProblem(player, "kacak"),
			metin = "Kamyonu al, rastgele seçilen noktaya götür. Yolda polis ve jandarma haber alır. Ödeme varışta yanında olan ekibe bölünür."}}},
			function(p) self:begin(p, "kacak") end)
	end)
	GangManager:getSingleton():addMenu(function(player, group, _, rows)
		rows[#rows + 1] = {id = "silahkamyonu", ad = "Silah kamyonu", alt = "Günde bir, 3 üye", sag = ("%d sandık"):format(ConvoyManager.TYPES.silah.arms),
			kapali = not GangManager:getSingleton():isLeader(player) and "Yalnız lider ve yardımcısı başlatır." or self:getProblem(player, "silah"),
			metin = "Çöldeki üsten yüklü kamyonu çal ve teslim noktasına götür. Sandıklar çete deposuna girer.",
			run = function(p) if Illegal.gangOf(p) == group and GangManager:getSingleton():isLeader(p) then self:begin(p, "silah") end end}
	end)
end

function ConvoyManager:getTeam(player, kind)
	local x, y, z = getElementPosition(player)
	local group = ConvoyManager.TYPES[kind].gang and Illegal.gangOf(player)
	return Illegal.around(x, y, z, 15, getElementDimension(player), function(p)
		return not p:isNewbieProtected() and not Illegal.isState(p) and (not group or p:getGroup() == group)
	end)
end

function ConvoyManager:getProblem(player, kind)
	if self.m_Active then return "Şu an yolda başka bir kamyon var." end
	if player:isNewbieProtected() then return "İlk 5 saatte suç işleyemezsin." end
	if Illegal.police() < ConvoyManager.POLICE then return ("En az %d polis oyunda olmalı."):format(ConvoyManager.POLICE) end
	if (self.m_Wait[kind] or 0) > Illegal.now() then return "Mal daha gelmedi, sonra uğra." end
	if kind == "silah" and tonumber(Underworld:getSingleton():getSetting("silahGunu")) == Illegal.day() then return "Bugünkü kamyon gitti." end
	if ConvoyManager.TYPES[kind].gang and not Illegal.gangOf(player) then return "Bir çetede olmalısın." end
	if #self:getTeam(player, kind) < ConvoyManager.PEOPLE then return ("Yanında ekipten en az %d kişi olun."):format(ConvoyManager.PEOPLE) end
end

function ConvoyManager:begin(player, kind)
	local problem = self:getProblem(player, kind)
	if problem then return player:sendError(problem) end
	local def = ConvoyManager.TYPES[kind]
	local s, e = def.starts[math.random(#def.starts)], def.ends[math.random(#def.ends)]
	local truck = TemporaryVehicle.create(def.model, s[1], s[2], s[3], s[4])
	truck.m_ConvoyTruck = true
	if def.locked then truck.m_DisableToggleEngine = true end
	local convoy = {kind = kind, def = def, truck = truck, target = e, start = Illegal.now(), team = {}, group = Illegal.gangOf(player), hot = not def.locked}
	for _, member in ipairs(self:getTeam(player, kind)) do
		convoy.team[member] = true
		member:sendInfo(("%s başladı. Kamyon haritanda, 15 dakika içinde al."):format(def.name))
	end
	self.m_Active = convoy
	self.m_Wait[kind] = Illegal.now() + ConvoyManager.WAIT
	if kind == "silah" then Underworld:getSingleton():setSetting("silahGunu", Illegal.day()) end
	self:show({s[1], s[2], s[3]}, "Kamyon")
end

function ConvoyManager:show(point, text)
	for member in pairs(self.m_Active.team) do
		if isElement(member) then
			if point then member:triggerEvent("illegalTarget", "kamyon", point[1], point[2], point[3], text, 0)
			else member:triggerEvent("illegalTarget", "kamyon", false) end
		end
	end
end

function ConvoyManager:use(player)
	local convoy = self.m_Active
	if not convoy or not isElement(convoy.truck) or player.vehicle ~= convoy.truck or getVehicleOccupant(convoy.truck) ~= player then return end
	if not convoy.team[player] then return end
	if not convoy.hot then
		Illegal.minigame(player, "kablo", "Düz kontak", "Aynı renkli kabloları bağla.", 4, function(p, _, success)
			if self.m_Active ~= convoy or p.vehicle ~= convoy.truck then return end
			if not success then return p:sendError("Motor çalışmadı.") end
			convoy.hot = true
			convoy.truck.m_DisableToggleEngine = nil
			convoy.truck:setEngineState(true)
		end)
		return true
	end
	local t = convoy.target
	if Illegal.isNear(player, t[1], t[2], t[3], 12, 0) then self:deliver(convoy) return true end
end

function ConvoyManager:deliver(convoy)
	local t, def = convoy.target, convoy.def
	local score = math.max(0, math.min(1, (getElementHealth(convoy.truck) - 250) / 750))
	local present = Illegal.around(t[1], t[2], t[3], 40, 0, function(p) return convoy.team[p] end)
	self:finish(("%s tamamlandı."):format(def.name))
	for _, member in ipairs(present) do
		if def.pay then Illegal.pay(member, def.pay, score, def.name, 1 / #present)
		else Illegal.crime(member) end
	end
	if def.arms and convoy.group then
		local amount = math.max(2, math.floor(def.arms * (0.5 + score * 0.5) + 0.5))
		GangManager:getSingleton():changeArms(convoy.group, amount)
		convoy.group:sendShortMessage(("Depoya %d silah sandığı girdi."):format(amount), 10000)
	end
end

function ConvoyManager:finish(text)
	local convoy = self.m_Active
	self:show()
	self.m_Active = nil
	if isElement(convoy.truck) then
		for _, occupant in pairs(getVehicleOccupants(convoy.truck) or {}) do removePedFromVehicle(occupant) end
		destroyElement(convoy.truck)
	end
	for member in pairs(convoy.team) do if isElement(member) then member:sendInfo(text) end end
end

function ConvoyManager:pulse()
	local convoy = self.m_Active
	if not convoy then return end
	local truck, now = convoy.truck, Illegal.now()
	if not isElement(truck) or isVehicleBlown(truck) then return self:finish("Kamyon yok oldu, iş yandı.") end
	local driver = getVehicleOccupant(truck)
	if driver and driver:isFactionDuty() and Illegal.isState(driver) then
		FactionState:getSingleton():sendShortMessage(("%s kaçak yüke el koydu."):format(driver:getName()))
		if driver.payForJob then driver:payForJob("polis", {base = 1500, reason = "Kaçak yük"}) end
		if RaidEvidence and RaidEvidence.add then RaidEvidence.add(3, convoy.def.name) end
		return self:finish("Kamyona polis el koydu.")
	end
	if not convoy.moving then
		if now - convoy.start > ConvoyManager.PICKUP_TIME then return self:finish("Kamyonu zamanında almadınız.") end
		if driver and convoy.team[driver] and convoy.hot then
			convoy.moving, convoy.alertAt = now, now + (convoy.def.locked and 0 or 90)
			self:show(convoy.target, "Teslim noktası")
		end
		return
	end
	if now - convoy.moving > ConvoyManager.LENGTH then return self:finish("Süre doldu, alıcı gitti.") end
	if now >= convoy.alertAt then
		convoy.alertAt = now + 120
		local x, y, z = getElementPosition(truck)
		-- Polis tam yeri değil, yaklaşık bölgeyi görür
		Illegal.alertPolice(convoy.def.alert, x + math.random(-150, 150), y + math.random(-150, 150), z)
		if driver and convoy.team[driver] and not convoy.wanted then
			convoy.wanted = true
			Illegal.wanted(driver, 3, convoy.def.crime)
		end
	end
end
