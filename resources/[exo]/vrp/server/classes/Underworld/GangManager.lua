-- Çete kuralları: adaylık, haftalık aidat, üye sınırı, ortak kasa ve /cete menüsü.
GangManager = inherit(Singleton)

function GangManager:constructor()
	self.m_Gangs = {}
	self.m_Menus = {}
	self.m_Bank = BankServer.get("illegal")
	for _, row in ipairs(sql:queryFetch("SELECT * FROM ??_gangs", sql:getPrefix()) or {}) do
		self.m_Gangs[row.Id] = row
	end
	addCommandHandler("cete", function(player) self:openMenu(player) end)
	addRemoteEvents{"gangMenuRequest"}
	addEventHandler("gangMenuRequest", root, function() if client then self:openMenu(client) end end)
	setTimer(bind(self.checkWeek, self), 10 * 60000, 0)
	setTimer(bind(self.checkWeek, self), 60000, 1)
end

function GangManager:get(group)
	local id = group:getId()
	if not self.m_Gangs[id] then
		self.m_Gangs[id] = {Id = id, Founded = Illegal.now(), Missed = 0, DuesWeek = Illegal.week(), Stash = 0, Arms = 0, Plot = 0, LastRaid = 0, LastWar = 0}
		self:save(group)
	end
	return self.m_Gangs[id]
end

function GangManager:save(group)
	local g = self.m_Gangs[group:getId()]
	return sql:queryExec("REPLACE INTO ??_gangs (Id, Founded, Missed, DuesWeek, Stash, Arms, Plot, LastRaid, LastWar) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)",
		sql:getPrefix(), g.Id, g.Founded, g.Missed, g.DuesWeek, g.Stash, g.Arms, g.Plot, g.LastRaid, g.LastWar)
end

function GangManager:changeStash(group, amount)
	local g = self:get(group)
	if g.Stash + amount < 0 then return false end
	g.Stash = math.floor(g.Stash + amount)
	return self:save(group)
end

function GangManager:changeArms(group, amount)
	local g = self:get(group)
	if g.Arms + amount < 0 then return false end
	g.Arms = g.Arms + amount
	return self:save(group)
end

function GangManager:isCandidate(group)
	return Illegal.now() - self:get(group).Founded < GANG_CANDIDATE_TIME
end

function GangManager:isLeader(player)
	local group = Illegal.gangOf(player)
	return group and group:getPlayerRank(player) >= GroupRank.Manager
end

-- Çeteye katılmaya veya kurmaya engel varsa sebebi
function GangManager:getLeaveProblem(player)
	local left = IllegalSide:getSingleton():get(player).LeftGang
	local wait = left + GANG_LEAVE_WAIT - Illegal.now()
	if left > 0 and wait > 0 then return ("çeteden yeni ayrılmış, %d gün beklemeli"):format(math.ceil(wait / 86400)) end
end

function GangManager:getJoinProblem(player, group)
	if not player:isIllegal() then return "Çeteye yalnız illegal taraf girebilir. Önce şehirdeki aracıyla konuş." end
	local problem = self:getLeaveProblem(player)
	if problem then return ("Katılamazsın: %s."):format(problem) end
	if table.size(group:getPlayers(true)) >= GANG_MAX_MEMBERS then return ("Çete dolu, en çok %d üye olabilir."):format(GANG_MAX_MEMBERS) end
end

function GangManager:onMemberLeft(playerId)
	local player = Player.getFromId(playerId)
	if player and IllegalSide:getSingleton().m_Data[player] then
		IllegalSide:getSingleton():get(player).LeftGang = Illegal.now()
		IllegalSide:getSingleton():save(player)
		nextframe(function() if isElement(player) then Underworld:getSingleton():sync(player) end end)
	else
		sql:queryExec("UPDATE ??_illegal_players SET LeftGang = ? WHERE Id = ?", sql:getPrefix(), Illegal.now(), playerId)
	end
end

function GangManager:onPurge(group)
	Turf:getSingleton():freeZones(group:getId())
	GangBase:getSingleton():clear(group:getId())
	self.m_Gangs[group:getId()] = nil
	sql:queryExec("DELETE FROM ??_gangs WHERE Id = ?", sql:getPrefix(), group:getId())
end

function GangManager:checkWeek()
	for _, group in pairs(GroupManager.Map) do
		if group:getType() == "Gang" and self:get(group).DuesWeek ~= Illegal.week() then
			self:get(group).DuesWeek = Illegal.week()
			self:save(group)
			Async.create(function() self:payDues(group) end)()
		end
	end
end

function GangManager:payDues(group)
	group:getActivity(true)
	local active = 0
	for _, hours in pairs(group.m_PlayerActivity) do
		if (tonumber(hours) or 0) >= 1 then active = active + 1 end
	end
	local g = self:get(group)
	local cost = GANG_DUES + (g.Plot > 0 and GANG_BASE_UPKEEP or 0)
	local paid = group:getMoney() >= cost and group:transferMoney(self.m_Bank, cost, "Haftalık aidat", "Group", "Dues") ~= false
	if paid and active >= GANG_MIN_ACTIVE then
		g.Missed = 0
		group:sendShortMessage(("Haftalık aidat ödendi: %s"):format(Illegal.money(cost)))
	else
		g.Missed = g.Missed + 1
		group:sendShortMessage(paid and ("Bu hafta %d aktif üye vardı, en az %d gerekiyor."):format(active, GANG_MIN_ACTIVE)
			or ("Kasada %s yoktu, aidat ödenmedi."):format(Illegal.money(cost)))
	end
	self:save(group)
	if g.Missed >= 4 then
		group:sendShortMessage("Çete dört hafta şartları karşılamadığı için dağıldı.")
		group:purge()
	elseif g.Missed >= 2 then
		group:sendShortMessage("Çete iki hafta şartları karşılamadığı için bölgelerini kaybetti.")
		Turf:getSingleton():freeZones(group:getId())
	end
end

-- Modüller /cete menüsüne satır ekler: function(player, group, data, rows)
function GangManager:addMenu(builder) table.insert(self.m_Menus, builder) end

function GangManager:openMenu(player)
	if not Illegal.isPlayer(player) or isPedDead(player) then return end
	local group = Illegal.gangOf(player)
	if not group then return player:sendError("Bir çetede değilsin.") end
	local g = self:get(group)
	local left = math.ceil((g.Founded + GANG_CANDIDATE_TIME - Illegal.now()) / 86400)
	local rows = {{id = "durum", ad = "Durum", alt = left > 0 and ("Aday, %d gün kaldı"):format(left) or "Tam çete",
		sag = g.Missed > 0 and ("%d eksik hafta"):format(g.Missed) or nil,
		metin = ("Haftalık aidat %s, çete kasasından alınır. İki eksik haftada bölgeler, dört eksik haftada çete gider."):format(Illegal.money(GANG_DUES + (g.Plot > 0 and GANG_BASE_UPKEEP or 0))),
		degerler = {{"Üye", ("%d / %d"):format(table.size(group:getPlayers(true)), GANG_MAX_MEMBERS)}, {"Kara para", Illegal.money(g.Stash)}, {"Silah sandığı", tostring(g.Arms)}},
		run = function(p) self:openMenu(p) end}}
	for _, builder in ipairs(self.m_Menus) do builder(player, group, g, rows) end
	IllegalMenu.open(player, {baslik = group:getName(), alt = "Çete", satirlar = rows, uzak = true}, function() end)
end
