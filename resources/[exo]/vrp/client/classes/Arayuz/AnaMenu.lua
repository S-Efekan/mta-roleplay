-- F1 ana menüsü: genel durum, araçlar, mülkler, meslek, üyelikler, yardım ve ayarlar.
-- Başka sistemler kendi sayfasını ekler:
--   AnaMenu.sayfaEkle({ad = "yeralti", baslik = "Yeraltı", sira = 30,
--     veri = function(ver) ver({satirlar = {...}, bos = "..."}) end,      satır biçimi arayuz/TASARIM.md içinde
--     eylem = function(is, veri) end,                                     veri: {id, sira, sekme, miktar}
--     gorunur = function() return true end})                              isteğe bağlı; false dönerse sekme görünmez
-- Ekranı arayuz resource'u çizer. Araç ve mülk bilgisi sunucudan gelir (server/classes/Arayuz/AnaMenuVeri.lua).
AnaMenu = {m_Sayfalar = {}, m_Acik = false}
addRemoteEvents{"anamenu:cevap"}

function AnaMenu.sayfaEkle(sayfa)
	for i, eski in ipairs(AnaMenu.m_Sayfalar) do
		if eski.ad == sayfa.ad then table.remove(AnaMenu.m_Sayfalar, i) break end
	end
	sayfa.sira = sayfa.sira or 50
	table.insert(AnaMenu.m_Sayfalar, sayfa)
	table.sort(AnaMenu.m_Sayfalar, function(a, b)
		if a.sira ~= b.sira then return a.sira < b.sira end
		return a.ad < b.ad
	end)
end

local function sayfaBul(ad)
	for _, sayfa in ipairs(AnaMenu.m_Sayfalar) do
		if sayfa.ad == ad then return sayfa end
	end
end

-- ---- Sunucudaki bilgi: aynı anda isteyen sayfalar tek cevabı paylaşır ----
local bekleyen, sonVeri, sonZaman = {}, nil, 0
local function sunucudan(fn, taze)
	if sonVeri and not taze and getTickCount() - sonZaman < 1500 then return fn(sonVeri) end
	bekleyen[#bekleyen + 1] = fn
	if #bekleyen == 1 then triggerServerEvent("anamenu:sor", localPlayer) end
end
addEventHandler("anamenu:cevap", root, function(veri)
	sonVeri, sonZaman = veri, getTickCount()
	local isteyenler = bekleyen
	bekleyen = {}
	for _, fn in ipairs(isteyenler) do fn(veri) end
	if AnaMenu.m_Acik then
		Arayuz.guncelle("menu", {banka = veri.banka})
		if #isteyenler == 0 then AnaMenu.tazele() end -- sunucu kendiliğinden yolladı: bir iş bitti
	end
end)

-- ---- Açma ve kapama ----
local function unvan()
	local birim = localPlayer:getFaction() or localPlayer:getCompany()
	if birim then return _(birim:getName()) end
	local is = localPlayer:getJob()
	if is then return _(is:getName()) end
	return localPlayer:getGroupId() ~= 0 and localPlayer:getGroupName() or "Sivil"
end

function AnaMenu.ac(sayfa)
	if not Arayuz.bosMu() then return end
	local sayfalar = {}
	for _, s in ipairs(AnaMenu.m_Sayfalar) do
		if not s.gorunur or s.gorunur() then sayfalar[#sayfalar + 1] = {ad = s.ad, baslik = s.baslik, tur = s.tur} end
	end
	AnaMenu.m_Acik, AnaMenu.m_Sayfa = true, sayfa or "genel"
	Arayuz.ac("menu", {
		ad = Karakter.adi(localPlayer), yuz = getElementModel(localPlayer), unvan = unvan(),
		nakit = localPlayer:getMoney(), banka = sonVeri and sonVeri.banka or 0, kara = localPlayer:getPrivateSync("BlackMoney") or 0,
		sayfa = AnaMenu.m_Sayfa, sayfalar = sayfalar, secenekler = AnaMenu.secenekler()
	}, AnaMenu.dinle)
	sunucudan(function() end, true)
end

function AnaMenu.toggle()
	if AnaMenu.m_Acik then Arayuz.kapat("menu") else AnaMenu.ac() end
end

function AnaMenu.tazele(ad)
	if not AnaMenu.m_Acik then return end
	local sayfa = sayfaBul(ad or AnaMenu.m_Sayfa)
	if not sayfa or not sayfa.veri then return end
	sayfa.veri(function(veri)
		-- Hiçbir satırın işi yoksa ama sayfa iş bekliyorsa Enter satırı açar
		if sayfa.eylem and veri.satirlar and not veri.tuslar then
			local isli = false
			for _, satir in ipairs(veri.satirlar) do
				if type(satir[1]) == "table" or satir.eylemler or satir.ayrinti and satir.ayrinti.eylemler then isli = true break end
			end
			if not isli then veri.tuslar = {{k = "Enter", e = "Aç", is = "ac"}} end
		end
		if AnaMenu.m_Acik then Arayuz.guncelle("menu", {sayfa = sayfa.ad, veri = veri}) end
	end)
end

function AnaMenu.dinle(eylem, veri)
	if eylem == "kapandi" then
		AnaMenu.m_Acik = false
	elseif eylem == "sayfa" then
		AnaMenu.m_Sayfa = veri.sayfa
		if veri.sayfa == "tuslar" then Arayuz.guncelle("menu", {sayfa = "tuslar", veri = {tuslar = AnaMenu.tuslar()}}) end
		AnaMenu.tazele(veri.sayfa)
	elseif eylem == "ayar" then
		core:set("Arayuz", "ayarlar", toJSON(veri, true))
		AnaMenu.olcek(veri)
	elseif eylem == "eylem" then
		if veri.sayfa == "ayarlar" then return AnaMenu.ayar(veri.is, veri.deger) end
		if veri.is == "secildi" or veri.is == "sekme" then return end
		local sayfa = sayfaBul(veri.sayfa)
		if sayfa and sayfa.eylem then sayfa.eylem(veri.is, veri) end
	end
end

-- eXo'nun kendi pencerelerinden birini açar; önce menü kapanır
local function pencere(fn)
	Arayuz.kapat("menu")
	setTimer(fn, 200, 1)
end
AnaMenu.pencere = pencere

local function para(n) return convertNumber(math.floor(n or 0)) .. " $" end
local function sure(dakika)
	local saat = math.floor(dakika / 60)
	return saat > 0 and ("%d saat %d dakika"):format(saat, dakika % 60) or ("%d dakika"):format(dakika)
end
local function haritada(x, y, ad)
	GPS:getSingleton():startNavigationTo(Vector3(x, y, getGroundPosition(x, y, 100) or 0))
	Arayuz.kapat("menu")
	Arayuz.bildirim(ad .. " haritada işaretlendi.", "bilgi")
end

-- ---- Genel ----
local YER_ADI = {
	[VehiclePositionType.Garage] = "Garajında", [VehiclePositionType.Mechanic] = "Otoparkta, çekilmiş",
	[VehiclePositionType.Hangar] = "Hangarda", [VehiclePositionType.Harbor] = "Limanda", [VehiclePositionType.Unregistered] = "Kaydı kapalı"
}
local function aracYeri(arac)
	if YER_ADI[arac.yer] then return YER_ADI[arac.yer] end
	if not isElement(arac.eleman) then return "Yeri bilinmiyor" end
	local x, y, z = getElementPosition(arac.eleman)
	if getPedOccupiedVehicle(localPlayer) == arac.eleman then return "İçindesin" end
	return ("%s, %d m"):format(getZoneName(x, y, z), getDistanceBetweenPoints2D(x, y, localPlayer.position.x, localPlayer.position.y))
end

local function meslekXP()
	return fromJSON(localPlayer:getPrivateSync("JobXP") or "") or {}
end
-- Seviye içindeki ilerleme: seviye, oran, yazı
local function ilerleme(xp)
	local seviye = getJobLevelFromXP(xp)
	if seviye >= JOB_XP_MAX_LEVEL then return seviye, 1, "En üst seviye" end
	local alt, ust = getJobXPForLevel(seviye), getJobXPForLevel(seviye + 1)
	return seviye, (xp - alt) / (ust - alt), ("%d / %d XP"):format(xp - alt, ust - alt)
end

AnaMenu.sayfaEkle({ad = "genel", baslik = "Genel", tur = "genel", sira = 1, veri = function(ver)
	sunucudan(function(v)
		local veri = {degerler = {}, hatirlat = {}, isaretler = {}}
		local function deger(ad, d, renk) veri.degerler[#veri.degerler + 1] = {ad, d, renk or ""} end
		local function not_(ad, d, renk) veri.hatirlat[#veri.hatirlat + 1] = {ad, d, renk or "sari"} end

		local enAd, enXP
		for id, xp in pairs(meslekXP()) do
			if JOBS[id] and xp > (enXP or 0) then enAd, enXP = JOBS[id].name, xp end
		end
		if enAd then
			local seviye, oran, yazi = ilerleme(enXP)
			veri.xp = {ad = ("%s, seviye %d"):format(enAd, seviye), oran = oran, yazi = yazi}
		end

		local is, birim = localPlayer:getJob(), localPlayer:getFaction() or localPlayer:getCompany()
		if birim then deger("Teşkilat", _(birim:getName())) end
		deger("İş", is and _(is:getName()) or "Şu an çalışmıyorsun")
		if localPlayer:getGroupId() ~= 0 then deger(localPlayer:getGroupType() == "Gang" and "Çete" or "Şirket", localPlayer:getGroupName()) end
		local yildiz = localPlayer:getWanteds()
		deger("Aranma", yildiz > 0 and yildiz .. " yıldız" or "Aranmıyorsun", yildiz > 0 and "kirmizi" or "")
		deger("Araç", ("%d / %d"):format(v.aracSayisi, v.aracSiniri))
		deger("Oynadığın süre", sure(localPlayer:getPlayTime()))

		for _, arac in ipairs(v.araclar) do
			if arac.yer == VehiclePositionType.Mechanic then not_(arac.ad, "Çekilmiş, otoparktan al", "kirmizi")
			elseif arac.can < 40 then not_(arac.ad, "Tamir istiyor", "kirmizi")
			elseif arac.yakit < 15 then not_(arac.ad, ("Yakıtı az, %%%d"):format(arac.yakit)) end
			if #veri.hatirlat >= 4 then break end
		end
		if localPlayer:getPoints() and localPlayer:getPoints() >= calculatePointsToNextLevel(localPlayer:getVehicleLevel()) and localPlayer:getVehicleLevel() < MAX_VEHICLE_LEVEL then
			not_("Seviye puanın birikti", "Meslek sayfasından harca", "yesil")
		end

		local x, y = getElementPosition(localPlayer)
		if getElementInterior(localPlayer) == 0 then veri.isaretler[1] = {x = x, y = y, tur = "ben"} end
		for _, arac in ipairs(v.araclar) do
			if arac.yer == VehiclePositionType.World and isElement(arac.eleman) then
				local ax, ay = getElementPosition(arac.eleman)
				table.insert(veri.isaretler, {x = ax, y = ay, tur = "arac", ad = arac.ad})
			end
		end
		for _, mulk in ipairs(v.mulkler) do table.insert(veri.isaretler, {x = mulk.x, y = mulk.y, tur = "ev", ad = mulk.kisa}) end
		ver(veri)
	end)
end})

-- ---- Araçlar ----
AnaMenu.sayfaEkle({ad = "araclar", baslik = "Araçlar", sira = 5, veri = function(ver)
	sunucudan(function(v)
		local satirlar = {}
		for _, arac in ipairs(v.araclar) do
			local dunyada = arac.yer == VehiclePositionType.World
			local eylemler = {}
			if dunyada then eylemler[1] = {k = "Enter", e = "Yerini göster", is = "goster"} end
			if arac.benim and (dunyada or arac.yer == VehiclePositionType.Garage) then
				if dunyada and v.garaj > 0 then table.insert(eylemler, {k = "g", e = "Garaja çek", is = "garaj", tut = 600}) end
				if dunyada then table.insert(eylemler, {k = "p", e = "Park yerine çek, 100 $", is = "park", tut = 600}) end
			end
			table.insert(satirlar, {id = arac.id, ad = arac.ad, alt = aracYeri(arac), sag = arac.can < 40 and "Hasarlı" or arac.benim and (arac.kilitli and "Kilitli" or "Açık") or "Anahtarı sende",
				renk = arac.can < 40 and "kirmizi" or "",
				ayrinti = {
					metin = arac.sahip and ("Sahibi: " .. arac.sahip) or nil,
					degerler = {{"Plaka", arac.plaka}, {"Yeri", aracYeri(arac)}, {"Kilometre", convertNumber(math.floor(arac.km / 1000)) .. " km"}, {"Vergi", para(isElement(arac.eleman) and arac.eleman:getTax() or 0)}},
					cubuklar = {
						{"Kaporta", arac.can / 100, ("%%%d"):format(arac.can), arac.can < 40 and "kirmizi" or "yesil"},
						{"Yakıt", arac.yakit / 100, ("%%%d"):format(arac.yakit), arac.yakit < 15 and "kirmizi" or "sari"}
					},
					eylemler = eylemler
				}})
		end
		if #satirlar > 0 then table.insert(satirlar, {grup = ("%d / %d araç"):format(v.aracSayisi, v.aracSiniri)}) end
		table.insert(satirlar, {id = "anahtar", ad = "Anahtarlar", alt = "Araçlarının anahtarı kimlerde", eylemler = {{k = "Enter", e = "Aç", is = "anahtar"}}})
		if localPlayer:getGroupId() ~= 0 then table.insert(satirlar, {id = "kiralik", ad = "Kiradaki araçlar", alt = localPlayer:getGroupName(), eylemler = {{k = "Enter", e = "Aç", is = "kiralik"}}}) end
		ver({satirlar = satirlar})
	end)
end, eylem = function(is, veri)
	if is == "anahtar" then return pencere(function() VehicleKeyListGUI:new() end) end
	if is == "kiralik" then return pencere(function() triggerServerEvent("groupShowRentedVehicles", localPlayer) end) end
	for _, arac in ipairs(sonVeri and sonVeri.araclar or {}) do
		if arac.id == veri.id and isElement(arac.eleman) then
			if is == "goster" then
				local x, y = getElementPosition(arac.eleman)
				haritada(x, y, arac.ad)
			elseif is == "garaj" then
				triggerServerEvent("vehicleRespawn", arac.eleman, true)
				setTimer(function() sunucudan(function() AnaMenu.tazele("araclar") end, true) end, 600, 1)
			elseif is == "park" then
				triggerServerEvent("vehicleRespawnWorld", arac.eleman)
				setTimer(function() sunucudan(function() AnaMenu.tazele("araclar") end, true) end, 600, 1)
			end
			return
		end
	end
end})

-- ---- Mülkler ----
local MULK_TURU = {ev = "Evin", kira = "Kiradasın", grup = "Şirket mülkü", dukkan = "Dükkân"}
AnaMenu.sayfaEkle({ad = "mulkler", baslik = "Mülkler", sira = 10, veri = function(ver)
	sunucudan(function(v)
		local satirlar = {}
		for _, m in ipairs(v.mulkler) do
			local d = {{"Yeri", getZoneName(m.x, m.y, m.z)}}
			if m.deger then table.insert(d, {"Değeri", para(m.deger)}) end
			if m.kiraci then table.insert(d, {"Kiracı", m.kiraci > 0 and m.kiraci .. " kişi" or "Yok"}) end
			if m.kira then table.insert(d, {"Kira", para(m.kira)}) end
			if m.kasa then table.insert(d, {"Kasada", para(m.kasa), "yesil"}) end
			if m.kilitli ~= nil then table.insert(d, {"Kapı", m.kilitli and "Kilitli" or "Açık"}) end
			table.insert(satirlar, {id = m.id, ad = m.ad, alt = MULK_TURU[m.tur] .. ", " .. getZoneName(m.x, m.y, m.z), sag = m.kasa and para(m.kasa) or "",
				ayrinti = {metin = m.tur == "ev" and "Kapıdayken evi yönetebilir, içindeyken eşya yerleştirebilirsin." or nil, degerler = d, eylemler = {{k = "Enter", e = "Yol tarifi", is = "goster"}}}})
		end
		if v.garaj < #GARAGE_UPGRADES_COSTS then
			local fiyat = GARAGE_UPGRADES_COSTS[v.garaj + 1]
			table.insert(satirlar, {id = "garaj", ad = v.garaj == 0 and "Garaj al" or "Garajı büyüt", alt = v.garaj == 0 and "Araçların çalınmadan burada durur" or ("Şu an %d. seviye"):format(v.garaj), sag = para(fiyat), renk = "sari",
				kapali = v.banka < fiyat and "Hesabında bu kadar para yok" or nil, eylemler = {{k = "Enter", e = "Hesaptan öde", is = "garaj", tut = 1000}}})
		else
			table.insert(satirlar, {id = "garaj", ad = "Garaj", alt = "En büyük boy"})
		end
		ver({satirlar = satirlar})
	end)
end, eylem = function(is, veri)
	if is == "garaj" then
		triggerServerEvent("vehicleUpgradeGarage", root)
		setTimer(function() sunucudan(function() AnaMenu.tazele("mulkler") end, true) end, 600, 1)
		return
	end
	for _, m in ipairs(sonVeri and sonVeri.mulkler or {}) do
		if m.id == veri.id then return haritada(m.x, m.y, m.ad) end
	end
end})

-- ---- Meslek ----
local SEVIYE = {
	{id = "arac", ad = "Araç seviyesi", metin = "Seviye yükseldikçe daha çok ve daha iyi araç alabilirsin.", al = function() return localPlayer:getVehicleLevel() end, en = MAX_VEHICLE_LEVEL, olay = "requestVehicleLevelUp"},
	{id = "is", ad = "İş seviyesi", metin = "Bazı işler belli bir seviyede açılır.", al = function() return localPlayer:getJobLevel() end, en = MAX_JOB_LEVEL, olay = "requestJobLevelUp"},
	{id = "gorunus", ad = "Görünüş seviyesi", metin = "Mağazalardaki pahalı kıyafetleri açar.", al = function() return localPlayer:getSkinLevel() end, en = MAX_SKIN_LEVEL, olay = "requestSkinLevelUp"},
	{id = "silah", ad = "Silah seviyesi", metin = "Emniyetin atış poligonunda yükselir.", al = function() return localPlayer:getWeaponLevel() end, en = MAX_WEAPON_LEVEL},
	{id = "balik", ad = "Balıkçılık seviyesi", metin = "Balık tuttukça yükselir.", al = function() return localPlayer:getFishingLevel() end, en = MAX_FISHING_LEVEL}
}
AnaMenu.sayfaEkle({ad = "meslek", baslik = "Meslek", sira = 15, veri = function(ver)
	local xpler, isler, seviyeler = meslekXP(), {}, {}
	for id, is in pairs(JOBS) do
		local xp = xpler[id] or 0
		local seviye, oran, yazi = ilerleme(xp)
		local kazanc = math.floor((getJobLevelFactor(seviye) - 1) * 100 + 0.5)
		isler[#isler + 1] = {id = id, ad = is.name, xp = xp, alt = xp > 0 and ("Seviye %d"):format(seviye) or "Henüz başlamadın", sag = kazanc > 0 and ("+%%%d kazanç"):format(kazanc) or "", renk = "yesil", soluk = xp == 0,
			ayrinti = {
				metin = IsRehberi.Liste[id] and IsRehberi.Liste[id].metin, degerler = IsRehberi.Liste[id] and IsRehberi.Liste[id].gerekli, eylemler = IsRehberi.eylemler(id),
				cubuklar = {{("Seviye %d"):format(seviye), oran, yazi, "sari"}},
				sartlar = {
					{"Daha iyi araç", seviye >= JOB_LEVEL_BETTER_VEHICLE, ("Seviye %d"):format(JOB_LEVEL_BETTER_VEHICLE)},
					{"Büyük işler", seviye >= JOB_LEVEL_BIG_WORK, ("Seviye %d"):format(JOB_LEVEL_BIG_WORK)},
					{"Özel müşteriler", seviye >= JOB_LEVEL_SPECIAL_CUSTOMER, ("Seviye %d"):format(JOB_LEVEL_SPECIAL_CUSTOMER)},
					{is.master and is.master .. " açma hakkı" or "En yüksek kazanç", seviye >= JOB_XP_MAX_LEVEL, ("Seviye %d"):format(JOB_XP_MAX_LEVEL)}
				}
			}}
	end
	table.sort(isler, function(a, b) if a.xp ~= b.xp then return a.xp > b.xp end return turkceOnce(a.ad, b.ad) end)
	local puan = localPlayer:getPoints() or 0
	for i, s in ipairs(SEVIYE) do
		local seviye = s.al()
		local bedel = s.olay and seviye < s.en and calculatePointsToNextLevel(seviye)
		seviyeler[i] = {id = s.id, ad = s.ad, alt = bedel and ("Sonraki seviye %d puan"):format(bedel) or nil, sag = ("%d / %d"):format(seviye, s.en),
			ayrinti = {metin = s.metin, cubuklar = {{"Seviye", seviye / s.en, ("%d / %d"):format(seviye, s.en), "mavi"}}, degerler = s.olay and {{"Puanın", convertNumber(puan)}, {"Gereken", bedel and convertNumber(bedel) or "En üst seviye"}} or nil,
				eylemler = bedel and {{k = "Enter", e = "Yükselt", is = "yukselt", tut = 700, kapali = puan < bedel}} or nil}}
	end
	ver({sekmeler = {"Meslekler", "Seviyeler"}, satirlar = {isler, seviyeler}})
end, eylem = function(is, veri)
	local sira = tonumber(tostring(is):match("^yer(%d)$"))
	if sira then
		local x, y = IsRehberi.enYakin(veri.id, sira)
		if x then haritada(x, y, "En yakın yer") end
		return
	end
	if is ~= "yukselt" then return end
	for _, s in ipairs(SEVIYE) do
		if s.id == veri.id and s.olay then
			triggerServerEvent(s.olay, resourceRoot)
			setTimer(AnaMenu.tazele, 500, 1, "meslek")
		end
	end
end})

-- ---- Üyelikler ----
local davetler = {} -- {tur, id, ad}
local DAVET = {faction = {"factionInvitation", "Teşkilat daveti"}, company = {"companyInvitation", "Şirket daveti"}, group = {"groupInvitation", "Grup daveti"}}
addRemoteEvents{"factionInvitationRetrieve", "companyInvitationRetrieve", "groupInvitationRetrieve"}
for tur, d in pairs(DAVET) do
	addEventHandler(d[1] .. "Retrieve", root, function(id, ad)
		davetler[tur] = id and id > 0 and {id = id, ad = ad} or nil
	end)
end
local function rutbe(birim, anahtar)
	local r = localPlayer:getPublicSync(anahtar)
	return r and birim.m_RankNames and birim.m_RankNames[r] and _(birim.m_RankNames[r]) or "Üye"
end
AnaMenu.sayfaEkle({ad = "uyelik", baslik = "Üyelikler", sira = 20, veri = function(ver)
	local l = {}
	for tur, d in pairs(davetler) do
		table.insert(l, {id = "davet:" .. tur, ad = _(d.ad), alt = DAVET[tur][2], renk = "sari", sag = "Yeni", eylemler = {{k = "Enter", e = "Kabul et", is = "kabul"}, {k = "x", e = "Reddet", is = "ret"}}})
	end
	local function ac(id, ad, alt) table.insert(l, {id = id, ad = ad, alt = alt, eylemler = {{k = "Enter", e = "Aç", is = "ac"}}}) end
	local f, c, is = localPlayer:getFaction(), localPlayer:getCompany(), localPlayer:getJob()
	if f then ac("faction", _(f:getName()), rutbe(f, "FactionRank")) end
	if c then ac("company", _(c:getName()), rutbe(c, "CompanyRank")) end
	if localPlayer:getGroupId() ~= 0 then
		local adlar = localPlayer:getPublicSync("GroupRankNames") or {}
		ac("group", localPlayer:getGroupName(), adlar[tostring(localPlayer:getPublicSync("GroupRank"))] or "Üye")
	end
	if is then table.insert(l, {id = "is", ad = _(is:getName()), alt = "Şu anki işin", eylemler = {{k = "Enter", e = "İşi bırak", is = "birak", tut = 700}}}) end
	ver({satirlar = l, bos = "Bir teşkilatta, şirkette ya da çetede değilsin."})
end, eylem = function(is, veri)
	if is == "kabul" or is == "ret" then
		local tur = veri.id:gsub("^davet:", "")
		if davetler[tur] then
			triggerServerEvent(DAVET[tur][1] .. (is == "kabul" and "Accept" or "Decline"), resourceRoot, davetler[tur].id)
			davetler[tur] = nil
			setTimer(AnaMenu.tazele, 500, 1, "uyelik")
		end
	elseif is == "birak" then
		triggerServerEvent("jobQuit", root)
		GPS:getSingleton():stopNavigation()
		setTimer(AnaMenu.tazele, 500, 1, "uyelik")
	elseif is == "ac" then
		local sinif = ({faction = FactionGUI, company = CompanyGUI, group = GroupGUI})[veri.id]
		if sinif then pencere(function() sinif:getSingleton():open() end) end
	end
end})

-- ---- Yardım ----
local YARDIM = {
	{"tanitim", "Tanıtımı yeniden izle", "Şehri ve tarafları anlatan sinematik", function() GirisSinematigi:getSingleton():baslat() end},
	{"rehber", "Rehber", "Banka, kimlik, firma ve mesleklerin kısa anlatımı", function() HelpGUI:getSingleton():open() end},
	{"destek", "Destek talebi", "Sorunu yetkililere yaz", function() Destek.ac() end},
	{"basarim", "Başarımlar", "Kazandıkların ve kalanlar", function() AchievementGUI:getSingleton():open() end},
	{"uyari", "Uyarılarım", "Yönetimden aldığın uyarılar", function() WarnManagement:new(localPlayer:getName()) end},
	{"esya", "Yere koyduğun eşyalar", "Dünyada duran eşyalarının listesi", function() triggerServerEvent("requestWorldItemListOfOwner", localPlayer, localPlayer:getPrivateSync("Id"), "player") end},
	{"bildirim", "Bildirim geçmişi", "Kaçırdığın kısa mesajlar", function() ShortMessageLogGUI:getSingleton():open() end},
	{"kisayol", "Sohbet kısayolları", "Tek tuşla gönderilen yazılar", function() BindGUI:new() end}
}
AnaMenu.sayfaEkle({ad = "yardim", baslik = "Yardım", sira = 90, veri = function(ver)
	local l = {}
	for i, y in ipairs(YARDIM) do l[i] = {id = y[1], ad = y[2], alt = y[3], eylemler = {{k = "Enter", e = "Aç", is = "ac"}}} end
	if (localPlayer:getRank() or 0) > 0 then table.insert(l, 1, {id = "yonetim", ad = "Yönetim paneli", alt = "Yalnız yetkililer görür", eylemler = {{k = "Enter", e = "Aç", is = "ac"}}}) end
	ver({satirlar = l})
end, eylem = function(_, veri)
	if veri.id == "yonetim" then return pencere(function() triggerServerEvent("openAdminGUI", localPlayer) end) end
	for _, y in ipairs(YARDIM) do
		if y[1] == veri.id then return pencere(y[4]) end
	end
end})

-- ---- Tuşlar ----
local TUS_ADI = {tab = "Tab", ralt = "Sağ Alt", lalt = "Sol Alt", lctrl = "Sol Ctrl", rctrl = "Sağ Ctrl", rshift = "Sağ Shift", lshift = "Sol Shift", mouse1 = "Sol tık", mouse2 = "Sağ tık", space = "Boşluk"}
local TUSLAR = {
	{"Her yerde", {{"KeyToggleMainMenu", "Ana menü"}, {"KeyToggleInventory", "Envanter"}, {"KeyToggleWallet", "Cüzdan"}, {"KeyTogglePhone", "Telefon"}, {"KeyToggleMap", "Harita"}, {"KeyToggleAnimationMenu", "Hareketler"}, {"KeyToggleScoreboard", "Oyuncular"}, {"KeyToggleCursor", "Fare imleci"}, {"KeyEntranceUse", "Kapıdan gir"}}},
	{"Araçta", {{"KeyToggleVehicleEngine", "Motor"}, {"KeyToggleVehicleLight", "Far"}, {"KeyToggleBelt", "Emniyet kemeri"}, {"KeyToggleVehicleBrake", "El freni"}, {"KeyIndicatorLeft", "Sol sinyal"}, {"KeyIndicatorRight", "Sağ sinyal"}, {"KeyIndicatorWarn", "Dörtlü"}, {"KeySpeedLimit", "Hız sınırı"}, {"KeyCruisingContro", "Hız sabitleyici"}}}
}
function AnaMenu.tuslar()
	local tumu, sonuc = KeyBinds:getSingleton():getBindsList("general"), {}
	for i, grup in ipairs(TUSLAR) do
		local l = {}
		for _, t in ipairs(grup[2]) do
			local tus = tumu[t[1]] and core:get("KeyBindings", t[1], tumu[t[1]].defaultKey)
			if tus and tus ~= "N/A" then l[#l + 1] = {TUS_ADI[tus] or #tus == 1 and utf8.upper(tus) or tus, t[2]} end
		end
		sonuc[i] = {grup[1], l}
	end
	return sonuc
end

-- ---- Ayarlar: açma kapama satırları ve eXo'nun ayrıntılı ayar pencereleri ----
local SECENEK = {
	{is = "gosterge", ad = "Göstergeyi göster", al = function() return core:get("HUD", "showUI", true) end, yap = function(d) core:set("HUD", "showUI", d) HUDUI:getSingleton():setEnabled(d) end},
	{is = "radar", ad = "Küçük haritayı göster", al = function() return core:get("HUD", "showRadar", true) end, yap = function(d) core:set("HUD", "showRadar", d) HUDRadar:getSingleton():setEnabled(d) end},
	{is = "sohbet", ad = "Sohbeti göster", al = function() return isChatVisible() end, yap = function(d) showChat(d) end},
	{is = "ipucu", ad = "Eşyaların üstünde yardım yazısı", al = function() return core:get("HUD", "elementHelpCaption", true) end, yap = function(d) core:set("HUD", "elementHelpCaption", d) ElementInfoManager:getSingleton():setState(d) end},
	{is = "tur", ad = "Yeni oyuncu turu", al = function() return Tour:getSingleton():isActive() end, yap = function(d) triggerServerEvent(d and "tourStart" or "tourStop", localPlayer) end},
	{is = "tus", ad = "Tuşları değiştir", ac = function() KeyBindings:getSingleton():open() end},
	{is = "gorsel", ad = "Görüntü ve ses ayarları", ac = function() SelfGUI:getSingleton():open() SelfGUI:getSingleton().m_TabPanel:forceTab(SelfGUI:getSingleton().m_TabSettings.TabIndex) end}
}
function AnaMenu.secenekler()
	local l = {}
	for i, s in ipairs(SECENEK) do l[i] = {ad = s.ad, is = s.is, tur = s.ac and "dugme" or nil, deger = s.al and (s.al() and true or false) or nil} end
	return l
end
function AnaMenu.ayar(is, deger)
	for _, s in ipairs(SECENEK) do
		if s.is == is then
			if s.ac then pencere(s.ac) else s.yap(deger) end
		end
	end
end

addCommandHandler("ayarlar", function() AnaMenu.ac("ayarlar") end)

-- Büyüklük ayarı eXo'nun kendi pencerelerine ve mesaj kutularına da uygulanır
function AnaMenu.olcek(v)
	local genel, gosterge = (tonumber(v.genel) or 100) / 100, (tonumber(v.olcek) or 100) / 100
	CacheArea.Olcek = math.max(0.7, math.min(1.3, genel))
	if HUDRadar:isInstantiated() then HUDRadar:getSingleton():setOlcek(genel * gosterge) else HUDRadar.Olcek = genel * gosterge end
end
-- Kayıtlı görünüş ayarları açılışta sayfaya verilir
addEventHandler("onClientResourceStart", root, function(kaynak)
	if kaynak ~= resource and getResourceName(kaynak) ~= "arayuz" then return end
	local kayit = core and core:get("Arayuz", "ayarlar", "")
	local ayarlar = kayit and kayit ~= "" and fromJSON(kayit)
	if ayarlar then Arayuz.cagir("ayarla", ayarlar) AnaMenu.olcek(ayarlar) end
end)
