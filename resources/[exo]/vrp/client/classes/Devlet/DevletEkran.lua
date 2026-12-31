-- Sunucunun açtığı liste, form ve onay ekranları.
-- arayuz resource'u çalışıyorsa onunla, yoksa eXo'nun kendi pencereleriyle gösterir.
DevletEkran = {}
addRemoteEvents{"devletEkranAc", "devletEkranKapat"}
addEvent("onArayuz", false)

local AD = "devlet"
local acik			-- {no, tur, spec, pencere | arayuz}

local function arayuz()
	local r = getResourceFromName("arayuz")
	return r and getResourceState(r) == "running" and r or nil
end

local function kapat(bildir)
	local e = acik
	if not e then return end
	acik = nil
	if isTimer(e.zaman) then killTimer(e.zaman) end
	if e.arayuz then
		local r = arayuz()
		if r then call(r, "kapat", AD) end
	elseif e.pencere then
		e.pencere.m_Sessiz = true
		delete(e.pencere)
	end
	if bildir then triggerServerEvent("devletEkranKapandi", localPlayer, e.no) end
end

local function cevapla(is, veri)
	if acik then triggerServerEvent("devletEkranCevap", localPlayer, acik.no, is, veri) end
end

-- arayuz ---------------------------------------------------------------------

local TUSLAR = {"Enter", "Backspace", "Delete"}

local function arayuzAc(r, tur, spec)
	if tur == "liste" then
		local satirlar, tuslar = {}, {}
		for i, s in ipairs(spec.satirlar) do
			satirlar[i] = {id = s.id, ad = s.ad, alt = s.alt, sag = s.sag, kapali = s.kapali, ayrinti = s.metin and {metin = s.metin} or nil}
		end
		for i, t in ipairs(spec.tuslar) do tuslar[i] = {k = TUSLAR[i], e = t.e, is = t.is, bos = t.bos} end
		return call(r, "ac", "liste", {ad = AD, yer = "orta", baslik = spec.baslik, alt = spec.alt, satirlar = satirlar, tuslar = tuslar, sure = spec.sure})
	elseif tur == "form" then
		local alanlar = {}
		for i, a in ipairs(spec.alanlar) do
			alanlar[i] = {id = a.id, ad = a.ad, tur = a.tur, secenek = a.secenek, deger = a.tur == "secim" and a.secenek[1][1] or ""}
		end
		return call(r, "ac", "form", {ad = AD, baslik = spec.baslik, metin = spec.metin, alanlar = alanlar, gonder = spec.gonder, kalsin = true})
	end
	return call(r, "ac", "onay", {ad = AD, baslik = spec.baslik, metin = spec.metin, evet = spec.evet})
end

addEventHandler("onArayuz", root, function(ad, eylem, veri)
	if ad ~= AD or not acik or not acik.arayuz then return end
	veri = type(veri) == "table" and veri or {}
	-- acildi'den önce gelen kapandi bir önceki ekranındır, yenisini kapatmamalı
	if eylem == "acildi" then acik.acildi = true return end
	if eylem == "kapandi" and (veri.cevap or not acik.acildi) then return end
	if eylem == "hayir" or eylem == "kapandi" then return kapat(true) end
	if acik.tur == "liste" then
		cevapla(eylem, veri.id)
	elseif acik.tur == "form" and eylem == "gonder" then
		cevapla("gonder", veri)
	elseif acik.tur == "onay" and eylem == "evet" then
		cevapla("evet")
	end
end)

-- eXo penceresi --------------------------------------------------------------

DevletPencere = inherit(GUIForm)

function DevletPencere:constructor(tur, spec)
	local satir = tur == "liste" and 13 or tur == "form" and 4 + #spec.alanlar + (spec.metin and 2 or 0) or 12
	GUIWindow.updateGrid()
	self.m_Width, self.m_Height = grid("x", 16), grid("y", satir)
	GUIForm.constructor(self, screenWidth/2-self.m_Width/2, screenHeight/2-self.m_Height/2, self.m_Width, self.m_Height, true)
	self.m_Window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, spec.baslik, true, true, self)
	self.m_Window:deleteOnClose(true)
	self[tur](self, spec, satir)
end

function DevletPencere:liste(spec)
	self.m_Alt = GUIGridLabel:new(1, 1, 15, 2, spec.alt or "", self.m_Window)
	self.m_Liste = GUIGridGridList:new(1, 3, 15, 7, self.m_Window)
	self.m_Liste:addColumn("", 0.75)
	self.m_Liste:addColumn("", 0.25)
	for _, s in ipairs(spec.satirlar) do
		local item = self.m_Liste:addItem(s.ad .. (s.kapali and "" or (s.alt and "  " .. s.alt or "")), s.sag or "")
		item.m_Satir = s
		if s.kapali then item:setColumnColor(1, Color.LightGrey):setColumnColor(2, Color.LightGrey) end
		item.onLeftClick = function() self.m_Bilgi:setText(s.kapali or s.metin or s.alt or s.ad) end
	end
	self.m_Bilgi = GUIGridLabel:new(1, 10, 15, 2, "", self.m_Window)
	for i, t in ipairs(spec.tuslar) do
		GUIGridButton:new(1 + (i - 1) * 5, 12, 5, 1, t.e, self.m_Window).onLeftClick = function()
			if t.bos then return cevapla(t.is) end
			local item = self.m_Liste:getSelectedItem()
			if not item then return ErrorBox:new("Önce listeden seç.") end
			if item.m_Satir.kapali then return ErrorBox:new(item.m_Satir.kapali) end
			cevapla(t.is, item.m_Satir.id)
		end
	end
end

function DevletPencere:form(spec, satir)
	local y = 1
	if spec.metin then
		GUIGridLabel:new(1, 1, 15, 2, spec.metin, self.m_Window)
		y = 3
	end
	local alanlar = {}
	for _, a in ipairs(spec.alanlar) do
		GUIGridLabel:new(1, y, 6, 1, a.ad, self.m_Window)
		if a.tur == "secim" then
			local c = GUIGridChanger:new(7, y, 9, 1, self.m_Window)
			for _, s in ipairs(a.secenek) do c:addItem(s[2]) end
			alanlar[a.id] = function()
				local _, index = c:getIndex()
				return a.secenek[tonumber(index) or tonumber((c:getIndex())) or 1][1]
			end
		else
			local e = GUIGridEdit:new(7, y, 9, 1, self.m_Window)
			if a.tur == "sayi" then e:setNumeric(true, true) end
			alanlar[a.id] = function() return e:getText() end
		end
		y = y + 1
	end
	GUIGridButton:new(1, satir - 1, 6, 1, spec.gonder or "Gönder", self.m_Window).onLeftClick = function()
		local degerler = {}
		for id, al in pairs(alanlar) do degerler[id] = al() end
		cevapla("gonder", degerler)
	end
end

function DevletPencere:onay(spec)
	GUIGridLabel:new(1, 1, 15, 9, spec.metin or "", self.m_Window):setAlignY("top")
	GUIGridButton:new(1, 11, 8, 1, spec.evet or "Tamam", self.m_Window).onLeftClick = function() cevapla("evet") end
end

function DevletPencere:destructor()
	GUIForm.destructor(self)
	if not self.m_Sessiz and acik and acik.pencere == self then
		local no = acik.no
		if isTimer(acik.zaman) then killTimer(acik.zaman) end
		acik = nil
		triggerServerEvent("devletEkranKapandi", localPlayer, no)
	end
end

-------------------------------------------------------------------------------

addEventHandler("devletEkranAc", root, function(no, tur, spec)
	local r = arayuz()
	if r and acik and acik.arayuz then acik = nil else kapat(false) end		-- arayuz aynı adla açınca içeriği yeniler
	acik = {no = no, tur = tur, spec = spec}
	if r then
		acik.arayuz = true
		arayuzAc(r, tur, spec)
	else
		acik.pencere = DevletPencere:new(tur, spec)
		if spec.sure then
			local bitis, e = getTickCount() + spec.sure * 1000, acik
			e.zaman = setTimer(function()
				if acik ~= e then return end
				e.pencere.m_Window:setTitleBarText(("%s  (%d sn)"):format(spec.baslik, math.max(0, math.ceil((bitis - getTickCount()) / 1000))))
			end, 1000, 0)
		end
	end
end)

addEventHandler("devletEkranKapat", root, function(no)
	if acik and (not no or acik.no == no) then kapat(false) end
end)
