-- Oyuncunun hangi tarafta olduğu, suç sayacı ve taraf değiştiren aracı.
IllegalSide = inherit(Singleton)

IllegalSide.BROKERS = {
	{"Rıza", 28, 2014.2, -1984.3, 13.5, 140},
	{"Sevda", 193, 1973.5, -1304.2, 20.8, 210},
}
-- Aracının kısa taşıma işleri
IllegalSide.DROPS = {
	{2380.6, -1813.5, 13.5}, {2540.9, -1371.9, 29.8}, {2125.4, -1005.8, 59.3}, {1622.8, -1560.8, 14.2},
	{1287.7, -1629.7, 13.5}, {782.2, -1330.8, 13.5}, {2671.6, -2178.8, 11.1}, {1372.0, -1892.8, 13.5},
}
IllegalSide.COURIER_TIME = 10 * 60
IllegalSide.COURIER_PAY = 900
IllegalSide.COURIER_WAIT = 10 * 60

function IllegalSide:constructor()
	self.m_Data = {}
	self.m_Courier = {}
	addRemoteEvents{"onLoadCharacter"}
	addEventHandler("onLoadCharacter", root, function() self:load(source) end)
	addEventHandler("onPlayerQuit", root, function()
		self:save(source)
		self:endCourier(source)
		self.m_Data[source] = nil
	end)
	addEventHandler("onPlayerWasted", root, function() self:endCourier(source, "Paketi kaybettin.") end)
	Illegal.onUse(20, bind(self.useCourier, self))
	for _, b in ipairs(IllegalSide.BROKERS) do
		IllegalNpc.create(b[1], b[2], b[3], b[4], b[5], b[6], 0, false, bind(self.openBroker, self))
	end
	setTimer(bind(self.checkCouriers, self), 5000, 0)
end

function IllegalSide:load(player)
	local row = sql:queryFetchSingle("SELECT * FROM ??_illegal_players WHERE Id = ?", sql:getPrefix(), player:getId())
	if not isElement(player) then return end
	row = row or {Since = 0, Crimes = 0, LastCrime = 0, CleanAsked = 0, LeftGang = 0, Forged = 0, Daily = ""}
	local daily = row.Daily ~= "" and fromJSON(row.Daily) or {}
	row.Daily = type(daily) == "table" and daily or {}
	self.m_Data[player] = row
	player:setPrivateSync("Illegal", row.Since > 0)
	Underworld:getSingleton():sync(player)
end

function IllegalSide:get(player)
	return self.m_Data[player] or {Since = 0, Crimes = 0, LastCrime = 0, CleanAsked = 0, LeftGang = 0, Forged = 0, Daily = {}}
end

function IllegalSide:save(player)
	local d = self.m_Data[player]
	if not d or not player.getId or not player:getId() then return end
	sql:queryExec("REPLACE INTO ??_illegal_players (Id, Since, Crimes, LastCrime, CleanAsked, LeftGang, Forged, Daily) VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
		sql:getPrefix(), player:getId(), d.Since, d.Crimes, d.LastCrime, d.CleanAsked, d.LeftGang, d.Forged, toJSON(d.Daily, true))
end

function IllegalSide:addCrime(player)
	local d = self.m_Data[player]
	if not d then return end
	d.Crimes, d.LastCrime = d.Crimes + 1, Illegal.now()
	if d.CleanAsked > 0 then
		d.CleanAsked = 0
		player:sendWarning("Yeni suç işledin, temize çıkma sürecin iptal oldu.")
	end
	self:save(player)
end

-- İllegale geçmeye engel varsa sebebi
function IllegalSide:getProblem(player)
	if player:isIllegal() then return "Zaten bizdensin." end
	if player:getPlayTime() < ILLEGAL_MIN_PLAYTIME then return ("Önce %d saat oyna."):format(ILLEGAL_MIN_PLAYTIME / 60) end
	if Illegal.isState(player) then return "Devlet görevlisiyle iş yapmam." end
	if player:getCompany() then return "Önce çalıştığın şirketten ayrıl." end
	local group = player:getGroup()
	if group and group:getType() ~= "Gang" then return "Önce firmandan ayrıl." end
	local left = StateCareer and StateCareer.getLeftAt and StateCareer.getLeftAt(player:getId())
	if left and Illegal.now() - left < ILLEGAL_STATE_WAIT then return "Devletten ayrılalı 14 gün olmadı." end
end

function IllegalSide:setIllegal(player, state)
	local d = self.m_Data[player]
	if not d then return false end
	d.Since, d.CleanAsked = state and Illegal.now() or 0, 0
	self:save(player)
	player:setPrivateSync("Illegal", state)
	if not state then Underworld:getSingleton():removePlayer(player) end
	Underworld:getSingleton():sync(player)
	return true
end

function IllegalSide:openBroker(player, ped)
	local name = IllegalNpc.Map[ped].name
	if player:isFactionDuty() then return player:sendPedChatMessage(name, "Hayırdır memur bey, hava alıyorum.") end
	if not player:isIllegal() then
		return IllegalMenu.open(player, {baslik = name, alt = "Aracı", dugme = "Kabul et", satirlar = {{
			id = "gec", ad = "İlk iş", sag = Illegal.money(IllegalSide.COURIER_PAY) .. " kara para", kapali = self:getProblem(player),
			metin = "Bir paketi zamanında teslim et. Kabul edersen illegal tarafa geçersin: legal şirket, firma ve devlet işlerine giremezsin, yeraltı sana açılır. Dönüş 25.000 $ ve 7 suçsuz gün ister.",
		}}}, function(p)
			local problem = self:getProblem(p)
			if problem then return p:sendError(problem) end
			self:setIllegal(p, true)
			p:sendSuccess("Artık illegal taraftasın. Yeraltı kapıları haritanda.")
			self:startCourier(p)
		end)
	end

	local d = self:get(player)
	local rows = {{id = "is", ad = "Paket taşı", alt = "10 dakikan var", sag = Illegal.money(IllegalSide.COURIER_PAY),
		metin = "Paketi haritada işaretlenen yere götür. Ne kadar hızlıysan o kadar iyi ödenir.",
		kapali = self:getCourierProblem(player)}}
	if d.CleanAsked > 0 then
		local left = d.CleanAsked + ILLEGAL_CLEAN_TIME - Illegal.now()
		rows[2] = {id = "temiz2", ad = "Legal tarafa dön", sag = left > 0 and ("%d saat kaldı"):format(math.ceil(left / 3600)) or "Hazır",
			metin = "Süre suçsuz geçtiyse kaydın silinir ve legal tarafa dönersin.", kapali = left > 0 and "Süre dolmadı." or nil}
	else
		rows[2] = {id = "temiz1", ad = "Temize çık", sag = Illegal.money(ILLEGAL_CLEAN_COST),
			metin = "Ücret bankadan alınır. Sonraki 7 gün suç işlemezsen legal tarafa dönebilirsin. Çetede olmamalısın.",
			kapali = player:getGroup() and "Önce çetenden ayrıl." or player:getBankMoney() < ILLEGAL_CLEAN_COST and "Bankanda yeterli para yok." or nil}
	end
	IllegalMenu.open(player, {baslik = name, alt = "Aracı", dugme = "Seç", satirlar = rows}, function(p, id)
		if id == "is" then
			local problem = self:getCourierProblem(p)
			if problem then return p:sendError(problem) end
			self:startCourier(p)
		elseif id == "temiz1" then
			if p:getGroup() or p:getBankMoney() < ILLEGAL_CLEAN_COST then return end
			p:transferBankMoney(BankServer.get("illegal"), ILLEGAL_CLEAN_COST, "Temize çıkma", "Illegal", "Clean")
			self.m_Data[p].CleanAsked = Illegal.now()
			self:save(p)
			p:sendInfo("7 gün suç işleme, sonra yanıma gel.")
		elseif id == "temiz2" then
			local data = self:get(p)
			if data.CleanAsked == 0 or Illegal.now() - data.CleanAsked < ILLEGAL_CLEAN_TIME or p:getGroup() then return end
			if CriminalRecord and CriminalRecord.clear then CriminalRecord.clear(p:getId()) end
			self:setIllegal(p, false)
			p:sendSuccess("Kaydın silindi, artık legal taraftasın.")
		end
	end)
end

function IllegalSide:getCourierProblem(player)
	if self.m_Courier[player] then return "Elinde zaten bir paket var." end
	local wait = (player.m_CourierWait or 0) - Illegal.now()
	if wait > 0 then return ("%d dakika sonra gel."):format(math.ceil(wait / 60)) end
end

function IllegalSide:startCourier(player)
	local best
	repeat best = IllegalSide.DROPS[math.random(#IllegalSide.DROPS)] until Illegal.distance(player, best[1], best[2], best[3]) > 300
	self.m_Courier[player] = {drop = best, start = Illegal.now()}
	player.m_CourierWait = Illegal.now() + IllegalSide.COURIER_WAIT
	player:triggerEvent("illegalTarget", "paket", best[1], best[2], best[3], "Paketi teslim et")
	player:triggerEvent("Countdown", IllegalSide.COURIER_TIME, "Teslimat")
	player:sendInfo("Paket sende. İşaretli yere git ve E'ye bas.")
end

function IllegalSide:useCourier(player)
	local job = self.m_Courier[player]
	if not job or player.vehicle or not Illegal.isNear(player, job.drop[1], job.drop[2], job.drop[3], 5, 0) then return end
	local score = 1 - (Illegal.now() - job.start) / IllegalSide.COURIER_TIME
	self:endCourier(player)
	Illegal.pay(player, IllegalSide.COURIER_PAY, score, "Paket taşıma")
	player:sendSuccess("Paket teslim edildi.")
	return true
end

function IllegalSide:endCourier(player, message)
	if not self.m_Courier[player] then return end
	self.m_Courier[player] = nil
	player:triggerEvent("illegalTarget", "paket", false)
	player:triggerEvent("CountdownStop", "Teslimat")
	if message then player:sendError(message) end
end

function IllegalSide:checkCouriers()
	for player, job in pairs(self.m_Courier) do
		if Illegal.now() - job.start > IllegalSide.COURIER_TIME then self:endCourier(player, "Geç kaldın, iş yandı.") end
	end
end

function Player:isIllegal()
	return IllegalSide:getSingleton():get(self).Since > 0
end

function Player:isInUnderworld()
	return getElementDimension(self) == UNDERWORLD_DIMENSION and getElementInterior(self) == 0
end
