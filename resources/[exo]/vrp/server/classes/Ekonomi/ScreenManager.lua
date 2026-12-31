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
	handler = handler or function() end
	if type(data.sekmeler) == "table" and type(data.sekmeler[1]) == "table" then
		handler = self:applyTabs(player, kind, data, handler)
	end
	self.m_Handlers[player] = self.m_Handlers[player] or {}
	self.m_Handlers[player][data.ad] = handler
	player:triggerEvent("screenOpen", kind, data)
end

-- Sekmeli liste: sekmeler = {{ad =, satirlar =, tuslar =, miktar =, bos =}, ...}. Ekrana sekme adları ve açık sekmenin
-- içeriği gider; ekran "sekme" eylemiyle (veri.sekme = sıra ya da ad) başka sekme isteyebilir.
function ScreenManager:applyTabs(player, kind, data, handler)
	local tabs = data.sekmeler
	data.sekmeler = {}
	for i, tab in ipairs(tabs) do data.sekmeler[i] = tab.ad end
	local function show(index)
		data.sekme = index
		data.satirlar, data.tuslar, data.miktar, data.bos = tabs[index].satirlar, tabs[index].tuslar, tabs[index].miktar, tabs[index].bos
	end
	show(tabs[data.sekme] and data.sekme or 1)
	return function(player, action, values)
		if action ~= "sekme" then return handler(player, action, values) end
		local index = tabs[tonumber(values.sekme)] and tonumber(values.sekme) or table.find(data.sekmeler, values.sekme)
		if index then
			show(index)
			player:triggerEvent("screenOpen", kind, data)
		end
	end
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
