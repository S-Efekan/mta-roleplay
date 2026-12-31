-- Devlet meslekleri: sınav, görev, hapis ve muhbirlik ayarları (sunucu ve istemci ortak)

DEVLET_MESLEK = {
	polis = {birlik = 1, ad = "Polis", soru = "kolluk", stajyer = "Stajyer polis"},
	jandarma = {birlik = 3, ad = "Jandarma", soru = "kolluk", stajyer = "Stajyer jandarma"},
	doktor = {birlik = 4, ad = "Doktor", soru = "saglik", stajyer = "Stajyer doktor"},
}

DEVLET_SART = {
	oyunSuresi = 10 * 60,			-- dakika
	soruSayisi = 20,
	gecmeNotu = 80,
	soruSuresi = 30,				-- saniye
	sinavBekleme = 24 * 60 * 60,	-- kalan 24 saat bekler
	stajGunu = 7,
	stajGorevi = 15,
	haftalikGorev = 5,				-- altında kalan üye pasife düşer
	pasifKatsayi = 0.5,
	istifaBekleme = 14 * 24 * 60 * 60,	-- devletten çeteye geçiş
}

-- Tamamlanan işin taban primi ($) ve meslek XP'si
DEVLET_PRIM = {
	devriye = {400, 10},
	ihbar = {500, 10},
	kontrol = {500, 10},
	yakalama = {600, 10},
	calinti = {700, 10},
	kacak = {0, 10},
	cagri = {380, 8},
	canlandirma = {500, 8},
	tedavi = {200, 6},
}
DEVLET_PRIM_YILDIZ = 250			-- yakalamada yıldız başına ek
DEVLET_PRIM_KACAK_ORAN = 0.10		-- el konan malın değerinden
DEVLET_PRIM_KACAK_UST = 2500

HAPIS = {
	enAz = 5,
	enCok = 45,
	enCokKacak = 60,			-- firar cezası eklenince
	kacakCarpani = 1.5,
	avukatIndirimi = 0.20,
	avukatUcreti = 50,			-- dakika başına $
	isIndirimi = 30,			-- iyi yapılan iş başına saniye
	isUstSinir = 0.5,			-- ceza en çok yarıya iner
	isBekleme = 20,				-- iki iş arası saniye
	muhbirIndirimi = 0.30,
	muhbirCezasi = 0.20,
	muhbirSuresi = 24 * 60 * 60,
	temizGun = 7,				-- illegalden legale geçişte temiz gün
}

BASKIN = {
	delil = 30,			-- savcının istediği delil puanı
	devlet = 4,			-- görevdeki en az polis/jandarma
	sure = 30,			-- dakika
}

KACIS = {
	disarida = 4,
	iceride = 2,
	devlet = 4,
	panoSuresi = 2 * 60,			-- saniye
	kapiSuresi = 12 * 60,			-- saniye
	bekleme = 3 * 24 * 60 * 60,
}
