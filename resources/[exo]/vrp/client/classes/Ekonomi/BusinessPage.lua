-- F1 menüsünde "İşlerim" sayfası: işletme, mekân, fiyat defteri, arsa ve inşa ekranlarını açar.
addEventHandler("onClientResourceStart", resourceRoot, function()
	if not AnaMenu or not AnaMenu.sayfaEkle then return end
	local function row(id, icon, name, text) return {id = id, ik = icon, ad = name, alt = text, ayrinti = {metin = text, eylemler = {{k = "Enter", e = "Aç", is = id}}}} end
	AnaMenu.sayfaEkle({ad = "islerim", baslik = "İşlerim", ik = "isletme", sira = 30, veri = function(ver)
		ver({satirlar = {
			row("isletme", "isletme", "Usta işletmem", "Ekip, günlük sözleşme ve kasa. Meslekte 10. seviyede kurulur."),
			row("mekan", "lokanta", "Mekânım", "Lokantanın içindeysen yönetim ekranı, dışarıdaysan mekânlarının listesi."),
			row("defter", "defter", "Fiyat defteri", "Gördüğün hal fiyatları, kârlı yollar ve lokanta siparişleri."),
			row("teslim", "kamyonet", "Mal teslim et", "Yük aracınla bir lokantanın kapısında ya da arsanda."),
			row("insa", "yapi", "Düzenle ve inşa et", "Evinin içinde, arsanda ya da mekânında."),
		}, bos = ""})
	end, eylem = function(action) triggerServerEvent("businessCommand", localPlayer, action) end})
end)
