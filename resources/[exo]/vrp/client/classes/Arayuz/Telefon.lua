-- Telefon: rehber, mesaj, arama, banka, taksi, ilan, hal, haber, 112. Ekran arayuz/ui/js/elde.js içinde, sunucusu server/classes/Arayuz/Telefon.lua.
-- eXo'nun Phone sınıfı arkada kalır: açık/kapalı durumu ve zil sesi onundur, arama olayları (AppCall) arayuz çalışırken buraya yönlenir.
Telefon = {Acik = false}
addRemoteEvents{"telefon:veri", "telefon:mesajgitti", "telefon:mesajgeldi", "telefon:okunmamis", "telefon:aramasonucu", "telefon:parageldi", "telefon:taksionay", "telefon:yolculuk"}

local GUN = {[0] = "Pazar", "Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi"}
local AY = {[0] = "Oca", "Şub", "Mar", "Nis", "May", "Haz", "Tem", "Ağu", "Eyl", "Eki", "Kas", "Ara"}
local ZIL_SURESI = 25000 -- bu kadar çalar, açılmazsa cevapsız sayılır

local veri, arama, zilZamani, sonKonum = {mesajlar = {}}, nil, nil, 0
local davetler, davetSira = {}, 0

local function tus() return utf8.upper(tostring(core:get("KeyBindings", "KeyTogglePhone", "u"))) end

-- ---- Rehber: eXo'nun ayar dosyasındaki listesi, {ad, numara} ----
local function rehber()
	local l = {}
	for _, k in pairs(fromJSON(core:get("ContactList", "Players", "[ [ ] ]")) or {}) do
		if k[1] and tonumber(k[2]) then l[#l + 1] = {ad = tostring(k[1]), no = tonumber(k[2])} end
	end
	table.sort(l, function(a, b) return turkceOnce(a.ad, b.ad) end)
	return l
end

local function rehberYaz(l)
	local j = {}
	for i, k in ipairs(l) do j[i] = {k.ad, k.no} end
	core:set("ContactList", "Players", toJSON(j))
end

function Telefon.isim(no)
	no = tonumber(no)
	if not no then return "Gizli numara" end
	for _, k in ipairs(rehber()) do if k.no == no then return k.ad end end
	for _, k in ipairs(veri.kurumlar or {}) do if k.no == no then return k.ad end end
	return (tostring(no):gsub("(%d%d%d)(%d%d%d)", "%1 %2"))
end

-- ---- Zaman yazıları ----
local function saati(z)
	local t, s = getRealTime(z), getRealTime()
	if t.yearday == s.yearday and t.year == s.year then return ("%02d:%02d"):format(t.hour, t.minute) end
	if s.timestamp - z < 172800 then return "dün" end
	return t.monthday .. " " .. AY[t.month]
end

local function once(z)
	local d = math.max(0, math.floor((getRealTime().timestamp - z) / 60))
	return d < 1 and "şimdi" or d < 60 and d .. " dk" or d < 1440 and math.floor(d / 60) .. " sa" or math.floor(d / 1440) .. " gün"
end

-- ---- Ekrana giden biçim ----
local function mesajlar()
	local l = {}
	for i, m in ipairs(veri.mesajlar) do l[i] = {no = m.no, kim = Telefon.isim(m.no), saat = saati(m.zaman), yeni = m.yeni, y = m.y} end
	return l
end

local function ekran()
	local t = getRealTime()
	local haberler, haller, taksiler = {}, {}, {}
	for i, h in ipairs(veri.haberler or {}) do haberler[i] = {m = h.metin, ne = once(h.zaman)} end
	for i, h in ipairs(veri.haller or {}) do haller[i] = {ad = h.ad, ne = once(h.zaman), fiyat = h.fiyat} end
	for i, x in ipairs(veri.taksiler or {}) do taksiler[i] = {id = x.id, ad = x.ad, sure = x.sure .. " dk"} end
	return {
		saat = ("%02d:%02d"):format(t.hour, t.minute), tarih = GUN[t.weekday], no = veri.no or false, banka = veri.banka or 0, hareketler = veri.hareketler or {},
		rehber = rehber(), kurumlar = veri.kurumlar or {}, mesajlar = mesajlar(), davetler = davetler, ilanlar = veri.ilanlar or {}, haberler = haberler, haller = haller, taksiler = taksiler,
		ayar = {acik = Phone:getSingleton():isOn() and true or false, zil = core:get("Phone", "Zil", true) and true or false},
		arama = arama and {kim = arama.kim, yuz = arama.yuz, hal = arama.hal, ["not"] = arama.neden, sesli = arama.sesli} or false
	}
end

local function yenile(alan)
	if not Telefon.Acik then return end
	local e = ekran()
	Arayuz.guncelle("telefon", alan and {[alan] = e[alan]} or e)
end

-- ---- Arama ----
local function zil(cal)
	if isTimer(zilZamani) then killTimer(zilZamani) end
	local uygulama = Phone:getSingleton():getAppByClass(AppCall)
	uygulama:playRingSound(false)
	if cal and core:get("Phone", "Zil", true) then uygulama:playRingSound(true, false, "player") end
end

local function bitir(neden)
	zil(false)
	if not arama then return end
	arama.hal, arama.neden = "bitti", neden
	local bu = arama
	yenile("arama")
	setTimer(function()
		if arama == bu then
			arama = nil
			yenile("arama")
		end
	end, 2200, 1)
end

local function kapatArama()
	if not arama then return end
	if arama.hal == "bitti" then
		arama = nil
		return yenile("arama")
	end
	if arama.hal == "geliyor" then
		triggerServerEvent("callBusy", root, arama.oyuncu)
	elseif isElement(arama.oyuncu) then
		triggerServerEvent("callReplace", root, arama.oyuncu)
	elseif arama.kurum then
		triggerServerEvent("callAbbortSpecial", localPlayer)
	end
	bitir("Görüşme bitti")
end

function Telefon.ara(no, ad)
	if arama then return end
	if not Phone:getSingleton():isOn() then return Arayuz.bildirim("Telefonun kapalı, ayarlardan aç.", "uyari") end
	arama = {kim = ad or Telefon.isim(no), hal = "araniyor", no = tonumber(no)}
	yenile("arama")
	triggerServerEvent("telefon:ara", localPlayer, no)
end

addEventHandler("telefon:aramasonucu", root, function(sonuc, bilgi)
	if not arama or arama.hal ~= "araniyor" then return end
	if sonuc == "kurum" then
		arama.kurum, arama.kim = true, bilgi ~= "" and bilgi or arama.kim
		triggerServerEvent("callStartSpecial", root, arama.no)
		yenile("arama")
	elseif isElement(sonuc) then
		arama.oyuncu = sonuc
		triggerServerEvent("callStart", root, sonuc, false, core:getConfig():get("Phone", "ShowSkin", true))
	else
		bitir(bilgi)
	end
end)

local function gorusme(kisi, yuz)
	zil(false)
	arama = arama or {}
	arama.oyuncu, arama.hal, arama.basladi = kisi, "gorusme", getTickCount()
	arama.kim = arama.kurum and arama.kim or arama.kim or Telefon.isim(kisi:getPublicSync("PhoneNumber"))
	if yuz then arama.yuz = kisi:getModel() end
	yenile("arama")
end

-- eXo'nun AppCall olayları. true dönerse eXo'nun kendi penceresi açılmaz.
function Telefon.aramaOlayi(ne, kisi, _, yuz)
	if not Arayuz.hazir() then return false end
	if ne == "gelen" then
		arama = {kim = Telefon.isim(kisi:getPublicSync("PhoneNumber")), oyuncu = kisi, hal = "geliyor", yuz = yuz and kisi:getModel() or nil}
		zil(true)
		zilZamani = setTimer(function()
			if arama and arama.hal == "geliyor" then
				Arayuz.bildirim("Cevapsız arama: " .. arama.kim, "uyari")
				kapatArama()
			end
		end, ZIL_SURESI, 1)
		if Telefon.Acik then yenile("arama") else Arayuz.bildirim(("%s arıyor. %s ile telefonunu aç."):format(arama.kim, tus()), "bilgi") end
	elseif ne == "acildi" then
		gorusme(kisi, yuz)
		if not Telefon.Acik then Arayuz.bildirim(arama.kim .. " ile görüşüyorsun.", "iyi") end
	elseif arama then
		if arama.hal == "geliyor" and ne == "kapandi" then Arayuz.bildirim("Cevapsız arama: " .. arama.kim, "uyari") end
		if arama.hal ~= "bitti" then bitir(ne == "mesgul" and arama.hal == "araniyor" and "Meşgul" or arama.hal == "araniyor" and "Ulaşılamıyor" or "Görüşme bitti") end
	end
	return true
end

-- ---- Mesajlar ----
local function mesajEkle(no, ben, metin, zaman)
	local sira, k
	for i, m in ipairs(veri.mesajlar) do if m.no == no then sira, k = i, m end end
	if sira then table.remove(veri.mesajlar, sira) else k = {no = no, y = {}} end
	k.zaman, k.yeni = zaman, not ben
	k.y[#k.y + 1] = {ben and 1 or 0, metin}
	table.insert(veri.mesajlar, 1, k)
	yenile("mesajlar")
end
addEventHandler("telefon:mesajgitti", root, function(no, metin, zaman) mesajEkle(no, true, metin, zaman) end)
addEventHandler("telefon:mesajgeldi", root, function(no, metin, zaman)
	mesajEkle(no, false, metin, zaman)
	if not Telefon.Acik then Arayuz.bildirim(Telefon.isim(no) .. ": " .. metin, "bilgi") end
	playSoundFrontEnd(42)
end)
addEventHandler("telefon:okunmamis", root, function(n)
	setTimer(function() Arayuz.bildirim(("Okunmamış %d mesajın var. Telefon: %s"):format(n, tus()), "bilgi") end, 8000, 1)
end)

-- ---- Davetler (taraf, şirket, grup): eXo bunları telefonun panosuna yazıyordu ----
function Telefon.davet(ad, metin, evet, hayir)
	davetSira = davetSira + 1
	davetler[#davetler + 1] = {id = davetSira, ad = ad, metin = metin}
	Telefon.m_Davet = Telefon.m_Davet or {}
	Telefon.m_Davet[davetSira] = {evet, hayir}
	yenile("davetler")
	Arayuz.bildirim(("%s Telefonunda, mesajlarda cevapla."):format(metin), "bilgi")
end

local function davetCevap(id, kabul)
	local d = Telefon.m_Davet and Telefon.m_Davet[id]
	if not d then return end
	d[kabul and 1 or 2]()
	Telefon.m_Davet[id] = nil
	for i, x in ipairs(davetler) do if x.id == id then table.remove(davetler, i) break end end
	yenile("davetler")
end

-- ---- Yazı isteyen işler: form açılır, bitince telefon kaldığı sayfaya döner ----
local function form(ad, tanim, sayfa, fn)
	tanim.ad = "telefon." .. ad
	Arayuz.ac("form", tanim, function(eylem, v)
		if eylem == "gonder" then
			fn(v)
			setTimer(Telefon.ac, 150, 1, sayfa)
		elseif eylem == "kapandi" and not v.devam and not v.cevap then
			setTimer(Telefon.ac, 100, 1, sayfa)
		end
	end)
end

local function gonder(olay, ...) triggerServerEvent("telefon:" .. olay, localPlayer, ...) end

local IS = {}
function IS.ara(v) Telefon.ara(v.no) end
function IS.cevapla()
	if not arama or arama.hal ~= "geliyor" or not isElement(arama.oyuncu) then return end
	triggerServerEvent("callAnswer", root, arama.oyuncu, isVoiceEnabled(), core:getConfig():get("Phone", "ShowSkin", true))
	gorusme(arama.oyuncu)
end
IS.reddet, IS.bitir = kapatArama, kapatArama
function IS.konum()
	if getTickCount() - sonKonum < 10000 then return Arayuz.bildirim("Konumunu on saniyede bir gönderebilirsin.", "uyari") end
	sonKonum = getTickCount()
	triggerServerEvent("callSendLocation", root)
end
function IS.mesaj(v) gonder("mesaj", v.no, v.metin) end
function IS.okundu(v)
	for _, m in ipairs(veri.mesajlar) do if m.no == v.no then m.yeni = false end end
	gonder("okundu", v.no)
end
function IS.davet(v) davetCevap(v.id, v.kabul) end
function IS.kisiekle()
	form("kisi", {baslik = "Rehbere ekle", gonder = "Kaydet", alanlar = {{id = "ad", ad = "Ad", tur = "yazi", en_az = 2, en_cok = 24}, {id = "no", ad = "Numara", tur = "yazi", en_az = 3, en_cok = 9}}}, "rehber", function(v)
		local no, l = tonumber((v.no:gsub("%s", ""))), rehber()
		if not no then return Arayuz.bildirim("Numara yalnız rakamlardan oluşur.", "kotu") end
		for i = #l, 1, -1 do if l[i].no == no then table.remove(l, i) end end
		l[#l + 1] = {ad = v.ad, no = no}
		rehberYaz(l)
	end)
end
function IS.kisisil(v)
	local l = rehber()
	for i = #l, 1, -1 do if l[i].no == v.no then table.remove(l, i) end end
	rehberYaz(l)
	yenile("rehber")
end
function IS.para(v)
	local alanlar = {{id = "tutar", ad = "Tutar", tur = "sayi", para = 1, en_az = 1, en_cok = math.max(1, veri.banka or 1), adim = 100, deger = 100}}
	if not v.no then table.insert(alanlar, 1, {id = "no", ad = "Numara", tur = "yazi", en_az = 3, en_cok = 9}) end
	form("para", {baslik = v.ad and v.ad .. " kişisine para gönder" or "Para gönder", metin = "Banka hesabından gider, geri alınamaz.", gonder = "Gönder", tut = 700, alanlar = alanlar}, "banka", function(c)
		gonder("para", v.no or tonumber((c.no:gsub("%s", ""))), c.tutar)
	end)
end
function IS.taksi(v)
	if not v.durak then return gonder("taksi", {sofor = v.id}) end
	Sehir.sec(function(x, y)
		gonder("taksi", {x = x, y = y})
		return true
	end)
end
function IS.ilanver()
	form("ilan", {baslik = "İlan ver", metin = ("%d $, %d gün yayında kalır."):format(TELEFON_ILAN_UCRETI, TELEFON_ILAN_SURESI), gonder = "Yayınla",
		alanlar = {{id = "baslik", ad = "Başlık", tur = "yazi", en_az = 3, en_cok = 40}, {id = "metin", ad = "Metin", tur = "yazi", en_az = 3, en_cok = 160}}}, "ilan", function(v) gonder("ilan", v.baslik, v.metin) end)
end
function IS.ilansil(v) gonder("ilansil", v.id) end
function IS.acil(v)
	form("acil", {baslik = "112 Acil", metin = "Yerin kendiliğinden gider.", gonder = "Çağır", alanlar = {{id = "metin", ad = "Ne oldu?", tur = "yazi", en_az = 3, en_cok = 120}}}, nil, function(c) gonder("acil", v.birim, c.metin) end)
end
function IS.ayar(v)
	if v.ad == "zil" then return core:set("Phone", "Zil", v.deger) end
	Phone:getSingleton().m_PhoneOn = v.deger
	core:getConfig():set("Phone", "On", v.deger)
	triggerServerEvent("setPhoneStatus", localPlayer, v.deger)
end

-- ---- Açma kapama ----
function Telefon.ac(sayfa, kisi)
	if isPedDead(localPlayer) then return end
	Telefon.Acik = true
	local e = ekran()
	e.sayfa, e.kisi = sayfa or false, kisi or false
	Arayuz.ac("telefon", e, function(eylem, v)
		if eylem == "kapandi" then
			Telefon.Acik = false
			if arama and arama.hal ~= "bitti" and not v.devam then Arayuz.bildirim(("Görüşme sürüyor. Telefon: %s"):format(tus()), "bilgi") end
		elseif IS[eylem] then
			IS[eylem](v)
		end
	end)
	gonder("sor")
end

function Telefon.toggle()
	if Telefon.Acik then return Arayuz.kapat("telefon") end
	if Arayuz.bosMu() then Telefon.ac() end
end

addEventHandler("telefon:veri", root, function(yeni)
	veri = yeni
	yenile()
end)
addEventHandler("telefon:parageldi", root, function(no, tutar)
	Arayuz.bildirim(("%s sana %s $ gönderdi."):format(Telefon.isim(no), convertNumber(tutar)), "iyi")
	if Telefon.Acik then gonder("sor") end
end)
addEventHandler("telefon:taksionay", root, function(t)
	Arayuz.ac("onay", {ad = "telefon.taksi", baslik = "Durak taksisi", metin = ("%s, %s $. Yol yaklaşık %d dakika. Ücret binince alınır."):format(t.yer, convertNumber(t.ucret), t.dakika or 1), evet = "Taksiyi çağır"}, function(eylem)
		if eylem == "evet" then gonder("taksi", {x = t.x, y = t.y, onay = true}) end
	end)
end)
addEventHandler("telefon:yolculuk", root, function() Arayuz.bildirim("Taksi yola çıktı, birazdan burada. Haritada sarı işaret.", "iyi") end)
