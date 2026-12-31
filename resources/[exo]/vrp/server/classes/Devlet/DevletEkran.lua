-- Sunucunun açtığı sade ekranlar. İçeriği sunucu yazar, istemci yalnız gösterir ve seçimi geri yollar.
-- Seçim, gönderilen ekranda gerçekten varsa kabul edilir; yetki ve tutarı çağıran kod yeniden denetler.
DevletEkran = {}
addRemoteEvents{"devletEkranCevap", "devletEkranKapandi"}

local sayac = 0

local function ac(player, tur, spec, fn, kapandi)
	sayac = sayac + 1
	player.m_DevletEkran = {no = sayac, tur = tur, spec = spec, fn = fn, kapandi = kapandi}
	player:triggerEvent("devletEkranAc", sayac, tur, spec)
end

-- spec: {baslik=, alt=, satirlar={{id=, ad=, alt=, sag=, kapali=, metin=}}, tuslar={{is=, e=, bos=true}}}
-- tuslar içindeki bos=true, satır seçmeden de basılabilen düğmedir. fn(player, is, id)
function DevletEkran.liste(player, spec, fn, kapandi) ac(player, "liste", spec, fn, kapandi) end

-- spec: {baslik=, metin=, alanlar={{id=, ad=, tur="yazi"|"sayi"|"secim", secenek={{id, ad}}}}, gonder=}. fn(player, degerler)
function DevletEkran.form(player, spec, fn, kapandi) ac(player, "form", spec, fn, kapandi) end

-- spec: {baslik=, metin=, evet=, hayir=}. fn(player)
function DevletEkran.onay(player, spec, fn, kapandi) ac(player, "onay", spec, fn, kapandi) end

function DevletEkran.kapat(player)
	if player.m_DevletEkran then
		player.m_DevletEkran = nil
		player:triggerEvent("devletEkranKapat")
	end
end

local function formTemizle(spec, veri)
	local sonuc = {}
	for _, alan in ipairs(spec.alanlar) do
		local deger = veri[alan.id]
		if alan.tur == "sayi" then
			deger = tonumber(deger)
			if not deger or deger ~= deger or deger < 0 or deger > 100000000 then return false end
			sonuc[alan.id] = math.floor(deger)
		elseif alan.tur == "secim" then
			local var = false
			for _, s in ipairs(alan.secenek) do
				if s[1] == deger then var = true end
			end
			if not var then return false end
			sonuc[alan.id] = deger
		else
			if type(deger) ~= "string" then return false end
			deger = deger:gsub("[%c#]", ""):gsub("^%s+", ""):gsub("%s+$", "")
			if deger == "" then return false end
			sonuc[alan.id] = utfSub(deger, 1, 60)
		end
	end
	return sonuc
end

addEventHandler("devletEkranCevap", root, function(no, is, veri)
	if not client then return end
	local ekran = client.m_DevletEkran
	if not ekran or ekran.no ~= no then return end

	if ekran.tur == "liste" then
		local tus
		for _, t in ipairs(ekran.spec.tuslar) do
			if t.is == is then tus = t end
		end
		if not tus then return end
		local id
		if not tus.bos then
			for _, satir in ipairs(ekran.spec.satirlar) do
				if satir.id == veri and not satir.kapali then id = satir.id end
			end
			if id == nil then return end
		end
		client.m_DevletEkran = nil
		ekran.fn(client, is, id)
	elseif ekran.tur == "form" then
		if type(veri) ~= "table" then return end
		local degerler = formTemizle(ekran.spec, veri)
		if not degerler then
			client:sendError("Alanları doğru doldur.")
			return
		end
		client.m_DevletEkran = nil
		ekran.fn(client, degerler)
	elseif ekran.tur == "onay" then
		client.m_DevletEkran = nil
		ekran.fn(client)
	end
	-- Yeni ekran açılmadıysa eskisi kapanır
	if isElement(client) and not client.m_DevletEkran then
		client:triggerEvent("devletEkranKapat", no)
	end
end)

addEventHandler("devletEkranKapandi", root, function(no)
	if not client then return end
	local ekran = client.m_DevletEkran
	if ekran and ekran.no == no then
		client.m_DevletEkran = nil
		if ekran.kapandi then ekran.kapandi(client) end
	end
end)
