-- F1 ana menüsünün gösterdiği araç ve mülk bilgisi. Yalnız okur; işler eXo'nun kendi olaylarından geçer.
AnaMenuVeri = inherit(Singleton)
addRemoteEvents{"anamenu:sor"}

local ARALIK = 700 -- aynı oyuncunun iki isteği arasındaki en kısa süre, ms

function AnaMenuVeri:constructor()
	addEventHandler("anamenu:sor", root, function()
		if not client or not client:isLoggedIn() then return end
		-- Çok sık sorulursa cevap en geç ARALIK sonra gider, istek kaybolmaz
		local oyuncu = client
		local gecen = getTickCount() - (oyuncu.m_AnaMenuSoru or -ARALIK)
		if gecen >= ARALIK then
			oyuncu.m_AnaMenuSoru = getTickCount()
			oyuncu:triggerEvent("anamenu:cevap", self:topla(oyuncu))
		elseif not oyuncu.m_AnaMenuBekleyen then
			oyuncu.m_AnaMenuBekleyen = true
			setTimer(function()
				if not isElement(oyuncu) then return end
				oyuncu.m_AnaMenuBekleyen, oyuncu.m_AnaMenuSoru = nil, getTickCount()
				oyuncu:triggerEvent("anamenu:cevap", self:topla(oyuncu))
			end, ARALIK - gecen, 1)
		end
	end)
end

function AnaMenuVeri:topla(player)
	local benim = {}
	for _, arac in pairs(VehicleManager:getSingleton():getPlayerVehicles(player)) do benim[#benim + 1] = arac end
	return {
		banka = player:getBankMoney(),
		garaj = player:getGarageType() or 0,
		aracSayisi = #benim,
		aracSiniri = math.floor(MAX_VEHICLES_PER_LEVEL * player:getVehicleLevel()),
		araclar = self:araclar(player, benim),
		mulkler = self:mulkler(player)
	}
end

function AnaMenuVeri:araclar(player, benim)
	local liste = {}
	local function ekle(arac, sahibim)
		if not isElement(arac) then return end
		liste[#liste + 1] = {
			id = arac:getId(), eleman = arac, ad = arac:getName(), plaka = arac:getPlateText() or "", yer = arac:getPositionType(),
			yakit = math.floor(arac:getFuel() or 0), km = math.floor(arac:getMileage() or 0), can = math.max(0, math.floor(arac:getHealthInPercent() or 0)),
			kilitli = arac:isLocked() and true or false, benim = sahibim, sahip = not sahibim and getElementData(arac, "OwnerName") or nil
		}
	end
	for _, arac in ipairs(benim) do ekle(arac, true) end
	-- Başkasının olup anahtarı bu oyuncuda bulunan araçlar
	for sahip, araclar in pairs(VehicleManager:getSingleton().m_Vehicles) do
		if sahip ~= player:getId() then
			for _, arac in pairs(araclar) do
				if arac:hasKey(player) then ekle(arac, false) end
			end
		end
	end
	table.sort(liste, function(a, b)
		if a.benim ~= b.benim then return a.benim end
		if a.ad ~= b.ad then return a.ad < b.ad end
		return a.id < b.id
	end)
	return liste
end

function AnaMenuVeri:mulkler(player)
	local liste = {}
	local function ekle(tur, id, ad, kisa, yer, alanlar)
		alanlar.tur, alanlar.id, alanlar.ad, alanlar.kisa = tur, tur .. id, ad, kisa
		alanlar.x, alanlar.y, alanlar.z = yer.x, yer.y, yer.z
		liste[#liste + 1] = alanlar
	end

	local ev = HouseManager:getSingleton():getPlayerHouse(player)
	if ev then
		ekle("ev", ev.m_Id, ("Ev, No %d"):format(ev.m_Id), "Ev", ev:getPosition(),
			{deger = ev.m_Price, kira = ev.m_RentPrice, kiraci = table.size(ev.m_Keys), kasa = ev.m_BankAccount:getMoney(), kilitli = ev.m_LockStatus and true or false})
	end
	for _, kiralik in ipairs(HouseManager:getSingleton():getPlayerRentedHouses(player)) do
		ekle("kira", kiralik.m_Id, ("Kiralık ev, No %d"):format(kiralik.m_Id), "Kira", kiralik:getPosition(), {kira = kiralik.m_RentPrice, kilitli = kiralik.m_LockStatus and true or false})
	end

	local grup = player:getGroup()
	if grup then
		for _, mulk in ipairs(GroupPropertyManager:getSingleton():getPropsForPlayer(player)) do
			ekle("grup", mulk.m_Id, mulk.m_Name, mulk.m_Name, mulk.m_Position, {deger = mulk.m_Price, kilitli = mulk.m_Open ~= 1})
		end
		for _, dukkan in ipairs(grup:getShops() or {}) do
			-- Kasadaki parayı yalnız yöneticiler görür
			ekle("dukkan", dukkan.m_Id, dukkan.m_Name, dukkan.m_Name, dukkan.m_Position, {deger = dukkan.m_Price, kasa = dukkan:isManageAllowed(player) and dukkan:getMoney() or nil})
		end
	end
	return liste
end
