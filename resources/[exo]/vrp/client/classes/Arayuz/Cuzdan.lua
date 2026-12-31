-- F2: cüzdan. Kartlar sunucudan gelir (server/classes/Arayuz/Cuzdan.lua), yüzler karakterin gerçek görünüşüdür.
Cuzdan = {Acik = false}
addRemoteEvents{"cuzdan:kartlar", "cuzdan:belge"}

local bekliyor, zamanlayici = false, nil

function Cuzdan.toggle()
	if Cuzdan.Acik then return Arayuz.kapat("cuzdan") end
	if not Arayuz.bosMu() or isPedDead(localPlayer) or bekliyor then return end
	bekliyor = true
	setTimer(function() bekliyor = false end, 2000, 1)
	triggerServerEvent("cuzdan:sor", localPlayer)
end

local function yakin()
	local kisi = Envanter.yakindaki()
	return kisi and Karakter.adi(kisi) or false
end

addEventHandler("cuzdan:kartlar", root, function(kartlar)
	if not bekliyor or not Arayuz.bosMu() then return end
	bekliyor, Cuzdan.Acik = false, true
	local sonYakin = yakin()
	Arayuz.ac("cuzdan", {nakit = localPlayer:getMoney(), yakin = sonYakin, kartlar = kartlar}, function(eylem, veri)
		if eylem == "kapandi" then
			Cuzdan.Acik = false
			if isTimer(zamanlayici) then killTimer(zamanlayici) end
		elseif eylem == "goster" then
			local kisi = Envanter.yakindaki()
			if kisi then triggerServerEvent("cuzdan:goster", localPlayer, veri.sira, kisi) end
		end
	end)
	-- Yanına biri gelince ya da gidince "Göster" satırı değişir
	if isTimer(zamanlayici) then killTimer(zamanlayici) end
	zamanlayici = setTimer(function()
		local y = yakin()
		if y ~= sonYakin then
			sonYakin = y
			Arayuz.guncelle("cuzdan", {yakin = y})
		end
	end, 700, 0)
end)

-- Biri sana kartını gösterdi. Başka ekranla uğraşıyorsan yalnız haber verilir.
addEventHandler("cuzdan:belge", root, function(kim, kart)
	local acik = Arayuz.cagir("acikEkran")
	if acik and acik ~= "belge" then return Arayuz.bildirim(kim .. " sana kartını gösteriyor.", "bilgi") end
	Arayuz.ac("belge", {kim = kim, kart = kart}, nil)
end)
