-- Oyuncunun kara parası, meslek XP'si, ruhsatları ve ortak iş ödemesi.
-- Üç taraf da bunu kullanır; ödeme hesabı yalnız burada yapılır.
PlayerEconomy = {}

function DatabasePlayer:loadEconomy(sync)
	local query = "SELECT * FROM ??_player_economy WHERE Id = ?;"
	local row
	if sync then
		row = sql:queryFetchSingle(query, sql:getPrefix(), self.m_Id)
	else
		row = sql:asyncQueryFetchSingle(query, sql:getPrefix(), self.m_Id)
	end
	row = row or {}
	self.m_JobXP = row.JobXP and fromJSON(row.JobXP) or {}
	self.m_Permits = row.Permits and fromJSON(row.Permits) or {}
	self.m_BadLuck = row.BadLuck or 0
	self.m_BlackMoney = row.BlackMoney or 0
	self.m_EconomyLoaded = true
	self:syncEconomy()
end

function DatabasePlayer:saveEconomy()
	-- Yüklenmeden kaydedersek bakiyeyi sıfırlarız.
	if not self.m_EconomyLoaded then return false end
	return sql:queryExec("INSERT INTO ??_player_economy (Id, BlackMoney, JobXP, BadLuck, Permits) VALUES (?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE BlackMoney = VALUES(BlackMoney), JobXP = VALUES(JobXP), BadLuck = VALUES(BadLuck), Permits = VALUES(Permits);",
		sql:getPrefix(), self.m_Id, self.m_BlackMoney, toJSON(self.m_JobXP, true), math.floor(self.m_BadLuck), toJSON(self.m_Permits, true))
end

function DatabasePlayer:syncEconomy()
	if not self:isActive() then return end
	self:setPrivateSync("BlackMoney", self.m_BlackMoney)
	self:setPrivateSync("JobXP", toJSON(self.m_JobXP, true))
	self:setPrivateSync("Permits", toJSON(self.m_Permits, true))
end

-- Kara para ------------------------------------------------------------------

function DatabasePlayer:getBlackMoney()
	return self.m_BlackMoney or 0
end

-- Verilen tutarı döndürür: 50.000 $ sınırı aşılırsa yalnız sığan kısım verilir.
function DatabasePlayer:giveBlackMoney(amount, reason)
	amount = math.floor(tonumber(amount) or 0)
	if isNan(amount) or amount <= 0 or not self.m_EconomyLoaded then return 0 end
	local given = math.min(amount, math.max(0, BLACK_MONEY_CARRY_LIMIT - self.m_BlackMoney))
	if given > 0 then
		self:changeBlackMoney(given, reason)
	end
	if given < amount and self:isActive() then
		self:sendWarning(("Üstünde en çok %s kara para taşıyabilirsin. %s sığmadı."):format(toMoneyString(BLACK_MONEY_CARRY_LIMIT), toMoneyString(amount - given)))
	end
	return given
end

function DatabasePlayer:takeBlackMoney(amount, reason)
	amount = math.floor(tonumber(amount) or 0)
	if isNan(amount) or amount <= 0 or self:getBlackMoney() < amount then return false end
	self:changeBlackMoney(-amount, reason)
	return true
end

-- Elden ele verme. Alıcının üstüne sığmıyorsa hiç vermez.
function DatabasePlayer:transferBlackMoney(target, amount, reason)
	amount = math.floor(tonumber(amount) or 0)
	if target == self or isNan(amount) or amount <= 0 then return false end
	if target:getBlackMoney() + amount > BLACK_MONEY_CARRY_LIMIT then return false end
	if not self:takeBlackMoney(amount, reason) then return false end
	target:giveBlackMoney(amount, reason)
	return true
end

-- Tutuklanınca tamamına el konur. El konan tutarı döndürür.
function DatabasePlayer:seizeBlackMoney(reason)
	local amount = self:getBlackMoney()
	if amount > 0 then
		self:changeBlackMoney(-amount, reason or "El konuldu")
	end
	return amount
end

function DatabasePlayer:changeBlackMoney(difference, reason)
	self.m_BlackMoney = self.m_BlackMoney + difference
	self:saveEconomy()
	StatisticsLogger:getSingleton():addMoneyLog("blackmoney", self, difference, reason or "Bilinmiyor")
	if self:isActive() then
		self:setPrivateSync("BlackMoney", self.m_BlackMoney)
		self:sendShortMessage(("%s%s%s"):format(difference > 0 and "+" or "-", toMoneyString(math.abs(difference)), reason and " - " .. reason or ""), "Kara para", {150, 40, 40}, 3000)
	end
end

-- Meslek XP'si ---------------------------------------------------------------

function DatabasePlayer:getJobXP(job)
	return self.m_JobXP and self.m_JobXP[job] or 0
end

function DatabasePlayer:getJobXPLevel(job)
	return getJobLevelFromXP(self:getJobXP(job))
end

function DatabasePlayer:giveJobXP(job, amount)
	if not JOBS[job] then error("Bilinmeyen meslek: " .. tostring(job)) end
	if not self.m_EconomyLoaded or not amount or amount <= 0 then return end
	local before = self:getJobXPLevel(job)
	self.m_JobXP[job] = math.floor((self:getJobXP(job) + amount) * 100 + 0.5) / 100
	local after = self:getJobXPLevel(job)
	if self:isActive() then
		self:setPrivateSync("JobXP", toJSON(self.m_JobXP, true))
		if after > before then
			self:sendSuccess(("%s seviyen %d oldu. Ek kazanç: %%%d"):format(JOBS[job].name, after, (getJobLevelFactor(after) - 1) * 100 + 0.5))
			if after == JOB_XP_MAX_LEVEL and JOBS[job].master then
				self:sendInfo(("Artık şunu kurabilirsin: %s"):format(JOBS[job].master))
			end
		end
	end
	if after > before then self:saveEconomy() end
	return after
end

-- Ruhsatlar ------------------------------------------------------------------

function DatabasePlayer:hasPermit(permit)
	return self.m_Permits ~= nil and self.m_Permits[permit] ~= nil
end

function DatabasePlayer:getPermitValue(permit)
	return self.m_Permits and self.m_Permits[permit]
end

-- state: true, bir değer (ör. kira günü) ya da kaldırmak için false
function DatabasePlayer:setPermit(permit, state)
	if not self.m_EconomyLoaded then return false end
	self.m_Permits[permit] = state or nil
	self:saveEconomy()
	self:syncEconomy()
	return true
end

-- Yeni oyuncu koruması ---------------------------------------------------------

function DatabasePlayer:isNewbieProtected()
	return self:getPlayTime() < NEWBIE_PROTECTION_MINUTES
end

-- İş ödemesi -------------------------------------------------------------------

-- Şans katsayısını ve (varsa) adını döndürür. random yalnız denemeler içindir.
-- weight: işin büyüklüğü (0-1). Küçük parçalara bölünen iş "şanssızlık" sayacını hızlı doldurmasın.
function PlayerEconomy.drawLuck(badLuck, weight, random)
	weight = math.min(1, weight or 1)
	if badLuck >= JOB_LUCK_PITY and weight >= 0.5 then
		return JOB_LUCK[3].factor, JOB_LUCK[3].name, 0
	end
	local roll = (random or math.random)() * 100
	for i, luck in ipairs(JOB_LUCK) do
		roll = roll - luck.chance
		if roll < 0 or i == #JOB_LUCK then
			return luck.factor, luck.name, i == 1 and badLuck + weight or 0
		end
	end
end

-- Biten her işi dinleyenler: fn(player, meslek, ödenen tutar). Usta işletmeleri ve yeni oyuncu turu kullanır.
PlayerEconomy.WorkListeners = {}
function PlayerEconomy.workDone(player, job, amount)
	for _, listener in ipairs(PlayerEconomy.WorkListeners) do listener(player, job, amount) end
end

-- Seviyesi yeten oyuncuya bazen özel iş verir; yoksa nil döner.
function PlayerEconomy.rollSpecial(player, job)
	local level = player:getJobXPLevel(job)
	for _, special in ipairs(JOB_SPECIALS) do
		if level >= special.level and chance(special.chance) then return special end
	end
end

-- Biten işin karşılığını öder ve XP'sini verir. Ödenen tutarı ve şans adını döndürür.
-- options: base (birim taban), count (birim sayısı), score (minigame puanı 0-1) ya da performance (0,7-1,3),
--          factor (rütbe, oyuncu yolcu gibi ek çarpan), noLuck, xp, account (ödeyen kasa), reason, cash (nakit öde),
--          black (kara para; verilmezse mesleğin tanımından gelir)
function Player:payForJob(job, options)
	local definition = JOBS[job] or error("Bilinmeyen meslek: " .. tostring(job))
	options = options or {}
	local count = options.count or 1
	local base = options.base or definition.base
	if not base or count <= 0 or not self.m_EconomyLoaded then return 0 end

	local performance = options.score and getPerformanceFromScore(options.score) or options.performance or 1
	performance = math.max(JOB_PERFORMANCE_MIN, math.min(JOB_PERFORMANCE_MAX, performance))
	local luck, luckName = 1, nil
	if not options.noLuck then
		luck, luckName, self.m_BadLuck = PlayerEconomy.drawLuck(self.m_BadLuck, base * count / (definition.base or base))
	end

	local black = options.black
	if black == nil then black = definition.black end
	local amount = base * count * performance * luck * getJobLevelFactor(self:getJobXPLevel(job)) * (options.factor or 1) * (JOB_PAY_MULTIPLICATOR or 1)
	local reason = options.reason or definition.name
	if luckName then reason = ("%s (%s)"):format(reason, luckName) end

	if black then
		amount = self:giveBlackMoney(amount, reason)
	else
		amount = math.floor(amount * (1 - JOB_INCOME_TAX))
		local account = options.account or BankServer.get("job." .. job)
		-- Hazır kasa yetmezse iş boşa gitmesin diye devlet kasası öder.
		if not account:transferMoney({self, not options.cash}, amount, reason, "Job", job) then
			BankServer.get("job." .. job):transferMoney({self, not options.cash}, amount, reason, "Job", job)
		end
	end

	local xp = (options.xp or definition.xp or 0) * count
	if options.score and options.score >= JOB_PERFECT_SCORE then xp = xp * JOB_PERFECT_XP_FACTOR end
	self:giveJobXP(job, xp)
	if not options.silent then PlayerEconomy.workDone(self, job, amount) end
	if luckName then
		self:triggerEvent("jobLuck", luckName, luck, amount)
	end
	return amount, luckName
end
