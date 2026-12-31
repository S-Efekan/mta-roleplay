-- Ev soyma: gözetle, kilidi aç, sessiz ol, topla, çalıntı malcıya sat. Ortak şehirde geçer.
HouseRobbery = inherit(Singleton)

HouseRobbery.NPC_LOOT = 8000
HouseRobbery.PLAYER_LOOT = 5000 -- evin kasasından alınan %10'un üstüne
HouseRobbery.MONEY_SHARE, HouseRobbery.MONEY_MAX = 0.10, 10000
HouseRobbery.INSURANCE_SHARE = 0.8
HouseRobbery.OWNER_WAIT = 7 * 86400
HouseRobbery.HOUSE_WAIT = 2 * 3600
HouseRobbery.PLAYER_WAIT = 30 * 60
HouseRobbery.LENGTH = 8 * 60
HouseRobbery.FINDS = 5 -- küçük eşya; altıncı arama büyük parçadır
HouseRobbery.UNIT = 100 -- bir "Çalıntı eşya" bu kadar kara para eder
HouseRobbery.ALARM_COST, HouseRobbery.INSURANCE_COST = 5000, 3000
HouseRobbery.FENCES = {
	{"Piotr", 44, 2344.76, -1233.29, 22.50, 74, {2348.10, -1233.54, 22.62, 240}},
	{"Jorvan", 73, 2759.16, -1177.98, 69.40, 74, {2762.65, -1178.32, 69.52, 262}},
	{"Makbule", 143, 2046.80, -1987.59, 13.80, 0, {2046.59, -1991.5, 13.5, 90}},
	{"Carlos", 114, 1730.60, -2148.86, 13.55, 109, {1734.09, -2147.95, 13.68, 280}},
}
HouseRobbery.SMALL = {"kol saati", "altın yüzük", "dizüstü bilgisayar", "telefon", "tablet", "kolye", "fotoğraf makinesi", "nakit zarfı"}

-- Sahipsiz evde eXo 0 tutar, Lua'da 0 doğru sayılır
local function ownerOf(house)
	return tonumber(house.m_Owner) and house.m_Owner > 0 and house.m_Owner or nil
end

function HouseRobbery:constructor()
	self.m_Robberies, self.m_Robbed = {}, {}
	setTimer(bind(self.pulse, self), 1000, 0)
	Illegal.onUse(15, bind(self.search, self))
	Illegal.onUse(16, bind(self.load, self))
	for _, f in ipairs(HouseRobbery.FENCES) do
		IllegalNpc.create(f[1], f[2], f[3], f[4], f[5], f[6], 0, true, bind(self.openFence, self))
		local van = createVehicle(482, f[7][1], f[7][2], f[7][3], 0, 0, f[7][4])
		setElementFrozen(van, true)
		setVehicleLocked(van, true)
		setVehicleDamageProof(van, true)
	end
	IllegalNpc.create("Nuri", 60, 1314.7, -1235.6, 13.5, 140, 0, false, bind(self.openSecurity, self))
end

function HouseRobbery:getSecurity(house)
	return sql:queryFetchSingle("SELECT * FROM ??_house_security WHERE House = ?", sql:getPrefix(), house.m_Id) or {House = house.m_Id, LastRob = 0, Alarm = 0, InsuredUntil = 0}
end

function HouseRobbery:saveSecurity(row)
	sql:queryExec("REPLACE INTO ??_house_security (House, LastRob, Alarm, InsuredUntil) VALUES (?, ?, ?, ?)", sql:getPrefix(), row.House, row.LastRob, row.Alarm, row.InsuredUntil)
end

function HouseRobbery:getTeam(house)
	local p = house.m_Pos
	local team = Illegal.around(p.x, p.y, p.z, 10, 0, function(player) return not player.vehicle and not player:isNewbieProtected() and not Illegal.isState(player) end)
	while #team > 4 do table.remove(team) end
	return team
end

function HouseRobbery:getProblem(house, player)
	if not player:isIllegal() then return "Bu iş sana göre değil. Önce şehirdeki aracıyla konuş." end
	if player:isNewbieProtected() then return "İlk 5 saatte suç işleyemezsin." end
	if house:isValidToEnter(player) then return "Bu evin anahtarı sende." end
	if self.m_Robberies[house] then return "Bu ev şu an soyuluyor." end
	if (self.m_Robbed[house] or 0) > Illegal.now() then return "Bu ev yeni soyuldu, sokak hareketli." end
	if (player.m_HouseRobWait or 0) > Illegal.now() then return ("%d dakika sonra yeniden soyabilirsin."):format(math.ceil((player.m_HouseRobWait - Illegal.now()) / 60)) end
	if #self:getTeam(house) < 2 then return "Kapıda en az iki kişi olmalı." end
	if ownerOf(house) then
		if Illegal.police() < 2 then return "Oyuncu evi için en az 2 polis oyunda olmalı." end
		if not Illegal.isVictimAvailable(ownerOf(house)) then return "Sahibi uzun süredir yok, evde bir şey kalmamış." end
		if self:getSecurity(house).LastRob + HouseRobbery.OWNER_WAIT > Illegal.now() then return "Bu ev son 7 günde soyulmuş." end
	end
end

function HouseRobbery:tryRob(house, player)
	if not Illegal.isPlayer(player) or player.vehicle or not house:isPlayerNearby(player) or getElementDimension(player) ~= 0 then return end
	local problem = self:getProblem(house, player)
	local watched = player.m_WatchedHouse == house and (player.m_WatchedUntil or 0) > Illegal.now()
	local info = {}
	if watched then
		local owner = ownerOf(house) and Player.getFromId(ownerOf(house))
		info = {{"Ev", ownerOf(house) and "Oyuncu evi" or "Boş ev"}, {"Sahibi", ownerOf(house) and (owner and house.m_PlayersInterior[owner] and "İçeride" or "Dışarıda") or "Yok"},
			{"Alarm", self:getSecurity(house).Alarm == 1 and "Var" or "Yok"}, {"Kapıda", ("%d kişi"):format(#self:getTeam(house))}}
	end
	IllegalMenu.open(player, {baslik = "Ev", alt = "Soygun", satirlar = {
		{id = "gozetle", ad = "Evi gözetle", alt = "20 saniye", metin = "Kapının önünde bekle, evde kim var ve alarm var mı öğren.", kapali = not player:isIllegal() and problem or watched and "Evi zaten gözetledin." or nil},
		{id = "kilit", ad = "Kilidi aç", alt = ("Maymuncuk: %d"):format(Illegal.itemCount(player, "Maymuncuk")), degerler = info,
			metin = "Pimleri sırayla yerine oturt. Başaramazsan alarm çalar.",
			kapali = problem or not watched and "Önce evi gözetle." or Illegal.itemCount(player, "Maymuncuk") < 1 and "Maymuncuğun yok. Yeraltında satılıyor." or nil},
	}}, function(p, id)
		if id == "gozetle" then
			Illegal.hold(p, 20, "Gözetleme", function(watcher)
				watcher.m_WatchedHouse, watcher.m_WatchedUntil = house, Illegal.now() + 15 * 60
				self:tryRob(house, watcher)
			end)
			return
		end
		local again = self:getProblem(house, p)
		if again then return p:sendError(again) end
		Illegal.minigame(p, "kilit", "Kapı kilidi", "Çizgi yeşildeyken boşluğa bas.", ownerOf(house) and 4 or 3, function(picker, score, success)
			local late = self:getProblem(house, picker)
			if late then return picker:sendError(late) end
			if not success then
				if math.random(2) == 1 then
					Illegal.takeItem(picker, "Maymuncuk", 1)
					picker:sendWarning("Maymuncuk kırıldı.")
				end
				self.m_Robbed[house] = Illegal.now() + 10 * 60
				Illegal.alertPolice("Bir evin kapısı zorlandı.", house.m_Pos.x, house.m_Pos.y, house.m_Pos.z)
				picker:sendError("Alarm çaldı, uzaklaş.")
				return Illegal.crime(picker)
			end
			self:begin(house, picker, score)
		end)
	end)
end

function HouseRobbery:begin(house, leader, score)
	local team = self:getTeam(house)
	local police = Illegal.police()
	local average = ownerOf(house) and HouseRobbery.PLAYER_LOOT or HouseRobbery.NPC_LOOT * (police == 0 and 0.5 or 1)
	local rob = {house = house, team = {}, noise = 0, finds = 0, spots = {}, start = Illegal.now(), loot = average * Illegal.lootFactor(leader, score)}
	self.m_Robberies[house] = rob
	house.m_LockStatus = false
	if ownerOf(house) then
		local security = self:getSecurity(house)
		security.LastRob = Illegal.now()
		self:saveSecurity(security)
		rob.security = security
		if security.Alarm == 1 then
			rob.alarmAt = Illegal.now() + 90
			Illegal.tell(ownerOf(house), "Evinin alarmı çalıyor!")
		end
	end
	for _, player in ipairs(team) do
		rob.team[player] = true
		player.m_HouseRobWait = Illegal.now() + HouseRobbery.PLAYER_WAIT
		house:enterHouse(player)
		player:sendInfo("Yavaş yürü. Aramak için dur ve E'ye bas, her seferinde başka bir köşede.")
	end
end

function HouseRobbery:getRobbery(player)
	local house = player.m_CurrentHouse
	local rob = house and self.m_Robberies[house]
	if rob and rob.team[player] and house.m_PlayersInterior[player] then return rob end
end

function HouseRobbery:search(player)
	local rob = self:getRobbery(player)
	if not rob or player:getPlayerAttachedObject() then return end
	if rob.finds > HouseRobbery.FINDS then player:sendInfo("Alınacak bir şey kalmadı.") return true end
	local x, y, z = getElementPosition(player)
	for _, spot in ipairs(rob.spots) do
		if getDistanceBetweenPoints3D(x, y, z, spot[1], spot[2], spot[3]) < 2.5 then
			player:sendError("Burası arandı, başka köşeye bak.")
			return true
		end
	end
	local started = Illegal.hold(player, 7, "Aranıyor", function(p)
		if self:getRobbery(p) ~= rob or rob.finds > HouseRobbery.FINDS then return end
		rob.finds = rob.finds + 1
		if rob.finds > HouseRobbery.FINDS then
			local ox, oy, oz = getElementPosition(p)
			local object = IllegalBag.create(ox, oy, oz, getElementDimension(p), {kind = "ganimet", model = 2912, value = math.floor(rob.loot * 0.4 / HouseRobbery.UNIT)})
			setElementInterior(object, getElementInterior(p))
			p:attachPlayerObject(object)
			return p:sendSuccess("Büyük parçayı buldun. Bir araca taşı ve bagajının yanında E'ye bas.")
		end
		if rob.finds == 1 and rob.security then self:robMoney(rob, p) end
		local units = math.max(1, math.floor(rob.loot * 0.12 / HouseRobbery.UNIT * (0.8 + math.random() * 0.4)))
		if p:getInventory():giveItem("Çalıntı eşya", units) then
			p:sendSuccess(("%s buldun. (%d çalıntı eşya)"):format(HouseRobbery.SMALL[math.random(#HouseRobbery.SMALL)]:gsub("^%l", string.upper), units))
		end
	end)
	if started then rob.spots[#rob.spots + 1] = {x, y, z} end
	return true
end

-- Oyuncu evinde kasadan küçük bir pay gider; sigortalıysa çoğu geri ödenir
function HouseRobbery:robMoney(rob, player)
	local account = rob.house.m_BankAccount
	local amount = math.min(HouseRobbery.MONEY_MAX, math.floor(account:getMoney() * HouseRobbery.MONEY_SHARE))
	if amount <= 0 then return end
	local bank = BankServer.get("illegal")
	if account:transferMoney(bank, amount, "Ev soygunu", "House", "Robbery") == false then return end
	player:giveBlackMoney(amount, "Evdeki kasa")
	local text = ("Evin soyuldu, kasadan %s alındı."):format(Illegal.money(amount))
	if rob.security.InsuredUntil > Illegal.now() then
		bank:transferMoney(account, math.floor(amount * HouseRobbery.INSURANCE_SHARE), "Ev sigortası", "House", "Insurance")
		text = text .. " Sigorta yüzde 80'ini karşıladı."
	end
	Illegal.tell(ownerOf(rob.house), text)
end

function HouseRobbery:alarm(rob, reason)
	if rob.alarmed then return end
	rob.alarmed = Illegal.now()
	local p = rob.house.m_Pos
	Illegal.alertPolice(reason, p.x, p.y, p.z)
	for player in pairs(rob.team) do
		if isElement(player) then
			player:sendWarning("İhbar edildiniz, polis geliyor. 90 saniye sonra bir şey bulamazsınız.")
			Illegal.wanted(player, 2, "Ev soyma")
		end
	end
end

function HouseRobbery:pulse()
	for house, rob in pairs(self.m_Robberies) do
		local inside, moving = 0, 0
		for player in pairs(rob.team) do
			if not isElement(player) then
				rob.team[player] = nil
			elseif house.m_PlayersInterior[player] and not isPedDead(player) then
				inside = inside + 1
				local vx, vy, vz = getElementVelocity(player)
				local speed = math.sqrt(vx * vx + vy * vy + vz * vz)
				moving = moving + (speed < 0.02 and 0 or speed < 0.06 and 0.5 or speed < 0.13 and 2 or 5)
			end
		end
		rob.noise = math.max(0, math.min(100, rob.noise + (moving > 0 and moving or -0.7)))
		for player in pairs(rob.team) do
			player:triggerEvent("robNoise", house.m_PlayersInterior[player] and rob.noise / 100 or false)
		end
		if rob.noise >= 100 then self:alarm(rob, "Komşular bir evden gürültü geldiğini bildirdi.") end
		if rob.alarmAt and Illegal.now() >= rob.alarmAt then self:alarm(rob, "Ev alarmı çalıyor.") end
		if rob.alarmed and Illegal.now() - rob.alarmed > 90 then rob.finds = HouseRobbery.FINDS + 1 end
		if Illegal.now() - rob.start > HouseRobbery.LENGTH then self:alarm(rob, "Bir evde uzun süredir ışık yanıyor.") end
		if inside == 0 then self:finish(house, rob) end
	end
end

function HouseRobbery:finish(house, rob)
	self.m_Robberies[house] = nil
	self.m_Robbed[house] = Illegal.now() + HouseRobbery.HOUSE_WAIT
	if ownerOf(house) and house:isLockable() then house.m_LockStatus = true end
	for player in pairs(rob.team) do
		if isElement(player) then
			player:triggerEvent("robNoise", false)
			if rob.finds > 0 then Illegal.crime(player) end
		end
	end
end

-- Taşınan büyük parçayı yakındaki araca koyar
function HouseRobbery:load(player)
	local object, data = IllegalBag.carried(player, "ganimet")
	if not object or player.vehicle or getElementInterior(player) ~= 0 then return end
	local x, y, z = getElementPosition(player)
	for _, vehicle in ipairs(getElementsWithinRange(x, y, z, 5, "vehicle", 0, getElementDimension(player))) do
		if not isVehicleLocked(vehicle) and vehicle.getVehicleType and vehicle:getVehicleType() == VehicleType.Automobile then
			vehicle.m_StolenGoods = (vehicle.m_StolenGoods or 0) + data.value
			IllegalBag.remove(object)
			player:sendSuccess("Araca yüklendi. Çalıntı malcıya götür.")
			return true
		end
	end
	player:sendError("Yakında açık bir araç yok.")
	return true
end

function HouseRobbery:openFence(player, ped)
	local x, y, z = getElementPosition(ped)
	local own, inCars, cars = Illegal.itemCount(player, "Çalıntı eşya"), 0, {}
	for _, vehicle in ipairs(getElementsWithinRange(x, y, z, 15, "vehicle", 0, 0)) do
		if (vehicle.m_StolenGoods or 0) > 0 then
			inCars = inCars + vehicle.m_StolenGoods
			cars[#cars + 1] = vehicle
		end
	end
	local _, carried = IllegalBag.carried(player, "ganimet")
	local total = own + inCars + (carried and carried.value or 0)
	if total == 0 then return player:sendPedChatMessage(IllegalNpc.Map[ped].name, "Elin boş gelme.") end
	IllegalMenu.open(player, {baslik = IllegalNpc.Map[ped].name, alt = "Çalıntı malcı", dugme = "Sat", satirlar = {{id = "sat", ad = "Hepsini sat",
		sag = Illegal.money(total * HouseRobbery.UNIT), metin = "Üstündeki ve 15 metre içindeki araçta duran mal birlikte satılır. Ödeme kara parayladır.",
		degerler = {{"Üstünde", tostring(own)}, {"Araçta", tostring(inCars)}}}}}, function(p)
		local units = Illegal.itemCount(p, "Çalıntı eşya")
		if units > 0 then Illegal.takeItem(p, "Çalıntı eşya", units) end
		local bag, data = IllegalBag.carried(p, "ganimet")
		if bag then
			units = units + data.value
			IllegalBag.remove(bag)
		end
		for _, vehicle in ipairs(cars) do
			if isElement(vehicle) and vehicle.m_StolenGoods then
				units = units + vehicle.m_StolenGoods
				vehicle.m_StolenGoods = nil
			end
		end
		if units > 0 then p:giveBlackMoney(units * HouseRobbery.UNIT, "Çalıntı mal satışı") end
	end)
end

--[[ Çilingir: ev sahibine alarm ve sigorta ]]
function HouseRobbery:openSecurity(player)
	local house = HouseManager:getSingleton():getPlayerHouse(player)
	if not house then return player:sendPedChatMessage("Nuri", "Evin olunca gel, alarm ve sigorta yaparım.") end
	local s = self:getSecurity(house)
	local insured = s.InsuredUntil > Illegal.now()
	IllegalMenu.open(player, {baslik = "Nuri", alt = "Çilingir", dugme = "Satın al", satirlar = {
		{id = "alarm", ad = "Alarm", sag = Illegal.money(HouseRobbery.ALARM_COST), metin = "Hırsız girdikten 90 saniye sonra polise haber verir, sana da bildirir.", kapali = s.Alarm == 1 and "Alarmın var." or nil},
		{id = "sigorta", ad = "Sigorta, 30 gün", sag = Illegal.money(HouseRobbery.INSURANCE_COST), metin = "Evin kasasından çalınan paranın yüzde 80'ini geri öder.", kapali = insured and "Sigortan sürüyor." or nil},
	}}, function(p, id)
		if HouseManager:getSingleton():getPlayerHouse(p) ~= house then return end
		local cost = id == "alarm" and HouseRobbery.ALARM_COST or HouseRobbery.INSURANCE_COST
		if p:getBankMoney() < cost or p:transferBankMoney(BankServer.get("server.house"), cost, "Ev güvenliği", "House", "Security") == false then
			return p:sendError("Bankanda yeterli para yok.")
		end
		local row = self:getSecurity(house)
		if id == "alarm" then row.Alarm = 1 else row.InsuredUntil = Illegal.now() + 30 * 86400 end
		self:saveSecurity(row)
		p:sendSuccess("Tamamdır, evin artık daha güvende.")
	end)
end
