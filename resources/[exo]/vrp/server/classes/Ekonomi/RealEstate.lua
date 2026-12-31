-- Emlak bürosu: arsalar, satılık evler, emlakçılık mesleği ve haftalık emlak/araç vergisi.
-- /evgoster: ruhsatlı emlakçı yanındaki oyuncuya önünde durduğu evi gösterir; bir saat içinde alınırsa payını alır.
RealEstate = inherit(Singleton)

local REFERRAL_TIME = 60 * 60
local OFFERS = {{id = 1.12, name = "Yüksek iste"}, {id = 1.05, name = "Biraz üstünü iste"}, {id = 1, name = "İlan fiyatını söyle"}, {id = 0.94, name = "İndirim yap"}}

function RealEstate:constructor()
	self.m_Bank = BankServer.get("server.building")
	self.m_TaxBank = BankServer.get("server.property_tax")
	self.m_Plots = {}
	self.m_Clients = {}		-- [oyuncu] = NPC alıcı
	self.m_Referrals = {}	-- [oyuncu id] = {house, realtor, time}
	self.m_RentPaid = {}
	for _, row in ipairs(sql:queryFetch("SELECT * FROM ??_plots", sql:getPrefix())) do
		if PLOTS[row.Id] then self:createPlot(row.Id, row.OwnerId, row.Wood, fromJSON(row.Friends), row.Base) end
	end

	self:loadListings()

	Building:getSingleton():addArea("plot", function(id)
		local plot, position = self.m_Plots[id], PLOTS[id]
		if not plot then return end
		return {canEdit = function(player) return plot.OwnerId == player:getId() end, x = position.x, y = position.y, z = position.z, interior = 0, dimension = 0, square = PLOT_SIZE, plot = plot}
	end)
	Building:getSingleton():addArea("plotHouse", function(id)
		local plot, interiorId = self.m_Plots[id], self:getPlotInterior(id)
		if not plot or not interiorId then return end
		local interior, x, y, z = unpack(HOUSE_INTERIOR_TABLE[interiorId])
		return {canEdit = function(player) return plot.OwnerId == player:getId() end, x = x, y = y, z = z, interior = interior, dimension = PLOT_INTERIOR_DIMENSION + id}
	end)

	self.m_Npc = ServiceNPC.create(150, Vector3(1485.6, -1765.5, 18.80), 0, "Emlak bürosu", bind(self.open, self), {name = "Emlak bürosu"})
	-- Vergi haftada bir, pazartesi 18.00'de alınır.
	GlobalTimer:getSingleton():registerEvent(bind(self.collectTaxes, self), "Haftalık vergi", 1, 18, 0)
	PlayerManager:getSingleton():getQuitHook():register(function(player) self:endClient(player) end)
	addCommandHandler("evgoster", function(player) if player:isLoggedIn() then self:showHouse(player) end end)
end

-- Arsa ---------------------------------------------------------------------------

function RealEstate:createPlot(id, ownerId, wood, friends, base)
	local plot = {Id = id, OwnerId = ownerId, Wood = wood, Friends = friends, Base = base or nil}
	plot.save = function()
		sql:queryExec("INSERT INTO ??_plots (Id, OwnerId, Wood, Friends) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE OwnerId = VALUES(OwnerId), Wood = VALUES(Wood), Friends = VALUES(Friends)", sql:getPrefix(), id, plot.OwnerId, plot.Wood, toJSON(plot.Friends, true))
		if plot.Base then sql:queryExec("UPDATE ??_plots SET Base = ? WHERE Id = ?", sql:getPrefix(), plot.Base, id)
		else sql:queryExec("UPDATE ??_plots SET Base = NULL WHERE Id = ?", sql:getPrefix(), id) end
	end
	self.m_Plots[id] = plot
	return plot
end

function RealEstate:getPlotAt(position)
	for id, plot in ipairs(PLOTS) do
		if math.abs(position.x - plot.x) <= PLOT_SIZE / 2 and math.abs(position.y - plot.y) <= PLOT_SIZE / 2 and math.abs(position.z - plot.z) <= PLOT_HEIGHT then return id end
	end
end

function RealEstate:getOwnedPlot(playerId)
	for id, plot in pairs(self.m_Plots) do if plot.OwnerId == playerId then return id, plot end end
end

function RealEstate:getPlotInterior(id)
	for _, object in ipairs(Building:getSingleton():getObjects("plot", id)) do if object.m_Build.part and object.m_Build.part.interior then return object.m_Build.part.interior, object end end
end

function RealEstate:buyPlot(player, id)
	if not PLOTS[id] or self.m_Plots[id] then player:sendError("Bu arsa satılık değil.") return end
	if self:getOwnedPlot(player:getId()) then player:sendError("Zaten bir arsan var.") return end
	if not player:transferBankMoney(self.m_Bank, PLOT_PRICE, "Arsa: " .. PLOTS[id].name, "Building", "Plot") then player:sendError(("Bankanda %s olmalı."):format(toMoneyString(PLOT_PRICE))) return end
	self:createPlot(id, player:getId(), 0, {}).save()
	self:payReferral(player, "plot", PLOT_PRICE)
	player:startNavigationTo(Vector3(PLOTS[id].x, PLOTS[id].y, PLOTS[id].z))
	player:sendSuccess(("%s senin. Arsada /insa yazarak inşa edersin, kerestesini kamyonetle getirip /teslim ile boşaltırsın."):format(PLOTS[id].name))
	return true
end

function RealEstate:clearPlot(id)
	self:removeListing("plot", id)
	self:emptyPlotHouse(id)
	Building:getSingleton():removeAll("plotHouse", id)
	Building:getSingleton():removeAll("plot", id)
	self.m_Plots[id] = nil
	sql:queryExec("DELETE FROM ??_plots WHERE Id = ?", sql:getPrefix(), id)
	sql:queryExec("DELETE FROM ??_property_tax WHERE Type = 'plot' AND Id = ?", sql:getPrefix(), id)
end

function RealEstate:sellPlot(player, id)
	self:clearPlot(id)
	self.m_Bank:transferMoney({player, true}, PLOT_PRICE / 2, "Arsa devri", "Building", "Plot")
	player:sendSuccess(("Arsa devredildi, bankana %s yattı."):format(toMoneyString(PLOT_PRICE / 2)))
end

-- Kamyonetle gelen keresteyi arsa deposuna boşaltır; arsada değilse false döner.
function RealEstate:deliverWood(player)
	local id = player:getInterior() == 0 and player:getDimension() == 0 and self:getPlotAt(player:getPosition())
	local plot = id and self.m_Plots[id]
	if not plot then return false end
	if plot.OwnerId ~= player:getId() and not table.find(plot.Friends, player:getId()) then player:sendError("Bu arsa senin değil.") return true end
	local vehicle = Cargo.findVehicle(player, player:getPosition(), 15)
	local amount = vehicle and math.min(Cargo.getAmount(vehicle, "kereste"), PLOT_WOOD_MAX - plot.Wood) or 0
	if amount <= 0 then player:sendError("Yanındaki araçta kereste yok ya da arsa deposu dolu.") return true end
	Cargo.change(vehicle, "kereste", -amount)
	plot.Wood = plot.Wood + amount
	plot.save()
	player:sendSuccess(("%d birim kereste boşaltıldı. Depoda %d birim var."):format(amount, plot.Wood))
	return true
end

function RealEstate:canEnterPlot(player, plot) return plot.OwnerId == player:getId() or table.find(plot.Friends, player:getId()) end

function RealEstate:onPlotObject(player, object)
	local plot = self.m_Plots[object.m_Build.owner]
	if not plot or player.vehicle and not object.m_Build.part.gate then return end
	if not self:canEnterPlot(player, plot) then player:sendError("Kilitli.") return end
	if object.m_Build.part.door then
		-- Menteşesinden 90 derece açılır, yeniden tıklanınca kapanır.
		if (object.m_DoorTime or 0) > getTickCount() then return end
		object.m_DoorTime = getTickCount() + 700
		object.m_DoorOpen = not object.m_DoorOpen
		local position = object:getPosition()
		moveObject(object, 600, position.x, position.y, position.z, 0, 0, object.m_DoorOpen and 90 or -90)
		return
	end
	if object.m_Build.part.gate then
		-- Kapı yere iner, dört saniye sonra geri çıkar.
		if object.m_GateTimer then return end
		local position = object:getPosition()
		moveObject(object, 1200, position.x, position.y, position.z - 5)
		object.m_GateTimer = setTimer(function()
			if not isElement(object) then return end
			moveObject(object, 1200, position.x, position.y, position.z)
			setTimer(function() if isElement(object) then object.m_GateTimer = nil end end, 1300, 1)
		end, 6000, 1)
		return
	end
	if player:isDead() then return end
	local interior, x, y, z = unpack(HOUSE_INTERIOR_TABLE[object.m_Build.part.interior])
	player.m_PlotReturn = {id = plot.Id, position = player:getPosition()}
	player:setInterior(interior, x, y, z)
	player:setDimension(PLOT_INTERIOR_DIMENSION + plot.Id)
	if not plot.exit or not isElement(plot.exit) then
		plot.exit = createMarker(x, y, z - 0.8, "cylinder", 1.2, 255, 255, 255, 125)
		plot.exit:setInterior(interior)
		plot.exit:setDimension(PLOT_INTERIOR_DIMENSION + plot.Id)
		addEventHandler("onMarkerHit", plot.exit, function(hit, matching)
			if not matching or hit:getType() ~= "player" or not hit.m_PlotEntered or getTickCount() - hit.m_PlotEntered < 3000 then return end
			self:leavePlotHouse(hit, plot.Id)
		end)
	end
	player.m_PlotEntered = getTickCount()
	player:sendInfo("Çıkmak için girişteki işaretin üstüne yeniden gel. /insa ile içini düzenlersin.")
end

function RealEstate:leavePlotHouse(player, id)
	local back = player.m_PlotReturn and player.m_PlotReturn.id == id and player.m_PlotReturn.position or Vector3(PLOTS[id].x, PLOTS[id].y, PLOTS[id].z + 1)
	player:setInterior(0, back)
	player:setDimension(0)
	player.m_PlotReturn = nil
end

function RealEstate:emptyPlotHouse(id)
	for _, player in ipairs(getElementsByType("player")) do if player:getDimension() == PLOT_INTERIOR_DIMENSION + id then self:leavePlotHouse(player, id) end end
	local plot = self.m_Plots[id]
	if plot and isElement(plot.exit) then plot.exit:destroy() end
end

-- Büro ekranı ----------------------------------------------------------------------

function RealEstate:open(player, tab)
	local plots, houses, work = {}, {}, {}
	local ownedId, owned = self:getOwnedPlot(player:getId())
	if ownedId then
		table.insert(plots, {id = "git" .. ownedId, ik = "arsa", ad = PLOTS[ownedId].name .. " (senin)", alt = ("%d parça, %d kereste"):format(Building:getSingleton():countObjects("plot", ownedId), owned.Wood), sag = "Yol göster"})
		table.insert(plots, {id = "arkadas", ik = "kisi", ad = "Yanımdakine anahtar ver", alt = ("%d kişide anahtar var"):format(#owned.Friends)})
		if #owned.Friends > 0 then table.insert(plots, {id = "kilit", ik = "kisi", ad = "Bütün anahtarları geri al"}) end
		table.insert(plots, {id = "devret", ik = "sat", ad = "Arsayı devret", sag = toMoneyString(PLOT_PRICE / 2)})
	end
	for id, plot in ipairs(PLOTS) do
		if not self.m_Plots[id] then table.insert(plots, {id = "al" .. id, ik = "arsa", ad = plot.name, alt = ("%d x %d m, en çok %d parça"):format(PLOT_SIZE, PLOT_SIZE, BUILD_AREAS.plot.limit), sag = toMoneyString(PLOT_PRICE), kapali = ownedId and "Arsan var" or nil}) end
	end
	for id, house in pairs(HouseManager:getSingleton().m_Houses) do
		local price = not house.m_Owner and house.m_Price or house:isForSale() and house.m_Price + house:getSalePrice()
		if price then table.insert(houses, {id = "ev" .. id, price = price, ik = "ev", ad = getZoneName(house.m_Pos), alt = house.m_Owner and "Sahibinden" or "Devletten", sag = toMoneyString(price)}) end
	end
	table.sort(houses, function(a, b) return a.price < b.price end)
	local licensed = player:hasPermit("emlak")
	if self.m_Clients[player] then
		work[1] = {id = "birak", ik = "kisi", ad = "Müşteriyi bırak"}
	else
		for i, client in ipairs(licensed and self:getClientOffers(player) or {}) do
			work[i] = {id = "is" .. i, ik = "kisi", ad = ("Alıcı: %s"):format(client.zone), alt = ("Ev %s, buradan %d m"):format(toMoneyString(client.price), client.distance), sag = client.special and client.special.name or nil}
		end
	end
	ScreenManager:getSingleton():open(player, "liste", {ad = "emlak", yer = "orta", baslik = "Emlak bürosu", sekme = tab, sekmeler = {
		{ad = "Arsalar", satirlar = plots, tuslar = {{k = "Enter", e = "Seç", is = "sec"}}},
		{ad = "Satılık evler", satirlar = houses, tuslar = {{k = "Enter", e = "Yol göster", is = "sec"}}, bos = "Satılık ev yok."},
		{ad = "İş yerleri", satirlar = self:getListingRows(player), tuslar = {{k = "Enter", e = "Seç", is = "sec"}}, bos = "Satılık iş yeri yok."},
		{ad = "Emlakçılık", satirlar = work, tuslar = {{k = "Enter", e = "Seç", is = "sec"}}, bos = "Müşteri almak için emlakçı lisansı gerekiyor."}}},
		function(player, action, data)
			if action == "sec" and ServiceNPC.isNear(player, self.m_Npc) then self:onSelect(player, tostring(data.id)) end
		end)
end

function RealEstate:onSelect(player, id)
	local kind, number = id:match("^(%a+)(%d*)$")
	number = tonumber(number)
	local ownedId, owned = self:getOwnedPlot(player:getId())
	if kind == "git" and PLOTS[number] then
		player:startNavigationTo(Vector3(PLOTS[number].x, PLOTS[number].y, PLOTS[number].z))
	elseif kind == "ev" and HouseManager:getSingleton().m_Houses[number] then
		player:startNavigationTo(HouseManager:getSingleton().m_Houses[number].m_Pos)
	elseif kind == "al" and PLOTS[number] then
		ScreenManager:getSingleton():open(player, "onay", {ad = "arsaAl", baslik = PLOTS[number].name, metin = ("%d x %d metrelik arsa %s. Haftalık vergisi %%1'dir, inşa ettiklerin yıkılamaz."):format(PLOT_SIZE, PLOT_SIZE, toMoneyString(PLOT_PRICE)), evet = "Satın al"}, function(player, action)
			ScreenManager:getSingleton():close(player, "arsaAl")
			if action == "evet" and self:buyPlot(player, number) then ScreenManager:getSingleton():close(player, "emlak") end
		end)
	elseif kind == "devret" and ownedId then
		ScreenManager:getSingleton():open(player, "onay", {ad = "arsaDevret", baslik = "Arsayı devret", metin = ("Üstündeki bütün yapılar silinir. Bankana %s yatar."):format(toMoneyString(PLOT_PRICE / 2)), evet = "Devret"}, function(player, action)
			ScreenManager:getSingleton():close(player, "arsaDevret")
			if action == "evet" and self:getOwnedPlot(player:getId()) == ownedId then self:sellPlot(player, ownedId) self:open(player) end
		end)
	elseif kind == "kilit" and owned then
		owned.Friends = {}
		owned.save()
		self:open(player)
	elseif kind == "arkadas" and owned then
		local target = self:getNearbyPlayer(player)
		if not target then player:sendError("Yanında kimse yok.") return end
		if #owned.Friends >= 8 or table.find(owned.Friends, target:getId()) then player:sendError("Anahtarı zaten var ya da sekiz kişi doldu.") return end
		table.insert(owned.Friends, target:getId())
		owned.save()
		target:sendInfo(("%s sana %s anahtarını verdi."):format(player:getName(), PLOTS[ownedId].name))
		self:open(player)
	elseif kind == "is" then
		self:startClient(player, player.m_RealtorOffers and player.m_RealtorOffers.list[number])
	elseif number and #kind >= 4 and table.find({"sat", "geri", "ilan", "yer"}, kind:sub(1, -2)) then
		self:onListingSelect(player, kind, number)
	elseif kind == "birak" then
		self:endClient(player)
		self:open(player, 4)
	end
end

function RealEstate:getNearbyPlayer(player)
	for _, other in ipairs(getElementsWithinRange(player:getPosition(), 6, "player")) do
		if other ~= player and other:isLoggedIn() and other:getDimension() == player:getDimension() then return other end
	end
end

-- Emlakçı: NPC alıcı -----------------------------------------------------------------

-- Teklifler 10 dakika aynı kalır; ekranı kapatıp açmak yeni alıcı getirmez.
function RealEstate:getClientOffers(player)
	if player.m_RealtorOffers and getTickCount() - player.m_RealtorOffers.time < 10 * 60 * 1000 then return player.m_RealtorOffers.list end
	local empty, list = {}, {}
	for _, house in pairs(HouseManager:getSingleton().m_Houses) do
		local distance = (house.m_Pos - player:getPosition()).length
		if not house.m_Owner and not house.m_SkyscraperId and distance > 400 and distance < 2500 then table.insert(empty, {house, distance}) end
	end
	for i = 1, math.min(3, #empty) do
		local house, distance = unpack(table.remove(empty, math.random(#empty)))
		list[i] = {house = house, price = house.m_Price, distance = distance, zone = getZoneName(house.m_Pos), special = PlayerEconomy.rollSpecial(player, "emlakci")}
	end
	player.m_RealtorOffers = {time = getTickCount(), list = list}
	return list
end

-- Yol uzunluğu ve ev fiyatı birlikte belirler; satışın %3'ü tavanlıdır, yoksa tek villa bütün işleri geçer.
function RealEstate:getClientBase(offer)
	return math.max(450, math.min(REALTOR_NPC_COMMISSION_MAX, offer.price * REALTOR_COMMISSION * 0.25 + offer.distance * 0.45))
end

function RealEstate:startClient(player, offer)
	if not offer or self.m_Clients[player] or not player:hasPermit("emlak") then return end
	if offer.house.m_Owner then player:sendError("Bu ev az önce satıldı.") player.m_RealtorOffers = nil return end
	ScreenManager:getSingleton():close(player, "emlak")
	local position = offer.house.m_Pos
	local client = {offer = offer, round = 1, limit = 0.95 + math.random() * 0.2, started = getTickCount()}
	client.ped = createPed(RestaurantManager.GuestSkins[math.random(#RestaurantManager.GuestSkins)], position.x + 1.5, position.y + 1.5, position.z)
	client.ped:setData("NPC:Immortal", true, true)
	client.ped:setData("SnapToGround", true, true)
	client.ped:setData("clickable", true, true)
	setElementFrozen(client.ped, true)
	addEventHandler("onElementClicked", client.ped, function(button, state, clicker)
		if clicker == player and button == "left" and state == "down" and (player:getPosition() - client.ped:getPosition()).length < 8 then self:bargain(player) end
	end)
	client.blip = Blip:new("Marker.png", position.x, position.y, player, 9999, {255, 200, 60})
	client.timer = setTimer(function() if isElement(player) then player:sendWarning("Alıcı beklemekten vazgeçti.") end self:endClient(player) end, 20 * 60 * 1000, 1)
	self.m_Clients[player] = client
	player:startNavigationTo(position)
	player:sendInfo("Alıcı evin önünde bekliyor. Yanına gidip tıkla, üç turda fiyatta anlaş.")
end

function RealEstate:endClient(player)
	local client = self.m_Clients[player]
	if not client then return end
	self.m_Clients[player] = nil
	if isTimer(client.timer) then killTimer(client.timer) end
	if isElement(client.ped) then client.ped:destroy() end
	delete(client.blip)
	if isElement(player) then
		player.m_RealtorOffers = nil
		ScreenManager:getSingleton():close(player, "pazarlik")
	end
end

function RealEstate:bargain(player)
	local client = self.m_Clients[player]
	if not client then return end
	if not client.mood then client.mood = client.limit > 1.08 and "Evi görünce gözleri parladı." or client.limit < 1 and "Duvarlardaki çatlağa bakıp yüzünü buruşturdu." or "Odaları sessizce geziyor." end
	local rows = {}
	for i, offer in ipairs(OFFERS) do rows[i] = {id = i, ik = "para", ad = offer.name, sag = toMoneyString(client.offer.price * offer.id), kapali = client.last and offer.id >= client.last and "Kabul etmedi" or nil} end
	ScreenManager:getSingleton():open(player, "liste", {ad = "pazarlik", yer = "sag", baslik = ("Pazarlık, tur %d/3"):format(client.round), alt = client.mood, satirlar = rows, tuslar = {{k = "Enter", e = "Teklif et", is = "teklif"}}}, function(player, action, data)
		local offer = OFFERS[tonumber(data.id)]
		if action ~= "teklif" or not offer or self.m_Clients[player] ~= client or (player:getPosition() - client.ped:getPosition()).length > 10 then return end
		if client.last and offer.id >= client.last then return end
		if offer.id <= client.limit then self:finishClient(player, offer.id) return end
		client.last, client.round = offer.id, client.round + 1
		if client.round > 3 then
			player:sendError("Alıcı pazarlıktan sıkıldı ve gitti.")
			self:endClient(player)
			return
		end
		client.mood = client.limit - offer.id > -0.05 and "Cüzdanına baktı, az kaldı." or "Başını salladı, bu çok fazla."
		self:bargain(player)
	end)
end

function RealEstate:finishClient(player, factor)
	local client = self.m_Clients[player]
	-- En yüksek kabul edilen teklif en iyi performanstır.
	local score = math.max(0, math.min(1, (factor - 0.94) / 0.18))
	self:endClient(player)
	local amount = player:payForJob("emlakci", {base = self:getClientBase(client.offer), score = score, factor = client.offer.special and client.offer.special.factor, reason = "Ev satışı"})
	player:sendSuccess(("Anlaştınız. Payın %s."):format(toMoneyString(amount)))
end

-- Emlakçı: oyuncu müşteri --------------------------------------------------------------

function RealEstate:showHouse(player)
	if not player:hasPermit("emlak") then player:sendError("Emlakçı lisansın yok.") return end
	local target, house = self:getNearbyPlayer(player), nil
	for _, other in pairs(HouseManager:getSingleton().m_Houses) do if (other.m_Pos - player:getPosition()).length < 10 then house = other break end end
	if not target or not house or player:getDimension() ~= 0 then player:sendError("Bir evin önünde, müşterinin yanında dur.") return end
	if house.m_Owner == player:getId() then player:sendError("Kendi evine aracılık edemezsin.") return end
	QuestionBox:new(target, ("%s sana %s semtindeki evi gösteriyor. Bir saat içinde alırsan ya da kiralarsan emlakçının payını satan taraf öder. Kabul ediyor musun?"):format(player:getName(), getZoneName(house.m_Pos)), function()
		if not isElement(target) or not isElement(player) then return end
		self.m_Referrals[target:getId()] = {house = house.m_Id, realtor = player:getId(), time = getRealTime().timestamp}
		player:sendSuccess("Müşterin kabul etti.")
	end, function() if isElement(player) then player:sendInfo("Müşteri kabul etmedi.") end end, player, 12)
end

-- Satış bitince çağrılır; emlakçının payını döndürür. account: payı ödeyen kasa
function RealEstate:payReferral(buyer, houseId, price, account)
	local referral = self.m_Referrals[buyer:getId()]
	if not referral or referral.house ~= houseId or getRealTime().timestamp - referral.time > REFERRAL_TIME then return 0 end
	self.m_Referrals[buyer:getId()] = nil
	local commission = math.floor(price * REALTOR_COMMISSION)
	local payee = {"player", referral.realtor, true}
	if commission < 1 or not (account or self.m_Bank):transferMoney(payee, commission, "Emlakçı payı", "Building", "Realtor") then return 0 end
	local realtor = DatabasePlayer.Map[referral.realtor]
	if isElement(realtor) then
		realtor:giveJobXP("emlakci", JOBS.emlakci.xp)
		PlayerEconomy.workDone(realtor, "emlakci", commission)
		realtor:sendSuccess(("Müşterin evi aldı, payın %s."):format(toMoneyString(commission)))
	end
	return commission
end

-- Kira sözleşmesi: sabit ücret, kiracı başına günde bir kez.
function RealEstate:payRentReferral(tenant, houseId)
	local referral, day = self.m_Referrals[tenant:getId()], Restaurant.getDay()
	if not referral or referral.house ~= houseId or getRealTime().timestamp - referral.time > REFERRAL_TIME then return end
	self.m_Referrals[tenant:getId()] = nil
	local realtor = DatabasePlayer.Map[referral.realtor]
	if self.m_RentPaid[tenant:getId()] == day or not isElement(realtor) then return end
	self.m_RentPaid[tenant:getId()] = day
	realtor:payForJob("emlakci", {base = 300, xp = 10, reason = "Kira sözleşmesi", noLuck = true})
end

-- Haftalık vergi ------------------------------------------------------------------------

function RealEstate:collectTaxes()
	local owners = {}
	local function add(ownerId, kind, id, value, name)
		if not ownerId or ownerId == 0 then return end
		owners[ownerId] = owners[ownerId] or {}
		table.insert(owners[ownerId], {kind = kind, id = id, value = value, name = name})
	end
	for id, house in pairs(HouseManager:getSingleton().m_Houses) do add(house.m_Owner, "house", id, house.m_Price, getZoneName(house.m_Pos)) end
	for id, plot in pairs(self.m_Plots) do add(plot.OwnerId, "plot", id, PLOT_PRICE, PLOTS[id].name) end
	for ownerId, properties in pairs(owners) do
		-- En pahalı mülk birinci sayılır, artan oran ucuzlara düşer.
		table.sort(properties, function(a, b) return a.value > b.value end)
		local owner, offline = DatabasePlayer.get(ownerId)
		if offline then owner:load(true) end
		for i, property in ipairs(properties) do
			local tax = math.floor(property.value * PROPERTY_TAX[math.min(i, #PROPERTY_TAX)])
			local text
			if owner:transferBankMoney(self.m_TaxBank, tax, "Emlak vergisi: " .. property.name, "House", "Tax") then
				sql:queryExec("DELETE FROM ??_property_tax WHERE Type = ? AND Id = ?", sql:getPrefix(), property.kind, property.id)
				text = ("%s için %s emlak vergisi ödendi."):format(property.name, toMoneyString(tax))
			else
				sql:queryExec("INSERT INTO ??_property_tax (Type, Id, Missed) VALUES (?, ?, 1) ON DUPLICATE KEY UPDATE Missed = Missed + 1", sql:getPrefix(), property.kind, property.id)
				local missed = sql:queryFetchSingle("SELECT Missed FROM ??_property_tax WHERE Type = ? AND Id = ?", sql:getPrefix(), property.kind, property.id).Missed
				if missed >= PROPERTY_TAX_MISSES then
					self:repossess(ownerId, property)
					text = ("%s: vergisi %d hafta ödenmediği için devlete geçti, değerinin yarısı bankana yattı."):format(property.name, missed)
				else
					text = ("%s için %s emlak vergisi ödenemedi. %d hafta sonra mülk elinden gider."):format(property.name, toMoneyString(tax), PROPERTY_TAX_MISSES - missed)
				end
			end
			if offline then owner:addOfflineMessage(text) else owner:sendInfo(text) end
		end
		if offline then delete(owner) end
	end
end

function RealEstate:repossess(ownerId, property)
	local bank
	if property.kind == "house" then
		local house = HouseManager:getSingleton().m_Houses[property.id]
		if house.m_BankAccount:getMoney() > 0 then house.m_BankAccount:transferMoney({"player", ownerId, true}, house.m_BankAccount:getMoney(), "Ev kasası", "House", "Sell") end
		house:clearHouse()
		bank = BankServer.get("server.house")
		sql:queryExec("DELETE FROM ??_property_tax WHERE Type = 'house' AND Id = ?", sql:getPrefix(), property.id)
	else
		self:clearPlot(property.id)
		bank = self.m_Bank
	end
	bank:transferMoney({"player", ownerId, true}, math.floor(property.value / 2), "Mülk bedeli", "House", "Sell")
end
