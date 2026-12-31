-- Destek talepleri ekranı: /report, /tickets, /bug ve F1 > Yardım (sunucu: server/classes/Arayuz/Destek.lua)
Destek = {}
addRemoteEvents{"destek:veri"}

local TURLER = {{"hata", "Oyun hatası"}, {"oyuncu", "Oyuncu şikâyeti"}, {"kayip", "Kayıp eşya ya da para"}, {"soru", "Soru"}}
local DURUM = {[0] = "Bekliyor", "Cevaplandı", "Kapandı"}
local veri, sekme, istek = {kendi = {}, simdi = 0}, 1, false

local function turAdi(tur)
	for _, t in ipairs(TURLER) do if t[1] == tur then return t[2] end end
	return tur
end

local function once(zaman)
	local dk = math.max(0, math.floor((veri.simdi - zaman) / 60))
	if dk < 1 then return "az önce" elseif dk < 60 then return dk .. " dk önce" elseif dk < 1440 then return math.floor(dk / 60) .. " saat önce" end
	return math.floor(dk / 1440) .. " gün önce"
end

local function ciz()
	local satirlar, tuslar, gelen = {}, nil, sekme == 2 and veri.acik
	for i, t in ipairs(gelen or veri.kendi) do
		local degerler = {{"Durum", DURUM[t.State or 0]}, {"Yazıldı", once(t.Time)}}
		if gelen then degerler = {{"Yazan", t.Name}, {"Yer", t.Position}, {"Yazıldı", once(t.Time)}} end
		if t.Answer and t.Answer ~= "" then degerler[#degerler + 1] = {"Cevap", t.Answer} end
		satirlar[i] = {id = tostring(t.Id), ad = gelen and t.Name or turAdi(t.Kind), alt = gelen and turAdi(t.Kind) or nil, sag = gelen and once(t.Time) or DURUM[t.State], soluk = not gelen and t.State ~= 0 or nil,
			ayrinti = {metin = t.Text, degerler = degerler}}
	end
	if gelen then tuslar = {{k = "Enter", e = "Cevapla", is = "cevapla"}, {k = "r", e = "Kapat", is = "kapat", tut = 700}}
	else tuslar = {{k = "Enter", e = "Yeni talep", is = "yeni", bos = true}, {k = "r", e = "Geri çek", is = "kapat", tut = 700}} end
	Arayuz.ac("liste", {ad = "destek", yer = "orta", baslik = "Destek", sekmeler = veri.acik and {"Taleplerim", ("Bekleyenler (%d)"):format(#veri.acik)} or nil, sekme = sekme,
		satirlar = satirlar, bos = gelen and "Bekleyen talep yok." or "Henüz talep yazmadın. Hata, şikâyet ya da sorularını buradan yetkililere iletirsin.", tuslar = tuslar}, Destek.dinle)
end

function Destek.ac()
	sekme, istek = 1, true
	triggerServerEvent("destek:sor", localPlayer)
end

addEventHandler("destek:veri", root, function(kendi, acik, simdi)
	veri = {kendi = kendi, acik = acik, simdi = simdi}
	if istek and acik and #acik > 0 then sekme = 2 end
	if not acik then sekme = 1 end
	if istek or Destek.m_Acik then istek, Destek.m_Acik = false, true ciz() end
end)

-- Formdan vazgeçilince listeye dönülür
local function donus(eylem, v)
	if eylem == "kapandi" and not v.devam and not v.cevap then Destek.m_Acik = true setTimer(ciz, 100, 1) end
end

local function yaz()
	Arayuz.ac("form", {ad = "destek.yaz", baslik = "Yeni talep", gonder = "Gönder", alanlar = {
		{id = "tur", ad = "Konu", tur = "secim", secenekler = TURLER},
		{id = "metin", ad = "Ne oldu?", tur = "yazi", en_az = 10, en_cok = 240}
	}, ["not"] = "Bulunduğun yer talebe kendiliğinden eklenir."}, function(eylem, v)
		if eylem == "gonder" then istek = true triggerServerEvent("destek:yaz", localPlayer, v.tur, v.metin) else donus(eylem, v) end
	end)
end

local function cevapla(t)
	Arayuz.ac("form", {ad = "destek.cevap", baslik = t.Name .. " için cevap", metin = t.Text, gonder = "Gönder",
		alanlar = {{id = "metin", ad = "Cevap", tur = "yazi", en_az = 2, en_cok = 240}}}, function(eylem, v)
		if eylem == "gonder" then istek = true triggerServerEvent("destek:cevapla", localPlayer, t.Id, v.metin) else donus(eylem, v) end
	end)
end

function Destek.dinle(eylem, v)
	if eylem == "kapandi" then Destek.m_Acik = false return end
	if eylem == "sekme" then sekme = v.sekme return ciz() end
	if eylem == "yeni" then Destek.m_Acik = false return yaz() end
	local talep
	for _, t in ipairs(sekme == 2 and veri.acik or veri.kendi) do if tostring(t.Id) == tostring(v.id) then talep = t end end
	if not talep then return end
	if eylem == "cevapla" then Destek.m_Acik = false cevapla(talep)
	elseif eylem == "kapat" and (talep.State or 0) == 0 then triggerServerEvent("destek:kapat", localPlayer, talep.Id) end
end
