-- Muhbirlik ve baskın delili. Bilgi veren tutuklunun adı kimseye gösterilmez.
Informant = {}
RaidEvidence = {}
StateVars = {}

local function simdi() return getRealTime().timestamp end

function StateVars.get(ad)
	local row = sql:queryFetchSingle("SELECT Value FROM ??_state_vars WHERE Name = ?", sql:getPrefix(), ad)
	return row and tonumber(row.Value) or 0
end

function StateVars.set(ad, deger)
	sql:queryExec("REPLACE INTO ??_state_vars (Name, Value) VALUES (?, ?)", sql:getPrefix(), ad, tostring(deger))
end

function RaidEvidence.get() return StateVars.get("delil") end

function RaidEvidence.add(puan, sebep)
	puan = math.floor(tonumber(puan) or 0)
	if puan == 0 then return end
	local once = RaidEvidence.get()
	local yeni = math.max(0, math.min(100, once + puan))
	StateVars.set("delil", yeni)
	if once < BASKIN.delil and yeni >= BASKIN.delil then
		FactionState:getSingleton():sendShortMessage("Yeraltı baskını için yeterli delil toplandı. Savcıdan izin istenebilir.")
	end
end

-- Muhbirlik ------------------------------------------------------------------

Informant.TUR = {
	kapi = {ad = "Yeraltı kapısı", soru = "Kapının olduğu bölge"},
	depo = {ad = "Çete deposu", soru = "Deponun olduğu bölge"},
	sahteci = {ad = "Sahte kimlikçi", soru = "Sahtecinin adı"},
}

function Informant.bekleyen(id)
	return sql:queryFetchSingle("SELECT Id FROM ??_informant_tips WHERE PlayerId = ? AND Status = 'bekliyor' AND Date > ?", sql:getPrefix(), id, simdi() - HAPIS.muhbirSuresi)
end

function Informant.form(player)
	if Informant.bekleyen(player:getId()) then return end
	DevletEkran.form(player, {baslik = "Muhbirlik", metin = "Bilgin 24 saat içinde doğrulanırsa cezan iner. Yanlışsa artar. Adını kimse öğrenmez.",
		alanlar = {
			{id = "tur", ad = "Bilgi", tur = "secim", secenek = {{"kapi", "Yeraltı kapısı (bölge adı)"}, {"depo", "Çete deposu (bölge adı)"}, {"sahteci", "Sahte kimlikçi (kişi adı)"}}},
			{id = "bilgi", ad = "Bölge ya da kişi", tur = "yazi"},
		}, gonder = "Bildir"}, function(p, v)
		if not Hapis.icerideMi(p) or Informant.bekleyen(p:getId()) then return end
		sql:queryExec("INSERT INTO ??_informant_tips (PlayerId, Kind, Info, Date) VALUES (?, ?, ?, ?)", sql:getPrefix(), p:getId(), v.tur, v.bilgi, simdi())
		p:sendSuccess("Bilgi ekiplere iletildi.")
		FactionState:getSingleton():sendShortMessage(("Yeni muhbir bilgisi: %s, %s"):format(Informant.TUR[v.tur].ad, v.bilgi))
	end)
end

function Informant.liste()
	return sql:queryFetch("SELECT * FROM ??_informant_tips WHERE Status = 'bekliyor' AND Date > ? ORDER BY Id DESC LIMIT 20", sql:getPrefix(), simdi() - HAPIS.muhbirSuresi) or {}
end

local function ayni(a, b) return utf8.lower(a) == utf8.lower(b) end

-- Bölgede gerçekten kapı ya da çete mülkü var mı?
local function bolgedeVar(tur, bolge)
	if tur == "kapi" then
		if not Underworld then return false end
		for _, g in pairs(Underworld:getSingleton():getGates() or {}) do
			if ayni(getZoneName(g.x, g.y, g.z), bolge) then return true end
		end
	else
		for _, mulk in pairs(GroupPropertyManager:getSingleton().Map) do
			local grup = mulk:getOwner()
			if grup and type(grup) == "table" and grup:getType() == "Gang" and isElement(mulk.m_Pickup) then
				local x, y, z = getElementPosition(mulk.m_Pickup)
				if ayni(getZoneName(x, y, z), bolge) then return true end
			end
		end
	end
	return false
end

-- Görevli bilgiyi yerinde doğrular. Doğruluğa sunucu karar verir.
function Informant.dogrula(polis, id)
	local tip = sql:queryFetchSingle("SELECT * FROM ??_informant_tips WHERE Id = ? AND Status = 'bekliyor'", sql:getPrefix(), id)
	if not tip or tip.Date < simdi() - HAPIS.muhbirSuresi then return polis:sendError("Bu bilginin süresi doldu.") end
	local dogru
	if tip.Kind == "sahteci" then
		local kisi = Account.getIdFromName(tip.Info)
		dogru = kisi and FakeId and FakeId.isForger and FakeId.isForger(kisi) and true or false
	else
		if polis:getInterior() ~= 0 or not ayni(getElementZoneName(polis), tip.Info) then
			return polis:sendError(("Doğrulamak için %s bölgesine gitmelisin."):format(tip.Info))
		end
		dogru = bolgedeVar(tip.Kind, tip.Info)
	end
	sql:queryExec("UPDATE ??_informant_tips SET Status = ? WHERE Id = ?", sql:getPrefix(), dogru and "dogru" or "yanlis", id)
	if dogru then
		RaidEvidence.add(10, "Muhbir bilgisi")
		polis:sendSuccess("Bilgi doğru çıktı, delil dosyasına eklendi.")
		DevletKazanc.ode(polis, "ihbar", {})
		FactionEvil:getSingleton():sendWarning("Polise içeriden bilgi sızdı.", "Sızıntı", false)
	else
		polis:sendInfo("Bilgi asılsız çıktı.")
		StateCareer.addTask(polis)
	end

	-- Muhbir hâlâ içerideyse ceza hemen değişir, değilse bir sonraki cezaya yansır
	local muhbir = Player.getFromId(tip.PlayerId)
	if muhbir and Hapis.icerideMi(muhbir) then
		sql:queryExec("UPDATE ??_informant_tips SET Applied = 1 WHERE Id = ?", sql:getPrefix(), id)
		local ceza = Hapis.ceza(muhbir)
		if dogru then
			muhbir:sendSuccess("Verdiğin bilgi doğru çıktı, cezan indi.")
			Hapis.azalt(muhbir, math.floor(ceza.Minutes * 60 * HAPIS.muhbirIndirimi))
		else
			muhbir:sendError("Verdiğin bilgi yanlış çıktı, cezan arttı.")
			Hapis.azalt(muhbir, -math.floor(ceza.Minutes * 60 * HAPIS.muhbirCezasi))
		end
	end
end

function Informant.cezaCarpani(id)
	local rows = sql:queryFetch("SELECT Id, Status FROM ??_informant_tips WHERE PlayerId = ? AND Applied = 0 AND Status IN ('dogru', 'yanlis')", sql:getPrefix(), id) or {}
	local carpan = 1
	for _, r in ipairs(rows) do
		carpan = carpan * (r.Status == "dogru" and 1 - HAPIS.muhbirIndirimi or 1 + HAPIS.muhbirCezasi)
		sql:queryExec("UPDATE ??_informant_tips SET Applied = 1 WHERE Id = ?", sql:getPrefix(), r.Id)
	end
	return math.max(0.5, math.min(1.5, carpan))
end
