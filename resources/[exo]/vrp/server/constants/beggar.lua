BeggarPhraseTypes = {Help = 1, Thanks = 2, NoHelp = 3, Rob = 4, Decline = 5, InVehicle = 6, NoTrust = 7, Destination = 8}
BeggarHelpPhrases = {
	{ -- Type: Money
		"Hey sen! Bi bozukluğun var mı?",
        "Toplumun dibine küçük bir bağış yapar mısın?",
        "Aylık otobüs kartı için acilen para lazım!"
	};
	{ -- Type: Food
		"B.. Be.. Ben çok açım... Hamburgerin var mı?",
        "Açlıktan ölüyorum, bana verecek bir hamburgerin yok mu?"
	};
	{ -- Type: Transport
		"Sen oradaki! Taksiye param yok! Beni bırakır mısın?",
		"İmdat, kayboldum! Beni de götürür müsün?",
	};
	{ -- Type: Weed
		"Ot var mı? İyi para veririm!",
        "Ot lazım! HEMEN!!!",
        "Torbacıya benziyorsun, bana da bir şeyin var mı?"
	};
    { -- Type: Heroin
		"Hey! Bir eroin yolculuğuna var mısın?",
		"Pşşt, sen! Şehrin en iyi eroini bende!"
	};
}

BeggarThanksPhrases = {
	{ -- Type: Money
		"Çok teşekkürler. Artık yine bira alabilirim!",
        "Sağ ol! Benim yaptığım hataları yapma!",
        "Belli bir striptizci buna çok sevinecek, sağ ol!"
	};
	{ -- Type: Food
		"Sağ ol usta, sıçanım açlıktan ölüyordu.",
        "Sağ ol... gerçi vejetaryenim ama eti atarım artık..",
        "Sağ ol, Cluckin' Bell'in artıkları hiç güzel değil",
        "Grazie! Bu, Pizza Stack'in çöpünden çoook daha iyi!"
	};
	{ -- Type: Transport
		"Çok sağ ol, tam da buraya gelecektim!",
        "Sağ ol dostum, San Andreas'a senin gibiler lazım!",
        "Burası dilenmek için çok daha iyi bir yer."
	};
    { -- Type: Weed
		"Seninle iş yapmak güzeldi.",
        "Sağ ol, bu şeye çok ihtiyacım var!",
        "Harika bir doğum günü hediyesi olacak!"
	};
	{ -- Type: Heroin
		"Seninle iş yapmak güzeldi.",
        "Çok fazla alma!",
        "Hastanede uyanırsan suç bende değil!"
	};
}

BeggarNoHelpPhrases = {
	"Seni pis herif!",
    "Peki, istemezsen isteme.",
    "Kaç bakalım!",
    "İyi günler.",
    "İnsan hayatta hep iki kez karşılaşır!",
    "Bugün pek yardımsever değil misin?",
    "Hadi ama!",
    "Yapma böyle ya!",
    "Beni burada bırakamazsın!",
    "Geri dön!"
}

BeggarRobPhrases = {
	"Zaten hiçbir şeyim yok. Bir de elimdekini mi alacaksın?",
    "Bu kadarı da fazla artık!",
    "Bunu hak edecek ne yaptım ben?",
    "O paraların nerelerden geçtiğini bir bilsen...",
    "Bir de insanlar BANA 'toplumun dibi' diyor! Pff..."
}

BeggarDeclinePhrases = {
	"Yok, oraya gitmek istemiyorum!",
	"Bu kesin paralıdır. Bas git!",
	"Bu arabaya mı? Olmaz.",
	"Fikrimi değiştirdim.",
    "Kusura bakma, sevgilim var!"
}

BeggarInVehiclePhrases = {
	"İnecek kadar vaktin vardır herhâlde!"
}


BeggarNoTrustPhrases = {
	"Seninle artık işim olmaz!",
    "Uza!",
    "Yok, seni artık sevmiyorum.",
    "Önce çal, sonra iş yap, öyle mi? Hayır, sağ ol!",
    "Teröristlerle pazarlık yapmam!"
}

BeggarDestinationPhrases = {
    "%s tarafına gitmek istiyorum.",
    "Beni şurada indirir misin: %s?",
    "Haydi gidelim: %s!"
}

BeggarTransportPositions = {
	Vector3(1482.74, -1725.00, 13.55), -- Usertreff
	Vector3(1648.6, -2323.8, 12.2), -- Flughafen
	Vector3(1786.2, -1285, 12.5), -- Stadthalle
	Vector3(1264, -2022, 58), -- Premiumshop
}


BeggarSkins = {
    200,
    77,
    78,
    79,
    133,
    134,
    135,
    136,
    137
}

BeggarItemBuyTypes = {
    [5] = {"Heroin"} -- list of all items that a beggar type sells to the player (and that a player can potentially rob by killing him)
}

BeggarItemBuy = {
	["Heroin"] = {["amount"] = 5, ["pricePerAmount"] = 30}
}

BeggarNames = { -- sıra önemli, araya ekleme
    "Hurdacı Nuri",
    "Köprüaltı Kazım",
    "Tuvaletçi Şükrü",
    "Şişeci Tony",
    "Trompetçi Hüsnü",
    "Votkacı Vasil",
    "Fayans Kadir",
    "Zonalı Sefer",
    "Kartoncu Rıza",
    "Sakallı Cemal",
    "Patron Cevat",
    "Çolak Mustafa",
    "Kasketli Yusuf",
    "Kaleci Sabri",
    "Tahsin Değirmenci",
    "Mangal Freddy",
    "Serseri Bilal",
    "Dalgın Yaşar",
    "Ekrem Terli",
    "Gülizar Arkadan",
    "Parkçı Recep",
    "Sandalcı Temel",
    "Çakmak Erol",
    "Ciddi Kemal",
    "Bitli Doris",
    "Gül Ana",
    "Simitçi Halide",
    "Duman Marie",
    "Şakacı Şaban",
    "Kısa Stumpy",
    "Uzun Saçlı Jesus",
    "Milyoner Donald",
    "Maestro Emin",
    "Ayyaş Selim",
    "Sokak Ozanı Veli"
}

BeggarAnimations = {
	{
        "crack", "crckdeth2", -1, false, true, false
    };
    {
        "dealer", "dealer_idle", -1, true, true, true
    };
    {
        "dealer", "dealer_idle", -1, true, false, true
    };
    {
        "dealer", "dealer_idle", -1, true, false, true
    };
}
