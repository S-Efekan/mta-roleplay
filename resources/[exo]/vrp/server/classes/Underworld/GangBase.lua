-- Çete üssü ve ortak depo: yeraltındaki havalimanında arsa, parça yerleştirme, depo ve savaş saatinde baskın.
GangBase = inherit(Singleton)

function GangBase:constructor()
	self.m_Parts, self.m_Raids = {}, {} -- m_Parts[object] = satır
	self.m_Types = {}
	for _, part in ipairs(GANG_BASE_PARTS) do self.m_Types[part.id] = part end
	for _, row in ipairs(sql:queryFetch("SELECT * FROM ??_gang_base_parts", sql:getPrefix()) or {}) do self:spawnPart(row) end
	addRemoteEvents{"gangPartPlaced"}
	addEventHandler("gangPartPlaced", root, function(x, y, z, rotation) if client then self:place(client, x, y, z, rotation) end end)
	GangManager:getSingleton():addMenu(bind(self.addMenu, self))
	Illegal.onUse(45, bind(self.use, self))
end

function GangBase:spawnPart(row)
	local part = self.m_Types[row.Type]
	if not part then return end
	local object = createObject(part.model, row.X, row.Y, row.Z, 0, 0, row.Rot)
	setElementDimension(object, UNDERWORLD_DIMENSION)
	setElementFrozen(object, true)
	self.m_Parts[object] = row
	return object
end

function GangBase:countParts(gangId, kind)
	local count = 0
	for _, row in pairs(self.m_Parts) do if row.Gang == gangId and (not kind or row.Type == kind) then count = count + 1 end end
	return count
end

function GangBase:removePart(object)
	sql:queryExec("DELETE FROM ??_gang_base_parts WHERE Id = ?", sql:getPrefix(), self.m_Parts[object].Id)
	self.m_Parts[object] = nil
	if isElement(object) then destroyElement(object) end
end

function GangBase:clear(gangId)
	for object, row in pairs(self.m_Parts) do
		if row.Gang == gangId then
			self.m_Parts[object] = nil
			if isElement(object) then destroyElement(object) end
		end
	end
	sql:queryExec("DELETE FROM ??_gang_base_parts WHERE Gang = ?", sql:getPrefix(), gangId)
end

function GangBase:getOwner(plot)
	for id, data in pairs(GangManager:getSingleton().m_Gangs) do if data.Plot == plot then return id end end
end

function GangBase:getState()
	local state = {}
	for plot, p in ipairs(GANG_BASE_PLOTS) do
		local owner = self:getOwner(plot)
		if owner then state[#state + 1] = {x = p[1], y = p[2], z = p[3], owner = owner, name = Turf.gangName(owner) or ""} end
	end
	return state
end

function GangBase:isInside(player, plot)
	local p = GANG_BASE_PLOTS[plot]
	if not p or not player:isInUnderworld() then return false end
	local x, y = getElementPosition(player)
	return math.abs(x - p[1]) <= GANG_BASE_SIZE and math.abs(y - p[2]) <= GANG_BASE_SIZE
end

function GangBase:getPlotAt(player)
	for plot in ipairs(GANG_BASE_PLOTS) do if self:isInside(player, plot) then return plot end end
end

function GangBase:addMenu(player, group, data, rows)
	local leader = GangManager:getSingleton():isLeader(player)
	if data.Plot == 0 then
		local plot = self:getPlotAt(player)
		rows[#rows + 1] = {id = "arsa", ad = "Üs arsası al", alt = "Yeraltında, havalimanı", sag = Illegal.money(GANG_BASE_COST),
			metin = ("Pistte boş bir arsanın üstünde dur. 50 x 50 metre, en çok %d parça. Haftalık bakım %s."):format(GANG_BASE_MAX_PARTS, Illegal.money(GANG_BASE_UPKEEP)),
			kapali = not leader and "Yalnız lider ve yardımcısı alır." or GangManager:getSingleton():isCandidate(group) and "Aday çete üs kuramaz." or not plot and "Yeraltındaki pistte bir arsanın üstünde dur."
				or self:getOwner(plot) and "Bu arsa dolu." or group:getMoney() < GANG_BASE_COST and "Çete kasasında yeterli para yok." or nil,
			run = function(p)
				local wanted = self:getPlotAt(p)
				if not wanted or self:getOwner(wanted) or data.Plot ~= 0 or GangManager:getSingleton():isCandidate(group) then return end
				if group:getMoney() < GANG_BASE_COST or group:transferMoney(GangManager:getSingleton().m_Bank, GANG_BASE_COST, "Üs arsası", "Group", "Base") == false then return end
				data.Plot = wanted
				GangManager:getSingleton():save(group)
				group:sendShortMessage("Üs arsası alındı. Arsanın üstünde /cete ile parça yerleştirin.", 10000)
				Underworld:getSingleton():syncAll()
			end}
		return
	end
	if not self:isInside(player, data.Plot) then
		rows[#rows + 1] = {id = "us", ad = "Üs", alt = "Haritanda işaretli", sag = ("%d / %d parça"):format(self:countParts(group:getId()), GANG_BASE_MAX_PARTS),
			metin = "Depo ve inşaat için üssün içinde ol.", run = function() end}
		return
	end
	local hasSafe = self:countParts(group:getId(), "kasa") > 0
	rows[#rows + 1] = {id = "depo", ad = "Depo", alt = hasSafe and "Kara para ve silah" or "Önce çete kasası yerleştir", sag = Illegal.money(data.Stash),
		kapali = not hasSafe and "Üste bir çete kasası yerleştirin." or nil, run = function(p) self:openStash(p, group) end}
	rows[#rows + 1] = {id = "insa", ad = "Parça yerleştir", sag = ("%d / %d"):format(self:countParts(group:getId()), GANG_BASE_MAX_PARTS),
		kapali = not leader and "Yalnız lider ve yardımcısı yerleştirir." or nil, run = function(p) self:openParts(p, group) end}
	rows[#rows + 1] = {id = "sok", ad = "En yakın parçayı sök", metin = "Yarı fiyatı çete kasasına döner.", kapali = not leader and "Yalnız lider ve yardımcısı söker." or nil,
		run = function(p)
			local object, row = self:getNearestPart(p, function(r) return r.Gang == group:getId() end)
			if not object then return p:sendError("Yakında parça yok.") end
			if row.Type == "kasa" and data.Stash + data.Arms > 0 then return p:sendError("Önce depoyu boşaltın.") end
			self:removePart(object)
			GangManager:getSingleton().m_Bank:transferMoney(group, math.floor(self.m_Types[row.Type].price / 2), "Parça sökme", "Group", "Base")
		end}
end

function GangBase:openStash(player, group)
	local data, leader = GangManager:getSingleton():get(group), GangManager:getSingleton():isLeader(player)
	local guns = {ak = {30, 60, "AK-47"}, tabanca = {24, 35, "Desert Eagle"}, zirh = {0, 0, "Çelik yelek"}}
	local rows = {
		{id = "koy", ad = "Kara para koy", alt = ("Üstünde %s"):format(Illegal.money(player:getBlackMoney())), sag = Illegal.money(data.Stash), metin = "Miktar 1.000 $'ın katıdır."},
		{id = "al", ad = "Kara para al", metin = "Miktar 1.000 $'ın katıdır.", kapali = not leader and "Yalnız lider ve yardımcısı alır." or nil},
	}
	for id, gun in pairs(guns) do
		rows[#rows + 1] = {id = id, ad = gun[3], alt = "1 sandık", sag = ("Depoda %d"):format(data.Arms), enCok = 1, kapali = data.Arms < 1 and "Depoda silah sandığı yok." or nil}
	end
	IllegalMenu.open(player, {baslik = "Depo", alt = group:getName(), satirlar = rows, miktar = {1, 50}}, function(p, id, amount)
		if Illegal.gangOf(p) ~= group or not self:isInside(p, data.Plot) then return end
		local manager, money = GangManager:getSingleton(), amount * 1000
		if id == "koy" then
			if not p:takeBlackMoney(money, "Çete deposu") then return p:sendError("Üstünde o kadar yok.") end
			manager:changeStash(group, money)
		elseif id == "al" then
			if not manager:isLeader(p) then return end
			if data.Stash < money or p:getBlackMoney() + money > BLACK_MONEY_CARRY_LIMIT then return p:sendError("Depoda o kadar yok ya da üstüne sığmıyor.") end
			manager:changeStash(group, -money)
			p:giveBlackMoney(money, "Çete deposu")
		elseif guns[id] then
			if not manager:changeArms(group, -1) then return p:sendError("Depoda silah sandığı yok.") end
			if id == "zirh" then setPedArmor(p, 100) else giveWeapon(p, guns[id][1], guns[id][2], true) end
		end
		group:addLog(p, "Çete deposu", ("%s: %d"):format(id, amount))
	end)
end

function GangBase:openParts(player, group)
	local rows = {}
	for i, part in ipairs(GANG_BASE_PARTS) do
		rows[i] = {id = part.id, ad = part.name, sag = Illegal.money(part.price), alt = part.defence and "Savunma" or nil,
			kapali = part.unique and self:countParts(group:getId(), part.id) > 0 and "Bundan bir tane olur." or nil}
	end
	IllegalMenu.open(player, {baslik = "Parça yerleştir", alt = group:getName(), dugme = "Yerleştir", satirlar = rows}, function(p, id)
		p.m_GangPart = {id = id, group = group}
		p:triggerEvent("objectPlacerStart", self.m_Types[id].model, "gangPartPlaced", false, true)
	end)
end

function GangBase:place(player, x, y, z, rotation)
	local pending = player.m_GangPart
	player.m_GangPart = nil
	x, y, z, rotation = tonumber(x), tonumber(y), tonumber(z), tonumber(rotation) or 0
	if not pending or not x or not y or not z or not Illegal.isPlayer(player) then return end
	local group, part = pending.group, self.m_Types[pending.id]
	if Illegal.gangOf(player) ~= group or not GangManager:getSingleton():isLeader(player) then return end
	local data = GangManager:getSingleton():get(group)
	local p = GANG_BASE_PLOTS[data.Plot]
	if not p or not self:isInside(player, data.Plot) or math.abs(x - p[1]) > GANG_BASE_SIZE or math.abs(y - p[2]) > GANG_BASE_SIZE or math.abs(z - p[3]) > 12 then
		return player:sendError("Parça arsanın içinde kalmalı.")
	end
	if self:countParts(group:getId()) >= GANG_BASE_MAX_PARTS then return player:sendError("Parça sınırı doldu.") end
	if part.unique and self:countParts(group:getId(), part.id) > 0 then return end
	if group:getMoney() < part.price or group:transferMoney(GangManager:getSingleton().m_Bank, part.price, "Üs parçası", "Group", "Base") == false then
		return player:sendError("Çete kasasında yeterli para yok.")
	end
	sql:queryExec("INSERT INTO ??_gang_base_parts (Gang, Type, X, Y, Z, Rot) VALUES (?, ?, ?, ?, ?, ?)", sql:getPrefix(), group:getId(), part.id, x, y, z, rotation)
	self:spawnPart({Id = sql:lastInsertId(), Gang = group:getId(), Type = part.id, X = x, Y = y, Z = z, Rot = rotation})
end

function GangBase:getNearestPart(player, filter)
	local best, bestRow, bestDistance
	for object, row in pairs(self.m_Parts) do
		if filter(row) then
			local distance = Illegal.distance(player, row.X, row.Y, row.Z)
			if distance < 6 and (not bestDistance or distance < bestDistance) then best, bestRow, bestDistance = object, row, distance end
		end
	end
	return best, bestRow
end

--[[ Baskın: yalnız savaş saatlerinde. Önce savunma parçaları kırılır (en çok 3), sonra kasadan pay alınır. ]]
function GangBase:getRaidProblem(gangId)
	local hour = getRealTime().hour
	if hour < UNDERWORLD_OPEN_HOUR or hour >= UNDERWORLD_CLOSE_HOUR then return "Üs baskını 19.00 ile 23.00 arasında olur." end
	local owner = GroupManager:getSingleton():getFromId(gangId)
	if not owner then return "Bu üs boş." end
	if Illegal.now() - GangManager:getSingleton():get(owner).LastRaid < GANG_BASE_RAID_WAIT then return "Bu üs yeni basıldı, 48 saat korunuyor." end
	local online = 0
	for _, member in pairs(owner:getOnlinePlayers()) do if member:isInUnderworld() then online = online + 1 end end
	if online < 3 then return "Savunan çeteden yeraltında en az 3 kişi olmalı." end
end

function GangBase:use(player)
	if player.vehicle or not player:isInUnderworld() then return end
	local group = Illegal.gangOf(player)
	if not group then return end
	local object, row = self:getNearestPart(player, function(r) return r.Gang ~= group:getId() and (r.Type == "kasa" or self.m_Types[r.Type].defence) end)
	if not object then
		if self:getNearestPart(player, function(r) return r.Gang == group:getId() and r.Type == "kasa" end) then self:openStash(player, group) return true end
		return
	end
	local problem = self:getRaidProblem(row.Gang)
	if problem then player:sendError(problem) return true end
	local owner = GroupManager:getSingleton():getFromId(row.Gang)
	local raid = self.m_Raids[row.Gang]
	if not raid or raid.day ~= Illegal.day() then raid = {day = Illegal.day(), broken = 0} self.m_Raids[row.Gang] = raid end
	local safe = row.Type == "kasa"
	if not safe and raid.broken >= GANG_BASE_RAID_PARTS then player:sendError("Bugünlük bu kadar parça kırılır.") return true end
	if not raid.warned then
		raid.warned = true
		owner:sendShortMessage(("%s üssünüze saldırıyor!"):format(group:getName()), 15000)
	end
	Illegal.hold(player, safe and 45 or 30, safe and "Kasa zorlanıyor" or "Parça kırılıyor", function(p)
		if not self.m_Parts[object] or self:getRaidProblem(row.Gang) or Illegal.gangOf(p) ~= group then return end
		if not safe then
			if raid.broken >= GANG_BASE_RAID_PARTS then return end
			raid.broken = raid.broken + 1
			return self:removePart(object)
		end
		local data = GangManager:getSingleton():get(owner)
		local loot = math.floor(data.Stash * GANG_BASE_RAID_SHARE)
		local given = loot > 0 and p:giveBlackMoney(loot, "Üs baskını") or 0
		data.LastRaid = Illegal.now()
		GangManager:getSingleton():changeStash(owner, -given)
		Illegal.crime(p)
		owner:sendShortMessage(("Kasanızdan %s alındı. Üs 48 saat korunuyor."):format(Illegal.money(given)), 15000)
	end)
	return true
end
