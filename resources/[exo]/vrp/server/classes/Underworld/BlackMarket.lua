-- Yeraltı satıcıları. Yalnız kara para geçer.
BlackMarket = inherit(Singleton)

BlackMarket.SELLERS = {
	{name = "Tilki", skin = 29, pos = {2069.1, -1781.8, 13.6, 290}, items = {
		{item = "Maymuncuk", price = 150, max = 10, text = "Ev ve araç kilitleri için. Beceremezsen kırılabilir."},
		{item = "Sprey boya", price = 100, max = 5, text = "Bir kutu bir duvara yeter."},
		{item = "Weed-Samen", label = "Esrar tohumu", price = 40, max = 10, text = "Şehirde toprağa ekilir, sulanırsa çabuk büyür."},
		{item = "Kimyasal", price = 60, max = 50, text = "Laboratuvarda 5 tanesi bir pişirim eder."},
		{item = "Boş kimlik kartı", price = 400, max = 5, text = "Sahte kimlik basmak için."},
		{item = "Özel mürekkep", price = 250, max = 5, text = "Sahte kimlik basmak için."},
	}},
	{name = "Demirci", skin = 30, pos = {2168.1, -1901.8, 13.5, 0}, weapons = {
		{weapon = 5, name = "Beyzbol sopası", price = 200, ammo = 1},
		{weapon = 4, name = "Bıçak", price = 300, ammo = 1},
		{weapon = 22, name = "Tabanca", price = 1200, ammo = 34, level = 1},
		{weapon = 25, name = "Pompalı tüfek", price = 2600, ammo = 12, level = 2},
		{weapon = 29, name = "MP5", price = 3800, ammo = 60, level = 4},
		{weapon = 30, name = "AK-47", price = 5500, ammo = 60, level = 6},
	}},
}

function BlackMarket:constructor()
	for _, seller in ipairs(BlackMarket.SELLERS) do
		local p = seller.pos
		IllegalNpc.create(seller.name, seller.skin, p[1], p[2], p[3], p[4], UNDERWORLD_DIMENSION, true, function(player)
			if seller.items then self:openItems(player, seller) else self:openWeapons(player, seller) end
		end)
	end
end

function BlackMarket:openItems(player, seller)
	local rows = {}
	for i, entry in ipairs(seller.items) do
		rows[i] = {id = i, ad = entry.label or entry.item, sag = Illegal.money(entry.price), metin = entry.text, enCok = entry.max,
			alt = ("Sende %d"):format(Illegal.itemCount(player, entry.item))}
	end
	IllegalMenu.open(player, {baslik = seller.name, alt = "Karaborsa", dugme = "Satın al", satirlar = rows, miktar = {1, 50}, acikKal = true}, function(p, id, amount)
		local entry = seller.items[id]
		local cost = entry.price * amount
		if p:getBlackMoney() < cost then return p:sendError(("%s kara para gerekiyor."):format(Illegal.money(cost))) end
		if p:getInventory():giveItem(entry.item, amount) then
			p:takeBlackMoney(cost, entry.label or entry.item)
			p:sendSuccess(("%d %s aldın."):format(amount, entry.label or entry.item))
		end
	end)
end

function BlackMarket:openWeapons(player, seller)
	local rows, level = {}, player:getJobXPLevel("suc")
	for i, entry in ipairs(seller.weapons) do
		rows[i] = {id = i, ad = entry.name, sag = Illegal.money(entry.price), alt = entry.ammo > 1 and ("%d mermi"):format(entry.ammo) or nil,
			metin = "Silah ruhsatsızdır. Üst aramasında el konur.",
			kapali = level < (entry.level or 1) and ("Suç seviyesi %d ister."):format(entry.level) or nil}
	end
	IllegalMenu.open(player, {baslik = seller.name, alt = "Karaborsa", dugme = "Satın al", satirlar = rows, acikKal = true}, function(p, id)
		local entry = seller.weapons[id]
		if not p:takeBlackMoney(entry.price, entry.name) then return p:sendError(("%s kara para gerekiyor."):format(Illegal.money(entry.price))) end
		giveWeapon(p, entry.weapon, entry.ammo, true)
	end)
end
