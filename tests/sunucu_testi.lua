-- Gerçek MTA sunucusunda çalışan denemeler. Boş bir TEST veritabanıyla kullan.
-- vrp/meta.xml sonuna geçici olarak <script src="sunucu_testi.lua" type="server"/> ekle,
-- dosyayı vrp klasörüne kopyala, sunucu penceresine "rptest" yaz.
-- Oyuncular taklittir; veritabanı, bcrypt ve çete/hesap kodu gerçektir.

local function check(name, ok)
	outputServerLog((ok and "[TEST] ok   " or "[TEST] HATA ") .. name)
end

local function run()
	local real = {isElement = isElement, getElementsByType = getElementsByType,
		loginSuccess = Account.loginSuccess, create = Group.create, distance = getDistanceBetweenPoints3D,
		questionBox = QuestionBox, setTimer = setTimer}
	local fakes, boxes = {}, {}
	isElement = function(e) if fakes[e] ~= nil then return fakes[e] end return real.isElement(e) end

	local function fake(name, x, hours, money)
		local p = {name = name, x = x, hours = hours, money = money, events = {}, serial = "SERI-" .. name}
		function p:getAccount() return self.account end
		function p:getGroup() return self.group end
		function p:getFaction() return self.faction end
		function p:getPlayTime() return self.hours * 60 end
		function p:getMoney() return self.money end
		function p:getName() return self.name end
		function p:getSerial() return self.serial end
		function p:getIP() return "127.0.0.1" end
		function p:getInterior() return 0 end
		function p:getDimension() return 0 end
		function p:getPosition() return self.x end
		function p:getLocale() return "de" end
		function p:triggerEvent(...) self.last = {...} end
		function p:sendError(t) self.message = t end
		p.sendInfo, p.sendSuccess = p.sendError, p.sendError
		function p:giveAchievement() end
		function p:loadCharacter() end
		function p:isIllegal() return not self.legal end
		IllegalSide:getSingleton().m_Data[p] = {Since = 1, Crimes = 3, LeftGang = 0}
		function p:transferMoney(_, amount) self.money = self.money - amount return true end
		fakes[p] = true
		return p
	end

	-- hesap: gerçek bcrypt ve veritabanı
	local logins = 0
	Account.loginSuccess = function() logins = logins + 1 end
	local user = "test_" .. getTickCount()
	local p = fake("kayit", 0, 0, 0)
	Async.create(Account.register)(p, user, "gizli-sifre", user .. "@ornek.com")
	real.setTimer(function()
		local row = sql:queryFetchSingle("SELECT Password FROM ??_account WHERE Name = ?", sql:getPrefix(), user)
		check("kayıt oldu, şifre bcrypt", logins == 1 and row and row.Password:sub(1, 4) == "$2y$")
		Async.create(Account.login)(p, user, "yanlis")
	end, 1500, 1)
	real.setTimer(function()
		check("yanlış şifre reddedildi", logins == 1 and p.last[1] == "loginfailed")
		Async.create(Account.login)(p, user, "gizli-sifre")
	end, 3000, 1)
	real.setTimer(function()
		check("doğru şifre kabul edildi", logins == 2)
		for i = 1, 5 do real.setTimer(function() Async.create(Account.login)(p, user, "yanlis") end, i * 400, 1) end
	end, 4500, 1)
	real.setTimer(function()
		Async.create(Account.login)(p, user, "gizli-sifre")
		check("5 hatadan sonra kilitlendi", logins == 2 and p.last[2]:find("Çok fazla") ~= nil)
	end, 8000, 1)

	-- çete kuruluşu
	real.setTimer(function()
		getDistanceBetweenPoints3D = function(a, b) return math.abs(a - b) end
		QuestionBox = {new = function(_, target, _, yes, no) boxes[target] = {yes = yes, no = no} end}
		local created = {}
		Group.create = function(name) local g = {members = {}} function g:addPlayer(q, r) self.members[q] = r q.group = self end
			function g:addLog() end function g:getId() return -1 end created[#created + 1] = g return g end
		local manager = GroupManager:getSingleton()
		local realInfo = manager.sendInfosToClient
		manager.sendInfosToClient = function() end

		local list = {}
		for i = 1, 5 do list[i] = fake("K" .. i, i, 20, 40000) list[i].account = {} end
		getElementsByType = function(t) return t == "player" and list or real.getElementsByType(t) end
		local leader = list[1]

		list[5].legal = true
		check("legal oyuncu kurucu olamaz", GangFounding.getProblem(list[5]) == "illegal tarafta değil")
		list[5].legal = nil
		IllegalSide:getSingleton().m_Data[list[5]].Crimes = 2
		check("3 suç işi gerekir", GangFounding.getProblem(list[5]) ~= nil)
		IllegalSide:getSingleton().m_Data[list[5]].Crimes = 3
		list[5].hours = 3
		GangFounding.start(leader, "Gece Kurtlari")
		check("şartsız kurucuyla başlamaz", leader.message:find("1 kişi daha") ~= nil and next(boxes) == nil)
		list[5].hours = 20 list[5].x = 500
		GangFounding.start(leader, "Gece Kurtlari")
		check("uzaktaki kurucu sayılmaz", leader.message:find("1 kişi daha") ~= nil)
		list[5].x = 5
		GangFounding.start(leader, "Gece Kurtlari")
		check("4 kişiye onay soruldu", boxes[list[2]] and boxes[list[3]] and boxes[list[4]] and boxes[list[5]] and true)
		for i = 2, 4 do boxes[list[i]].yes() end
		check("tam onaysız kurulmaz, para alınmaz", #created == 0 and leader.money == 40000)
		boxes[list[5]].no()
		check("ret isteği iptal eder", #created == 0 and GangFounding.Requests[leader] == nil)
		GangFounding.start(leader, "Gece Kurtlari")
		list[3].money = 10
		for i = 2, 5 do boxes[list[i]].yes() end
		check("parası biten kurucuyla kurulmaz", #created == 0 and leader.money == 40000)
		list[3].money = 40000
		GangFounding.start(leader, "Gece Kurtlari")
		for i = 2, 5 do boxes[list[i]].yes() end
		local paid = 0
		for i = 1, 5 do paid = paid + 40000 - list[i].money end
		check("çete kuruldu, toplam 150.000$ alındı", #created == 1 and paid == 150000)
		check("kuran kişi lider", created[1] and created[1].members[leader] == GroupRank.Leader and created[1].members[list[2]] == GroupRank.Normal)
		GroupManager.ActiveMap[-1] = nil

		manager.sendInfosToClient = realInfo
		QuestionBox, Group.create, Account.loginSuccess = real.questionBox, real.create, real.loginSuccess
		getDistanceBetweenPoints3D, getElementsByType, isElement = real.distance, real.getElementsByType, real.isElement
		-- giriş sinematiği: karakter başına bir kez açılır
		local once = client
		client = fake("tanitim", 0, 0, 0)
		function client:getId() return 999999 end
		sql:queryExec("DELETE FROM ??_character WHERE Id = 999999", sql:getPrefix())
		sql:queryExec("INSERT INTO ??_character (Id) VALUES (999999)", sql:getPrefix())
		local sinematik = GirisSinematigi:getSingleton()
		sinematik:sor()
		check("yeni karakter tanıtımı izlememiş", client.last[1] == "giris:durum" and client.last[2] == false)
		sinematik:bitti()
		sinematik:sor()
		check("izleyince bir daha açılmaz", client.last[2] == true)
		sql:queryExec("DELETE FROM ??_character WHERE Id = 999999", sql:getPrefix())
		client = once
		for q in pairs(fakes) do IllegalSide:getSingleton().m_Data[q] = nil end
		outputServerLog("[TEST] bitti")
	end, 9000, 1)
end
addCommandHandler("rptest", run)
