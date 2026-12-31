-- Bölgeler: duvar yazısı, savaş ilanı, savaş, haraç turu ve satış payı. Hepsi yeraltında geçer.
Turf = inherit(Singleton)

function Turf:constructor()
	self.m_Zones, self.m_Wars, self.m_Tributes = {}, {}, {}
	for id in ipairs(TURF_ZONES) do
		local row = sql:queryFetchSingle("SELECT * FROM ??_turf_zones WHERE Id = ?", sql:getPrefix(), id) or {Owner = 0, Protected = 0, TributeDay = 0, Walls = ""}
		local walls = row.Walls ~= "" and split(row.Walls, ",") or {}
		local zone = {owner = row.Owner, protected = row.Protected, tributeDay = row.TributeDay, walls = {}, painted = {}}
		for i = 1, 5 do zone.walls[i], zone.painted[i] = tonumber(walls[i]) or 0, 0 end
		self.m_Zones[id] = zone
	end
	for _, row in ipairs(sql:queryFetch("SELECT * FROM ??_turf_wars WHERE Result = ''", sql:getPrefix()) or {}) do self.m_Wars[row.Id] = row end
	setTimer(bind(self.pulse, self), 1000, 0)
	Illegal.onUse(30, bind(self.useWall, self))
	addEventHandler("onPlayerWasted", root, function() self:onDeath(source, true) end)
	addEventHandler("onPlayerQuit", root, function() self:onDeath(source) end)
	GangManager:getSingleton():addMenu(bind(self.addMenu, self))
end

function Turf:saveZone(id)
	local z = self.m_Zones[id]
	sql:queryExec("REPLACE INTO ??_turf_zones (Id, Owner, Protected, TributeDay, Walls) VALUES (?, ?, ?, ?, ?)", sql:getPrefix(),
		id, z.owner, z.protected, z.tributeDay, table.concat(z.walls, ","))
end

function Turf.gangName(id)
	local group = id ~= 0 and GroupManager:getSingleton():getFromId(id)
	return group and group:getName() or nil
end

function Turf:getZone(player)
	if not player:isInUnderworld() then return end
	local x, y = getElementPosition(player)
	return getTurfZoneAt(x, y)
end

function Turf:countZones(gangId)
	local count = 0
	for _, z in ipairs(self.m_Zones) do if z.owner == gangId then count = count + 1 end end
	return count
end

function Turf:countWalls(id, gangId)
	local count = 0
	for _, owner in ipairs(self.m_Zones[id].walls) do if owner == gangId then count = count + 1 end end
	return count
end

function Turf:setOwner(id, gangId)
	local z = self.m_Zones[id]
	z.owner, z.protected = gangId, gangId ~= 0 and Illegal.now() + TURF_PROTECTION or 0
	for i = 1, 5 do z.walls[i] = gangId end
	self:saveZone(id)
	Underworld:getSingleton():syncAll()
end

function Turf:freeZones(gangId)
	for id, z in ipairs(self.m_Zones) do
		if z.owner == gangId then self:setOwner(id, 0) end
		for i = 1, 5 do if z.walls[i] == gangId then z.walls[i] = 0 end end
		self:saveZone(id)
	end
	for warId, war in pairs(self.m_Wars) do
		if war.Attacker == gangId or war.Defender == gangId then self:closeWar(warId, "iptal") end
	end
	Underworld:getSingleton():syncAll()
end

function Turf:message(gangId, text)
	local group = GroupManager:getSingleton():getFromId(gangId)
	if group then group:sendShortMessage(text, 12000) end
end

function Turf:onSale(x, y, amount)
	local id = getTurfZoneAt(x, y)
	local group = id and self.m_Zones[id].owner ~= 0 and GroupManager:getSingleton():getFromId(self.m_Zones[id].owner)
	if group then GangManager:getSingleton():changeStash(group, math.floor(amount * TURF_SALE_SHARE)) end
end

--[[ Duvar yazısı ]]
function Turf:useWall(player)
	local id = not player.vehicle and self:getZone(player)
	if not id then return end
	for i, wall in ipairs(TURF_ZONES[id].walls) do
		if Illegal.distance(player, wall[1], wall[2], wall[3]) <= TURF_WALL_RANGE then
			local group = Illegal.gangOf(player)
			if not group then player:sendError("Duvar yazısı için bir çetede olmalısın.") return true end
			local problem = self:getWallProblem(player, group, id, i)
			if problem then player:sendError(problem) return true end
			Illegal.minigame(player, "cizgi", "Duvar yazısı", "Çizgiyi boya, dışına taşma.", 3, function(p, score, success)
				if not success then return p:sendError("Yazı akıp gitti, tekrar dene.") end
				if Illegal.gangOf(p) ~= group then return end
				local again = self:getWallProblem(p, group, id, i)
				if again then return p:sendError(again) end
				p:getInventory():removeItem("Sprey boya", 1)
				self:paint(p, group, id, i)
			end)
			return true
		end
	end
end

function Turf:getWallProblem(player, group, id, wall)
	local z = self.m_Zones[id]
	if z.walls[wall] == group:getId() then return "Bu duvar zaten sizin." end
	if self.m_Active and self.m_Active.Zone == id then return "Savaş sırasında duvar boyanmaz." end
	local wait = z.painted[wall] + TURF_WALL_COOLDOWN - Illegal.now()
	if wait > 0 then return ("Boya daha kurumadı, %d dakika sonra dene."):format(math.ceil(wait / 60)) end
	if player:getInventory():getItemAmount("Sprey boya") < 1 then return "Sprey boyan yok. Karaborsada satılıyor." end
end

function Turf:paint(player, group, id, wall)
	local z, gangId = self.m_Zones[id], group:getId()
	local previous = z.walls[wall]
	z.walls[wall], z.painted[wall] = gangId, Illegal.now()
	self:saveZone(id)
	Illegal.crime(player)
	local name = TURF_ZONES[id].name
	if previous ~= 0 then self:message(previous, ("%s bölgesindeki duvarınızı %s boyadı."):format(name, group:getName())) end
	if z.owner == 0 and self:countWalls(id, gangId) == 5 then
		if self:countZones(gangId) >= TURF_MAX_ZONES then
			player:sendInfo(("En çok %d bölge tutabilirsiniz."):format(TURF_MAX_ZONES))
		else
			self:setOwner(id, gangId)
			self:message(gangId, ("%s artık sizin."):format(name))
		end
	elseif z.owner == 0 then
		player:sendSuccess(("%s: %d / 5 duvar sizin."):format(name, self:countWalls(id, gangId)))
	elseif z.owner ~= gangId then
		player:sendSuccess(("%s: %d duvar boyandı. Savaş ilanı için %d gerekir."):format(name, self:countWalls(id, gangId), TURF_WALLS_TO_ATTACK))
	end
	Underworld:getSingleton():syncAll()
end

--[[ Savaş ilanı ]]
function Turf:getNextStart()
	local now = Illegal.now()
	local time = getRealTime(now)
	local dayStart = now - time.hour * 3600 - time.minute * 60 - time.second
	local start = math.max(now + TURF_WAR_NOTICE, dayStart + UNDERWORLD_OPEN_HOUR * 3600)
	local function clamp(value)
		if value > dayStart + UNDERWORLD_CLOSE_HOUR * 3600 - 2100 then
			dayStart = dayStart + 86400
			return dayStart + UNDERWORLD_OPEN_HOUR * 3600
		end
		return value
	end
	start = clamp(start)
	local moved
	repeat -- savaşlar üst üste binmesin
		moved = false
		for _, war in pairs(self.m_Wars) do
			if math.abs(war.StartsAt - start) < 2100 then
				start, moved = clamp(war.StartsAt + 2100), true
			end
		end
	until not moved
	return start
end

function Turf:getAttackProblem(player, group, id)
	local z, gangId = self.m_Zones[id], group:getId()
	if not GangManager:getSingleton():isLeader(player) then return "Savaşı yalnız lider ve yardımcısı ilan eder." end
	if z.owner == 0 then return "Bölge sahipsiz. 5 duvarı da boyayan alır." end
	if z.owner == gangId then return "Bu bölge zaten sizin." end
	if z.protected > Illegal.now() then return ("Bölge %d saat daha korumada."):format(math.ceil((z.protected - Illegal.now()) / 3600)) end
	if self:countWalls(id, gangId) < TURF_WALLS_TO_ATTACK then return ("Önce bu bölgede %d duvar boyayın."):format(TURF_WALLS_TO_ATTACK) end
	if self:countZones(gangId) >= TURF_MAX_ZONES then return ("En çok %d bölge tutabilirsiniz."):format(TURF_MAX_ZONES) end
	for _, war in pairs(self.m_Wars) do if war.Zone == id then return "Bu bölge için ilan edilmiş savaş var." end end
	if GangManager:getSingleton():get(group).LastWar == Illegal.day(self:getNextStart()) then return "Günde bir saldırı ilan edebilirsiniz." end
	if group:getMoney() < TURF_WAR_COST then return ("Çete kasasında %s olmalı."):format(Illegal.money(TURF_WAR_COST)) end
end

function Turf:declare(player, group, id)
	local problem = self:getAttackProblem(player, group, id)
	if problem then return player:sendError(problem) end
	local start = self:getNextStart()
	if group:transferMoney(GangManager:getSingleton().m_Bank, TURF_WAR_COST, "Savaş ilanı", "Group", "War") == false then return end
	local defender = self.m_Zones[id].owner
	sql:queryExec("INSERT INTO ??_turf_wars (Zone, Attacker, Defender, StartsAt) VALUES (?, ?, ?, ?)", sql:getPrefix(), id, group:getId(), defender, start)
	local warId = sql:lastInsertId()
	self.m_Wars[warId] = {Id = warId, Zone = id, Attacker = group:getId(), Defender = defender, StartsAt = start, Postponed = 0, Result = ""}
	GangManager:getSingleton():get(group).LastWar = Illegal.day(start)
	GangManager:getSingleton():save(group)
	local time = getRealTime(start)
	local text = ("%s savaşı %02d.%02d %02d:%02d'de. En az %d, en çok %d kişi."):format(TURF_ZONES[id].name, time.monthday, time.month + 1, time.hour, time.minute, TURF_WAR_MIN, TURF_WAR_MAX)
	self:message(group:getId(), text)
	self:message(defender, ("%s size savaş açtı. %s"):format(group:getName(), text))
	Underworld:getSingleton():syncAll()
end

function Turf:closeWar(warId, result)
	sql:queryExec("UPDATE ??_turf_wars SET Result = ? WHERE Id = ?", sql:getPrefix(), result, warId)
	self.m_Wars[warId] = nil
	if self.m_Active and self.m_Active.Id == warId then
		self.m_Active = nil
		for _, player in ipairs(getElementsByType("player")) do
			if Illegal.isPlayer(player) and player:isIllegal() then player:triggerEvent("turfWar", false) end
		end
	end
	Underworld:getSingleton():syncAll()
end

--[[ Savaş ]]
function Turf:pulse()
	self:pulseTributes()
	if self.m_Active then return self:pulseWar() end
	for _, war in pairs(self.m_Wars) do
		if war.StartsAt <= Illegal.now() then
			if Illegal.now() - war.StartsAt > TURF_WAR_LENGTH then
				self:reschedule(war) -- sunucu o saatte kapalıydı
			else
				war.roster, war.dead, war.score = {[war.Attacker] = {}, [war.Defender] = {}}, {}, {[war.Attacker] = 0, [war.Defender] = 0}
				war.ends, war.intruders = Illegal.now() + TURF_WAR_JOIN, {}
				self.m_Active = war
				for _, gangId in ipairs({war.Attacker, war.Defender}) do
					self:message(gangId, ("%s savaşı başlıyor. 3 dakika içinde bölgede olan ilk %d kişi katılır."):format(TURF_ZONES[war.Zone].name, TURF_WAR_MAX))
				end
			end
			return
		end
	end
end

function Turf:reschedule(war)
	repeat war.StartsAt = war.StartsAt + 86400 until war.StartsAt > Illegal.now()
	sql:queryExec("UPDATE ??_turf_wars SET StartsAt = ?, Postponed = ? WHERE Id = ?", sql:getPrefix(), war.StartsAt, war.Postponed, war.Id)
	Underworld:getSingleton():syncAll()
end

function Turf:pulseWar()
	local war, now = self.m_Active, Illegal.now()
	local present = {[war.Attacker] = 0, [war.Defender] = 0}
	for _, player in ipairs(getElementsByType("player")) do
		if Illegal.isPlayer(player) and not isPedDead(player) and self:getZone(player) == war.Zone then
			local group = Illegal.gangOf(player)
			local side = group and war.roster[group:getId()]
			if side and not war.fighting and not side[player] and not war.dead[player:getId()] and table.size(side) < TURF_WAR_MAX then side[player] = true end
			if side and side[player] then
				present[group:getId()] = present[group:getId()] + 1
			elseif war.fighting or not side then
				self:pushOut(war, player)
			end
		else
			war.intruders[player] = nil
		end
	end

	if not war.fighting then
		if now >= war.ends then self:beginFight(war, present) end
	else
		local a, d = present[war.Attacker], present[war.Defender]
		if a > d then war.score[war.Attacker] = war.score[war.Attacker] + 1
		elseif d > a then war.score[war.Defender] = war.score[war.Defender] + 1 end
		if war.score[war.Attacker] >= TURF_WAR_HOLD or not next(war.roster[war.Defender]) then return self:endWar(war, war.Attacker) end
		if war.score[war.Defender] >= TURF_WAR_HOLD or not next(war.roster[war.Attacker]) then return self:endWar(war, war.Defender) end
		if now >= war.ends then
			return self:endWar(war, war.score[war.Attacker] > war.score[war.Defender] and war.Attacker or war.Defender)
		end
	end
	self:sendWar(war, present)
end

function Turf:pushOut(war, player)
	war.intruders[player] = (war.intruders[player] or 0) + 1
	if war.intruders[player] == 1 then
		player:sendWarning("Burada savaş var ve listede değilsin. 10 saniye içinde çık.")
	elseif war.intruders[player] > 10 then
		war.intruders[player] = nil
		if player.vehicle then removePedFromVehicle(player) end
		local gate
		for _, g in ipairs(Underworld:getSingleton():getGates()) do
			if getTurfZoneAt(g.x, g.y) ~= war.Zone then gate = g break end
		end
		setElementPosition(player, gate.x, gate.y, gate.z + 0.5)
	end
end

function Turf:beginFight(war, present)
	local name = TURF_ZONES[war.Zone].name
	if present[war.Attacker] < TURF_WAR_MIN then
		self:message(war.Attacker, ("%s: yeterli kişi gelmedi, saldırı düştü."):format(name))
		self:message(war.Defender, ("%s: saldıran çete gelmedi, bölge sizde."):format(name))
		self.m_Zones[war.Zone].protected = Illegal.now() + 86400
		self:saveZone(war.Zone)
		return self:closeWar(war.Id, "gelmedi")
	end
	if present[war.Defender] < TURF_WAR_MIN and war.Postponed == 0 then
		war.Postponed = 1
		war.roster, war.dead, war.intruders, war.score = nil, nil, nil, nil
		self.m_Active = nil
		self:reschedule(war)
		for _, gangId in ipairs({war.Attacker, war.Defender}) do
			self:message(gangId, ("%s savaşı yarın aynı saate ertelendi, savunan çetede yeterli kişi yoktu. Bir daha ertelenmez."):format(name))
		end
		for _, player in ipairs(getElementsByType("player")) do
			if Illegal.isPlayer(player) and player:isIllegal() then player:triggerEvent("turfWar", false) end
		end
		return
	end
	war.fighting, war.ends = true, Illegal.now() + TURF_WAR_LENGTH
	for _, gangId in ipairs({war.Attacker, war.Defender}) do self:message(gangId, "Savaş başladı. Bölgede kalabalık olan taraf puan toplar.") end
	if not next(war.roster[war.Defender]) then self:endWar(war, war.Attacker) end
end

function Turf:endWar(war, winner)
	local loser = winner == war.Attacker and war.Defender or war.Attacker
	local name = TURF_ZONES[war.Zone].name
	for player in pairs(war.roster[winner]) do
		if isElement(player) then player:giveJobXP("suc", JOBS.suc.xp) end
	end
	self:message(winner, ("%s savaşını kazandınız."):format(name))
	self:message(loser, ("%s savaşını kaybettiniz."):format(name))
	self:setOwner(war.Zone, winner)
	self:closeWar(war.Id, winner == war.Attacker and "saldiran" or "savunan")
end

function Turf:onDeath(player, killed)
	local war = self.m_Active
	if war and war.roster then
		for _, side in pairs(war.roster) do
			if side[player] then
				side[player] = nil
				if not war.fighting then break end
				war.dead[player:getId()] = true
				if killed then
					player:sendInfo("Bu savaşa geri dönemezsin.")
					setTimer(function()
						if isElement(player) then takeAllWeapons(player) player.m_ReviveWeaponsInfo = nil end
					end, 1000, 1)
				end
			end
		end
	end
	for id, tribute in pairs(self.m_Tributes) do
		if IllegalBag.holder(tribute.bag) == player then tribute.dropped = Illegal.now() end
	end
end

function Turf:getWarState()
	local war = self.m_Active
	if not war then return false end
	return {zone = war.Zone, attacker = war.Attacker, defender = war.Defender}
end

function Turf:sendWar(war, present)
	local data = {bolge = TURF_ZONES[war.Zone].name, basladi = war.fighting == true, sure = war.ends - Illegal.now(), hedef = TURF_WAR_HOLD,
		saldiran = {ad = Turf.gangName(war.Attacker), puan = war.score[war.Attacker], kisi = present[war.Attacker]},
		savunan = {ad = Turf.gangName(war.Defender), puan = war.score[war.Defender], kisi = present[war.Defender]}}
	for gangId in pairs(war.roster) do
		local group = GroupManager:getSingleton():getFromId(gangId)
		if group then
			for _, player in pairs(group:getOnlinePlayers()) do
				if player:isInUnderworld() then player:triggerEvent("turfWar", data) end
			end
		end
	end
end

function Turf:getState()
	local state = {}
	for id, z in ipairs(self.m_Zones) do
		local walls = {}
		for i, owner in ipairs(z.walls) do walls[i] = {id = owner, name = Turf.gangName(owner) or ""} end
		state[id] = {owner = z.owner, name = Turf.gangName(z.owner) or "", walls = walls, protected = z.protected}
	end
	for _, war in pairs(self.m_Wars) do state[war.Zone].war = war.StartsAt end
	return state
end

--[[ Haraç turu: günde bir kez, en az 2 üye bölgenin 4 noktasını dolaşır. Çanta yolda çalınabilir. ]]
function Turf:getTributeProblem(player, group, id)
	local z = self.m_Zones[id]
	if z.owner ~= group:getId() then return "Bu bölge sizin değil." end
	if z.tributeDay == Illegal.day() then return "Bu bölgenin haracı bugün toplandı." end
	if self.m_Active and self.m_Active.Zone == id then return "Savaş varken haraç toplanmaz." end
	if player.vehicle or player:getPlayerAttachedObject() then return "Ellerin boş ve yaya olmalısın." end
	local x, y, zPos = getElementPosition(player)
	if #Illegal.around(x, y, zPos, 15, UNDERWORLD_DIMENSION, Illegal.ofGang(group)) < 2 then return "Yanında çeteden biri daha olmalı." end
end

function Turf:startTribute(player, group, id)
	local problem = self:getTributeProblem(player, group, id)
	if problem then return player:sendError(problem) end
	self.m_Zones[id].tributeDay = Illegal.day()
	self:saveZone(id)
	local order = {1, 2, 3, 4, 5}
	table.remove(order, math.random(5))
	local x, y, z = getElementPosition(player)
	local tribute = {group = group, zone = id, order = order, step = 1, wait = 0, pot = 0, start = Illegal.now(), members = {}}
	tribute.bag = IllegalBag.create(x, y, z, UNDERWORLD_DIMENSION, {kind = "harac", onPickup = function(p) return self:pickTribute(p, tribute) end})
	player:attachPlayerObject(tribute.bag)
	self.m_Tributes[id] = tribute
	self:showTribute(tribute)
end

function Turf:showTribute(tribute, clear)
	local point = TURF_ZONES[tribute.zone].walls[tribute.order[tribute.step]]
	for _, player in pairs(tribute.group:getOnlinePlayers()) do
		if clear or not point then player:triggerEvent("illegalTarget", "harac", false)
		else player:triggerEvent("illegalTarget", "harac", point[1], point[2], point[3], ("Haraç %d / 4"):format(tribute.step), UNDERWORLD_DIMENSION) end
	end
end

function Turf:pickTribute(player, tribute)
	tribute.dropped = nil
	if player:getGroup() == tribute.group then return true end
	self:endTribute(tribute, ("Haraç çantanızı %s kaptı."):format(player:getName()))
	if tribute.pot > 0 then player:giveBlackMoney(tribute.pot, "Çalınan haraç") end
	Illegal.crime(player)
	return false
end

function Turf:endTribute(tribute, text)
	self:showTribute(tribute, true)
	self.m_Tributes[tribute.zone] = nil
	IllegalBag.remove(tribute.bag)
	if text then tribute.group:sendShortMessage(text, 10000) end
end

function Turf:pulseTributes()
	for id, tribute in pairs(self.m_Tributes) do
		local now = Illegal.now()
		if not isElement(tribute.bag) then
			self:endTribute(tribute, "Haraç turu bitti, çanta kayboldu.")
		elseif now - tribute.start > TURF_TRIBUTE_TIME or (tribute.dropped and now - tribute.dropped > 180) then
			self:endTribute(tribute, "Haraç turu süresi doldu.")
		else
			local carrier = IllegalBag.holder(tribute.bag)
			if not carrier and not tribute.dropped then tribute.dropped = now end
			local point = TURF_ZONES[id].walls[tribute.order[tribute.step]]
			local near = Illegal.around(point[1], point[2], point[3], 12, UNDERWORLD_DIMENSION, Illegal.ofGang(tribute.group))
			if carrier and #near >= 2 and Illegal.isNear(carrier, point[1], point[2], point[3], 12, UNDERWORLD_DIMENSION) then
				tribute.wait = tribute.wait + 1
				if tribute.wait == 1 then carrier:sendShortMessage("Para toplanıyor, 8 saniye bekle.") end
				if tribute.wait >= 8 then
					tribute.wait, tribute.step, tribute.pot = 0, tribute.step + 1, tribute.pot + TURF_TRIBUTE / 4
					for _, member in ipairs(near) do tribute.members[member] = (tribute.members[member] or 0) + 1 end
					if tribute.step > 4 then self:finishTribute(tribute) else self:showTribute(tribute) end
				end
			else
				tribute.wait = 0
			end
		end
	end
end

function Turf:finishTribute(tribute)
	local score = 1 - (Illegal.now() - tribute.start) / TURF_TRIBUTE_TIME
	local members = {}
	for player, points in pairs(tribute.members) do
		if points >= 2 and isElement(player) then members[#members + 1] = player end
	end
	self:endTribute(tribute, ("%s haracı toplandı."):format(TURF_ZONES[tribute.zone].name))
	for _, player in ipairs(members) do Illegal.pay(player, TURF_TRIBUTE, score, "Haraç", 1 / #members) end
end

function Turf:addMenu(player, group, data, rows)
	local id = self:getZone(player)
	if id then
		local name = TURF_ZONES[id].name
		if self.m_Zones[id].owner == group:getId() then
			rows[#rows + 1] = {id = "harac", ad = "Haraç turu", alt = name, sag = Illegal.money(TURF_TRIBUTE), kapali = self:getTributeProblem(player, group, id),
				metin = "En az iki üye bölgedeki dört noktayı dolaşır. Günde bir kez. Çantayı taşıyan ölürse rakip parayı kapabilir.",
				run = function(p) self:startTribute(p, group, id) end}
		else
			rows[#rows + 1] = {id = "savas", ad = "Savaş ilan et", alt = name, sag = Illegal.money(TURF_WAR_COST), kapali = self:getAttackProblem(player, group, id),
				metin = "En az bir saat sonrasına ilan edilir. 4'e 4 ile 8'e 8 arası. Toplam 10 dakika üstün olan bölgeyi alır, bölge 48 saat korunur.",
				run = function(p) self:declare(p, group, id) end}
		end
	end
	for zoneId, z in ipairs(self.m_Zones) do
		if z.owner == group:getId() then
			rows[#rows + 1] = {id = "bolge" .. zoneId, ad = TURF_ZONES[zoneId].name, alt = "Bölgeniz",
				sag = z.protected > Illegal.now() and "Korumada" or nil,
				metin = "Bölgedeki uyuşturucu satışının yüzde 10'u çete kasasına gelir.",
				degerler = {{"Duvar", ("%d / 5"):format(self:countWalls(zoneId, group:getId()))}, {"Haraç", z.tributeDay == Illegal.day() and "Toplandı" or "Bekliyor"}},
				run = function() end}
		end
	end
	for _, war in pairs(self.m_Wars) do
		if war.Attacker == group:getId() or war.Defender == group:getId() then
			local time = getRealTime(war.StartsAt)
			local other = war.Attacker == group:getId() and war.Defender or war.Attacker
			rows[#rows + 1] = {id = "savas" .. war.Id, ad = ("%s savaşı"):format(TURF_ZONES[war.Zone].name), alt = Turf.gangName(other) or "",
				sag = ("%02d.%02d %02d:%02d"):format(time.monthday, time.month + 1, time.hour, time.minute),
				metin = "Başlangıçtan sonraki 3 dakika içinde bölgede olan ilk 8 kişi katılır.", run = function() end}
		end
	end
end
