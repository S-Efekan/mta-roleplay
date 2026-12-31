-- 10. seviyede kurulan usta işletmeleri: ekip, işlerden pay ve günlük sözleşme. Komut: /isletme
Mastery = inherit(Singleton)

function Mastery:constructor()
	self.m_Bank = BankServer.get("server.mastery")
	self.m_Businesses = {}		-- [sahip id]
	self.m_Workers = {}			-- [çalışan id] = işletme
	for _, row in ipairs(sql:queryFetch("SELECT * FROM ??_master_business", sql:getPrefix())) do
		if JOBS[row.Job] then self:add(row.OwnerId, row.Job, fromJSON(row.Data), row.LastWork) end
	end
	table.insert(PlayerEconomy.WorkListeners, function(player, job, amount) self:onWork(player, job, amount) end)
	self.m_OpsTimer = setTimer(bind(self.minute, self), 60 * 1000, 0)
	self.m_Timer = setTimer(bind(self.hourly, self), 60 * 60 * 1000, 0)
	self.m_Npc = ServiceNPC.create(187, Vector3(1489.6, -1765.5, 18.80), 0, "Ticaret odası", bind(self.openFounding, self), {name = "Ticaret odası"})
	addCommandHandler("isletme", function(player) if player:isLoggedIn() then self:open(player) end end)
end

function Mastery:destructor()
	for _, business in pairs(self.m_Businesses) do self:save(business) end
end

function Mastery:add(ownerId, job, data, lastWork)
	data = data or {}
	local business = {owner = ownerId, job = job, name = data.name or JOBS[job].master, till = data.till or 0, workers = data.workers or {}, day = data.day or 0, progress = data.progress or 0,
		done = data.done or false, imported = data.imported or 0, lastWork = lastWork}
	self.m_Businesses[ownerId] = business
	self:loadOps(business, data.ops or {})
	for _, worker in ipairs(business.workers) do self.m_Workers[worker[1]] = business end
	return business
end

function Mastery:save(business)
	sql:queryExec("INSERT INTO ??_master_business (OwnerId, Job, Data, LastWork) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE Job = VALUES(Job), Data = VALUES(Data), LastWork = VALUES(LastWork)",
		sql:getPrefix(), business.owner, business.job, toJSON({name = business.name, till = math.floor(business.till), workers = business.workers, day = business.day, progress = math.floor(business.progress), done = business.done, imported = business.imported, ops = self:getOpsData(business)}, true), business.lastWork)
end

-- Oyuncunun bu meslekte sahibi ya da çalışanı olduğu işletme
function Mastery:getBusiness(playerId, job)
	local business = self.m_Businesses[playerId]
	if not business or job and business.job ~= job then business = self.m_Workers[playerId] end
	if business and (not job or business.job == job) then return business end
end

function Mastery:newDay(business)
	local day = Restaurant.getDay()
	if business.day ~= day then business.day, business.progress, business.done = day, 0, false end
end

function Mastery:onWork(player, job, amount)
	local business = self:getBusiness(player:getId(), job)
	if not business or not amount or amount <= 0 then return end
	self:newDay(business)
	business.lastWork = getRealTime().timestamp
	if business.owner ~= player:getId() then
		business.till = business.till + math.floor(amount * MASTER_SHARE)
		local bonus = math.floor(amount * MASTER_WORKER_BONUS)
		if bonus > 0 then self.m_Bank:transferMoney({player, true}, bonus, business.name, "Job", "Mastery", {silent = true}) end
	end
	business.progress = business.progress + amount
	self:workForOps(business, amount)
	if business.progress >= MASTER_CONTRACT_TARGET and not business.done then
		business.done = true
		local factor, name = PlayerEconomy.drawLuck(0, 0.1)
		local reward = math.floor(MASTER_CONTRACT_REWARD * factor)
		business.till = business.till + reward
		self:notify(business, ("%s: günlük sözleşme tamam, kasaya %s girdi%s."):format(business.name, toMoneyString(reward), name and " (" .. name .. ")" or ""))
		self:save(business)
	end
end

function Mastery:notify(business, text)
	local owner, offline = DatabasePlayer.get(business.owner)
	if offline then owner:addOfflineMessage(text) delete(owner) else owner:sendInfo(text) end
end

function Mastery:hourly()
	for _, business in pairs(self.m_Businesses) do
		if getRealTime().timestamp - business.lastWork > MASTER_IDLE_DAYS * 86400 then
			self:notify(business, ("%s %d gün çalışmadığı için kapandı. Kasası ve kuruluş bedelinin yarısı bankana yattı."):format(business.name, MASTER_IDLE_DAYS))
			self:close(business)
		else
			self:supplyRestaurants(business)
			self:save(business)
		end
	end
end

-- Kapanışta kasa, kuruluş bedelinin yarısı ve sonradan alınan araçların yarısı döner.
function Mastery:getRefund(business)
	local op = MASTER_OPS[business.job]
	return math.floor(business.till + MASTER_PRICE / 2 + (op and (business.units - 1) * op.price / 2 or 0))
end

function Mastery:close(business)
	self.m_Bank:transferMoney({"player", business.owner, true}, self:getRefund(business), business.name, "Job", "Mastery")
	for _, worker in ipairs(business.workers) do self.m_Workers[worker[1]] = nil end
	self.m_Businesses[business.owner] = nil
	self:refreshScene(business)
	sql:queryExec("DELETE FROM ??_master_business WHERE OwnerId = ?", sql:getPrefix(), business.owner)
end

-- Kuruluş ----------------------------------------------------------------------------

function Mastery:openFounding(player)
	if self.m_Businesses[player:getId()] then self:open(player) return end
	local rows = {}
	for job, contract in pairs(MASTER_CONTRACTS) do
		local level = player:getJobXPLevel(job)
		table.insert(rows, {id = job, level = level, ik = "isletme", ad = JOBS[job].master, alt = ("%s, seviyen %d"):format(JOBS[job].name, level), sag = toMoneyString(MASTER_PRICE), kapali = level < JOB_XP_MAX_LEVEL and "10. seviye ister" or nil})
	end
	table.sort(rows, function(a, b) if a.level ~= b.level then return a.level > b.level end return a.ad < b.ad end)
	ScreenManager:getSingleton():open(player, "liste", {ad = "isletmeKur", yer = "orta", baslik = "Ticaret odası", alt = "Tek işletme kurabilirsin. Çalışanların işinden %10 pay alırsın.", satirlar = rows, tuslar = {{k = "Enter", e = "Kur", is = "kur"}}}, function(player, action, data)
		if action == "kur" and ServiceNPC.isNear(player, self.m_Npc) and self:found(player, data.id) then
			ScreenManager:getSingleton():close(player, "isletmeKur")
			self:open(player)
		end
	end)
end

function Mastery:found(player, job)
	if not MASTER_CONTRACTS[job] or player:getJobXPLevel(job) < JOB_XP_MAX_LEVEL then player:sendError("Bu işletme için meslekte 10. seviye olmalısın.") return end
	if self.m_Businesses[player:getId()] then player:sendError("Zaten bir işletmen var.") return end
	if not player:transferBankMoney(self.m_Bank, MASTER_PRICE, JOBS[job].master, "Job", "Mastery") then player:sendError(("Bankanda %s olmalı."):format(toMoneyString(MASTER_PRICE))) return end
	local business = self:add(player:getId(), job, nil, getRealTime().timestamp)
	self:save(business)
	player:sendSuccess(("%s kuruldu. /isletme ile yönetirsin."):format(business.name))
	return business
end

-- Yönetim ----------------------------------------------------------------------------

function Mastery:open(player)
	local business = self:getBusiness(player:getId())
	if not business then player:sendInfo("İşletmen yok. Bir meslekte 10. seviyeye gelince belediyedeki ticaret odasından kurarsın.") return end
	self:newDay(business)
	local owner = business.owner == player:getId()
	local rows = {{id = "sozlesme", ik = "sozlesme", ad = MASTER_CONTRACTS[business.job], alt = business.done and "Bugünkü sözleşme tamam" or "Ekip bugün bu tutarda iş bitirsin", sag = ("%s / %s"):format(toMoneyString(math.floor(math.min(business.progress, MASTER_CONTRACT_TARGET))), toMoneyString(MASTER_CONTRACT_TARGET))}}
	if owner then
		table.insert(rows, {id = "kasa", ik = "para", ad = "Kasayı boşalt", sag = toMoneyString(math.floor(business.till))})
		table.insert(rows, {id = "ozel", ik = "isletme", ad = "Özel işler", alt = MASTER_OPS[business.job] and ("%s, %d iş hakkı"):format(MASTER_OPS[business.job].name, business.tokens) or nil})
		for _, worker in ipairs(business.workers) do table.insert(rows, {id = "cikar" .. worker[1], ik = "kisi", ad = worker[2], alt = "Seçersen işten çıkarırsın"}) end
		for _, other in ipairs(getElementsWithinRange(player:getPosition(), 10, "player")) do
			if other ~= player and other:isLoggedIn() and other:getDimension() == player:getDimension() and not self.m_Workers[other:getId()] then table.insert(rows, {id = "al" .. other:getId(), ik = "kisi", ad = ("%s: işe al"):format(other:getName())}) end
		end
		table.insert(rows, {id = "ad", ik = "kalem", ad = "Adını değiştir"})
		table.insert(rows, {id = "kapat", ik = "sat", ad = "İşletmeyi kapat", alt = ("Kasayla birlikte %s döner"):format(toMoneyString(self:getRefund(business)))})
	else
		table.insert(rows, {id = "ayril", ik = "kapi", ad = "İşten ayrıl"})
	end
	ScreenManager:getSingleton():open(player, "liste", {ad = "isletme", yer = "orta", baslik = business.name, alt = ("%d / %d çalışan. Çalışan iş başına %%5 fazla kazanır, işletmeye %%10 pay yazılır."):format(#business.workers, self:getWorkerLimit(business)), satirlar = rows, tuslar = {{k = "Enter", e = "Seç", is = "sec"}}}, function(player, action, data)
		if action == "sec" and self:getBusiness(player:getId()) == business then self:onSelect(player, business, tostring(data.id)) end
	end)
end

function Mastery:onSelect(player, business, id)
	if id == "ayril" and self.m_Workers[player:getId()] == business then
		self:removeWorker(business, player:getId())
		ScreenManager:getSingleton():close(player, "isletme")
		return
	end
	if business.owner ~= player:getId() then return end
	if id == "kasa" then
		local amount = math.floor(business.till)
		if amount > 0 and self.m_Bank:transferMoney({player, true}, amount, business.name, "Job", "Mastery") then business.till = 0 end
	elseif id == "ozel" then self:openOps(player, business) return
	elseif id:sub(1, 5) == "cikar" then self:removeWorker(business, tonumber(id:sub(6)))
	elseif id:sub(1, 2) == "al" then self:hire(player, business, tonumber(id:sub(3))) return
	elseif id == "ad" then
		ScreenManager:getSingleton():open(player, "form", {ad = "isletmeAd", baslik = "İşletmenin adı", alanlar = {{id = "ad", ad = "Ad", tur = "yazi", deger = business.name}}, gonder = "Kaydet"}, function(player, action, data)
			local name = data.ad or type(data.alanlar) == "table" and data.alanlar.ad
			if action ~= "gonder" or type(name) ~= "string" then return end
			name = name:gsub("[%c#]", "")
			if utfLen(name) < 3 or utfLen(name) > 32 then player:sendError("Ad 3-32 harf olmalı.") return end
			business.name = name
			self:save(business)
			ScreenManager:getSingleton():close(player, "isletmeAd")
			self:open(player)
		end)
		return
	elseif id == "kapat" then
		ScreenManager:getSingleton():open(player, "onay", {ad = "isletmeKapat", baslik = "İşletmeyi kapat", metin = ("Ekip dağılır, depodaki mal gider. Bankana %s yatar."):format(toMoneyString(self:getRefund(business))), evet = "Kapat"}, function(player, action)
			ScreenManager:getSingleton():close(player, "isletmeKapat")
			if action == "evet" and self.m_Businesses[player:getId()] == business then
				ScreenManager:getSingleton():close(player, "isletme")
				self:close(business)
			end
		end)
		return
	else
		return
	end
	self:save(business)
	self:open(player)
end

function Mastery:hire(player, business, targetId)
	local target = targetId and DatabasePlayer.Map[targetId]
	if not isElement(target) or (target:getPosition() - player:getPosition()).length > 12 or target:getDimension() ~= player:getDimension() then return end
	if #business.workers >= self:getWorkerLimit(business) then player:sendError(("En çok %d çalışan alabilirsin."):format(self:getWorkerLimit(business))) return end
	QuestionBox:new(target, ("%s seni işe almak istiyor: %s. %s işlerinden %%5 fazla kazanırsın. Kabul ediyor musun?"):format(player:getName(), business.name, JOBS[business.job].name), function()
		if isElement(target) and self.m_Businesses[business.owner] == business and self:addWorker(business, target) and isElement(player) then player:sendSuccess(("%s işe girdi."):format(target:getName())) end
	end, function() if isElement(player) then player:sendInfo("Teklifin kabul edilmedi.") end end, player, 12)
end

function Mastery:addWorker(business, target)
	local id = target:getId()
	if id == business.owner or self.m_Workers[id] or #business.workers >= self:getWorkerLimit(business) then return false end
	table.insert(business.workers, {id, target:getName()})
	self.m_Workers[id] = business
	self:save(business)
	target:sendSuccess(("%s ekibine girdin."):format(business.name))
	return true
end

function Mastery:removeWorker(business, id)
	for i, worker in ipairs(business.workers) do
		if worker[1] == id then
			table.remove(business.workers, i)
			self.m_Workers[id] = nil
			self:save(business)
			return true
		end
	end
end

-- İthalat deposu: günde bir ucuz parti
function Mastery:import(player, business)
	local hall = MARKET_HALLS.ls
	local vehicle = (player:getPosition() - Vector3(hall.x, hall.y, hall.z)).length < 40 and Cargo.findVehicle(player, player:getPosition(), 15)
	self:newDay(business)
	if business.job ~= "tuccar" or business.imported == business.day then return false end
	if not vehicle then player:sendError("Yük aracınla Los Santos limanındaki halin yanında ol.") return false end
	local good = MARKET_ORDER[math.random(#MARKET_ORDER)]
	local amount = math.min(MASTER_IMPORT_AMOUNT, Cargo.getRoom(vehicle, good))
	local price = math.floor(amount * MARKET_GOODS[good].base * MASTER_IMPORT_FACTOR)
	if amount < 1 or not player:transferBankMoney(self.m_Bank, price, "İthalat: " .. MARKET_GOODS[good].name, "Job", "Mastery") then player:sendError("Araçta yer ya da bankanda yeterli para yok.") return false end
	Cargo.change(vehicle, good, amount)
	business.imported = business.day
	player:sendSuccess(("%d birim %s alındı: %s"):format(amount, MARKET_GOODS[good].name:lower(), toMoneyString(price)))
	return true
end
