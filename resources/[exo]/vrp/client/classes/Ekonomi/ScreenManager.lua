-- Sunucunun açtığı ekranları ve minigame'leri arayuz resource'una iletir.
ScreenManager = inherit(Singleton)
addRemoteEvents{"screenOpen", "screenClose", "minigameStart", "minigameCancel", "jobLuck"}
addEvent("onArayuz", false)

function ScreenManager:constructor()
	self.m_Open = {}
	addEventHandler("screenOpen", root, bind(self.open, self))
	addEventHandler("screenClose", root, bind(self.close, self))
	addEventHandler("minigameStart", root, bind(self.startMinigame, self))
	addEventHandler("minigameCancel", root, bind(self.cancelMinigame, self))
	addEventHandler("jobLuck", root, function(name, factor, amount)
		self:call("bildirim", ("%s! Kazancın x%s: %s"):format(name, tostring(factor):gsub("%.", ","), toMoneyString(amount)), "iyi")
	end)
	addEventHandler("onArayuz", root, bind(self.onAction, self))
end

function ScreenManager:call(name, ...)
	local resource = getResourceFromName("arayuz")
	if not resource or getResourceState(resource) ~= "running" then
		ErrorBox:new("Arayüz yüklenmedi. Yöneticiye haber ver.")
		return false
	end
	return call(resource, name, ...)
end

function ScreenManager:open(kind, data)
	self.m_Open[data.ad] = true
	self:call("ac", kind, data)
end

function ScreenManager:close(name)
	if not self.m_Open[name] then return end
	self.m_Open[name] = nil
	self:call("kapat", name)
end

function ScreenManager:onAction(name, action, data)
	if self.m_Minigame and name == self.m_Minigame.name then
		if action == "bitti" or action == "kapandi" then
			local id, score = self.m_Minigame.id, action == "bitti" and data and data.puan or 0
			self.m_Minigame = nil
			triggerServerEvent("minigameResult", localPlayer, id, score)
		end
		return
	end
	if not self.m_Open[name] then return end
	if action == "kapandi" then self.m_Open[name] = nil end
	triggerServerEvent("screenAction", localPlayer, name, action, data)
end

function ScreenManager:startMinigame(id, kind, options)
	self.m_Minigame = {id = id, name = "minigame" .. id}
	self:call("ac", "oyun", {ad = self.m_Minigame.name, tur = kind, zorluk = options.zorluk, baslik = options.title, metin = options.hint})
end

function ScreenManager:cancelMinigame(id)
	if self.m_Minigame and self.m_Minigame.id == id then
		local name = self.m_Minigame.name
		self.m_Minigame = nil
		self:call("kapat", name)
	end
end
