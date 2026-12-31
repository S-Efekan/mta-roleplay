-- Görev ve sürüş sınavı işaretçileri. Noktaya varınca sunucuya bildirir, kararı sunucu verir.
DevletRota = {}
addRemoteEvents{"devletRotaGoster", "devletRotaGizle"}

local rota, isaret, blip, sonIstek = nil, nil, nil, 0

local function temizle()
	if isElement(isaret) then destroyElement(isaret) end
	if blip then delete(blip) end
	isaret, blip = nil, nil
end

local function ciz()
	if not rota then return end
	local kalan = math.max(0, rota.bitis - getTickCount()) / 1000
	local metin = ("%s  %d/%d\n%s%d:%02d"):format(rota.baslik, rota.i, rota.toplam, rota.aciklama and rota.aciklama .. "\n" or "", kalan / 60, kalan % 60)
	local w, h = 320, rota.aciklama and 74 or 54
	local x, y = screenWidth - w - 24, screenHeight * 0.36
	dxDrawRectangle(x, y, w, h, tocolor(18, 20, 24, 210))
	dxDrawRectangle(x, y, 3, h, tocolor(58, 186, 242, 255))
	dxDrawText(metin, x + 14, y, x + w - 10, y + h, tocolor(240, 242, 245, 255), 1, "default-bold", "left", "center", true, true)
end

local function denetle()
	if not rota or getTickCount() - sonIstek < 1500 then return end
	if (localPlayer.vehicle and true or false) ~= rota.arac then return end
	if localPlayer:getInterior() ~= 0 then return end
	local element = localPlayer.vehicle or localPlayer
	if getDistanceBetweenPoints3D(element:getPosition(), rota.x, rota.y, rota.z) <= rota.yaricap + 1.5 then
		sonIstek = getTickCount()
		triggerServerEvent("devletRotaNokta", localPlayer, rota.no)
	end
end

addEventHandler("devletRotaGoster", root, function(veri)
	local yeni = not rota
	temizle()
	rota = veri
	rota.bitis = getTickCount() + veri.kalan * 1000
	sonIstek = 0
	isaret = createMarker(veri.x, veri.y, veri.z - 1, veri.arac and "checkpoint" or "cylinder", veri.arac and math.min(6, veri.yaricap) or veri.yaricap, 58, 186, 242, 140)
	if veri.sonraki and veri.arac then setMarkerTarget(isaret, veri.sonraki[1], veri.sonraki[2], veri.sonraki[3]) end
	blip = Blip:new("Marker.png", veri.x, veri.y, 9999, {58, 186, 242})
	if yeni then
		addEventHandler("onClientRender", root, ciz)
		rota.zaman = nil
		DevletRota.timer = setTimer(denetle, 250, 0)
	else
		playSoundFrontEnd(13)
	end
end)

addEventHandler("devletRotaGizle", root, function()
	if not rota then return end
	temizle()
	rota = nil
	removeEventHandler("onClientRender", root, ciz)
	if isTimer(DevletRota.timer) then killTimer(DevletRota.timer) end
end)

-- F1 ana menüsü (arayüz tarafı tanımlıysa): devlet görevlileri için iş sayfası
addEventHandler("onClientResourceStart", resourceRoot, function()
	if not AnaMenu or not AnaMenu.sayfaEkle then return end
	AnaMenu.sayfaEkle({ad = "devlet", baslik = "Devlet", ik = "rozet", sira = 40, gorunur = function() local id = localPlayer:getFactionId() return id and id >= 1 and id <= 4 or localPlayer:getData("inJail") and true end, veri = function(ver)
		local satirlar = {}
		local id = localPlayer:getFactionId()
		if id and id >= 1 and id <= 4 then
			satirlar[1] = {id = "gorev", ad = "Görevler", alt = "Devriye, ihbar, ambulans çağrısı", ayrinti = {eylemler = {{k = "Enter", e = "Aç", is = "gorev"}}}}
			if id <= 3 then satirlar[2] = {id = "gbt", ad = "Polis bilgisayarı", alt = "Görev aracında ya da karakolda", ayrinti = {eylemler = {{k = "Enter", e = "Aç", is = "gbt"}}}} end
		end
		if localPlayer:getData("inJail") then satirlar[#satirlar + 1] = {id = "hapis", ad = "Cezaevi", alt = "Avukat, iş, muhbirlik", ayrinti = {eylemler = {{k = "Enter", e = "Aç", is = "hapis"}}}} end
		ver({satirlar = satirlar, bos = "Devlet memuru değilsin. Başvuru belediyedeki memurda."})
	end, eylem = function(is)
		triggerServerEvent("devletKomut", localPlayer, is)
	end})
end)
