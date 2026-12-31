-- Devlet sisteminin eXo olaylarına bağlandığı yer
DevletOlay = inherit(Singleton)
addRemoteEvents{"devletKomut"}

function DevletOlay:constructor()
	addEventHandler("characterInitialized", root, function()
		local player = source
		local birlik = player:getFaction()
		if birlik and (birlik:isStateFaction() or birlik:isRescueFaction()) then
			StateCareer.haftaDenetle(player:getId())
			StateCareer.terfiDenetle(player)
		end
		Hapis.girisDenetle(player)
	end)
	PlayerManager:getSingleton():getQuitHook():register(function(player) StateCareer.temizle(player) end)
	PlayerManager:getSingleton():getWastedHook():register(function(player)
		DevletMinigame.iptal(player)
		DevletRota.bitir(player, false, "yaralandın.")
	end)
	addCommandHandler("112", function(player, _, ...) DevletOlay.acilCagri(player, table.concat({...}, " ")) end)
end

-- Telefon da bunu çağırabilir. tur: "polis", "saglik" ya da nil (ikisi)
function DevletOlay.acilCagri(player, metin, tur)
	if not player:isLoggedIn() then return false end
	metin = utfSub((metin or ""):gsub("#%x%x%x%x%x%x", ""):gsub("%%", ""), 1, 120)
	if utfLen(metin) < 3 then player:sendError("Ne olduğunu yaz: /112 silahlı kavga var") return false end
	if (player.m_Son112 or -30000) > getTickCount() - 30000 then player:sendError("Az önce aradın, ekipler haberli.") return false end
	player.m_Son112 = getTickCount()
	local x, y, z = getElementPosition(player)
	local yer = getOpticalZoneName(x, y, z)
	local yazi = ("112: %s\nYer: %s\nArayan: %s"):format(metin, yer, player:getName())
	local konum = player:getInterior() == 0 and player:getDimension() == 0 and {x, y, z} or nil
	if tur ~= "saglik" then FactionState:getSingleton():sendWarning(yazi, "Acil çağrı", false, konum) end
	if tur ~= "polis" then FactionRescue:getSingleton():sendWarning(yazi, "Acil çağrı", false, konum) end
	player:sendSuccess("Çağrın konumunla birlikte iletildi.")
	return true
end

-- F1 menüsündeki kısayollar; komutlarla aynı denetimlerden geçer
addEventHandler("devletKomut", root, function(is)
	if not client or not client:isLoggedIn() then return end
	if is == "gorev" then DevletGorev.ac(client)
	elseif is == "gbt" then PoliceComputer.ac(client)
	elseif is == "hapis" then Hapis.ekran(client) end
end)
