-- Yeni oyuncu turu (~30 dakika): kural sınavı, ücretsiz ehliyet, üç pizza teslimatı ve banka. Toplam ödül 1.000 $.
-- eXo'nun turunun yerine yazıldı; istemci tarafı (ok, işaret, kutu) eXo'nundur.
Tour = inherit(Singleton)

-- arrive: işarete varınca çalışır, true dönerse adım biter. check: birkaç saniyede bir bakılır.
Tour.Steps = {
	{title = "Hoş geldin", text = "M tuşu haritayı açar. Oku izle, belediyenin önündeki işarete gel. Beş kısa soruyla şehrin kurallarını öğreneceksin.", arrived = "Beş sorunun dördünü bil. Geçemezsen on dakika sonra işarete yeniden gel.",
		x = 1481.09, y = -1770.12, z = 17.9, money = 150,
		arrive = function(tour, player) Exam.start(player, "kural", "Şehir kuralları", function(player, passed) if passed then tour:finishStep(player, 1) end end) end, again = true},
	{title = "Telefon ve taksi", text = "U tuşu telefonu açar: 112, taksi, ilan ve mesaj orada. Taksi çağır ya da yürü, sürücü kursuna git.", arrived = "Sürücü kursuna vardın.",
		x = 1779.07, y = -1725.88, z = 13.55, money = 100, arrive = function() return true end},
	{title = "Ehliyet", text = "Kursa girip görevliye tıkla: önce teori, sonra direksiyon sınavı. Tur boyunca otomobil ehliyeti ücretsiz.", arrived = "İçerideki görevliye tıkla. B tuşu imleci açar.",
		x = 1779.07, y = -1725.88, z = 13.55, money = 250, check = function(player) return player.m_HasDrivingLicense end},
	{title = "İlk işin", text = "Pizzacıya git, patrona tıklayıp işe gir ve üç pizza teslim et. Hızlı ve düzgün teslim edersen daha çok kazanırsın.", arrived = "Patrona tıkla ve işe gir. Kırmızı işaretten araç alırsın.",
		x = 2108.83, y = -1786.57, z = 12.56, money = 300, job = "pizza", count = 3},
	{title = "Paran güvende olsun", text = "Üstündeki nakdin yarısı ölünce düşer, bankadaki düşmez. Karakolun yanındaki bankamatiğe git.", arrived = "Bankamatiğe tıklayıp paranı yatır. Tuttuğun her işin seviyesi F1 menüsünde.",
		x = 1508.89, y = -1673.20, z = 13.05, money = 200, arrive = function() return true end},
}

function Tour:constructor()
	addRemoteEvents{"tourStart", "tourStop", "tourSuccess", "tourSkip"}
	addEventHandler("tourStart", root, bind(self.start, self))
	addEventHandler("tourStop", root, function() if client then self:stop(client) end end)
	addEventHandler("tourSuccess", root, function(id) if client then self:onArrive(client, id) end end)
	addEventHandler("tourSkip", root, function() if client then self:skip(client) end end)
	self.m_Active = {}		-- [oyuncu] = {step, count}
	self.m_BankAccountServer = BankServer.get("gameplay.tour")
	Player.getQuitHook():register(function(player)
		if self.m_Active[player] then self:save(player) self.m_Active[player] = nil end
	end)
	table.insert(PlayerEconomy.WorkListeners, function(player, job) self:onWork(player, job) end)
	self.m_Timer = setTimer(function()
		for player, state in pairs(self.m_Active) do
			local step = Tour.Steps[state.step]
			if step and step.check and step.check(player) then self:finishStep(player, state.step) end
		end
	end, 3000, 0)
end

function Tour:load(player)
	local row = sql:queryFetchSingle("SELECT Tour FROM ??_character WHERE Id = ?;", sql:getPrefix(), player:getId())
	local state = row and row.Tour and fromJSON(row.Tour) or {}
	return {step = tonumber(state.step) or 1, count = tonumber(state.count) or 0}
end

function Tour:save(player)
	sql:queryExec("UPDATE ??_character SET Tour = ? WHERE Id = ?;", sql:getPrefix(), toJSON(self.m_Active[player]), player:getId())
end

function Tour:start()
	if not client or not client:isLoggedIn() then return end
	self:begin(client)
end

function Tour:begin(player)
	local state = self:load(player)
	if state.step > #Tour.Steps then
		player:sendInfo("Turu daha önce bitirdin.")
		player:triggerEvent("tourStop")
		return
	end
	self.m_Active[player] = state
	self:show(player)
end

function Tour:show(player)
	local state = self.m_Active[player]
	local step = Tour.Steps[state.step]
	player:triggerEvent("tourShow", state.step, ("%s (%d/%d)"):format(step.title, state.step, #Tour.Steps), step.text, step.arrived, step.x, step.y, step.z)
end

function Tour:stop(player)
	if not self.m_Active[player] then return end
	self:save(player)
	self.m_Active[player] = nil
	player:triggerEvent("tourStop")
	player:sendInfo("Turu bitirdin. Fikrin değişirse F1 menüsünde Ayarlar'dan kaldığın yerden sürdürebilirsin.")
end

-- Adımı ödülsüz geçer
function Tour:skip(player)
	local state = self.m_Active[player]
	if not state then return end
	state.step, state.count = state.step + 1, 0
	self:save(player)
	player:triggerEvent("tourStop")
	if state.step > #Tour.Steps then
		self.m_Active[player] = nil
		player:sendSuccess("Turun sonuna geldin. İyi oyunlar.")
		return
	end
	self:show(player)
end

function Tour:onArrive(player, id)
	local state = self.m_Active[player]
	local step = state and state.step == id and Tour.Steps[id]
	if not step or (player:getPosition() - Vector3(step.x, step.y, step.z)).length > 8 then return end
	if step.arrive and step.arrive(self, player) then self:finishStep(player, id) return end
	-- Sınav kalınca işaret geri gelsin.
	if step.again then setTimer(function() if isElement(player) and self.m_Active[player] == state and state.step == id then self:show(player) end end, 3 * 60 * 1000, 1) end
end

function Tour:onWork(player, job)
	local state = self.m_Active[player]
	local step = state and Tour.Steps[state.step]
	if not step or step.job ~= job then return end
	state.count = state.count + 1
	if state.count >= step.count then self:finishStep(player, state.step)
	else player:sendShortMessage(("%d / %d teslimat"):format(state.count, step.count), "Tur") end
end

function Tour:finishStep(player, id)
	local state = self.m_Active[player]
	if not state or state.step ~= id then return end
	state.step, state.count = id + 1, 0
	self:save(player) -- ödül verilmeden kaydedilir, adım iki kez ödenmesin
	self.m_BankAccountServer:transferMoney({player, false}, Tour.Steps[id].money, "Tur", "Gameplay", "Tour")
	player:triggerEvent("tourStop")
	if state.step > #Tour.Steps then
		self.m_Active[player] = nil
		player:sendSuccess("Turu bitirdin. İlk 5 saat kimse sana zarar veremez, seni soyamaz; sen de suç işleyemezsin.")
		return
	end
	id = state.step
	setTimer(function() if isElement(player) and self.m_Active[player] == state and state.step == id then self:show(player) end end, 4000, 1)
end

-- Turdaki yeni oyuncu otomobil ehliyetini ücretsiz alır.
function Tour:isLicenseFree(player)
	local state = self.m_Active[player]
	return state ~= nil and state.step <= 3 and not player.m_HasDrivingLicense
end
