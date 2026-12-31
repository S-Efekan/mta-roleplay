-- Sunucudan arayuz resource'unun ekranlarını açar; cevap verilen fonksiyona gelir.
-- ScreenManager:getSingleton():open(player, "liste", {ad = "ruhsat", baslik = ..., satirlar = ...}, function(player, action, data) end)
-- Her ekranın adı (ad) oyuncu başına tektir. Aynı adla yeniden açmak içeriği yeniler.
ScreenManager = inherit(Singleton)
addRemoteEvents{"screenAction"}

function ScreenManager:constructor()
	self.m_Handlers = {}
	addEventHandler("screenAction", root, function(name, action, data)
		if not client or type(name) ~= "string" or type(action) ~= "string" then return end
		local handler = self.m_Handlers[client] and self.m_Handlers[client][name]
		if not handler or client:isDead() then return end
		if action == "kapandi" then self.m_Handlers[client][name] = nil return end
		-- Çift tıklama aynı işi iki kez yapmasın.
		if getTickCount() - (client.m_LastScreenAction or -1000) < 200 then return end
		client.m_LastScreenAction = getTickCount()
		handler(client, action, type(data) == "table" and data or {})
	end)
	PlayerManager:getSingleton():getQuitHook():register(function(player) self.m_Handlers[player] = nil end)
end

function ScreenManager:open(player, kind, data, handler)
	self.m_Handlers[player] = self.m_Handlers[player] or {}
	self.m_Handlers[player][data.ad] = handler or function() end
	player:triggerEvent("screenOpen", kind, data)
end

function ScreenManager:close(player, name)
	if self.m_Handlers[player] then self.m_Handlers[player][name] = nil end
	player:triggerEvent("screenClose", name)
end

-- Listeden gelen miktarı doğrular; geçersizse nil döner.
function ScreenManager.amount(data, max)
	local amount = tonumber(data.miktar)
	if not amount or isNan(amount) then return end
	amount = math.floor(amount)
	if amount < 1 or amount > max then return end
	return amount
end
