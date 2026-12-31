-- Çete kuruluşu: GANG_FOUNDER_COUNT kişi yan yana durur, her biri şartları taşır,
-- onay verir ve kendi payını öder. Kimse onaylamadan kimseden para alınmaz.
-- Aday dönemi, aidat ve üye sınırı GangManager içinde.
GangFounding = {}
GangFounding.TIMEOUT = 60 * 1000
GangFounding.Requests = {} -- [lider] = {name, founders, accepted}

-- Oyuncunun kurucu olmasına engel varsa sebebini döndürür
function GangFounding.getProblem(player)
	if not isElement(player) or not player.getAccount or not player:getAccount() then return "oyunda değil" end
	if player:getGroup() then return "zaten bir firmada veya çetede" end
	if player:getFaction() and player:getFaction():isStateFaction() then return "devlet görevlisi" end
	if not player:isIllegal() then return "illegal tarafta değil" end
	if IllegalSide:getSingleton():get(player).Crimes < GANG_FOUNDER_MIN_CRIMES then
		return ("en az %d suç işi yapmamış"):format(GANG_FOUNDER_MIN_CRIMES)
	end
	local left = GangManager:getSingleton():getLeaveProblem(player)
	if left then return left end
	if player:getPlayTime() < GANG_FOUNDER_MIN_PLAYTIME then
		return ("%d saatten az oynamış"):format(GANG_FOUNDER_MIN_PLAYTIME / 60)
	end
	if player:getMoney() < GANG_FOUNDER_COST then
		return ("üzerinde %s yok"):format(toMoneyString(GANG_FOUNDER_COST))
	end
	return nil
end

function GangFounding.isNear(leader, player)
	return leader:getInterior() == player:getInterior() and leader:getDimension() == player:getDimension()
		and getDistanceBetweenPoints3D(leader:getPosition(), player:getPosition()) <= GANG_FOUNDER_RANGE
end

function GangFounding.start(leader, name)
	if GangFounding.Requests[leader] then
		leader:sendError("Önceki çete kurma isteğin hâlâ yanıt bekliyor.")
		return
	end
	local problem = GangFounding.getProblem(leader)
	if problem then
		leader:sendError(("Çete kuramazsın: %s."):format(problem))
		return
	end

	local founders = {leader}
	for _, player in ipairs(getElementsByType("player")) do
		if #founders < GANG_FOUNDER_COUNT and player ~= leader and not GangFounding.getProblem(player)
			and GangFounding.isNear(leader, player) then
			founders[#founders + 1] = player
		end
	end
	if #founders < GANG_FOUNDER_COUNT then
		leader:sendError(("Yanında şartları taşıyan %d kişi daha olmalı: en az %d saat oynamış, grupsuz ve üzerinde %s olan."):format(
			GANG_FOUNDER_COUNT - #founders, GANG_FOUNDER_MIN_PLAYTIME / 60, toMoneyString(GANG_FOUNDER_COST)))
		return
	end

	local request = {name = name, founders = founders, accepted = {[leader] = true}}
	GangFounding.Requests[leader] = request
	if #founders == 1 then return GangFounding.finish(leader, request) end

	for _, player in ipairs(founders) do
		if player ~= leader then
			QuestionBox:new(player, ("%s, %s adlı çeteyi kuruyor. Payın %s. Kurucu olmak istiyor musun?"):format(
				leader:getName(), name, toMoneyString(GANG_FOUNDER_COST)),
				function() GangFounding.accept(leader, request, player) end,
				function() GangFounding.cancel(leader, request, ("%s kabul etmedi."):format(player:getName())) end,
				leader, GANG_FOUNDER_RANGE)
		end
	end
	leader:sendInfo("Kurucuların onayı bekleniyor.")
	setTimer(function() GangFounding.cancel(leader, request, "Süre doldu.") end, GangFounding.TIMEOUT, 1)
end

function GangFounding.accept(leader, request, player)
	if GangFounding.Requests[leader] ~= request then
		player:sendError("Bu çete kurma isteği artık geçerli değil.")
		return
	end
	request.accepted[player] = true
	for _, founder in ipairs(request.founders) do
		if not request.accepted[founder] then return end
	end
	GangFounding.finish(leader, request)
end

function GangFounding.cancel(leader, request, reason)
	if GangFounding.Requests[leader] ~= request then return end
	GangFounding.Requests[leader] = nil
	for _, founder in ipairs(request.founders) do
		if isElement(founder) then
			founder:sendError(("%s kurulamadı: %s"):format(request.name, reason))
		end
	end
end

function GangFounding.finish(leader, request)
	-- Onay beklenirken para harcanmış, oyuncu uzaklaşmış veya isim alınmış olabilir
	for _, founder in ipairs(request.founders) do
		local problem = GangFounding.getProblem(founder)
		if not problem and not GangFounding.isNear(leader, founder) then problem = "uzaklaştı" end
		if problem then
			local who = isElement(founder) and founder:getName() or "Bir kurucu"
			return GangFounding.cancel(leader, request, ("%s: %s."):format(who, problem))
		end
	end
	local manager = GroupManager:getSingleton()
	if manager:getByName(request.name) then
		return GangFounding.cancel(leader, request, "Bu isim alınmış.")
	end
	local group = Group.create(request.name, GroupManager.GroupTypes["Gang"])
	if not group then return GangFounding.cancel(leader, request, "İç hata.") end

	GangFounding.Requests[leader] = nil
	for _, founder in ipairs(request.founders) do
		founder:transferMoney(manager.m_BankAccountServer, GANG_FOUNDER_COST, "Çete kuruluşu", "Group", "Creation")
		group:addPlayer(founder, founder == leader and GroupRank.Leader or GroupRank.Normal)
		founder:sendSuccess(("%s kuruldu."):format(request.name))
		manager:sendInfosToClient(founder)
	end
	leader:giveAchievement(60)
	group:addLog(leader, "Gang/Firma", ("hat die Gang %s erstellt!"):format(request.name))
	manager:addActiveGroup(group)
end
