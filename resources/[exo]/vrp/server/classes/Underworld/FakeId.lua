-- Sahte kimlik: sahteci basar, alıcı parasını elden nakit öder. Yolda işe yarar, karakolda parmak izi gerçeği söyler.
FakeId = {Active = {}}
FakeId.PRINTER = {2202.8, -1422.8, 24.0, 270}
FakeId.FIRST = {"Ali", "Burak", "Can", "Deniz", "Emre", "Gül", "Hakan", "İpek", "Kaan", "Leyla", "Mert", "Nil", "Onur", "Pelin", "Selin", "Tolga", "Umut", "Yasemin"}
FakeId.LAST = {"Akın", "Bulut", "Çelik", "Demir", "Ersoy", "Güneş", "Kaya", "Koç", "Öztürk", "Polat", "Sarı", "Şahin", "Taş", "Uçar", "Yıldız"}

function FakeId.initialize()
	local p = FakeId.PRINTER
	IllegalNpc.create("Matbaacı", 187, p[1], p[2], p[3], p[4], UNDERWORLD_DIMENSION, true, FakeId.openPrinter)
	addEventHandler("onLoadCharacter", root, function()
		FakeId.Active[source] = sql:queryFetchSingle("SELECT * FROM ??_fake_ids WHERE Holder = ? AND Expires > ? ORDER BY Id DESC LIMIT 1", sql:getPrefix(), source:getId(), Illegal.now())
	end)
	addEventHandler("onPlayerQuit", root, function() FakeId.Active[source] = nil end)
	addCommandHandler("kimliksat", function(player, _, target, price) FakeId.offer(player, target, price) end)
end

function FakeId.getStock(player)
	return sql:queryFetch("SELECT * FROM ??_fake_ids WHERE Forger = ? AND Holder = 0", sql:getPrefix(), player:getId()) or {}
end

function FakeId.openPrinter(player)
	local cards, ink = Illegal.itemCount(player, "Boş kimlik kartı"), Illegal.itemCount(player, "Özel mürekkep")
	local rows = {{id = "bas", ad = "Kimlik bas", alt = ("Kart %d, mürekkep %d"):format(cards, ink), sag = ("Seviye %d"):format(player:getJobXPLevel("sahteci")),
		metin = "Yazıyı ve mührü kılavuz çizgide durdur. Kalite arttıkça yol kontrolünde fark edilmesi zorlaşır.",
		kapali = (cards < 1 or ink < 1) and "Bir boş kart ve bir mürekkep gerekiyor. Karaborsada var." or nil}}
	for _, row in ipairs(FakeId.getStock(player)) do
		rows[#rows + 1] = {id = row.Id, ad = row.Name, alt = "Elindeki kimlik", sag = ("Kalite %%%d"):format(row.Quality * 100),
			metin = "Satmak için alıcının yanında dur: /kimliksat isim fiyat. Alıcı onaylayınca nakit öder. 7 gün geçerlidir.", kapali = "Bunu /kimliksat ile satabilirsin."}
	end
	IllegalMenu.open(player, {baslik = "Matbaacı", alt = "Sahte kimlik", dugme = "Bas", satirlar = rows}, function(p, id)
		if id ~= "bas" then return end
		Illegal.minigame(p, "muhur", "Kimlik baskısı", "Yazıyı çizgiye gelince durdur.", 3, function(forger, score, success)
			if Illegal.itemCount(forger, "Boş kimlik kartı") < 1 or not Illegal.takeItem(forger, "Özel mürekkep", 1) then return end
			Illegal.takeItem(forger, "Boş kimlik kartı", 1)
			forger:giveJobXP("sahteci", JOBS.sahteci.xp)
			IllegalSide:getSingleton():addCrime(forger)
			local data = IllegalSide:getSingleton():get(forger)
			data.Forged = data.Forged + 1
			IllegalSide:getSingleton():save(forger)
			if not success then return forger:sendError("Baskı kaydı, kart çöpe gitti.") end
			local level = forger:getJobXPLevel("sahteci")
			local name = FakeId.FIRST[math.random(#FakeId.FIRST)] .. " " .. FakeId.LAST[math.random(#FakeId.LAST)]
			sql:queryExec("INSERT INTO ??_fake_ids (Forger, Name, Level, Quality) VALUES (?, ?, ?, ?)", sql:getPrefix(), forger:getId(), name, level, score)
			forger:sendSuccess(("%s adına kimlik hazır."):format(name))
		end)
	end)
end

function FakeId.offer(player, targetName, price)
	if not Illegal.isPlayer(player) or not player:isIllegal() or isPedDead(player) then return end
	price = math.floor(tonumber(price) or 0)
	if not targetName or price < 1 or price > 100000 then return player:sendInfo("Kullanım: /kimliksat isim fiyat") end
	local target = PlayerManager:getSingleton():getPlayerFromPartOfName(targetName, player)
	if not target or target == player or not Illegal.isPlayer(target) then return end
	local x, y, z = getElementPosition(player)
	if not Illegal.isNear(target, x, y, z, 5, getElementDimension(player)) then return player:sendError("Alıcı yanında olmalı.") end
	local card = FakeId.getStock(player)[1]
	if not card then return player:sendError("Satacak kimliğin yok.") end
	player:sendInfo("Alıcının onayı bekleniyor.")
	QuestionBox:new(target, ("%s sana 7 gün geçerli sahte kimlik satıyor. Fiyat %s nakit."):format(player:getName(), Illegal.money(price)), function()
		if not isElement(player) or not isElement(target) then return end
		local px, py, pz = getElementPosition(player)
		if not Illegal.isNear(target, px, py, pz, 8, getElementDimension(player)) then return target:sendError("Satıcı uzaklaştı.") end
		local row = sql:queryFetchSingle("SELECT * FROM ??_fake_ids WHERE Id = ? AND Holder = 0", sql:getPrefix(), card.Id)
		if not row then return target:sendError("Bu kimlik satılmış.") end
		if target:getMoney() < price or target:transferMoney(player, price, "Sahte kimlik", "Illegal", "FakeId") == false then
			player:sendError("Alıcının üstünde o kadar nakit yok.")
			return target:sendError("Üstünde yeterli nakit yok.")
		end
		row.Holder, row.Expires = target:getId(), Illegal.now() + FAKE_ID_VALID
		sql:queryExec("UPDATE ??_fake_ids SET Holder = ?, Expires = ? WHERE Id = ?", sql:getPrefix(), row.Holder, row.Expires, row.Id)
		FakeId.Active[target] = row
		player:giveJobXP("sahteci", JOBS.sahteci.xp)
		target:sendSuccess(("Yol kontrolünde adın artık %s. 7 gün geçerli."):format(row.Name))
	end, function() if isElement(player) then player:sendError("Alıcı vazgeçti.") end end, player, 10)
end

function FakeId.getActive(player)
	local row = FakeId.Active[player]
	if not row or row.Expires <= Illegal.now() then return nil end
	return {name = row.Name, level = row.Level, forgerId = row.Forger, expires = row.Expires}
end

-- Yol kontrolü: sahte olduğu fark edilirse true. Kimlik fark edilince yanar.
function FakeId.checkRoadside(player)
	local row = FakeId.Active[player]
	if not row or row.Expires <= Illegal.now() then return false end
	local chance = 0.40 - 0.30 * (row.Level - 1) / (JOB_XP_MAX_LEVEL - 1)
	chance = chance * (1.3 - 0.6 * row.Quality)
	if math.random() >= chance then return false end
	sql:queryExec("UPDATE ??_fake_ids SET Expires = ? WHERE Id = ?", sql:getPrefix(), Illegal.now(), row.Id)
	FakeId.Active[player] = nil
	return true
end

function FakeId.isForger(playerId)
	local row = sql:queryFetchSingle("SELECT Forged FROM ??_illegal_players WHERE Id = ?", sql:getPrefix(), playerId)
	return row ~= nil and row ~= false and (row.Forged or 0) > 0
end
