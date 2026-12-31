-- Göstergeyi ve küçük haritayı oyunun verisiyle besler. Çizim arayuz resource'undadır; can, zırh, nefes, saat,
-- semt ve araç bilgisini o kendisi okur, buradan para, silah, aranma, simgeler, çete bölgeleri ve izlenen kişi gider.
-- arayuz çalışmıyorsa Acik ve Harita false kalır, eXo'nun eski göstergesi çizilir.
Gosterge = {Acik = false, Harita = false}

local GUC = {[1] = true, [39] = true, [40] = true} -- şarjör yazılmayan silahlar: muşta, uzaktan bomba ve kumandası
local sonDeger, sonSimge, sonBolge, sonKisi

local function hudAcik()
	return HUDUI:isInstantiated() and localPlayer:isLoggedIn() and not Karakter.Acik and HUDUI:getSingleton().m_IsVisible and HUDUI:getSingleton().m_Enabled
end
local function haritaAcik()
	local r = HUDRadar:isInstantiated() and HUDRadar:getSingleton()
	return r and r.m_Enabled and r.m_Visible and not r.m_GWRadar or false
end

local function silah(kisi)
	local id = getPedWeapon(kisi)
	if not id or id == 0 then return false end
	local s = {ad = _(WEAPON_NAMES[id] or getWeaponNameFromID(id)), resim = "http://mta/" .. getResourceName(getThisResource()) .. "/" .. FileModdingHelper:getSingleton():getWeaponImage(id)}
	if id >= 16 and id <= 43 and not GUC[id] then
		s.sarjor = getPedAmmoInClip(kisi)
		s.toplam = math.max(0, getPedTotalAmmo(kisi) - s.sarjor)
	end
	return s
end

local function degerler()
	local kisi = HUDUI:getSingleton():getLocalTarget()
	if kisi ~= sonKisi then
		sonKisi = kisi
		Arayuz.cagir("gostergeKisi", kisi)
	end
	local v = {nakit = localPlayer:getMoney(), kara = localPlayer:getPrivateSync("BlackMoney") or 0, aranma = kisi:getWanteds() or 0, silah = silah(kisi)}
	local iz = toJSON(v, true)
	if iz ~= sonDeger then
		sonDeger = iz
		Arayuz.cagir("gosterge", v)
	end
end

local function simgeRengi(blip)
	local renk = blip:getColor()
	if renk == Color.White and core:get("HUD", "coloredBlips", true) then renk = blip:getOptionalColor() end
	return renk
end

local function simgeler()
	local l, iz = {}, {}
	if core:get("HUD", "drawBlips", true) then
		local oran = Blip.getScaleMultiplier()
		for _, b in ipairs(HUDRadar:getSingleton():getVisibleBlipsForRadar() or {}) do
			if b.m_RawImagePath ~= "North.png" then -- kuzey işaretini harita kendisi çizer
				local x, y = b:getPosition()
				local e = b:getAttachedElement()
				local s = {resim = ":" .. getResourceName(getThisResource()) .. "/" .. b:getImagePath(), renk = simgeRengi(b), boy = b:getSize() * oran, hep = b:getStreamDistance() > 600, -- uzaktaki hedefler kenarda bekler, yakındakiler haritadan çıkınca kaybolur
					 eleman = e, x = x, y = y,
					z = b.m_RawImagePath == "Marker.png" and b:getZ() or nil}
				l[#l + 1] = s
				iz[#iz + 1] = ("%s %s %s %s %s %s"):format(s.resim, tostring(s.renk), s.boy, e and tostring(e) or x, e and "" or y, tostring(s.z))
			end
		end
	end
	iz = table.concat(iz, "|")
	if iz ~= sonSimge then
		sonSimge = iz
		Arayuz.cagir("haritaIsaret", l)
	end
end

local function bolgeler()
	local l = {}
	for _, a in pairs(HUDRadar:getSingleton().m_Areas) do
		l[#l + 1] = {a.X, a.Y, a.Width, a.Height, a.color, a.flashing and true or false}
	end
	local iz = toJSON(l, true)
	if iz ~= sonBolge then
		sonBolge = iz
		Arayuz.cagir("haritaAlan", l)
	end
end

-- Neyin görüneceği değişmişse sayfaya söyler; eXo'nun kapattığı her yerde (ölüm, etkinlik, ara sahne) gösterge de kapanır
local sonDurum
local function durum()
	local acik = Arayuz.hazir() and hudAcik() or false
	local harita = acik and haritaAcik()
	local iz = tostring(acik) .. tostring(harita)
	if iz == sonDurum then return acik, harita end
	sonDurum = iz
	Gosterge.Harita = harita
	if Arayuz.hazir() then
		if acik ~= Gosterge.Acik or acik then
			sonDeger, sonSimge, sonBolge, sonKisi = nil, nil, nil, nil
			Arayuz.cagir("gostergeAc", acik, {nakit = true, harita = not harita})
		end
	end
	Gosterge.Acik = acik
	MessageBoxManager.onRadarPositionChange()
	return acik, harita
end

local tur = 0
setTimer(function()
	tur = tur + 1
	local acik, harita = durum()
	if not acik then return end
	degerler()
	if harita and tur % 3 == 0 then
		simgeler()
		bolgeler()
	end
end, 200, 0)

-- Sesli konuşanın adı
addEventHandler("onClientPlayerVoiceStart", root, function() Arayuz.cagir("gosterge", {konusan = Karakter.adi(source)}) end)
addEventHandler("onClientPlayerVoiceStop", root, function() Arayuz.cagir("gosterge", {konusan = false}) end)

-- arayuz yeniden başlatılırsa her şey baştan gider
addEventHandler("onClientResourceStart", root, function(r)
	if getResourceName(r) == "arayuz" then sonDurum = nil end
end)
addEventHandler("onClientResourceStop", root, function(r)
	if getResourceName(r) == "arayuz" then Gosterge.Acik, Gosterge.Harita, sonDurum = false, false, nil end
end)
