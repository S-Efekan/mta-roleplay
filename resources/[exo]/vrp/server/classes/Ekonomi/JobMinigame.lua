-- Meslek minigame'lerinin sunucu tarafı: işi, süreyi ve sonucu sunucu denetler.
-- JobMinigame:getSingleton():start(player, "odun", {title = ..., hint = ..., difficulty = 1-5, job = "oduncu"}, function(player, score) end)
JobMinigame = inherit(Singleton)
addRemoteEvents{"minigameResult"}

function JobMinigame:constructor()
	self.m_Sessions = {}
	self.m_NextId = 0
	addEventHandler("minigameResult", root, function(id, score)
		if client then self:onResult(client, id, score) end
	end)
	PlayerManager:getSingleton():getQuitHook():register(function(player) self:cancel(player) end)
	PlayerManager:getSingleton():getWastedHook():register(function(player) self:cancel(player) end)
end

function JobMinigame:start(player, kind, options, callback)
	local definition = MINIGAMES[kind] or error("Bilinmeyen minigame: " .. tostring(kind))
	if self.m_Sessions[player] then return false end
	options = table.copy(options or {})
	-- Meslek seviyesi hedefi büyütür.
	local level = options.job and player:getJobXPLevel(options.job) or 1
	options.zorluk = math.max(1, math.min(5, (options.difficulty or 3) - math.floor(level / 5)))
	self.m_NextId = self.m_NextId + 1
	local session = {id = self.m_NextId, start = getTickCount(), definition = definition, callback = callback, minTime = options.minTime or definition.minTime}
	session.timer = setTimer(function() self:finish(player, 0) end, definition.timeout, 1)
	self.m_Sessions[player] = session
	player:triggerEvent("minigameStart", session.id, kind, options)
	return true
end

function JobMinigame:onResult(player, id, score)
	local session = self.m_Sessions[player]
	if not session or session.id ~= id then return end
	score = tonumber(score)
	if not score or isNan(score) then score = 0 end
	-- Ağ gecikmesi süreyi yalnız uzatabilir; en kısa süreden hızlı sonuç kabul edilmez.
	if score > 0 and getTickCount() - session.start < session.minTime then score = 0 end
	self:finish(player, math.max(0, math.min(1, score)))
end

function JobMinigame:finish(player, score)
	local session = self:clear(player)
	if session and isElement(player) then
		session.callback(player, score)
	end
end

-- Sonuç bildirmeden kapatır (çıkış, ölüm).
function JobMinigame:cancel(player)
	local session = self:clear(player)
	if session and isElement(player) then
		player:triggerEvent("minigameCancel", session.id)
	end
end

function JobMinigame:clear(player)
	local session = self.m_Sessions[player]
	if not session then return end
	self.m_Sessions[player] = nil
	if isTimer(session.timer) then killTimer(session.timer) end
	return session
end

function JobMinigame:isPlaying(player)
	return self.m_Sessions[player] ~= nil
end
