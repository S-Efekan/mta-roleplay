-- Uyuşturucu: yeraltındaki laboratuvarda üretilir, şehirdeki alıcılara satılır. Aynı alıcıya satıldıkça fiyat düşer.
DrugTrade = inherit(Singleton)

DrugTrade.PRODUCTS = {
	{item = "Esrar paketi", price = 120},
	{item = "Kristal paketi", price = 190},
}
DrugTrade.WEED_PER_PACK = 5
DrugTrade.CHEMICALS_PER_COOK = 5
DrugTrade.DROP_PER_SALE, DrugTrade.RECOVERY, DrugTrade.LOWEST = 0.04, 0.01, 0.4
DrugTrade.REPORT_CHANCE = 10
DrugTrade.LAB = {2377.2, -2059.8, 13.5, 210}
DrugTrade.BUYERS = {
	{"Kemal", 22, 2540.9, -1371.9, 29.8, 0}, {"Ceko", 21, 2361.5, -1328.0, 24.0, 270}, {"Arda", 23, 2456.6, -1514.1, 24.0, 0},
	{"Melis", 13, 1980.7, -1029.3, 24.8, 260}, {"Bora", 19, 2467.8, -1707.5, 13.5, 200}, {"Tamer", 24, 2280.3, -1410.2, 24.9, 130},
	{"Suzan", 12, 2054.2, -1709.4, 13.5, 80}, {"Vedat", 25, 1950.9, -2030.0, 13.5, 210}, {"İlker", 28, 2768.4, -1628.1, 12.2, 240},
}

function DrugTrade:constructor()
	self.m_Demand = {}
	local l = DrugTrade.LAB
	IllegalNpc.create("Kimyager", 70, l[1], l[2], l[3], l[4], UNDERWORLD_DIMENSION, true, bind(self.openLab, self))
	for i, b in ipairs(DrugTrade.BUYERS) do
		self.m_Demand[i] = {}
		for k in ipairs(DrugTrade.PRODUCTS) do self.m_Demand[i][k] = 1 end
		IllegalNpc.create(b[1], b[2], b[3], b[4], b[5], b[6], 0, true, function(player) self:openBuyer(player, i) end)
	end
	setTimer(function()
		for _, demand in ipairs(self.m_Demand) do
			for k, value in ipairs(demand) do demand[k] = math.min(1, value + DrugTrade.RECOVERY) end
		end
	end, 60000, 0)
end

function DrugTrade:openLab(player)
	local weed, chemicals = Illegal.itemCount(player, "Weed"), Illegal.itemCount(player, "Kimyasal")
	IllegalMenu.open(player, {baslik = "Kimyager", alt = "Laboratuvar", dugme = "Başla", satirlar = {
		{id = "pisir", ad = "Kristal pişir", alt = ("Kimyasal: %d"):format(chemicals), sag = "5 kimyasal",
			metin = "Sıcaklığı yeşil aralıkta tut. Ne kadar iyi tutarsan o kadar çok paket çıkar.", kapali = chemicals < DrugTrade.CHEMICALS_PER_COOK and "5 kimyasal gerekiyor." or nil},
		{id = "paketle", ad = "Esrar paketle", alt = ("Esrar: %d"):format(weed), sag = "5 esrar, 1 paket",
			metin = "Üstündeki bütün esrarı satılacak paketlere böler.", kapali = weed < DrugTrade.WEED_PER_PACK and "En az 5 esrar gerekiyor." or nil},
	}}, function(p, id)
		if id == "paketle" then
			local packs = math.min(50, math.floor(Illegal.itemCount(p, "Weed") / DrugTrade.WEED_PER_PACK))
			if packs < 1 then return end
			Illegal.hold(p, 10, "Paketleniyor", function(worker)
				if Illegal.itemCount(worker, "Weed") < packs * DrugTrade.WEED_PER_PACK then return end
				if worker:getInventory():giveItem("Esrar paketi", packs) then
					Illegal.takeItem(worker, "Weed", packs * DrugTrade.WEED_PER_PACK)
					worker:sendSuccess(("%d esrar paketi hazır."):format(packs))
				end
			end)
		elseif Illegal.takeItem(p, "Kimyasal", DrugTrade.CHEMICALS_PER_COOK) then
			local started = Illegal.minigame(p, "isi", "Kristal pişirme", "Isıtmak için basılı tut, yeşil aralıkta kal.", 3, function(cook, score, success)
				if not success then return cook:sendError("Karışım yandı.") end
				local packs = math.floor(3 + score * 4 + 0.5)
				if cook:getInventory():giveItem("Kristal paketi", packs) then
					cook:sendSuccess(("%d kristal paketi çıktı."):format(packs))
					cook:giveJobXP("suc", 5)
				end
			end)
			if not started then p:getInventory():giveItem("Kimyasal", DrugTrade.CHEMICALS_PER_COOK) end
		end
	end)
end

function DrugTrade:openBuyer(player, index)
	local name = DrugTrade.BUYERS[index][1]
	if player:isNewbieProtected() then return player:sendPedChatMessage(name, "Seni daha önce buralarda görmedim.") end
	if Illegal.police() < 1 then return player:sendPedChatMessage(name, "Bugün alıcı yok, sokak fazla sakin.") end
	local rows = {}
	for k, product in ipairs(DrugTrade.PRODUCTS) do
		local have = Illegal.itemCount(player, product.item)
		rows[k] = {id = k, ad = product.item, alt = ("Sende %d"):format(have), sag = Illegal.money(product.price * self.m_Demand[index][k]) .. " / paket",
			metin = "Aynı alıcıya sattıkça fiyat düşer, zamanla toparlar. Başka mahalledeki alıcı daha çok verebilir.",
			degerler = {{"Talep", ("%%%d"):format(self.m_Demand[index][k] * 100 + 0.5)}}, enCok = math.max(1, math.min(10, have)),
			kapali = have < 1 and "Sende bundan yok." or nil}
	end
	IllegalMenu.open(player, {baslik = name, alt = "Alıcı", dugme = "Sat", satirlar = rows, miktar = {1, 10}}, function(p, id, amount) self:sell(p, index, id, amount) end)
end

function DrugTrade:sell(player, index, id, amount)
	local product, demand = DrugTrade.PRODUCTS[id], self.m_Demand[index]
	if Illegal.police() < 1 or not Illegal.takeItem(player, product.item, amount) then return end
	local total = 0
	for _ = 1, amount do
		total = total + product.price * demand[id]
		demand[id] = math.max(DrugTrade.LOWEST, demand[id] - DrugTrade.DROP_PER_SALE)
	end
	Illegal.pay(player, total, 0.5, product.item, nil, amount)
	local b = DrugTrade.BUYERS[index]
	Turf:getSingleton():onSale(b[3], b[4], total)
	if math.random(100) <= DrugTrade.REPORT_CHANCE then
		Illegal.alertPolice("Şüpheli bir alışveriş görüldü.", b[3], b[4], b[5])
		Illegal.wanted(player, 1, "Uyuşturucu satışı")
	end
end
