-- Devlet mesleklerinde saatlik maaş yok; tamamlanan iş prim verir (bkz. DEVLET_PRIM).
DevletKazanc = {}

local function bugun() return math.floor(getRealTime().timestamp / 86400) end

function DevletKazanc.rutbeKatsayi(rutbe)
	if rutbe <= 0 then return 0.7 elseif rutbe >= 3 then return 1.3 end
	return 1
end

-- Aynı kişi için aynı iş günde bir kez prim verir
function DevletKazanc.bugunOdendi(tur, hedefId)
	local pre = sql:getPrefix()
	if sql:queryFetchSingle("SELECT Target FROM ??_state_rewards WHERE Kind = ? AND Target = ? AND Day = ?", pre, tur, hedefId, bugun()) then
		return true
	end
	sql:queryExec("INSERT IGNORE INTO ??_state_rewards (Kind, Target, Day) VALUES (?, ?, ?)", pre, tur, hedefId, bugun())
	return false
end

-- opt: taban (varsayılanın yerine), basari 0..1, hedefId (günde bir kez)
function DevletKazanc.ode(player, tur, opt)
	opt = opt or {}
	local birlik = player:getFaction()
	if not birlik or not (birlik:isStateFaction() or birlik:isRescueFaction()) then return 0 end
	if opt.hedefId and DevletKazanc.bugunOdendi(tur, opt.hedefId) then
		player:sendInfo("Bu kişi için bugün prim ödendi, bir daha ödenmez.")
		return 0
	end

	local anahtar = DevletKazanc.meslekAnahtari(birlik)
	local katsayi = DevletKazanc.rutbeKatsayi(birlik:getPlayerRank(player) or 0)
	if StateCareer.isPassive(player:getId()) then katsayi = katsayi * DEVLET_SART.pasifKatsayi end

	-- Şans, seviye ve performans ortak formülde (Player:payForJob)
	local tutar, sansAdi = player:payForJob(anahtar, {
		base = opt.taban or DEVLET_PRIM[tur][1],
		xp = DEVLET_PRIM[tur][2],
		factor = katsayi,
		score = opt.basari,
		reason = "Görev primi",
		account = BankServer.get(birlik:isRescueFaction() and "faction.rescue" or "faction.state"),
	})
	StateCareer.addTask(player)
	player:sendSuccess(("Görev primi: %d $%s"):format(tutar, sansAdi and (" (%s)"):format(sansAdi) or ""))
	return tutar
end

function DevletKazanc.meslekAnahtari(birlik)
	if birlik:isRescueFaction() then return "doktor" end
	return birlik:getId() == DEVLET_MESLEK.jandarma.birlik and "jandarma" or "polis"
end
