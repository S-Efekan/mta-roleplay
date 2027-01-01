-- vrp ile arayuz resource'u arasındaki tek kapı.
-- Arayuz.ac("liste", {ad = "ev", ...}, function(eylem, veri) end)   liste, form, onay ve oyunda dinleyici veri.ad ile, ötekilerde ekran adıyla eşleşir
-- Arayuz.cagir("bildirim", "Metin", "iyi")                           arayuz'ün herhangi bir export'u
Arayuz = {m_Dinleyen = {}}

local ADLI = {liste = true, form = true, onay = true, oyun = true}
addEvent("onArayuz", false)

function Arayuz.hazir()
	local r = getResourceFromName("arayuz")
	return r and getResourceState(r) == "running" or false
end

function Arayuz.cagir(ad, ...)
	if not Arayuz.hazir() then return false end
	return call(getResourceFromName("arayuz"), ad, ...)
end

function Arayuz.ac(ekran, veri, dinleyen)
	Arayuz.m_Dinleyen[ADLI[ekran] and veri.ad or ekran] = dinleyen
	return Arayuz.cagir("ac", ekran, turkceTablo(veri))
end

function Arayuz.kapat(ad) return Arayuz.cagir("kapat", ad) end
function Arayuz.guncelle(ad, veri) return Arayuz.cagir("guncelle", ad, turkceTablo(veri)) end
function Arayuz.acik(ad) return Arayuz.cagir("acikEkran") == ad end
function Arayuz.bildirim(metin, tur) return Arayuz.cagir("bildirim", turkce(metin), tur) end

-- Oyuncu bir şey yazarken, ara sahnede ya da giriş ekranındayken menü tuşları çalışmaz
function Arayuz.bosMu()
	return localPlayer:isLoggedIn() and not GirisSinematigi.Oynuyor and not Karakter.Acik and not LoginGUI:isInstantiated()
		and not isChatBoxInputActive() and not isConsoleActive() and not guiGetInputEnabled()
end

addEventHandler("onArayuz", root, function(ad, eylem, veri)
	local dinleyen = Arayuz.m_Dinleyen[ad]
	if not dinleyen then return end
	if eylem == "kapandi" then Arayuz.m_Dinleyen[ad] = nil end
	dinleyen(eylem, veri)
end)
