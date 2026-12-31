-- İllegal tarafın gerçek sunucuda çalışan denemeleri. ekonomi_testi.lua'dan sonra yüklenir; komut: "illegaltest".
-- Oyuncular ve çeteler taklittir; kurallar, para, veritabanı ve NPC'ler gerçektir.
local failed, count = 0, 0
local function check(name, ok)
	count = count + 1
	if not ok then failed = failed + 1 end
	outputServerLog((ok and "[TEST] ok   " or "[TEST] HATA ") .. name)
end

local function run()
	local real, fakes, list = {}, {}, {}
	local function override(name, value) real[name] = _G[name] _G[name] = value end
	local function onFake(name, fn)
		local original = _G[name]
		override(name, function(e, ...) if fakes[e] then return fn(e, ...) end return original(e, ...) end)
	end
	local clock, police, menu, playing = Illegal.now(), 5, nil, nil
	local minigameScore = 1

	onFake("isElement", function(p) return not p.gone end)
	onFake("getElementType", function() return "player" end)
	onFake("getElementPosition", function(p) return p.x, p.y, p.z end)
	onFake("setElementPosition", function(p, x, y, z) p.x, p.y, p.z = x, y, z return true end)
	onFake("getElementDimension", function(p) return p.dim end)
	onFake("setElementDimension", function(p, d) p.dim = d return true end)
	onFake("getElementInterior", function(p) return p.int end)
	onFake("getElementVelocity", function(p) return p.speed or 0, 0, 0 end)
	onFake("isPedDead", function(p) return p.dead == true end)
	onFake("removePedFromVehicle", function(p) p.vehicle = nil return true end)
	onFake("giveWeapon", function(p, w) p.weapon = w return true end)
	onFake("setPedArmor", function(p, a) p.armor = a return true end)
	onFake("takeAllWeapons", function(p) p.weapon = nil return true end)
	local byType = getElementsByType
	override("getElementsByType", function(t, ...) if t == "player" then return list end return byType(t, ...) end)
	local oldNow, oldPolice, oldHold, oldGame, oldOpen = Illegal.now, Illegal.police, Illegal.hold, Illegal.minigame, ScreenManager.open
	local oldAlert, alerts = Illegal.alertPolice, 0
	Illegal.now = function() return clock end
	Illegal.police = function() return police end
	Illegal.hold = function(p, _, _, cb) cb(p) return true end
	Illegal.minigame = function(p, _, _, _, _, cb) cb(p, minigameScore, minigameScore > 0) return true end
	Illegal.alertPolice = function() alerts = alerts + 1 end
	ScreenManager.open = function(_, p, _, data, cb) menu = {player = p, data = data, cb = cb} end

	local function pick(id, amount)
		if menu then menu.cb(menu.player, "sec", {id = id, miktar = amount}) end
	end
	local function row(id)
		for _, r in ipairs(menu and menu.data.satirlar or {}) do if r.id == id then return r end end
	end

	local function player(id, x, y, z, dim)
		local p = EkonomiTest.player(id)
		p.x, p.y, p.z, p.dim, p.int = x or 0, y or 0, z or 0, dim or 0, 0
		p.m_BlackMoney, p.m_JobXP, p.m_Permits, p.m_BadLuck, p.m_WantedLevel = 0, {}, {}, 0, 0
		p.items = {}
		p.inventory = {
			getItemAmount = function(_, item) return p.items[item] or 0 end,
			giveItem = function(_, item, n) p.items[item] = (p.items[item] or 0) + n return true end,
			removeItem = function(_, item, n) if (p.items[item] or 0) < n then return false end p.items[item] = p.items[item] - n return true end,
		}
		p.getInventory = function() return p.inventory end
		p.getGroup = function() return p.group end
		p.getFaction = function() return p.faction end
		p.getCompany = function() end
		p.isFactionDuty = function() return p.duty end
		p.isStateEmployee = function() return p.duty or false end
		p.isLoggedIn = function() return not p.gone end
		p.getData = function() end
		p.isStateCuffed = function() return false end
		p.getWanteds = function() return p.m_WantedLevel end
		p.giveWanteds = function(_, n) p.m_WantedLevel = p.m_WantedLevel + n end
		p.sendPedChatMessage = function(_, _, text) p.message = text end
		p.attachPlayerObject = function(_, o) p.attached = o end
		p.detachPlayerObject = function() p.attached = nil end
		p.getPlayerAttachedObject = function() return p.attached end
		p.transferMoney = function(_, to, amount) if p.m_Money < amount then return false end p.m_Money = p.m_Money - amount if fakes[to] then to.m_Money = (to.m_Money or 0) + amount end return true end
		p.getMoney = function() return p.m_Money or 0 end
		p.m_Money = 0
		fakes[p] = true
		list[#list + 1] = p
		IllegalSide:getSingleton().m_Data[p] = {Since = 0, Crimes = 0, LastCrime = 0, CleanAsked = 0, LeftGang = 0, Forged = 0, Daily = {}}
		sql:queryExec("DELETE FROM ??_illegal_players WHERE Id = ?", sql:getPrefix(), id)
		return p
	end
	local function illegal(...) local p = player(...) IllegalSide:getSingleton().m_Data[p].Since = 1 return p end
	local function move(p, x, y, z, dim) p.x, p.y, p.z = x, y, z if dim then p.dim = dim end end
	local function use(p) p.m_IllegalUseTick = nil p.message = nil return Illegal.use(p) end

	local function gang(id, name, members)
		local g = {money = 1000000, members = members, messages = {}}
		function g:getId() return id end
		function g:getName() return name end
		function g:getType() return "Gang" end
		function g:getPlayers() return self.members end
		function g:getOnlinePlayers() return self.members end
		function g:getPlayerRank(p) return p == self.members[1] and GroupRank.Leader or GroupRank.Normal end
		function g:getMoney() return self.money end
		function g:transferMoney(_, amount) if self.money < amount then return false end self.money = self.money - amount return true end
		function g:sendShortMessage(text) self.messages[#self.messages + 1] = text end
		function g:addLog() end
		GroupManager.Map[id] = g
		for _, p in ipairs(members) do p.group = g end
		sql:queryExec("DELETE FROM ??_gangs WHERE Id = ?", sql:getPrefix(), id)
		GangManager:getSingleton().m_Gangs[id] = nil
		return g
	end

	local side, world, gangs, turf, base = IllegalSide:getSingleton(), Underworld:getSingleton(), GangManager:getSingleton(), Turf:getSingleton(), GangBase:getSingleton()
	local mode = world.m_Settings.yeralti
	local U = UNDERWORLD_DIMENSION
	local cleanup = {}

	local steps = {
		{"taraf ve kurye", function()
			local b = IllegalSide.BROKERS[1]
			local p = player(910001, b[3], b[4], b[5])
			check("başta legal", not p:isIllegal())
			use(p)
			check("aracı menüsü açıldı", menu and menu.player == p and row("gec") and not row("gec").kapali)
			pick("gec")
			check("illegale geçti, kurye başladı", p:isIllegal() and side.m_Courier[p] ~= nil)
			local d = side.m_Courier[p].drop
			move(p, d[1], d[2], d[3])
			clock = clock + 120
			use(p)
			check("teslimat kara para ödedi", p:getBlackMoney() > 300 and side:get(p).Crimes == 1 and p:getJobXP("suc") == 30)
			local stored = sql:queryFetchSingle("SELECT * FROM ??_illegal_players WHERE Id = 910001", sql:getPrefix())
			check("veritabanına yazıldı", stored and stored.Since > 0 and stored.Crimes == 1)
			local cop = player(910002, b[3], b[4], b[5]) cop.duty = true
			menu = nil use(cop)
			check("görevli polis iş alamaz", menu == nil)
			p.m_BankAccount = nil
			side.m_Data[p].CleanAsked = clock
			side:addCrime(p)
			check("suç temize çıkmayı bozar", side:get(p).CleanAsked == 0)
		end},
		{"yeraltı kapısı", function()
			world.m_Settings.yeralti = "acik"
			local g = world:getGates()[1]
			check("6 farklı kapı", #world:getGates() == UNDERWORLD_ACTIVE_GATES and world:getGates()[1].name ~= world:getGates()[2].name)
			local legal = player(910003, g.x, g.y, g.z)
			use(legal)
			check("legal geçemez", legal.dim == 0)
			local last
			legal.triggerEvent = function(_, name, data) if name == "underworldState" then last = data end end
			world:sync(legal)
			check("legale bölge verisi gitmez", last == false)
			local p = illegal(910004, g.x, g.y, g.z)
			p.m_WantedLevel = 2 use(p)
			check("aranan geçemez", p.dim == 0)
			p.m_WantedLevel = 0 use(p)
			check("illegal geçer", p.dim == U and p:isInUnderworld())
			local state
			p.triggerEvent = function(_, name, data) if name == "underworldState" then state = data end end
			world:sync(p)
			check("illegale bölgeler gider", state and #state.zones == #TURF_ZONES and #state.gates == 6)
			world.m_Settings.yeralti = "kapali"
			world:clear()
			check("kapanınca şehre çıkar", p.dim == 0)
			world.m_Settings.yeralti = "acik"
			check("polis baskını", world:openRaid({legal}, 1) ~= false and world:isRaider(legal))
			world:endRaid()
			check("baskın biter", not world:isRaider(legal))
		end},
		{"çete, duvar ve savaş", function()
			local A, B = {}, {}
			for i = 1, 5 do A[i] = illegal(910100 + i, 0, 0, 0, U) B[i] = illegal(910200 + i, 0, 0, 0, U) end
			local ga, gb = gang(990001, "Test A", A), gang(990002, "Test B", B)
			cleanup[#cleanup + 1] = function() for _, id in ipairs({990001, 990002}) do gangs:onPurge(GroupManager.Map[id]) GroupManager.Map[id] = nil end end
			turf:freeZones(990001) turf:freeZones(990002)
			local zone = 1
			for id, z in ipairs(turf.m_Zones) do if z.owner == 0 then zone = id break end end
			local walls = TURF_ZONES[zone].walls
			local center = {(TURF_ZONES[zone].rect[1] + TURF_ZONES[zone].rect[3]) / 2, (TURF_ZONES[zone].rect[2] + TURF_ZONES[zone].rect[4]) / 2}
			A[1].items["Sprey boya"] = 5
			for i = 1, 5 do move(A[1], walls[i][1], walls[i][2], walls[i][3]) use(A[1]) end
			check("5 duvarla bölge alındı", turf.m_Zones[zone].owner == 990001 and A[1].items["Sprey boya"] == 0)
			B[1].items["Sprey boya"] = 5
			clock = clock + TURF_PROTECTION + 3600
			move(B[1], walls[1][1], walls[1][2], walls[1][3]) use(B[1])
			check("tek duvarla savaş açılmaz", turf:getAttackProblem(B[1], gb, zone) ~= nil)
			move(B[1], walls[2][1], walls[2][2], walls[2][3]) use(B[1])
			gangs:openMenu(B[1])
			check("savaş satırı açık", row("savas") and not row("savas").kapali)
			pick("savas")
			local war for _, w in pairs(turf.m_Wars) do if w.Zone == zone then war = w end end
			check("savaş ilan edildi, para alındı", war and war.Attacker == 990002 and gb.money == 995000)
			check("en az bir saat sonra, açılış saatlerinde", war.StartsAt >= clock + TURF_WAR_NOTICE and getRealTime(war.StartsAt).hour >= 19)
			clock = war.StartsAt
			turf:pulse()
			check("savaş başladı", turf.m_Active == war and world:isOpen())
			for i = 1, 5 do move(B[i], center[1], center[2], 20) if i <= 4 then move(A[i], center[1], center[2], 20) end end
			A[5].x = 0
			turf:pulse()
			clock = clock + TURF_WAR_JOIN turf:pulse()
			check("çatışma başladı", war.fighting == true and table.size(war.roster[990002]) == 5 and table.size(war.roster[990001]) == 4)
			move(A[5], center[1], center[2], 20)
			for _ = 1, 12 do turf:pulse() end
			check("listede olmayan dışarı atıldı", getTurfZoneAt(A[5].x, A[5].y) ~= zone)
			turf:onDeath(B[5], true) turf:onDeath(B[4], true)
			B[5].x, B[4].x = 0, 0
			local before = war.score[990001]
			turf:pulse()
			check("ölen sayılmaz, kalabalık taraf puan alır", war.score[990001] == before + 1)
			for _ = 1, TURF_WAR_HOLD do if turf.m_Active then turf:pulse() end end
			check("savunan kazandı, koruma başladı", not turf.m_Active and turf.m_Zones[zone].owner == 990001 and turf.m_Zones[zone].protected > clock)

			-- haraç
			for i = 1, 2 do move(A[i], walls[1][1], walls[1][2], walls[1][3]) end
			turf.m_Zones[zone].tributeDay = 0
			turf:startTribute(A[1], ga, zone)
			local tribute = turf.m_Tributes[zone]
			check("haraç turu başladı", tribute and A[1].attached == tribute.bag)
			for _ = 1, 4 do
				local w = walls[tribute.order[tribute.step]]
				for i = 1, 2 do move(A[i], w[1], w[2], w[3]) end
				for _ = 1, 8 do clock = clock + 1 turf:pulse() end
			end
			check("haraç iki üyeye bölündü", not turf.m_Tributes[zone] and A[1]:getBlackMoney() > 0 and A[2]:getBlackMoney() > 0 and A[1].attached == nil)
			check("aynı gün ikinci tur yok", turf:getTributeProblem(A[1], ga, zone) ~= nil)

			local stash = gangs:get(ga).Stash
			turf:onSale(center[1], center[2], 1000)
			check("satış payı kasaya", gangs:get(ga).Stash == stash + 100)

			-- çete kuralları
			check("legal katılamaz", gangs:getJoinProblem(player(910300), ga) ~= nil)
			side.m_Data[A[5]].LeftGang = clock
			check("yeni ayrılan bekler", gangs:getLeaveProblem(A[5]) ~= nil)

			-- üs
			local plot
			for i in ipairs(GANG_BASE_PLOTS) do if not base:getOwner(i) then plot = i break end end
			local pp = GANG_BASE_PLOTS[plot]
			move(A[1], pp[1], pp[2], pp[3])
			gangs:openMenu(A[1])
			check("aday çete üs alamaz", row("arsa") and row("arsa").kapali ~= nil)
			gangs:get(ga).Founded = clock - GANG_CANDIDATE_TIME - 10
			gangs:openMenu(A[1]) pick("arsa")
			check("arsa alındı", gangs:get(ga).Plot == plot)
			gangs:openMenu(A[1])
			check("kasasız depo kapalı", row("depo") and row("depo").kapali ~= nil)
			for i, id in ipairs({"kasa", "bariyer", "bariyer", "bariyer", "bariyer"}) do
				A[1].m_GangPart = {id = id, group = ga}
				base:place(A[1], pp[1] + i, pp[2], pp[3], 0)
			end
			A[1].m_GangPart = {id = "kasa", group = ga}
			base:place(A[1], pp[1], pp[2] + 3, pp[3], 0)
			check("5 parça, ikinci kasa yok", base:countParts(990001) == 5 and base:countParts(990001, "kasa") == 1)
			A[1].m_GangPart = {id = "varil", group = ga}
			base:place(A[1], pp[1] + 200, pp[2], pp[3], 0)
			check("arsa dışına konmaz", base:countParts(990001) == 5)
			A[1].m_BlackMoney = 10000
			gangs:openMenu(A[1]) pick("depo") pick("koy", 10)
			check("depoya kondu", A[1]:getBlackMoney() == 0 and gangs:get(ga).Stash == stash + 10100)
			gangs:changeArms(ga, 2)
			gangs:openMenu(A[1]) pick("depo") pick("ak", 1)
			check("sandıktan silah", A[1].weapon == 30 and gangs:get(ga).Arms == 1)
			local hour = getRealTime().hour
			override("getRealTime", function(t) local r = real.getRealTime(t) if not t then r.hour = 20 end return r end)
			for i = 1, 3 do A[i].dim = U end
			for i = 1, 4 do move(B[1], pp[1] + 6, pp[2], pp[3], U) use(B[1]) end
			check("en çok 3 parça kırılır", base:countParts(990001) == 2)
			local total = gangs:get(ga).Stash
			move(B[1], pp[1] - 1, pp[2], pp[3])
			for object, r in pairs(base.m_Parts) do if r.Gang == 990001 and r.Type ~= "kasa" then base:removePart(object) end end
			B[1].m_BlackMoney = 0
			use(B[1])
			check("kasadan %15 alındı, 48 saat koruma", B[1]:getBlackMoney() == math.floor(total * 0.15) and base:getRaidProblem(990001) ~= nil)
			_G.getRealTime = real.getRealTime
		end},
		{"gerçek grup kaydı", function()
			local g = Group.create("Test Gercek " .. getTickCount(), GroupManager.GroupTypes["Gang"])
			check("tür Gang", g and g:getType() == "Gang")
			gangs:get(g).Stash = 5
			gangs:save(g)
			turf.m_Zones[8].owner = g:getId()
			local id = g:getId()
			g:purge()
			check("dağılınca bölge ve kayıt silinir", turf.m_Zones[8].owner == 0 and gangs.m_Gangs[id] == nil
				and not sql:queryFetchSingle("SELECT * FROM ??_gangs WHERE Id = ?", sql:getPrefix(), id))
		end},
		{"ev soyma", function()
			local house
			for _, h in pairs(HouseManager:getSingleton().m_Houses) do if not h.m_IsInSkyscraper then house = h break end end
			local robbery = HouseRobbery:getSingleton()
			local owner = house.m_Owner
			house.m_Owner = 0
			local a, b = illegal(910401, house.m_Pos.x, house.m_Pos.y, house.m_Pos.z), illegal(910402, house.m_Pos.x, house.m_Pos.y, house.m_Pos.z)
			house.isPlayerNearby = function() return true end
			house.enterHouse = function(h, p) h.m_PlayersInterior[p] = true p.m_CurrentHouse = h p.int = 1 end
			a.items.Maymuncuk = 2
			robbery:tryRob(house, a)
			check("gözetlemeden kilit yok", row("kilit") and row("kilit").kapali == "Önce evi gözetle.")
			pick("gozetle")
			check("boş ev tanındı", row("kilit") and not row("kilit").kapali and row("kilit").ayrinti.degerler[1][2] == "Boş ev")
			pick("kilit")
			check("ikisi de içeride", robbery.m_Robberies[house] and house.m_PlayersInterior[a] and house.m_PlayersInterior[b])
			for i = 1, 6 do a.x = i * 5 use(a) end
			check("5 küçük ve 1 büyük parça", (a.items["Çalıntı eşya"] or 0) >= 5 and a.attached ~= nil)
			b.speed = 0.2
			for _ = 1, 25 do robbery:pulse() end
			check("koşunca ihbar ve aranma", robbery.m_Robberies[house].alarmed and a.m_WantedLevel == 2)
			house.m_PlayersInterior[a], house.m_PlayersInterior[b] = nil, nil
			a.int, b.int = 0, 0
			robbery:pulse()
			check("soygun kapandı, ev bekliyor", not robbery.m_Robberies[house] and robbery:getProblem(house, a) ~= nil)
			local f = HouseRobbery.FENCES[1]
			move(a, f[3], f[4], f[5])
			a.m_BlackMoney = 0
			for ped, info in pairs(IllegalNpc.Map) do if info.name == f[1] then robbery:openFence(a, ped) end end
			pick("sat")
			check("çalıntı malcı ödedi", a:getBlackMoney() > 1000 and a.items["Çalıntı eşya"] == 0 and a.attached == nil)
			house.m_Owner, house.isPlayerNearby, house.enterHouse = owner, nil, nil
		end},
		{"araç kaçırma", function()
			local theft = CarTheft:getSingleton()
			local car = next(theft.m_Npc)
			check("sokakta kilitli araçlar var", car and isVehicleLocked(car) and table.size(theft.m_Npc) >= 5)
			local x, y, z = getElementPosition(car)
			local p = illegal(910501, x, y, z)
			use(p)
			check("maymuncuk ister", isVehicleLocked(car) and p.message:find("Maymuncuğun yok") ~= nil)
			p.items.Maymuncuk = 1
			use(p)
			check("kilit açıldı", not isVehicleLocked(car) and theft.m_Stolen[car])
			p.vehicle = car
			local occupant, occupants = getVehicleOccupant, getVehicleOccupants
			override("getVehicleOccupant", function(v, ...) if v == p.vehicle then return p end return occupant(v, ...) end)
			override("getVehicleOccupants", function(v, ...) if v == p.vehicle then return {[0] = p} end return occupants(v, ...) end)
			use(p)
			check("düz kontak", theft.m_Stolen[car].stage == 2 and theft.m_Stolen[car].shop)
			local d = theft.m_Stolen[car].shop[7]
			move(p, d[1], d[2], d[3])
			use(p)
			check("parçacı ödedi, araç gitti", p:getBlackMoney() > 1500 and not isElement(car) and p.vehicle == nil)
			_G.getVehicleOccupant, _G.getVehicleOccupants = occupant, occupants
			local n = player(910502, x, y, z) n.isNewbieProtected = function() return true end
			check("yeni oyuncu suç işleyemez", theft:getProblem(n, {m_NpcCar = true}) ~= nil)
		end},
		{"uyuşturucu ve karaborsa", function()
			local market, drugs = BlackMarket:getSingleton(), DrugTrade:getSingleton()
			local p = illegal(910601, 2069.1, -1781.8, 13.6, U)
			p.m_BlackMoney = 1000
			use(p)
			check("karaborsa menüsü", row(4) and row(4).ad == "Kimyasal")
			pick(4, 10)
			check("kimyasal alındı", p.items.Kimyasal == 10 and p:getBlackMoney() == 400)
			pick(4, 50)
			check("parası yetmeyen alamaz", p.items.Kimyasal == 10)
			local l = DrugTrade.LAB
			move(p, l[1], l[2], l[3])
			use(p) pick("pisir")
			check("kristal pişti", p.items["Kristal paketi"] == 7 and p.items.Kimyasal == 5)
			p.items.Weed = 12
			use(p) pick("paketle")
			check("esrar paketlendi", p.items["Esrar paketi"] == 2 and p.items.Weed == 2)
			local b = DrugTrade.BUYERS[1]
			move(p, b[3], b[4], b[5], 0)
			p.m_BlackMoney = 0
			use(p)
			pick(2, 7)
			check("satıldı, talep düştü", p.items["Kristal paketi"] == 0 and p:getBlackMoney() > 400 and math.abs(drugs.m_Demand[1][2] - 0.72) < 0.001)
			police = 0 menu = nil use(p)
			check("polis yokken alıcı yok", menu == nil)
			police = 5
		end},
		{"kaçakçılık ve silah kamyonu", function()
			local convoy = ConvoyManager:getSingleton()
			local team = {}
			for i = 1, 3 do team[i] = illegal(910700 + i, 2768.4, -1628.1, 12.2, U) end
			police = 2
			check("4 polis ister", convoy:getProblem(team[1], "kacak") ~= nil)
			police = 5
			use(team[1]) pick("kacak")
			local c = convoy.m_Active
			check("sefer başladı", c and isElement(c.truck) and table.size(c.team) == 3)
			local occupant, occupants = getVehicleOccupant, getVehicleOccupants
			override("getVehicleOccupant", function(v) if v == c.truck then return c.driver end return occupant(v) end)
			override("getVehicleOccupants", function(v) if v == c.truck then return {[0] = c.driver} end return occupants(v) end)
			for i = 1, 3 do move(team[i], c.target[1], c.target[2], c.target[3], 0) end
			c.driver, team[1].vehicle = team[1], c.truck
			convoy:pulse()
			alerts = 0 clock = clock + 100 convoy:pulse()
			check("polise ihbar gitti", alerts == 1 and team[1].m_WantedLevel == 3)
			for i = 1, 3 do team[i].m_BlackMoney = 0 end
			use(team[1])
			check("ödeme üçe bölündü", not convoy.m_Active and team[1]:getBlackMoney() > 3000 and team[3]:getBlackMoney() > 3000 and not isElement(c.truck))
			local g = gang(990003, "Test C", team)
			cleanup[#cleanup + 1] = function() gangs:onPurge(g) GroupManager.Map[990003] = nil end
			world.m_Settings.silahGunu = nil
			convoy:begin(team[1], "silah")
			c = convoy.m_Active
			check("silah kamyonu başladı", c and c.hot == false)
			team[1].vehicle, c.driver = c.truck, team[1]
			use(team[1])
			check("düz kontak yapıldı", c.hot == true)
			move(team[1], c.target[1], c.target[2], c.target[3], 0)
			use(team[1])
			check("sandıklar depoda", gangs:get(g).Arms == 6)
			check("günde bir kamyon", convoy:getProblem(team[1], "silah") ~= nil)
			convoy.m_Wait = {}
			world.m_Settings.silahGunu = nil
			team[1].vehicle = nil
			for i = 1, 3 do move(team[i], 0, 0, 0, U) end
			convoy:begin(team[1], "kacak")
			c = convoy.m_Active
			local cop = player(910710) cop.duty = true
			c.driver = cop
			convoy:pulse()
			check("polis el koydu", not convoy.m_Active)
			_G.getVehicleOccupant, _G.getVehicleOccupants = occupant, occupants

			local drop = AirDrop:getSingleton()
			drop:drop()
			local w = drop.m_Point
			move(team[2], w[1], w[2], w[3], U)
			use(team[2])
			check("sandık kilitli", drop.m_Crate ~= nil)
			clock = clock + AirDrop.LOCK_TIME + 1
			use(team[2])
			check("sandık açıldı", drop.m_Crate == nil and team[2].items.Kimyasal == 15 and gangs:get(g).Arms == 8)
		end},
		{"aklama", function()
			local wash = Laundering:getSingleton()
			local paid = 0
			local oldClean = wash.clean
			wash.clean = function(_, p, black, cut) p.clean = (p.clean or 0) + math.floor(black * (1 - cut)) paid = paid + 1 return true end
			local team = {}
			for i = 1, 3 do team[i] = illegal(910800 + i, 1973.5, -1304.2, 20.8, U) team[i].m_BlackMoney = 30000 end
			local p = team[1]
			wash:openShark(p) pick("tefeci", 50)
			check("tefeci %35 keser", p.clean == 3250 and p:getBlackMoney() == 25000)
			wash:openShark(p)
			check("günlük sınır", row("tefeci").kapali ~= nil)
			check("lokantasız paravan yok", row("paravan").kapali ~= nil)
			if RestaurantManager then
				local manager, clean = RestaurantManager:getSingleton(), p.clean
				manager.getDailyTurnover = function() return 10000 end
				wash:openShark(p) pick("paravan", 31)
				check("cironun %30'undan fazlası aklanmaz", p.clean == clean and p:getBlackMoney() == 25000)
				wash:openShark(p) pick("paravan", 30)
				check("paravan: %20 kesinti ya da denetim", p:getBlackMoney() == 22000 and (p.clean == clean + 2400 or wash:isFrontClosed(p)))
				manager.getDailyTurnover, p.clean, p.m_BlackMoney = nil, clean, 25000
				wash:openShark(p)
			end
			pick("mal", 100)
			check("faturasız mal", p.items["Faturasız mal"] == 100 and p:getBlackMoney() == 15000)
			local w = Laundering.WHOLESALER
			move(p, w[1], w[2], w[3], 0)
			wash:openWholesaler(p) pick("sat")
			check("toptancı %15 keser", p.clean == 3250 + 8500 and p.items["Faturasız mal"] == 0)
			move(p, 1973.5, -1304.2, 20.8, U)
			override("getRealTime", function(t) local r = real.getRealTime(t) if not t then r.weekday, r.hour = 3, 20 end return r end)
			wash:beginNight(p)
			_G.getRealTime = real.getRealTime
			local night = next(wash.m_Nights)
			check("aklama gecesi: 50.000 sınırı", night and night.total == 50000 and p.attached == night.bag)
			for _, member in ipairs(team) do member.clean = 0 end
			for _ = 1, 3 do
				local n = night.points[night.step]
				move(p, n[1], n[2], n[3], 0)
				for _ = 1, 60 do wash:pulse() end
			end
			check("üç noktadan sonra %10 kesinti", not next(wash.m_Nights) and team[1].clean + team[2].clean + team[3].clean == 45000)
			for _, member in ipairs(team) do member.m_BlackMoney = 10000 side.m_Data[member].Daily = {} move(member, 1973.5, -1304.2, 20.8, U) end
			override("getRealTime", function(t) local r = real.getRealTime(t) if not t then r.weekday, r.hour = 6, 20 end return r end)
			wash:beginNight(p)
			_G.getRealTime = real.getRealTime
			night = next(wash.m_Nights)
			local thief = illegal(910810)
			wash:pickNight(thief, night)
			check("çantayı kapan alır", thief:getBlackMoney() == 30000 and not next(wash.m_Nights))
			wash.clean = oldClean
		end},
		{"sahte kimlik", function()
			local boxes
			override("QuestionBox", {new = function(_, target, text, yes, no) boxes = {target = target, text = text, yes = yes, no = no} end})
			local pr = FakeId.PRINTER
			local f, buyer = illegal(910901, pr[1], pr[2], pr[3], U), player(910902, pr[1], pr[2], pr[3], U)
			sql:queryExec("DELETE FROM ??_fake_ids WHERE Forger = ?", sql:getPrefix(), f:getId())
			FakeId.openPrinter(f)
			check("malzemesiz basılmaz", row("bas").kapali ~= nil)
			f.items["Boş kimlik kartı"], f.items["Özel mürekkep"] = 1, 1
			FakeId.openPrinter(f) pick("bas")
			check("kimlik basıldı", #FakeId.getStock(f) == 1 and f:getJobXP("sahteci") == 10 and FakeId.isForger(910901))
			local manager = PlayerManager:getSingleton()
			manager.getPlayerFromPartOfName = function() return buyer end
			FakeId.offer(f, "x", "3000")
			boxes.yes()
			check("nakitsiz alınmaz", FakeId.getActive(buyer) == nil)
			buyer.m_Money = 5000
			FakeId.offer(f, "x", "3000") boxes.yes()
			local active = FakeId.getActive(buyer)
			check("nakit ödendi, kimlik geçti", active and active.forgerId == 910901 and buyer.m_Money == 2000 and f.m_Money == 3000 and #FakeId.getStock(f) == 0)
			local caught = 0
			for _ = 1, 3000 do
				local row = FakeId.Active[buyer]
				if FakeId.checkRoadside(buyer) then caught = caught + 1 row.Expires = clock + 1000 FakeId.Active[buyer] = row end
			end
			check(("kontrolde yakalanma %%28 civarı (%d / 3000)"):format(caught), caught > 750 and caught < 930)
			clock = clock + 2000
			check("süresi biter", FakeId.getActive(buyer) == nil)
			manager.getPlayerFromPartOfName = nil
			_G.QuestionBox = real.QuestionBox
		end},
	}
	for _, step in ipairs(steps) do
		menu = nil
		local ok, err = pcall(step[2])
		if not ok then check(step[1] .. ": " .. tostring(err), false) end
	end
	for _, fn in ipairs(cleanup) do local ok, err = pcall(fn) if not ok then check("temizlik: " .. tostring(err), false) end end
	for name, value in pairs(real) do _G[name] = value end
	Illegal.now, Illegal.police, Illegal.hold, Illegal.minigame, ScreenManager.open, Illegal.alertPolice = oldNow, oldPolice, oldHold, oldGame, oldOpen, oldAlert
	world.m_Settings.yeralti = mode
	for p in pairs(fakes) do side.m_Data[p] = nil end
	sql:queryExec("DELETE FROM ??_illegal_players WHERE Id BETWEEN 910000 AND 911000", sql:getPrefix())
	for _, item in ipairs({"Maymuncuk", "Sprey boya", "Çalıntı eşya", "Kimyasal", "Esrar paketi", "Kristal paketi", "Faturasız mal", "Boş kimlik kartı", "Özel mürekkep"}) do
		local found = false
		for name in pairs(InventoryManager:getSingleton().m_ItemData or {}) do if name == item then found = true end end
		check("eşya kayıtlı: " .. item, found)
	end
	outputServerLog(("[TEST] bitti, %d deneme, %d hata"):format(count, failed))
	failed, count = 0, 0
end
addCommandHandler("illegaltest", function() Async.create(run)() end)
