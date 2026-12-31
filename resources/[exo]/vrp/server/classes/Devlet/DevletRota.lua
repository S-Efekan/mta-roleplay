-- Nokta nokta ilerleyen rota. Hem görevler hem sürüş sınavı kullanır.
-- spec: {noktalar={{x,y,z}}, yaricap=, arac=araç | "gorev" | "ambulans" | nil (yaya), sure=saniye, baslik=, nokta=fn(player, i), bitti=fn(player, tamam, sebep)}
-- nokta fonksiyonu false dönerse rota beklemeye geçer; DevletRota.devam ile sürer.
DevletRota = {}
addRemoteEvents{"devletRotaNokta", "devletRotaIptal"}

local ENHIZLI = 85		-- m/s; bundan hızlı gelen nokta kabul edilmez

local function goster(player, rota)
	local n, sonraki = rota.noktalar[rota.i], rota.noktalar[rota.i + 1]
	player:triggerEvent("devletRotaGoster", {
		no = rota.no, x = n[1], y = n[2], z = n[3], yaricap = rota.yaricap, arac = rota.arac and true or false,
		sonraki = sonraki, i = rota.i, toplam = #rota.noktalar, baslik = rota.baslik,
		kalan = math.max(0, math.floor((rota.bitis - getTickCount()) / 1000)), aciklama = rota.aciklama and rota.aciklama[rota.i]
	})
end

local sayac = 0
function DevletRota.basla(player, spec)
	if player.m_DevletRota then return false end
	sayac = sayac + 1
	spec.no = sayac
	spec.i = 1
	spec.yaricap = spec.yaricap or 6
	spec.bitis = getTickCount() + spec.sure * 1000
	spec.son, spec.sonZaman = player:getPosition(), getTickCount()
	spec.zaman = setTimer(function()
		if isElement(player) then DevletRota.bitir(player, false, "Süre doldu.") end
	end, spec.sure * 1000, 1)
	player.m_DevletRota = spec
	goster(player, spec)
	return true
end

function DevletRota.bitir(player, tamam, sebep)
	local rota = player.m_DevletRota
	if not rota then return end
	player.m_DevletRota = nil
	if isTimer(rota.zaman) then killTimer(rota.zaman) end
	if isElement(player) then player:triggerEvent("devletRotaGizle") end
	rota.bitti(player, tamam, sebep)
end

function DevletRota.ilerle(player)
	local rota = player.m_DevletRota
	if not rota then return end
	rota.bekliyor = nil
	rota.son, rota.sonZaman = player:getPosition(), getTickCount()
	rota.i = rota.i + 1
	if rota.i > #rota.noktalar then
		DevletRota.bitir(player, true)
	else
		goster(player, rota)
	end
end

-- Görev aracı: kendi birliğinin aracı
function DevletRota.gorevAraci(player, model)
	local arac = getPedOccupiedVehicle(player)
	if not arac or not instanceof(arac, FactionVehicle) or arac:getFaction() ~= player:getFaction() then return false end
	return not model or arac:getModel() == model
end

addEventHandler("devletRotaNokta", root, function(no)
	if not client then return end
	local rota = client.m_DevletRota
	if not rota or rota.no ~= no or rota.bekliyor or client:isDead() then return end
	local n = rota.noktalar[rota.i]
	if client:getInterior() ~= 0 or client:getDimension() ~= 0 then return end
	if getDistanceBetweenPoints3D(client:getPosition(), n[1], n[2], n[3]) > rota.yaricap + 20 then return end

	if rota.arac == "gorev" or rota.arac == "ambulans" then
		if not DevletRota.gorevAraci(client, rota.arac == "ambulans" and 416 or nil) then
			client:sendError(rota.arac == "ambulans" and "Buraya ambulansla gelmelisin." or "Buraya görev aracıyla gelmelisin.")
			return
		end
	elseif rota.arac then
		if getPedOccupiedVehicle(client) ~= rota.arac then return end
	elseif client.vehicle then
		return
	end

	local yol = getDistanceBetweenPoints3D(rota.son, n[1], n[2], n[3]) - rota.yaricap - 20
	if yol / math.max(0.001, (getTickCount() - rota.sonZaman) / 1000) > ENHIZLI then return end

	rota.bekliyor = true
	if rota.nokta and rota.nokta(client, rota.i) == false then return end
	DevletRota.ilerle(client)
end)

addEventHandler("devletRotaIptal", root, function()
	if client and client.m_DevletRota then DevletRota.bitir(client, false, "Vazgeçtin.") end
end)
