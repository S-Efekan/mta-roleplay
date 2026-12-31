JobTaxi = inherit(Job)

function JobTaxi:constructor()
	Job.constructor(self, 60, 1747.8, -1863.6, 13.58, 0, "Marker.png", {230, 180, 40}, "files/images/Jobs/HeaderPizzaDelivery.png", "Taksici",
		"Yolcuyu bulunduğu yerden alıp adresine götür. Çarpmadan ve oyalanmadan sürersen bahşiş artar. Gerçek oyuncular da taksine binebilir; taksimetre kendiliğinden çalışır.\n\nŞart: otomobil ehliyeti ve taksi ruhsatı.", LexiconPages.JobPizzaDelivery)
end

function JobTaxi:start() end
