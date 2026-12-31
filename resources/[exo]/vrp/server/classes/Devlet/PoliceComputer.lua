-- Polis bilgisayarı: devlet aracında ve karakolda açılır. Her sorgu kayda geçer.
PoliceComputer = {}
addRemoteEvents{"devletPolisBilgisayari"}

local ISTASYON = {
	{237.8, 108.9, 1003.2, 10, 0, 45}, {1530.2, -1671.7, 6.2, 0, 5, 60}, {1554, -1675, 16, 0, 0, 45},		-- Los Santos
	{163, 1904, 18.7, 0, 0, 90}, {-210, 997, 19.5, 0, 0, 40},												-- Area 51, Fort Carson
	{-1590, 715, -5.2, 0, 0, 60}, {2281, 2431, 3.3, 0, 0, 60}, {1194, -1822, 13.6, 0, 0, 60},				-- SF, LV, FBI
}

local function gorevli(player)
	return player:getFaction() and player:getFaction():isStateFaction() and player:isFactionDuty()
end

local function istasyonda(player)
	local x, y, z = getElementPosition(player)
	for _, s in ipairs(ISTASYON) do
		if player:getInterior() == s[4] and player:getDimension() == s[5] and getDistanceBetweenPoints3D(x, y, z, s[1], s[2], s[3]) <= s[6] then return true end
	end
	return false
end

function PoliceComputer.erisim(player)
	if not gorevli(player) then return false, "Önce görev başı yapmalısın." end
	local arac = player.vehicle
	if arac and instanceof(arac, FactionVehicle) and arac:isStateVehicle() then return true end
	if istasyonda(player) then return true end
	return false, "Bilgisayar yalnız görev aracında ve karakolda açılır."
end

local function kaydet(player, tur, sorgu)
	sql:queryExec("INSERT INTO ??_police_queries (OfficerId, Kind, Query, Date) VALUES (?, ?, ?, ?)", sql:getPrefix(), player:getId(), tur, utfSub(tostring(sorgu), 1, 60), getRealTime().timestamp)
end

local function tarih(t) return getOpticalTimestamp(t) end

local function denetle(player)
	local tamam, neden = PoliceComputer.erisim(player)
	if not tamam then player:sendError(neden) end
	return tamam
end

function PoliceComputer.ac(player)
	if not denetle(player) then return end
	local ist = istasyonda(player)
	DevletEkran.liste(player, {baslik = "Polis bilgisayarı", alt = StateCareer.durumYazisi(player), satirlar = {
		{id = "kisi", ad = "Kişi sorgula", alt = "Sabıka, aranma, ehliyet"},
		{id = "plaka", ad = "Plaka sorgula", alt = "Sahibi ve çalıntı kaydı"},
		{id = "aranan", ad = "Arananlar"},
		{id = "ceza", ad = "Para cezası yaz", alt = "Yanındaki kişiye"},
		{id = "iz", ad = "Parmak izi al", alt = "Yalnız karakolda", kapali = not ist and "Karakolda olmalısın" or nil},
		{id = "calinti", ad = "Çalıntı araçlar"},
		{id = "muhbir", ad = "Muhbir bilgileri", sag = tostring(#Informant.liste())},
		{id = "savci", ad = "Savcılık", alt = "Yeraltı baskını izni", sag = ("%d/%d delil"):format(RaidEvidence.get(), BASKIN.delil)},
		{id = "gorev", ad = "Görevler", alt = "Devriye ve ihbar"},
		{id = "kayit", ad = "Sorgu kayıtları", kapali = player:getFaction():getPlayerRank(player) < 4 and "Rütben yetmiyor" or nil},
	}, tuslar = {{is = "ac", e = "Aç"}}}, function(p, _, id)
		if denetle(p) then PoliceComputer[id](p) end
	end)
end

function PoliceComputer.gorev(player) DevletGorev.ac(player) end

-- Kişi -----------------------------------------------------------------------

function PoliceComputer.kisi(player)
	DevletEkran.form(player, {baslik = "Kişi sorgula", alanlar = {{id = "ad", ad = "Ad", tur = "yazi"}}, gonder = "Sorgula"}, function(p, v)
		if not denetle(p) then return end
		kaydet(p, "kisi", v.ad)
		-- Etkin sahte ad temiz görünür; gerçeği karakoldaki parmak izi verir.
		if FakeId and FakeId.getActive then
			for _, o in pairs(getElementsByType("player")) do
				local sahte = o:isLoggedIn() and FakeId.getActive(o)
				if sahte and utf8.lower(sahte.name) == utf8.lower(v.ad) then
					return PoliceComputer.kisiGoster(p, sahte.name, {{ad = "Aranma", sag = "Yok"}, {ad = "Sabıka", sag = "Temiz"}, {ad = "Ehliyet", sag = "Geçerli"}})
				end
			end
		end
		local hedef = PlayerManager:getSingleton():getPlayerFromPartOfName(v.ad, p, true)
		local id = hedef and hedef:isLoggedIn() and hedef:getId() or Account.getIdFromName(v.ad)
		if not id then return p:sendError("Bu adla kayıt yok.") end
		PoliceComputer.kisiKaydi(p, id)
	end)
end

function PoliceComputer.kisiKaydi(player, id)
	local k = sql:queryFetchSingle("SELECT WantedLevel, HasDrivingLicense, HasBikeLicense, HasTruckLicense, HasPilotsLicense FROM ??_character WHERE Id = ?", sql:getPrefix(), id)
	if not k then return player:sendError("Bu kişinin karakter kaydı yok.") end
	local o = Player.getFromId(id)
	local ehliyet = {}
	if o then
		k.WantedLevel = o:getWanteds()
		k.HasDrivingLicense, k.HasBikeLicense, k.HasTruckLicense, k.HasPilotsLicense = o.m_HasDrivingLicense, o.m_HasBikeLicense, o.m_HasTruckLicense, o.m_HasPilotsLicense
	end
	for _, e in ipairs({{"HasDrivingLicense", "B"}, {"HasBikeLicense", "A"}, {"HasTruckLicense", "C"}, {"HasPilotsLicense", "Pilot"}}) do
		if k[e[1]] and k[e[1]] ~= 0 then ehliyet[#ehliyet + 1] = e[2] end
	end
	local satirlar = {
		{ad = "Aranma", sag = k.WantedLevel > 0 and ("%d yıldız"):format(k.WantedLevel) or "Yok"},
		{ad = "Firar", sag = CriminalRecord.getFugitive(id) and "Hapisten kaçtı" or "Yok"},
		{ad = "Ehliyet", sag = #ehliyet > 0 and table.concat(ehliyet, ", ") or "Yok"},
	}
	local kayitlar = CriminalRecord.getAll(id)
	satirlar[#satirlar + 1] = {ad = "Sabıka", sag = #kayitlar > 0 and ("%d kayıt"):format(#kayitlar) or "Temiz"}
	for _, r in ipairs(kayitlar) do
		satirlar[#satirlar + 1] = {ad = r.Crimes, alt = tarih(r.Date), sag = ("%d dk"):format(r.Minutes)}
	end
	PoliceComputer.kisiGoster(player, Account.getNameFromId(id) or "?", satirlar)
end

function PoliceComputer.kisiGoster(player, ad, satirlar)
	for i, s in ipairs(satirlar) do s.id = i end
	DevletEkran.liste(player, {baslik = ad, alt = "Kişi kaydı", satirlar = satirlar, tuslar = {{is = "geri", e = "Geri", bos = true}}}, function(p) PoliceComputer.ac(p) end)
end

function PoliceComputer.aranan(player)
	local satirlar = {}
	for _, o in pairs(getElementsByType("player")) do
		if o:isLoggedIn() and o:getWanteds() > 0 then
			satirlar[#satirlar + 1] = {id = o:getId(), ad = o:getName(), sag = ("%d yıldız"):format(o:getWanteds()), alt = o.m_Firari and "Hapisten kaçtı" or nil, w = o:getWanteds()}
		end
	end
	table.sort(satirlar, function(a, b) return a.w > b.w end)
	DevletEkran.liste(player, {baslik = "Arananlar", alt = ("%d kişi"):format(#satirlar), satirlar = satirlar, tuslar = {{is = "kayit", e = "Kaydı aç"}, {is = "geri", e = "Geri", bos = true}}}, function(p, is, id)
		if is == "geri" then return PoliceComputer.ac(p) end
		if not denetle(p) then return end
		kaydet(p, "kisi", Account.getNameFromId(id) or id)
		PoliceComputer.kisiKaydi(p, id)
	end)
end

-- Yakındaki oyunculardan seçtirir
local function yakindan(player, baslik, uzaklik, fn)
	local satirlar = {}
	for _, o in pairs(getElementsByType("player")) do
		if o ~= player and o:isLoggedIn() and o:getInterior() == player:getInterior() and o:getDimension() == player:getDimension()
			and getDistanceBetweenPoints3D(o:getPosition(), player:getPosition()) <= uzaklik then
			local sahte = FakeId and FakeId.getActive and FakeId.getActive(o)
			satirlar[#satirlar + 1] = {id = o:getId(), ad = sahte and sahte.name or o:getName()}
		end
	end
	if #satirlar == 0 then return player:sendError("Yakında kimse yok.") end
	DevletEkran.liste(player, {baslik = baslik, alt = "Yakındaki kişiler", satirlar = satirlar, tuslar = {{is = "sec", e = "Seç"}}}, function(p, _, id)
		local hedef = Player.getFromId(id)
		if not denetle(p) then return end
		if not hedef or getDistanceBetweenPoints3D(hedef:getPosition(), p:getPosition()) > uzaklik + 5 then return p:sendError("Kişi uzaklaştı.") end
		fn(p, hedef)
	end)
end

-- Ceza -----------------------------------------------------------------------

function PoliceComputer.ceza(player)
	yakindan(player, "Para cezası", 12, function(p, hedef)
		DevletEkran.form(p, {baslik = "Para cezası", metin = "Kişi kabul etmezse bir yıldız alır. Cezadan prim ödenmez.",
			alanlar = {{id = "tutar", ad = "Tutar (50-5.000 $)", tur = "sayi"}, {id = "sebep", ad = "Sebep", tur = "yazi"}}, gonder = "Cezayı yaz"}, function(p2, v)
			if not denetle(p2) or not isElement(hedef) then return end
			if v.tutar < 50 or v.tutar > 5000 then return p2:sendError("Tutar 50 ile 5.000 $ arasında olmalı.") end
			if getDistanceBetweenPoints3D(hedef:getPosition(), p2:getPosition()) > 20 then return p2:sendError("Kişi uzaklaştı.") end
			if (hedef.m_SonCeza or -60000) > getTickCount() - 60000 then return p2:sendError("Bu kişiye az önce ceza yazıldı.") end
			hedef.m_SonCeza = getTickCount()
			kaydet(p2, "ceza", hedef:getName() .. " " .. v.tutar)
			local sonuclandi
			local function red()
				if sonuclandi or not isElement(hedef) then return end
				sonuclandi = true
				hedef:giveWanteds(1)
				CriminalRecord.officerWanted(hedef, 1, "Ödenmeyen ceza: " .. v.sebep)
				hedef:sendError("Cezayı ödemedin, artık aranıyorsun.")
				if isElement(p2) then p2:sendInfo("Kişi cezayı ödemedi, bir yıldız aldı.") end
			end
			QuestionBox:new(hedef, ("%s sana %d $ ceza yazdı. Sebep: %s. Ödüyor musun?"):format(p2:getName(), v.tutar, v.sebep), function()
				if sonuclandi then return end
				local kasa = BankServer.get("faction.state")
				if hedef:getBankMoney() >= v.tutar then
					hedef:transferBankMoney(kasa, v.tutar, "Para cezası", "Faction", "Ticket")
				elseif hedef:getMoney() >= v.tutar then
					hedef:transferMoney(kasa, v.tutar, "Para cezası", "Faction", "Ticket")
				else
					return red()
				end
				sonuclandi = true
				hedef:sendInfo("Cezayı ödedin.")
				if isElement(p2) then p2:sendSuccess("Ceza ödendi.") end
			end, red, false, false)
		end)
	end)
end

function PoliceComputer.iz(player)
	if not istasyonda(player) then return player:sendError("Parmak izi yalnız karakolda alınır.") end
	yakindan(player, "Parmak izi", 6, function(p, hedef)
		if not istasyonda(p) then return end
		DevletMinigame.basla(p, "parmakizi", "Parmak izi eşleştirme", function(p2, basari)
			if not isElement(hedef) then return end
			if basari < 0.6 then return p2:sendError("İz eşleşmedi, yeniden dene.") end
			kaydet(p2, "iz", hedef:getName())
			local sahte = FakeId and FakeId.getActive and FakeId.getActive(hedef)
			if sahte then
				p2:sendWarning(("Kimlik sahte. Gerçek adı: %s"):format(hedef:getName()))
				if not hedef.m_SahteYakalandi then
					hedef.m_SahteYakalandi = true
					hedef:giveWanteds(2)
					hedef:addCrimeReason("Sahte kimlik")
				end
			else
				p2:sendInfo("Kimlik gerçek.")
			end
			PoliceComputer.kisiKaydi(p2, hedef:getId())
		end)
	end)
end

-- Plaka ----------------------------------------------------------------------

function PoliceComputer.isStolen(id)
	return sql:queryFetchSingle("SELECT * FROM ??_stolen_vehicles WHERE VehicleId = ?", sql:getPrefix(), id)
end

-- reporterId: bildiren görevliyse o görevli aracı bulunca prim alamaz
function PoliceComputer.setStolen(id, calinti, sebep, reporterId)
	if calinti then
		sql:queryExec("REPLACE INTO ??_stolen_vehicles (VehicleId, Reason, ReporterId, Date) VALUES (?, ?, ?, ?)", sql:getPrefix(), id, utfSub(sebep or "Araç hırsızlığı", 1, 100), reporterId or 0, getRealTime().timestamp)
	else
		sql:queryExec("DELETE FROM ??_stolen_vehicles WHERE VehicleId = ?", sql:getPrefix(), id)
	end
end

local function plakadanBul(plaka)
	plaka = plaka:upper():gsub("%s", "")
	for _, arac in pairs(getElementsByType("vehicle")) do
		if getVehiclePlateText(arac):upper():gsub("%s", "") == plaka then return arac end
	end
end

local function sahip(arac)
	local ad = getElementData(arac, "OwnerName")
	return ad and ad ~= "" and tostring(ad) or "Bilinmiyor"
end

function PoliceComputer.plaka(player)
	DevletEkran.form(player, {baslik = "Plaka sorgula", alanlar = {{id = "plaka", ad = "Plaka", tur = "yazi"}}, gonder = "Sorgula"}, function(p, v)
		if not denetle(p) then return end
		kaydet(p, "plaka", v.plaka)
		local arac = plakadanBul(v.plaka)
		if not arac then return p:sendError("Bu plaka kayıtlı değil.") end
		local id = arac.getId and arac:getId()
		local kayit = id and PoliceComputer.isStolen(id)
		local satirlar = {
			{id = 1, ad = "Araç", sag = getVehicleName(arac)}, {id = 2, ad = "Sahibi", sag = sahip(arac)},
			{id = 3, ad = "Durum", sag = kayit and "Çalıntı" or "Temiz", alt = kayit and kayit.Reason or nil},
		}
		local tuslar = {{is = "geri", e = "Geri", bos = true}}
		if kayit then tuslar[2] = {is = "bulundu", e = "Araç bulundu", bos = true}
		elseif id and id > 0 then tuslar[2] = {is = "calinti", e = "Çalıntı bildir", bos = true} end
		DevletEkran.liste(p, {baslik = getVehiclePlateText(arac), alt = "Araç kaydı", satirlar = satirlar, tuslar = tuslar}, function(p2, is)
			if is == "geri" or not denetle(p2) then return PoliceComputer.ac(p2) end
			if not isElement(arac) then return end
			if is == "calinti" then
				PoliceComputer.setStolen(id, true, "Görevli bildirimi", p2:getId())
				p2:sendSuccess("Araç çalıntı olarak kaydedildi.")
			else
				PoliceComputer.bulundu(p2, arac, id)
			end
		end)
	end)
end

function PoliceComputer.bulundu(player, arac, id)
	local kayit = PoliceComputer.isStolen(id)
	if not kayit then return end
	if getDistanceBetweenPoints3D(player:getPosition(), arac:getPosition()) > 12 then return player:sendError("Aracın yanında olmalısın.") end
	PoliceComputer.setStolen(id, false)
	player:sendSuccess("Araç bulundu olarak kapatıldı.")
	if kayit.ReporterId == 0 then DevletKazanc.ode(player, "calinti", {hedefId = id}) end
end

function PoliceComputer.calinti(player)
	local satirlar = {}
	for _, r in ipairs(sql:queryFetch("SELECT * FROM ??_stolen_vehicles ORDER BY Date DESC LIMIT 30", sql:getPrefix()) or {}) do
		for _, arac in pairs(getElementsByType("vehicle")) do
			if arac.getId and arac:getId() == r.VehicleId then
				satirlar[#satirlar + 1] = {id = r.VehicleId, ad = ("%s, %s"):format(getVehiclePlateText(arac), getVehicleName(arac)), alt = r.Reason, sag = tarih(r.Date)}
				break
			end
		end
	end
	DevletEkran.liste(player, {baslik = "Çalıntı araçlar", alt = ("%d kayıt"):format(#satirlar), satirlar = satirlar, tuslar = {{is = "geri", e = "Geri", bos = true}}}, function(p) PoliceComputer.ac(p) end)
end

-- Muhbir ve savcı ------------------------------------------------------------

function PoliceComputer.muhbir(player)
	local satirlar = {}
	for _, t in ipairs(Informant.liste()) do
		satirlar[#satirlar + 1] = {id = t.Id, ad = Informant.TUR[t.Kind].ad, alt = t.Info, sag = tarih(t.Date)}
	end
	DevletEkran.liste(player, {baslik = "Muhbir bilgileri", alt = "Bölgeye git, orada doğrula", satirlar = satirlar,
		tuslar = {{is = "dogrula", e = "Doğrula"}, {is = "geri", e = "Geri", bos = true}}}, function(p, is, id)
		if is == "geri" then return PoliceComputer.ac(p) end
		if denetle(p) then Informant.dogrula(p, id) end
	end)
end

function PoliceComputer.savci(player)
	local delil, ekip = RaidEvidence.get(), FactionState:getSingleton():getOnlinePlayers(true, true)
	local engel = delil < BASKIN.delil and "Delil yetmiyor" or #ekip < BASKIN.devlet and "Ekip yetmiyor" or not Underworld and "Yeraltı kapalı" or nil
	DevletEkran.liste(player, {baslik = "Savcılık", alt = engel or "Savcı baskını onaylıyor", satirlar = {
		{id = "delil", ad = "Delil puanı", alt = "Yakalama, görev ve doğru muhbir bilgisi kazandırır", sag = ("%d/%d"):format(delil, BASKIN.delil)},
		{id = "ekip", ad = "Görevdeki ekip", sag = ("%d/%d"):format(#ekip, BASKIN.devlet)},
	}, tuslar = engel and {{is = "geri", e = "Geri", bos = true}} or {{is = "baskin", e = "Baskını başlat", bos = true}, {is = "geri", e = "Geri", bos = true}}}, function(p, is)
		if is == "geri" then return PoliceComputer.ac(p) end
		if not denetle(p) then return end
		local kisiler = FactionState:getSingleton():getOnlinePlayers(true, true)
		if RaidEvidence.get() < BASKIN.delil or #kisiler < BASKIN.devlet or not Underworld then return end
		if Underworld:getSingleton():openRaid(kisiler, BASKIN.sure) then
			RaidEvidence.add(-BASKIN.delil)
			FactionState:getSingleton():sendWarning("Savcı yeraltı baskınını onayladı. Kapılar 30 dakika açık.", "Baskın", false)
		else
			p:sendError("Savcı şu an onay vermiyor, bölge savaşı sürüyor.")
		end
	end)
end

function PoliceComputer.kayit(player)
	if player:getFaction():getPlayerRank(player) < 4 then return end
	local satirlar = {}
	for _, r in ipairs(sql:queryFetch("SELECT * FROM ??_police_queries ORDER BY Id DESC LIMIT 50", sql:getPrefix()) or {}) do
		satirlar[#satirlar + 1] = {id = r.Id, ad = r.Query, alt = Account.getNameFromId(r.OfficerId) or "?", sag = tarih(r.Date)}
	end
	DevletEkran.liste(player, {baslik = "Sorgu kayıtları", alt = "Son 50 sorgu", satirlar = satirlar, tuslar = {{is = "geri", e = "Geri", bos = true}}}, function(p) PoliceComputer.ac(p) end)
end

addEventHandler("devletPolisBilgisayari", root, function() if client then PoliceComputer.ac(client) end end)
addCommandHandler("gbt", function(player) if player:isLoggedIn() then PoliceComputer.ac(player) end end)
