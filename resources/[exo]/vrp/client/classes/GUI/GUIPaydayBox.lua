-- eXo'nun maaş günü kutusu yerine kısa gider özeti: oturarak para kazanılmadığı için gösterilecek
-- yalnız vergi, kira ve bilgi satırları var.
addEvent("paydayBox", true)
addEventHandler("paydayBox", root, function(veri)
	local satirlar = {}
	for _, gider in ipairs(veri.outgoing or {}) do satirlar[#satirlar + 1] = ("%s: %s"):format(turkce(gider[1]), toMoneyString(gider[2])) end
	for _, bilgi in ipairs(veri.info or {}) do satirlar[#satirlar + 1] = turkce(bilgi[1]) end
	if #satirlar > 0 then ShortMessage:new(table.concat(satirlar, "\n"), "Giderler", Color.Accent, 12000) end
end)
