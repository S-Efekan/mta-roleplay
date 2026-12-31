-- İllegal tarafın ortak araçları: ödül, kara para, polis sayısı, E tuşu, menü, minigame, çanta ve NPC.
Illegal = {}

function Illegal.now() return getRealTime().timestamp end
function Illegal.day(time) return math.floor(((time or Illegal.now()) + 3 * 3600) / 86400) end
function Illegal.week(time) return math.floor((Illegal.day(time) + 3) / 7) end -- pazartesi başlar

function Illegal.isPlayer(player) return isElement(player) and getElementType(player) == "player" and player.isLoggedIn and player:isLoggedIn() end

function Illegal.distance(player, x, y, z)
	local px, py, pz = getElementPosition(player)
	return getDistanceBetweenPoints3D(px, py, pz, x, y, z)
end

function Illegal.isNear(player, x, y, z, range, dimension)
	if not isElement(player) or getElementInterior(player) ~= 0 then return false end
	if dimension and getElementDimension(player) ~= dimension then return false end
	return Illegal.distance(player, x, y, z) <= range
end

-- Yakındaki, ayakta olan illegaller; filter(player) isteğe bağlı
function Illegal.around(x, y, z, range, dimension, filter)
	local result = {}
	for _, player in ipairs(getElementsByType("player")) do
		if Illegal.isPlayer(player) and player:isIllegal() and not isPedDead(player)
			and Illegal.isNear(player, x, y, z, range, dimension) and (not filter or filter(player)) then
			result[#result + 1] = player
		end
	end
	return result
end

function Illegal.ofGang(group)
	return function(player) return player:getGroup() == group end
end

function Illegal.gangOf(player)
	local group = player:getGroup()
	if group and group:getType() == "Gang" then return group end
	return nil
end

function Illegal.police()
	return FactionState:getSingleton():countPlayers(true, false)
end

function Illegal.isState(player)
	if player.isStateEmployee then return player:isStateEmployee() end
	local faction = player:getFaction()
	return (faction and (faction:isStateFaction() or faction:isRescueFaction())) and true or false
end

-- Ortak formülle ödenmeyen ganimetin (eşya, torba) büyüklüğü
function Illegal.lootFactor(player, score)
	local luck, _
	luck, _, player.m_BadLuck = PlayerEconomy.drawLuck(player.m_BadLuck or 0)
	return getPerformanceFromScore(score or 0.5) * luck * getJobLevelFactor(player:getJobXPLevel("suc")) / ILLEGAL_REWARD_MEAN
end

-- average: tasarımdaki ortalama kazanç. Kara para öder, XP verir, suçu sayar.
function Illegal.pay(player, average, score, reason, factor, xp)
	IllegalSide:getSingleton():addCrime(player)
	return player:payForJob("suc", {base = average / ILLEGAL_REWARD_MEAN, score = score or 0.5, reason = reason, factor = factor, xp = xp})
end

function Illegal.itemCount(player, item) return player:getInventory():getItemAmount(item) or 0 end

-- Birkaç yığına bölünmüş eşyayı da alır
function Illegal.takeItem(player, item, amount)
	if Illegal.itemCount(player, item) < amount then return false end
	if player:getInventory():removeItem(item, amount) then return true end
	for _ = 1, amount do player:getInventory():removeItem(item, 1) end
	return true
end

-- Oyuncu 30 dakika içinde oyundaysa hırsızlığa açıktır; değilse malına dokunulmaz
function Illegal.isVictimAvailable(ownerId)
	local player = Player.getFromId(ownerId)
	if player and isElement(player) then return not player:isNewbieProtected() end
	local quit = PlayerManager:getSingleton().m_QuitPlayers[ownerId]
	return quit ~= nil and getTickCount() - quit < 30 * 60000
end

function Illegal.tell(playerId, text)
	local player = Player.getFromId(playerId)
	if player and isElement(player) then player:sendWarning(text) end
end

function Illegal.money(amount)
	return (tostring(math.floor(amount)):reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", "")) .. " $"
end

-- Ödemesi sonra gelen suç (soygun, hırsızlık): sayaç ve XP
function Illegal.crime(player)
	IllegalSide:getSingleton():addCrime(player)
	player:giveJobXP("suc", JOBS.suc.xp)
end

function Illegal.wanted(player, level, reason)
	if player:getData("isFaceConcealed") then return end
	player:giveWanteds(level)
	if player.addCrimeReason then player:addCrimeReason(reason) end
	player:sendWarning(("%s nedeniyle aranıyorsun."):format(reason))
end

function Illegal.alertPolice(text, x, y, z)
	FactionState:getSingleton():sendWarning(text, "Yeni ihbar", false, {x, y, z})
end

--[[ Günlük sayaçlar: Illegal.daily(player, "arac", 2) sınır dolmadıysa artırıp true döner ]]
function Illegal.dailyCount(player, key)
	local data = IllegalSide:getSingleton():get(player)
	if data.Daily.day ~= Illegal.day() then data.Daily = {day = Illegal.day(), denetim = data.Daily.denetim} end
	return data.Daily[key] or 0
end

function Illegal.daily(player, key, max, amount)
	amount = amount or 1
	local used = Illegal.dailyCount(player, key)
	if used + amount > max then return false end
	IllegalSide:getSingleton():get(player).Daily[key] = used + amount
	IllegalSide:getSingleton():save(player)
	return true
end

--[[ E tuşu: modüller işleyici kaydeder, ilk işleyen kazanır ]]
Illegal.UseHandlers = {}
function Illegal.onUse(priority, handler)
	table.insert(Illegal.UseHandlers, {priority = priority, handler = handler})
	table.sort(Illegal.UseHandlers, function(a, b) return a.priority < b.priority end)
end

function Illegal.use(player)
	if not Illegal.isPlayer(player) or isPedDead(player) or JobMinigame:getSingleton():isPlaying(player) then return end
	if getTickCount() - (player.m_IllegalUseTick or 0) < 700 then return end
	player.m_IllegalUseTick = getTickCount()
	for _, entry in ipairs(Illegal.UseHandlers) do
		if entry.handler(player) then return true end
	end
end

--[[ Sunucunun kurduğu menü. satirlar: {id, ad, alt, sag, metin, degerler, kapali, run}. run(oyuncu, miktar) yoksa callback(oyuncu, id, miktar) çalışır. Seçim burada doğrulanır. ]]
IllegalMenu = {}
function IllegalMenu.open(player, menu, callback)
	local x, y, z = getElementPosition(player)
	local dimension = getElementDimension(player)
	local rows, byId = {}, {}
	for i, row in ipairs(menu.satirlar) do
		byId[row.id] = row
		rows[i] = {id = row.id, ik = row.ik, ad = row.ad, alt = row.alt, sag = row.sag, kapali = row.kapali,
			ayrinti = {metin = row.metin, degerler = row.degerler}}
	end
	if #rows == 0 then return player:sendInfo(menu.bos or "Şu an yapılacak bir şey yok.") end
	ScreenManager:getSingleton():open(player, "liste", {ad = "illegal", yer = "sag", baslik = menu.baslik, alt = menu.alt, satirlar = rows,
		tuslar = {{k = "Enter", e = menu.dugme or "Seç", is = "sec"}}, miktar = menu.miktar}, function(p, action, data)
		if action ~= "sec" then return end
		if isPedDead(p) or getElementDimension(p) ~= dimension or (not menu.uzak and Illegal.distance(p, x, y, z) > 8) then
			return ScreenManager:getSingleton():close(p, "illegal")
		end
		local row = byId[data.id]
		if not row then return end
		if row.kapali then return p:sendError(row.kapali) end
		local amount = 1
		if menu.miktar then
			amount = ScreenManager.amount(data, row.enCok or menu.miktar[2])
			if not amount or amount < menu.miktar[1] then return p:sendError("Bu miktar olmaz.") end
		end
		if not menu.acikKal then ScreenManager:getSingleton():close(p, "illegal") end
		if row.run then return row.run(p, amount) end
		callback(p, row.id, amount)
	end)
end

--[[ Ortak minigame altyapısının üstüne yerinde durma ve ayakta olma şartı ]]
function Illegal.minigame(player, kind, title, hint, difficulty, callback)
	local x, y, z = getElementPosition(player)
	local vehicle = player.vehicle
	local started = JobMinigame:getSingleton():start(player, kind, {title = title, hint = hint, difficulty = difficulty, job = "suc"}, function(p, score)
		if isPedDead(p) then return end
		if p.vehicle ~= vehicle or (not vehicle and Illegal.distance(p, x, y, z) > 4) then score = 0 end
		callback(p, score, score > 0)
	end)
	if not started then player:sendError("Önce elindeki işi bitir.") end
	return started
end

--[[ Belli süre yerinde durmayı isteyen iş ]]
function Illegal.hold(player, seconds, title, callback)
	if player.m_IllegalHold then return false end
	local x, y, z = getElementPosition(player)
	local dimension = getElementDimension(player)
	player:triggerEvent("illegalHold", seconds, title)
	player.m_IllegalHold = setTimer(function()
		if not isElement(player) then killTimer(sourceTimer) return end
		local left = select(2, getTimerDetails(sourceTimer))
		if isPedDead(player) or getElementDimension(player) ~= dimension or Illegal.distance(player, x, y, z) > 2.5 then
			killTimer(sourceTimer)
			player.m_IllegalHold = nil
			player:triggerEvent("illegalHold", false)
			player:sendError("Yerinden ayrıldın, iş yarım kaldı.")
		elseif left == 1 then
			player.m_IllegalHold = nil
			player:triggerEvent("illegalHold", false)
			callback(player)
		end
	end, 500, math.max(1, math.floor(seconds * 2)))
	return true
end

--[[ Taşınan çanta/eşya. kind: "ganimet", "aklama", "harac" ]]
IllegalBag = {Map = {}}
function IllegalBag.create(x, y, z, dimension, data)
	local object = createObject(data.model or 1550, x, y, z)
	setElementDimension(object, dimension)
	setElementCollisionsEnabled(object, false)
	IllegalBag.Map[object] = data
	return object
end

function IllegalBag.carried(player, kind)
	local object = player:getPlayerAttachedObject()
	local data = object and IllegalBag.Map[object]
	if data and (not kind or data.kind == kind) then return object, data end
end

function IllegalBag.remove(object)
	if not IllegalBag.Map[object] then return end
	IllegalBag.Map[object] = nil
	if not isElement(object) then return end
	for _, player in ipairs(getElementsByType("player")) do
		if player.getPlayerAttachedObject and player:getPlayerAttachedObject() == object then player:detachPlayerObject(object) end
	end
	destroyElement(object)
end

function IllegalBag.holder(object)
	for _, player in ipairs(getElementsByType("player")) do
		if player.getPlayerAttachedObject and player:getPlayerAttachedObject() == object then return player end
	end
end

function IllegalBag.use(player)
	if player.vehicle or player:getPlayerAttachedObject() then return end
	local px, py, pz = getElementPosition(player)
	for object, data in pairs(IllegalBag.Map) do
		if not isElement(object) then
			IllegalBag.Map[object] = nil
		elseif getElementDimension(object) == getElementDimension(player) and getElementInterior(object) == getElementInterior(player)
			and getDistanceBetweenPoints3D(px, py, pz, getElementPosition(object)) < 2.5 and not IllegalBag.holder(object) then
			local allowed = not data.onPickup or data.onPickup(player, object, data)
			if allowed and IllegalBag.Map[object] then player:attachPlayerObject(object) end
			return true
		end
	end
end

--[[ Konuşulan NPC. onlyIllegal: tanımadığıyla konuşmaz ]]
IllegalNpc = {Map = {}}
function IllegalNpc.create(name, skin, x, y, z, rotation, dimension, onlyIllegal, onTalk)
	local ped = NPC:new(skin, x, y, z, rotation)
	setElementDimension(ped, dimension)
	setElementFrozen(ped, true)
	ped:setImmortal(true)
	setElementData(ped, "Ped:fakeNameTag", name)
	setElementData(ped, "NPC:Immortal_serverside", true)
	setElementData(ped, "IllegalNpc", true)
	IllegalNpc.Map[ped] = {name = name, onlyIllegal = onlyIllegal, onTalk = onTalk}
	addEventHandler("onElementClicked", ped, function(button, state, player)
		if button == "left" and state == "down" then IllegalNpc.talk(player, ped) end
	end)
	return ped
end

function IllegalNpc.talk(player, ped)
	local info = IllegalNpc.Map[ped]
	if not info or not Illegal.isPlayer(player) or isPedDead(player) or player.vehicle then return end
	local x, y, z = getElementPosition(ped)
	if getElementDimension(player) ~= getElementDimension(ped) or Illegal.distance(player, x, y, z) > 5 then return end
	if info.onlyIllegal and not player:isIllegal() then
		player:sendPedChatMessage(info.name, "Seni tanımıyorum, işine bak.")
		return true
	end
	info.onTalk(player, ped)
	return true
end

function IllegalNpc.use(player)
	for ped in pairs(IllegalNpc.Map) do
		if isElement(ped) and getElementDimension(ped) == getElementDimension(player) then
			local x, y, z = getElementPosition(ped)
			if Illegal.distance(player, x, y, z) < 2.5 then return IllegalNpc.talk(player, ped) end
		end
	end
end

function Illegal.initialize()
	addRemoteEvents{"illegalUse"}
	addEventHandler("illegalUse", root, function() if client then Illegal.use(client) end end)
	Illegal.onUse(50, IllegalBag.use)
	Illegal.onUse(5, IllegalNpc.use) -- bazı NPC'ler kapının dibinde durur
	addEventHandler("onPlayerDamage", root, function(attacker)
		if isElement(attacker) and getElementType(attacker) == "vehicle" then attacker = getVehicleOccupant(attacker) end
		if isElement(attacker) and getElementType(attacker) == "player" and attacker ~= source then
			source.m_LastCombat, attacker.m_LastCombat = getTickCount(), getTickCount()
		end
	end)

	IllegalSide:new()
	Underworld:new()
	GangManager:new()
	Turf:new()
	GangBase:new()
	BlackMarket:new()
	HouseRobbery:new()
	CarTheft:new()
	DrugTrade:new()
	ConvoyManager:new()
	AirDrop:new()
	Laundering:new()
	FakeId.initialize()
end
