-- Belediyenin önündeki ruhsat bürosu: meslek ruhsatlarını şartını sağlayana satar.
PermitOffice = inherit(Singleton)

function PermitOffice:constructor()
	self.m_Bank = BankServer.get("server.permits")
	self.m_Npc = ServiceNPC.create(147, Vector3(1476.5, -1765.5, 18.80), 0, "Ruhsat bürosu", bind(self.open, self), {name = "Ruhsat bürosu"})
end

function PermitOffice:getMissing(player, permit)
	if player:hasPermit(permit.key) then return "Var" end
	if permit.minHours and player:getPlayTime() < permit.minHours * 60 then return ("%d saat oyun ister"):format(permit.minHours) end
	if permit.license and not player[permit.license](player) then return "Otomobil ehliyeti ister" end
end

function PermitOffice:open(player)
	local rows = {}
	for key, permit in pairs(PERMITS) do
		permit.key = key
		table.insert(rows, {id = key, order = permit.order, ik = "ruhsat", ad = (permit.name:gsub("^%l", string.upper)), sag = toMoneyString(permit.price),
			kapali = self:getMissing(player, permit), ayrinti = {metin = permit.text}})
	end
	table.sort(rows, function(a, b) return a.order < b.order end)
	ScreenManager:getSingleton():open(player, "liste", {ad = "ruhsat", yer = "sag", baslik = "Ruhsat bürosu", satirlar = rows, tuslar = {{k = "Enter", e = "Başvur", is = "al"}}},
		function(player, action, data)
			if action == "al" then self:apply(player, data.id) end
		end)
end

function PermitOffice:apply(player, key)
	local permit = PERMITS[key]
	if not permit or not ServiceNPC.isNear(player, self.m_Npc) then return end
	local missing = self:getMissing(player, permit)
	if missing then player:sendError(missing) return end
	if player:getBankMoney() < permit.price then
		player:sendError(("Bankanda %s olmalı."):format(toMoneyString(permit.price)))
		return
	end
	ScreenManager:getSingleton():close(player, "ruhsat")
	if permit.exam then
		Exam.start(player, key, "Ruhsat sınavı", function(player, passed) if passed then self:grant(player, key) end end)
	elseif permit.shooting then
		JobMinigame:getSingleton():start(player, "av", {title = "Atış sınavı", hint = "Nefesini tut, ibre ortadayken ateş et", difficulty = 2}, function(player, score)
			if score >= 0.6 then self:grant(player, key) else player:sendError("Atış sınavını geçemedin. Yeniden deneyebilirsin.") end
		end)
	else
		self:grant(player, key)
	end
end

-- Ücret yalnız ruhsat verilirken alınır; sınavdan kalan ödemez.
function PermitOffice:grant(player, key)
	local permit = PERMITS[key]
	if player:hasPermit(key) then return end
	if not player:transferBankMoney(self.m_Bank, permit.price, "Ruhsat: " .. permit.name, "Permit", key) then
		player:sendError("Bankanda yeterli para yok.")
		return
	end
	player:setPermit(key, true)
	player:sendSuccess(("Yeni ruhsatın: %s"):format(permit.name))
end
