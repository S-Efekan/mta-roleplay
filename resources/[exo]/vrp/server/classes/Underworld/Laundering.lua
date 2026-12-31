-- Kara para aklama: tefeci, paravan lokanta, faturasız mal ve haftada iki kez aklama gecesi.
Laundering = inherit(Singleton)

Laundering.GOODS_UNIT = 100 -- bir "Faturasız mal" bu kadar kara para tutar
Laundering.NIGHT_DAYS = {[3] = true, [6] = true} -- çarşamba, cumartesi
Laundering.NIGHT_HOUR = 20
Laundering.NIGHT_TIME, Laundering.NIGHT_ALERT, Laundering.NIGHT_STAY = 45 * 60, 10 * 60, 60
Laundering.NIGHT_POINTS = {
	{1112.4, -1107.4, 24.8}, {1520.2, -1911.3, 14.8}, {490.2, -1114.3, 72.3}, {2825.0, -1175.3, 25.3}, {1715.9, -781.1, 54.4},
	{267.3, -1621.0, 33.3}, {2671.6, -2178.8, 11.1}, {784.0, -1020.7, 26.4}, {1278.7, -1877.3, 13.6}, {1332.8, -1247.5, 13.5},
}
Laundering.WHOLESALER = {2194.2, -1992.4, 13.5, 45}

function Laundering:constructor()
	self.m_Bank = BankServer.get("illegal")
	self.m_Nights = {}
	Illegal.onUse(18, bind(self.useNight, self))
	setTimer(bind(self.pulse, self), 1000, 0)
	IllegalNpc.create("Tefeci Salih", 46, 1973.5, -1304.2, 20.8, 210, UNDERWORLD_DIMENSION, true, bind(self.openShark, self))
	local w = Laundering.WHOLESALER
	IllegalNpc.create("Toptancı Cemal", 58, w[1], w[2], w[3], w[4], 0, true, bind(self.openWholesaler, self))
end

function Laundering:clean(player, black, cut, reason)
	return self.m_Bank:transferMoney(player, math.floor(black * (1 - cut)), reason, "Illegal", "Laundering")
end

function Laundering:getFrontLimit(player)
	if not RestaurantManager or not RestaurantManager.getDailyTurnover then return end
	local turnover = RestaurantManager:getSingleton():getDailyTurnover(player)
	if not turnover or (turnover <= 0 and #RestaurantManager:getSingleton():getOwned(player:getId()) == 0) then return end
	return math.max(0, math.floor(turnover * LAUNDER_FRONT_SHARE) - Illegal.dailyCount(player, "paravan"))
end

function Laundering:isFrontClosed(player)
	return (IllegalSide:getSingleton():get(player).Daily.denetim or 0) > Illegal.now()
end

function Laundering:openShark(player)
	local shark = LAUNDER_SHARK_DAILY - Illegal.dailyCount(player, "tefeci")
	local front = self:getFrontLimit(player)
	local closed = self:isFrontClosed(player)
	local rows = {
		{id = "tefeci", ad = "Tefeci", alt = ("Bugün kalan %s"):format(Illegal.money(shark)), sag = "%35 kesinti", metin = "Anında nakit, risksiz ama pahalı. 100 $ ve katları.",
			kapali = shark < 100 and "Bugünkü sınırın doldu." or nil},
		{id = "mal", ad = "Faturasız mal", alt = "Şehirdeki toptancıya sat", sag = "%15 kesinti", metin = "Kara parayla mal al, Willowfield'daki toptancıya götür. Yolda aranırsan mala el konur. Sefer başına en çok 10.000 $.",
			kapali = Illegal.itemCount(player, "Faturasız mal") > 0 and "Önce elindeki malı sat." or nil},
		{id = "paravan", ad = "Paravan lokanta", alt = front and ("Bugün kalan %s"):format(Illegal.money(front)) or nil, sag = "%20 kesinti",
			metin = "Lokantanın o günkü gerçek cirosunun en çok yüzde 30'u kadar aklanır. Yüzde 5 denetim riski var: ceza ve 3 gün kapalı kalma.",
			kapali = not front and "Çalışan bir lokantan yok." or closed and "Lokantan denetimde." or front < 100 and "Bugünkü sınırın doldu." or nil},
	}
	rows[4] = {id = "gece", ad = "Aklama gecesi", alt = "Çarşamba ve cumartesi 20.00", sag = "%10 kesinti", kapali = self:getNightProblem(player),
		metin = "En az 3 kişi, kişi başı 20.000 $, toplam 50.000 $. Çantayı 45 dakikada şehirdeki 3 noktaya uğrat. 10. dakikada polis bölgeyi öğrenir, çantayı kapan parayı alır."}
	IllegalMenu.open(player, {baslik = "Tefeci Salih", alt = ("Üstünde %s kara para"):format(Illegal.money(player:getBlackMoney())), dugme = "Akla", satirlar = rows,
		miktar = {1, 200}}, function(p, id, amount)
		local black = amount * 100
		if id == "gece" then return self:beginNight(p) end
		if p:getBlackMoney() < black then return p:sendError("Üstünde o kadar kara para yok.") end
		if id == "tefeci" then
			if not Illegal.daily(p, "tefeci", LAUNDER_SHARK_DAILY, black) then return p:sendError("Günlük sınırı aşıyor.") end
			p:takeBlackMoney(black, "Tefeci")
			self:clean(p, black, LAUNDER_SHARK_CUT, "Tefeci")
		elseif id == "mal" then
			if black > LAUNDER_GOODS_MAX then return p:sendError("Sefer başına en çok 10.000 $.") end
			if Illegal.itemCount(p, "Faturasız mal") > 0 then return end
			if p:getInventory():giveItem("Faturasız mal", black / Laundering.GOODS_UNIT) then
				p:takeBlackMoney(black, "Faturasız mal")
				local w = Laundering.WHOLESALER
				p:triggerEvent("illegalTarget", "toptanci", w[1], w[2], w[3], "Toptancı", 0)
			end
		elseif id == "paravan" then
			local limit = self:getFrontLimit(p)
			if not limit or self:isFrontClosed(p) then return end
			if black > limit or not Illegal.daily(p, "paravan", math.huge, black) then return p:sendError("Bugünkü cirona göre fazla.") end
			p:takeBlackMoney(black, "Paravan lokanta")
			if math.random(100) <= 5 then
				IllegalSide:getSingleton():get(p).Daily.denetim = Illegal.now() + 3 * 86400
				IllegalSide:getSingleton():save(p)
				p:sendError("Denetim geldi: para gitti, 3 gün lokantadan aklayamazsın.")
				if RaidEvidence and RaidEvidence.add then RaidEvidence.add(1, "Paravan işletme") end
				return Illegal.wanted(p, 1, "Kara para aklama")
			end
			self:clean(p, black, LAUNDER_FRONT_CUT, "Lokanta cirosu")
		end
		p:sendSuccess("Tamamdır.")
	end)
end

function Laundering:openWholesaler(player)
	local units = Illegal.itemCount(player, "Faturasız mal")
	if units < 1 then return player:sendPedChatMessage("Toptancı Cemal", "Malın varsa alırım, fatura sormam.") end
	local black = units * Laundering.GOODS_UNIT
	IllegalMenu.open(player, {baslik = "Toptancı Cemal", alt = "Toptancı", dugme = "Sat", satirlar = {{id = "sat", ad = ("%d faturasız mal"):format(units),
		sag = Illegal.money(black * (1 - LAUNDER_GOODS_CUT)), metin = "Ödeme temiz nakittir."}}}, function(p)
		if not Illegal.takeItem(p, "Faturasız mal", units) then return end
		p:triggerEvent("illegalTarget", "toptanci", false)
		self:clean(p, black, LAUNDER_GOODS_CUT, "Toptan satış")
		IllegalSide:getSingleton():addCrime(p)
	end)
end

--[[ Aklama gecesi ]]
function Laundering:getNightTeam(player)
	local x, y, z = getElementPosition(player)
	return Illegal.around(x, y, z, 15, UNDERWORLD_DIMENSION, function(p) return p:getBlackMoney() >= 1000 and not p:isNewbieProtected() end)
end

function Laundering:getNightProblem(player)
	local time = getRealTime()
	if not Laundering.NIGHT_DAYS[time.weekday] or time.hour ~= Laundering.NIGHT_HOUR then return "Çarşamba ve cumartesi 20.00 ile 21.00 arasında başlar." end
	if Illegal.dailyCount(player, "gece") > 0 then return "Bu gece zaten katıldın." end
	if player:getPlayerAttachedObject() then return "Ellerin boş olmalı." end
	if player:getBlackMoney() < 1000 then return "En az 1.000 $ kara paran olmalı." end
	if #self:getNightTeam(player) < 3 then return "Yanında üstünde kara para olan en az 3 kişi olun." end
end

function Laundering:beginNight(leader)
	local problem = self:getNightProblem(leader)
	if problem then return leader:sendError(problem) end
	local night = {shares = {}, total = 0, points = {}, step = 1, start = Illegal.now(), stay = 0}
	local team = self:getNightTeam(leader)
	for _, player in ipairs(team) do
		local share = math.min(LAUNDER_NIGHT_PLAYER, player:getBlackMoney(), LAUNDER_NIGHT_GROUP - night.total)
		if share > 0 and Illegal.daily(player, "gece", 1) and player:takeBlackMoney(share, "Aklama gecesi") then
			night.shares[player] = share
			night.total = night.total + share
		end
	end
	local pool = {}
	for i, point in ipairs(Laundering.NIGHT_POINTS) do pool[i] = point end
	for i = 1, 3 do night.points[i] = table.remove(pool, math.random(#pool)) end
	local x, y, z = getElementPosition(leader)
	night.bag = IllegalBag.create(x, y, z, UNDERWORLD_DIMENSION, {kind = "aklama", onPickup = function(p) return self:pickNight(p, night) end})
	leader:attachPlayerObject(night.bag)
	self.m_Nights[night] = true
	self:tellNight(night, ("Çantada %s var. 45 dakika içinde üç noktaya uğrayın, her birinde 60 saniye bekleyin."):format(Illegal.money(night.total)))
	self:showNight(night)
end

function Laundering:tellNight(night, text)
	for player in pairs(night.shares) do if isElement(player) then player:sendInfo(text) end end
end

function Laundering:showNight(night, clear)
	local point = night.points[night.step]
	for player in pairs(night.shares) do
		if isElement(player) then
			if clear or not point then player:triggerEvent("illegalTarget", "aklama", false)
			else player:triggerEvent("illegalTarget", "aklama", point[1], point[2], point[3], ("Aklama %d / 3"):format(night.step), 0) end
		end
	end
end

function Laundering:endNight(night, text)
	self:showNight(night, true)
	self.m_Nights[night] = nil
	IllegalBag.remove(night.bag)
	self:tellNight(night, text)
end

-- Çantayı başkası kapınca: polis el koyar, rakip kara para olarak alır
function Laundering:pickNight(player, night)
	if night.shares[player] then return true end
	if player:isFactionDuty() and Illegal.isState(player) then
		self:endNight(night, "Çantaya polis el koydu.")
		if RaidEvidence and RaidEvidence.add then RaidEvidence.add(3, "Aklama çantası") end
		player:payForJob("polis", {base = 1500, reason = "El konan kara para"})
	elseif player:isIllegal() then
		self:endNight(night, ("Çantayı %s kaptı."):format(player:getName()))
		player:giveBlackMoney(night.total, "Kapılan çanta")
		Illegal.crime(player)
	end
	return false
end

function Laundering:useNight(player)
	-- Taşıyan yanlışlıkla başka iş başlatmasın diye yalnız bilgi verir
	local _, data = IllegalBag.carried(player, "aklama")
	if not data or player:isInUnderworld() then return end
	for night in pairs(self.m_Nights) do
		local p = night.points[night.step]
		if night.shares[player] and p and Illegal.isNear(player, p[1], p[2], p[3], 10, 0) then
			player:sendInfo(("%d saniye daha bekle."):format(Laundering.NIGHT_STAY - night.stay))
			return true
		end
	end
end

function Laundering:pulse()
	local now = Illegal.now()
	for night in pairs(self.m_Nights) do
		if not isElement(night.bag) or now - night.start > Laundering.NIGHT_TIME then
			self:endNight(night, "Süre doldu, aklama gecesi yandı.")
		else
			local carrier, p = IllegalBag.holder(night.bag), night.points[night.step]
			if not night.alerted and now - night.start > Laundering.NIGHT_ALERT then
				night.alerted = true
				Illegal.alertPolice("Bu bölgede yüklü miktarda kara para taşınıyor.", p[1] + math.random(-120, 120), p[2] + math.random(-120, 120), p[3])
			end
			if carrier and night.shares[carrier] and Illegal.isNear(carrier, p[1], p[2], p[3], 10, 0) then
				night.stay = night.stay + 1
				if night.stay % 15 == 0 then carrier:sendShortMessage(("%d / %d saniye"):format(night.stay, Laundering.NIGHT_STAY)) end
				if night.stay >= Laundering.NIGHT_STAY then
					night.stay, night.step = 0, night.step + 1
					if night.step > 3 then
						self:endNight(night, "Para aklandı, payınız cebinizde.")
						for player, share in pairs(night.shares) do
							if isElement(player) then
								self:clean(player, share, LAUNDER_NIGHT_CUT, "Aklama gecesi")
								Illegal.crime(player)
							end
						end
					else
						self:showNight(night)
					end
				end
			else
				night.stay = 0
			end
		end
	end
end
