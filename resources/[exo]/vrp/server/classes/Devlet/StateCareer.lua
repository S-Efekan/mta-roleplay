-- Polis, jandarma ve doktorluğa giriş: başvuru, yazılı sınav, uygulama, akademi, stajyerlik.
StateCareer = inherit(Singleton)
StateCareer.Map = {}

local ALANLAR = {"Track", "Stage", "ExamLock", "Lessons", "JoinedAt", "Tasks", "WeekStart", "WeekTasks", "Passive", "LeftAt", "OfficerWanteds"}
local HAFTA = 7 * 24 * 60 * 60
local function simdi() return getRealTime().timestamp end

function StateCareer:constructor()
	self.m_Ped = NPC:new(281, 2771, -2374.5, 819.24, 180)
	self.m_Ped:setInterior(5)
	self.m_Ped:setImmortal(true)
	self.m_Ped:setFrozen(true)
	self.m_Ped:setData("clickable", true, true)
	addEventHandler("onElementClicked", self.m_Ped, function(button, state, player)
		if button ~= "left" or state ~= "down" then return end
		if getDistanceBetweenPoints3D(player:getPosition(), source:getPosition()) > 6 then
			return player:sendError("Memura biraz daha yaklaş.")
		end
		StateCareer.basvuruEkrani(player)
	end)
	ElementInfo:new(self.m_Ped, "Devlet memurluğu", 1.3)

	self.m_HaftaTimer = setTimer(function()
		for _, player in pairs(getElementsByType("player")) do
			if player:isLoggedIn() then StateCareer.haftaDenetle(player:getId()) end
		end
	end, 60 * 60 * 1000, 0)
end

-- Kayıt ----------------------------------------------------------------------

function StateCareer.get(id)
	if StateCareer.Map[id] then return StateCareer.Map[id] end
	local row = sql:queryFetchSingle("SELECT * FROM ??_state_career WHERE PlayerId = ?", sql:getPrefix(), id)
		or {PlayerId = id, Track = "", Stage = "", ExamLock = 0, Lessons = 0, JoinedAt = 0, Tasks = 0, WeekStart = 0, WeekTasks = 0, Passive = 0, LeftAt = 0, OfficerWanteds = 0}
	StateCareer.Map[id] = row
	return row
end

function StateCareer.save(id)
	local row = StateCareer.get(id)
	local degerler = {}
	for i, alan in ipairs(ALANLAR) do degerler[i] = row[alan] end
	degerler[#degerler + 1] = id
	sql:queryExec(("REPLACE INTO ??_state_career (%s, PlayerId) VALUES (%s?)"):format(table.concat(ALANLAR, ", "), ("?, "):rep(#ALANLAR)),
		sql:getPrefix(), unpack(degerler))
end

function StateCareer.getLeftAt(id)
	local zaman = StateCareer.get(id).LeftAt
	return zaman > 0 and zaman or nil
end

function StateCareer.isPassive(id) return StateCareer.get(id).Passive == 1 end

local function devletBirligi(faction)
	return faction and (faction:isStateFaction() or faction:isRescueFaction())
end

function DatabasePlayer:isStateEmployee()
	return devletBirligi(self:getFaction()) and true or false
end

-- Faction:addPlayer ve removePlayer buradan geçer; admin ataması da kayda girer.
function StateCareer.onJoin(faction, id, rank)
	if not devletBirligi(faction) then return end
	local row = StateCareer.get(id)
	for anahtar, m in pairs(DEVLET_MESLEK) do
		if m.birlik == faction:getId() then row.Track = anahtar end
	end
	row.Stage = (rank or 0) == 0 and "stajyer" or "gorevli"
	row.JoinedAt, row.WeekStart = simdi(), simdi()
	row.Tasks, row.WeekTasks, row.Passive, row.Lessons = 0, 0, 0, 0
	StateCareer.save(id)
end

function StateCareer.onLeave(faction, id)
	if not devletBirligi(faction) then return end
	local row = StateCareer.get(id)
	row.Stage, row.Track, row.LeftAt, row.Passive = "", "", simdi(), 0
	StateCareer.save(id)
end

-- Görev sayacı, terfi ve haftalık denetim ------------------------------------

function StateCareer.addTask(player)
	local id = player:getId()
	StateCareer.haftaDenetle(id)
	local row = StateCareer.get(id)
	row.Tasks, row.WeekTasks = row.Tasks + 1, row.WeekTasks + 1
	if row.Passive == 1 and row.WeekTasks >= DEVLET_SART.haftalikGorev then
		row.Passive = 0
		player:sendSuccess("Yeniden aktif görevlisin, primlerin tam ödenecek.")
	end
	StateCareer.save(id)
	StateCareer.terfiDenetle(player)
end

function StateCareer.terfiDenetle(player)
	local faction = player:getFaction()
	if not devletBirligi(faction) or faction:getPlayerRank(player) ~= 0 then return end
	local row = StateCareer.get(player:getId())
	if row.JoinedAt == 0 then
		row.JoinedAt = simdi()
		return StateCareer.save(player:getId())
	end
	if simdi() - row.JoinedAt >= DEVLET_SART.stajGunu * 86400 and row.Tasks >= DEVLET_SART.stajGorevi then
		faction:setPlayerRank(player:getId(), 1)
		player:setPublicSync("FactionRank", 1)
		row.Stage = "gorevli"
		StateCareer.save(player:getId())
		faction:addLog(player, "Fraktion", "stajyerliği tamamladı")
		player:sendSuccess(("Stajyerlik bitti. Yeni rütben: %s"):format(faction:getRankName(1)))
	end
end

function StateCareer.haftaDenetle(id)
	local row = StateCareer.get(id)
	if row.Stage ~= "stajyer" and row.Stage ~= "gorevli" then return end
	if simdi() - row.WeekStart < HAFTA then return end
	row.Passive = row.WeekTasks < DEVLET_SART.haftalikGorev and 1 or 0
	row.WeekStart, row.WeekTasks = simdi(), 0
	StateCareer.save(id)
	local player = Player.getFromId(id)
	if row.Passive == 1 and player then
		player:sendWarning(("Geçen hafta %d görevin altında kaldın. Pasif görevli sayılıyorsun; primin yarıya indi, %d görevde düzelir."):format(DEVLET_SART.haftalikGorev, DEVLET_SART.haftalikGorev))
	end
end

function StateCareer.durumYazisi(player)
	local faction = player:getFaction()
	local row = StateCareer.get(player:getId())
	if faction:getPlayerRank(player) == 0 then
		local gun = math.min(DEVLET_SART.stajGunu, math.floor((simdi() - row.JoinedAt) / 86400))
		return ("Stajyerlik: %d/%d gün, %d/%d görev"):format(gun, DEVLET_SART.stajGunu, math.min(row.Tasks, DEVLET_SART.stajGorevi), DEVLET_SART.stajGorevi)
	end
	return ("Bu hafta %d görev%s"):format(row.WeekTasks, row.Passive == 1 and ", pasif görevli" or "")
end

-- Stajyer direksiyona ancak yanında ya da yakınında görevdeki bir kıdemli varken geçer.
-- Görevde hiç kıdemli yoksa kural işlemez, yoksa oyuncu azken stajyer çalışamaz.
function StateCareer.surebilirMi(player, arac)
	local faction = player:getFaction()
	if not devletBirligi(faction) or faction:getPlayerRank(player) ~= 0 then return true end
	local kidemliVar = false
	for _, p in pairs(faction:getOnlinePlayers(true, true)) do
		if p ~= player and (faction:getPlayerRank(p) or 0) > 0 then
			kidemliVar = true
			if p.vehicle == arac or getDistanceBetweenPoints3D(p:getPosition(), player:getPosition()) < 60 then return true end
		end
	end
	return not kidemliVar
end

StateCareer.StajyerSilahi = {[3] = true, [22] = true, [23] = true, [24] = true}

-- Başvuru --------------------------------------------------------------------

-- Aynı kişinin çetedeki ikinci karakteri
local function ikinciKarakterCetede(player)
	local rows = MultiAccount.getAccountsBySerial(player:getSerial())
	for _, r in pairs(rows or {}) do
		if r.PlayerId ~= player:getId() then
			local k = sql:queryFetchSingle([[SELECT c.FactionId, g.Type FROM ??_character c LEFT JOIN ??_groups g ON g.Id = c.GroupId WHERE c.Id = ?]], sql:getPrefix(), sql:getPrefix(), r.PlayerId)
			if k then
				local f = k.FactionId and k.FactionId > 0 and FactionManager:getSingleton():getFromId(k.FactionId)
				if (f and f:isEvilFaction()) or k.Type == "Gang" or tonumber(k.Type) == 1 then return true end
			end
		end
	end
	return false
end

function StateCareer.engel(player)
	if player:getFaction() then return "Zaten bir birliktesin" end
	if (player.isIllegal and player:isIllegal()) or (player:getGroup() and player:getGroup():getType() == "Gang") then return "Çete üyesi başvuramaz" end
	if player:getPlayTime() < DEVLET_SART.oyunSuresi then return ("En az %d saat oynamış olmalısın"):format(DEVLET_SART.oyunSuresi / 60) end
	if not player.m_HasDrivingLicense then return "B sınıfı ehliyet gerekli" end
	if player:getWanteds() > 0 or not CriminalRecord.isClean(player:getId()) then return "Sabıkan temiz olmalı" end
	if ikinciKarakterCetede(player) then return "Diğer karakterin bir çetede" end
	return nil
end

local function dersler(track)
	local liste = {}
	for i, d in ipairs(DEVLET_DERSLER) do
		for _, m in ipairs(d.meslek) do
			if m == track then liste[#liste + 1] = {no = i, ders = d} end
		end
	end
	return liste
end

local ASAMA = {yazili = "Yazılı sınav", surus = "Sürüş sınavı", beceri = "Beceri sınavı", akademi = "Akademi"}

function StateCareer.basvuruEkrani(player)
	if player.m_DevletSinav or player.m_DevletRota then return player:sendError("Önce sınavını bitir.") end
	local row = StateCareer.get(player:getId())
	local engel = StateCareer.engel(player)
	local satirlar = {}
	if row.Track == "" or row.Stage == "" then
		for _, anahtar in ipairs({"polis", "jandarma", "doktor"}) do
			satirlar[#satirlar + 1] = {id = anahtar, ad = DEVLET_MESLEK[anahtar].ad, kapali = engel,
				alt = anahtar == "polis" and "Los Santos ve şehirler" or anahtar == "jandarma" and "Kırsal, kara yolu, kaçakçılık" or "Hastane ve ambulans",
				metin = "Aşamalar: yazılı sınav, sürüş, beceri, akademi, 7 günlük stajyerlik."}
		end
		return DevletEkran.liste(player, {baslik = "Devlet memurluğu", alt = engel or "Bir meslek seç", satirlar = satirlar, tuslar = {{is = "sec", e = "Başvur"}}}, function(p, _, anahtar)
			if StateCareer.engel(p) then return p:sendError(StateCareer.engel(p)) end
			local r = StateCareer.get(p:getId())
			r.Track, r.Stage, r.Lessons = anahtar, "yazili", 0
			StateCareer.save(p:getId())
			StateCareer.basvuruEkrani(p)
		end)
	end

	local bekle = row.ExamLock > simdi() and ("%d saat sonra yeniden girebilirsin"):format(math.ceil((row.ExamLock - simdi()) / 3600)) or nil
	local sira = {"yazili", "surus", "beceri", "akademi"}
	local aktif = table.find(sira, row.Stage) or 5
	local track = row.Track
	local aciklama = {
		yazili = ("%d soru, geçme notu %d, soru başına %d saniye"):format(DEVLET_SART.soruSayisi, DEVLET_SART.gecmeNotu, DEVLET_SART.soruSuresi),
		surus = "Rotayı süresinde ve aracı hasarsız bitir",
		beceri = track == "doktor" and "Kalp masajı, en az 7 doğru vuruş" or "Atış, 16 hedefin en az 11'i",
		akademi = "Dersleri oku, soruyu bil",
	}
	for i, asama in ipairs(sira) do
		satirlar[#satirlar + 1] = {id = asama, ad = ASAMA[asama], alt = aciklama[asama], sag = i < aktif and "Tamam" or nil,
			kapali = i < aktif and "Tamamlandı" or i > aktif and "Sırası gelmedi" or engel or bekle}
	end
	DevletEkran.liste(player, {baslik = DEVLET_MESLEK[track].ad .. " başvurusu", alt = engel or bekle or ASAMA[row.Stage], satirlar = satirlar,
		tuslar = {{is = "basla", e = "Başla"}, {is = "vazgec", e = "Başvuruyu sil", bos = true}}}, function(p, is, asama)
		local r = StateCareer.get(p:getId())
		if p:getFaction() then return end
		if is == "vazgec" then
			r.Track, r.Stage, r.Lessons = "", "", 0		-- ExamLock kalır, bekleme atlanamaz
			StateCareer.save(p:getId())
			return StateCareer.basvuruEkrani(p)
		end
		local e = StateCareer.engel(p)
		if e then return p:sendError(e) end
		if r.Stage ~= asama or r.ExamLock > simdi() then return end
		if asama == "yazili" then StateCareer.yaziliBasla(p)
		elseif asama == "surus" then StateCareer.surusBasla(p)
		elseif asama == "beceri" then StateCareer.beceriBasla(p)
		else StateCareer.akademiEkrani(p) end
	end)
end

local function asamaGec(player, asama)
	local row = StateCareer.get(player:getId())
	row.Stage, row.ExamLock = asama, 0
	StateCareer.save(player:getId())
end

-- Yazılı ---------------------------------------------------------------------

local function karisik(n)
	local t = {}
	for i = 1, n do t[i] = i end
	for i = n, 2, -1 do
		local j = math.random(i)
		t[i], t[j] = t[j], t[i]
	end
	return t
end

function StateCareer.yaziliBasla(player)
	local row = StateCareer.get(player:getId())
	-- Yarıda bırakmak kalmak sayılır; kilit baştan yazılır, geçince silinir.
	row.ExamLock = simdi() + DEVLET_SART.sinavBekleme
	StateCareer.save(player:getId())
	local havuz = DEVLET_SORULAR[DEVLET_MESLEK[row.Track].soru]
	local sira = karisik(#havuz)
	player.m_DevletSinav = {havuz = havuz, sira = sira, no = 0, dogru = 0}
	StateCareer.soruSor(player)
end

function StateCareer.soruSor(player)
	local s = player.m_DevletSinav
	if not s then return end
	if isTimer(s.zaman) then killTimer(s.zaman) end
	s.no = s.no + 1
	if s.no > DEVLET_SART.soruSayisi then return StateCareer.yaziliBitir(player) end
	local soru = s.havuz[s.sira[s.no]]
	local satirlar = {}
	for i, sik in ipairs(karisik(4)) do
		satirlar[i] = {id = "s" .. i, ad = soru[sik + 1]}
		if sik == 1 then s.cevap = "s" .. i end
	end
	s.zaman = setTimer(function()
		if isElement(player) then StateCareer.soruSor(player) end
	end, (DEVLET_SART.soruSuresi + 2) * 1000, 1)
	DevletEkran.liste(player, {baslik = ("Soru %d/%d"):format(s.no, DEVLET_SART.soruSayisi), alt = soru[1], sure = DEVLET_SART.soruSuresi,
		satirlar = satirlar, tuslar = {{is = "cevap", e = "Cevapla"}}}, function(p, _, id)
		local sinav = p.m_DevletSinav
		if not sinav then return end
		if id == sinav.cevap then sinav.dogru = sinav.dogru + 1 end
		StateCareer.soruSor(p)
	end, function(p) StateCareer.sinavIptal(p, "Sınavı yarıda bıraktın. 24 saat sonra yeniden girebilirsin.") end)
end

function StateCareer.sinavIptal(player, mesaj)
	local s = player.m_DevletSinav
	if not s then return end
	if isTimer(s.zaman) then killTimer(s.zaman) end
	player.m_DevletSinav = nil
	if mesaj then player:sendError(mesaj) end
end

function StateCareer.yaziliBitir(player)
	local s = player.m_DevletSinav
	player.m_DevletSinav = nil
	DevletEkran.kapat(player)
	local not_ = math.floor(s.dogru * 100 / DEVLET_SART.soruSayisi)
	if not_ >= DEVLET_SART.gecmeNotu then
		asamaGec(player, "surus")
		player:sendSuccess(("Notun %d. Yazılı sınavı geçtin, sırada sürüş var."):format(not_))
	else
		player:sendError(("Notun %d, geçme notu %d. 24 saat sonra yeniden girebilirsin."):format(not_, DEVLET_SART.gecmeNotu))
	end
end

-- Sürüş ----------------------------------------------------------------------

local SURUS = {
	polis = {model = 596, bas = {1761.76, -1687.31, 13.3, 180}, sure = 8 * 60, noktalar = {
		{1807.23, -1711.17, 13.37}, {1651.56, -1729.75, 13.38}, {1327.79, -1730.02, 13.04}, {1310.11, -1575.86, 13.04}, {1349.55, -1399.87, 12.97},
		{1106.99, -1392.60, 13.12}, {1060.16, -1276.25, 13.40}, {1060.41, -1161.71, 23.36}, {1323.85, -1148.96, 23.3}, {1451.98, -1285.99, 13.04},
		{1700.87, -1305.06, 13.10}, {1712.74, -1427.98, 13.04}, {1468.86, -1438.64, 13.04}, {1427.40, -1577.95, 13.02}, {1527.44, -1718.88, 13.04}, {1802.97, -1734.55, 13.39}}},
	doktor = {model = 416, bas = {1178.72, -1339.06, 14.2, 270}, sure = 8 * 60, noktalar = {
		{1106.99, -1392.60, 13.12}, {804.73, -1393.98, 13.14}, {650.62, -1397.89, 13.04}, {625.97, -1534.58, 14.72}, {796.70, -1676.98, 13.01},
		{1019.96, -1574.58, 13.04}, {1048.16, -1516.02, 13.04}, {1065.41, -1419.91, 13.08}, {1060.16, -1276.25, 13.40}, {1178.5, -1339, 14}}},
	-- Kırsal rota: Fort Carson çevresi benzinlikleri
	jandarma = {model = 599, bas = {-210.24, 1003.5, 19.6, 90}, sure = 12 * 60, noktalar = {
		{51.42, 1222.16, 18.91}, {172.73, 1176.68, 14.77}, {639.08, 1683.37, 7.18}, {663.09, 1716.32, 7}, {51.42, 1222.16, 18.91}, {-180.73, 1034.90, 19.5}}},
}

function StateCareer.surusBasla(player)
	local track = StateCareer.get(player:getId()).Track
	local s = SURUS[track]
	if player.vehicle then removePedFromVehicle(player) end
	local arac = TemporaryVehicle.create(s.model, s.bas[1], s.bas[2], s.bas[3], s.bas[4])
	player:setInterior(0)
	player:setDimension(0)
	player:setPosition(Vector3(s.bas[1], s.bas[2] + 3, s.bas[3] + 0.5))
	addEventHandler("onVehicleStartEnter", arac, function(kim) if kim ~= player then cancelEvent() end end)
	addEventHandler("onVehicleExplode", arac, function() if player.m_DevletRota and player.m_DevletRota.arac == source then DevletRota.bitir(player, false, "Araç kullanılamaz hâlde.") end end)
	player:sendInfo("Önündeki araca bin. Motor X, farlar L.")
	nextframe(function()
		if not isElement(player) or not isElement(arac) then return end
		DevletRota.basla(player, {noktalar = s.noktalar, yaricap = track == "jandarma" and 14 or 7, arac = arac, sure = s.sure, baslik = "Sürüş sınavı",
			bitti = function(p, tamam, sebep)
				local saglik = isElement(arac) and getElementHealth(arac) or 0
				if isElement(arac) then
					if isElement(p) and p.vehicle == arac then removePedFromVehicle(p) end
					arac:destroy()
				end
				if not isElement(p) then return end
				if tamam and saglik >= 700 then
					asamaGec(p, "beceri")
					p:sendSuccess("Sürüş sınavını geçtin. Belediyedeki memura dön, sırada beceri sınavı var.")
				else
					p:sendError(("Sürüş sınavından kaldın: %s Hemen yeniden girebilirsin."):format(tamam and "araç fazla hasar aldı." or sebep or ""))
				end
			end})
	end)
end

-- Beceri ---------------------------------------------------------------------

function StateCareer.beceriBasla(player)
	local doktor = StateCareer.get(player:getId()).Track == "doktor"
	DevletMinigame.basla(player, doktor and "ritim" or "atis", doktor and "Kalp masajı" or "Atış poligonu", function(p, basari)
		if StateCareer.get(p:getId()).Stage ~= "beceri" then return end
		if basari >= 0.68 then
			asamaGec(p, "akademi")
			p:sendSuccess("Beceri sınavını geçtin. Akademi dersleri açıldı.")
		else
			p:sendError("Bu kez olmadı. Hemen yeniden deneyebilirsin.")
		end
		StateCareer.basvuruEkrani(p)
	end)
end

-- Akademi --------------------------------------------------------------------

local function bitDolu(maske, no) return math.floor(maske / 2 ^ no) % 2 == 1 end

function StateCareer.akademiEkrani(player)
	local row = StateCareer.get(player:getId())
	local satirlar, kalan = {}, 0
	for _, d in ipairs(dersler(row.Track)) do
		local tamam = bitDolu(row.Lessons, d.no)
		if not tamam then kalan = kalan + 1 end
		satirlar[#satirlar + 1] = {id = d.no, ad = d.ders.ad, kapali = tamam and "Tamamlandı" or nil, sag = tamam and "Tamam" or nil}
	end
	if kalan == 0 then return StateCareer.goreveBasla(player) end
	DevletEkran.liste(player, {baslik = "Akademi", alt = ("%d ders kaldı"):format(kalan), satirlar = satirlar, tuslar = {{is = "oku", e = "Dersi aç"}}}, function(p, _, no)
		StateCareer.dersAc(p, no)
	end)
end

function StateCareer.dersAc(player, no)
	local ders = DEVLET_DERSLER[no]
	local acildi = getTickCount()
	DevletEkran.onay(player, {baslik = ders.ad, metin = ders.metin, evet = "Okudum, soruya geç"}, function(p)
		if getTickCount() - acildi < 8000 then
			p:sendInfo("Metni sonuna kadar oku.")
			return StateCareer.dersAc(p, no)
		end
		local satirlar, cevap = {}, nil
		for i, sik in ipairs(karisik(4)) do
			satirlar[i] = {id = "s" .. i, ad = ders.soru[sik + 1]}
			if sik == 1 then cevap = "s" .. i end
		end
		DevletEkran.liste(p, {baslik = ders.ad, alt = ders.soru[1], satirlar = satirlar, tuslar = {{is = "cevap", e = "Cevapla"}}}, function(p2, _, id)
			local row = StateCareer.get(p2:getId())
			if row.Stage ~= "akademi" then return end
			if id == cevap then
				if not bitDolu(row.Lessons, no) then
					row.Lessons = row.Lessons + 2 ^ no
					StateCareer.save(p2:getId())
				end
				StateCareer.akademiEkrani(p2)
			else
				p2:sendError("Yanlış. Dersi bir daha oku.")
				StateCareer.dersAc(p2, no)
			end
		end)
	end)
end

function StateCareer.goreveBasla(player)
	local engel = StateCareer.engel(player)
	if engel then return player:sendError(engel) end
	local track = StateCareer.get(player:getId()).Track
	local meslek = DEVLET_MESLEK[track]
	local faction = FactionManager:getSingleton():getFromId(meslek.birlik)
	faction:addPlayer(player:getId(), 0)
	faction:addLog(player, "Fraktion", "sınavla birliğe katıldı")
	HistoryPlayer:getSingleton():addJoinEntry(player:getId(), player:getId(), faction:getId(), "faction")
	FactionManager:getSingleton():sendInfosToClient(player)
	player:sendSuccess(("Tebrikler, artık %ssın. Göreve merkezdeki işaretten başla, işler için /gorev yaz."):format(meslek.stajyer:lower()))
end

-- Oyuncu çıkınca
function StateCareer.temizle(player)
	StateCareer.sinavIptal(player)
	if player.m_DevletRota then DevletRota.bitir(player, false, "") end
	DevletMinigame.iptal(player)
	if player.getId and player:getId() then StateCareer.Map[player:getId()] = nil end
end
