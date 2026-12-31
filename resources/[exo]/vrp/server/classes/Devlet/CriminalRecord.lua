-- Sabıka kaydı ve NPC hâkim. Tutuklanan herkes buradan geçer.
CriminalRecord = {}
Mahkeme = {}

local function simdi() return getRealTime().timestamp end

-- Suç adları -----------------------------------------------------------------

function Player:addCrimeReason(ad)
	self.m_SucAdlari = self.m_SucAdlari or {}
	if type(ad) == "string" and #self.m_SucAdlari < 8 and not table.find(self.m_SucAdlari, ad) then
		table.insert(self.m_SucAdlari, utfSub(ad, 1, 48))
	end
end

-- Görevlinin elle verdiği yıldız ayrı sayılır: yakalama primi yalnız sunucunun gördüğü suçtan ödenir.
function CriminalRecord.officerWanted(player, adet, sebep)
	player:addCrimeReason(sebep)
	local row = StateCareer.get(player:getId())
	row.OfficerWanteds = math.min(MAX_WANTED_LEVEL, row.OfficerWanteds + adet)
	StateCareer.save(player:getId())
end

function CriminalRecord.verifiedWanteds(player)
	return math.max(0, player:getWanteds() - StateCareer.get(player:getId()).OfficerWanteds)
end

-- Kayıt ----------------------------------------------------------------------

function CriminalRecord.getAll(id)
	return sql:queryFetch("SELECT * FROM ??_criminal_records WHERE PlayerId = ? AND Cleared = 0 ORDER BY Id DESC LIMIT 20", sql:getPrefix(), id) or {}
end

function CriminalRecord.isClean(id)
	if sql:queryFetchSingle("SELECT Id FROM ??_criminal_records WHERE PlayerId = ? AND Cleared = 0 LIMIT 1", sql:getPrefix(), id) then return false end
	return not CriminalRecord.getFugitive(id)
end

-- Son suçun üstünden geçen gün; hiç yoksa nil
function CriminalRecord.getCleanDays(id)
	local row = sql:queryFetchSingle("SELECT Date FROM ??_criminal_records WHERE PlayerId = ? ORDER BY Id DESC LIMIT 1", sql:getPrefix(), id)
	return row and math.floor((simdi() - row.Date) / 86400) or nil
end

function CriminalRecord.clear(id)
	if CriminalRecord.getFugitive(id) then return false end
	sql:queryExec("UPDATE ??_criminal_records SET Cleared = 1 WHERE PlayerId = ?", sql:getPrefix(), id)
	return true
end

function CriminalRecord.getFugitive(id)
	return sql:queryFetchSingle("SELECT * FROM ??_fugitives WHERE PlayerId = ?", sql:getPrefix(), id)
end

-- Hâkim ----------------------------------------------------------------------

-- secenek: teslim (kendi geldi), kacti (yakalanırken oyundan çıktı), polis (kişi)
-- Dönen: dakika, suç adları
function Mahkeme.yargila(player, secenek)
	secenek = secenek or {}
	local id, wanted = player:getId(), math.max(1, player:getWanteds())
	local suclar = player.m_SucAdlari or {}
	if #suclar == 0 then
		for _, suc in pairs(player:getCrimes()) do
			if type(suc) == "table" and suc.text then suclar[#suclar + 1] = suc.text end
		end
	end
	if #suclar == 0 then suclar = {("%d yıldızla aranma"):format(wanted)} end

	local dakika = HAPIS.enAz + (wanted - 1) * (HAPIS.enCok - HAPIS.enAz) / (MAX_WANTED_LEVEL - 1)
	-- Son 7 gündeki her sabıka %10, en çok %30
	local tekrar = sql:queryFetchSingle("SELECT COUNT(*) AS n FROM ??_criminal_records WHERE PlayerId = ? AND Date > ?", sql:getPrefix(), id, simdi() - 7 * 86400)
	dakika = dakika * (1 + math.min(0.3, 0.1 * (tekrar and tekrar.n or 0)))
	if secenek.teslim then dakika = dakika * 0.75 end
	if secenek.kacti then dakika = dakika * 1.25 end

	if FakeId and FakeId.getActive and FakeId.getActive(player) then
		dakika = dakika + 5
		suclar[#suclar + 1] = "Sahte kimlik"
	end
	dakika = dakika * Informant.cezaCarpani(id)
	dakika = math.max(HAPIS.enAz, math.min(HAPIS.enCok, dakika))

	local firar = CriminalRecord.getFugitive(id)
	if firar then
		dakika = math.min(HAPIS.enCokKacak, math.max(dakika, firar.Minutes * HAPIS.kacakCarpani))
		suclar[#suclar + 1] = "Hapisten kaçma"
		sql:queryExec("DELETE FROM ??_fugitives WHERE PlayerId = ?", sql:getPrefix(), id)
	end
	dakika = math.floor(dakika + 0.5)

	sql:queryExec("INSERT INTO ??_criminal_records (PlayerId, OfficerId, Crimes, Wanteds, Minutes, Date) VALUES (?, ?, ?, ?, ?, ?)", sql:getPrefix(),
		id, secenek.polis and secenek.polis:getId() or 0, table.concat(suclar, ", "), wanted, dakika, simdi())

	player.m_SucAdlari = nil
	local row = StateCareer.get(id)
	if row.OfficerWanteds > 0 then
		row.OfficerWanteds = 0
		StateCareer.save(id)
	end
	return dakika, suclar
end
