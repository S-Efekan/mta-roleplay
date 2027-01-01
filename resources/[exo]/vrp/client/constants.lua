-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/constants.lua
-- *  PURPOSE:     Global clientside constants
-- *
-- ****************************************************************************
screenWidth, screenHeight = guiGetScreenSize()
screenSize = Vector2(screenWidth, screenHeight)
ASPECT_RATIO_MULTIPLIER = (screenWidth/screenHeight)/(16/9)

HTTP_DOWNLOAD = not DEBUG
FILE_HTTP_SERVER_URL = "https://web.invalid/files/release/production/vrp_assets/" -- Todo: move to config
FILE_HTTP_FALLBACK_URL = "https://web.invalid/files/release/production/vrp_assets/" -- Todo: see above
TEXTURE_HTTP_URL = "https://web.invalid/textures"
HTTP_CONNECT_ATTEMPTS = 2 -- Todo: see above

RadarDesign = {Monochrome = 1, GTA = 2}
for i, v in pairs(RadarDesign) do RadarDesign[v] = i end

UIStyle = {vRoleplay = 1, eXo = 2, Default = 3, Chart = 4,
		[1] = "vRoleplay", [2] = "Klasik", [3] = "Default", [4] = "Chart",}

--for i, v in pairs(UIStyle) do UIStyle[v] = i end -- this doesn't work for some weird reason!

NametagStyle = {On = 1, Off = 2}
for i, v in pairs(NametagStyle) do NametagStyle[v] = i end

MATERIAL_TYPES =
{
	[1] = 	--// GRASS
	{
		9,
		10,
		11,
		12,
		13,
		14,
		15,
		16,
		17,
		20,
		80,
		81,
		82,
		115,
		116,
		117,
		118,
		119,
		120,
		121,
		122,
		125,
		146,
		147,
		148,
		149,
		150,
		151,
		152,
		153,
		160,
	},
	[2] = 	--// DIRT
	{
		19,
		21,
		22,
		24,
		25,
		26,
		27,
		40,
		83,
		84,
		87,
		88,
		100,
		110,
		123,
		124,
		126,
		128,
		129,
		130,
		132,
		133,
		141,
		142,
		145,
		155,
		156,
	},
	[3] = { -- BUSHY, but not hedge
		111,
		112,
		114,
	}
}


HelpTextTitles = {
	Jobs = {
		Boxer = "Meslek: Boksör";
		BusDriver = "Meslek: Otobüs şoförü";
		Farmer = "Meslek: Çiftçi";
		Logistician = "Meslek: Nakliyeci";
		Lumberjack = "Meslek: Oduncu";
		Mechanic = "Meslek: Tamirci";
		Police = "Meslek: Polis";
		RoadSweeper = "Meslek: Sokak temizlikçisi";
		Trashman = "Meslek: Çöpçü";
		ServiceTechnician = "Meslek: Servis teknisyeni";
		PizzaDelivery = "Meslek: Pizza kuryesi";
		HeliTransport = "Meslek: Helikopter pilotu";
		ForkLift = "Meslek: Forklift sürücüsü";
		TreasureSeeker = "Meslek: Hazine avcısı";
		Gravel = "Meslek: Madenci";
	};
	Minigames = {
		ZombieSurvival = "Minigame: Zombie Survival";
		GoJump = "Minigame: GoJump";
		SideSwipe = "Minigame: SideSwipe";
		SniperGame = "Minigame: Sniper Game";
		TCars = "Minigame: 2Cars";
		Roulette = "Casino: Roulette";
	};
}

HelpTexts = {
	Jobs = {
		Boxer = [[			Boksör olarak diğer boksörlerin karşısına çıkıp onları yenmelisin.
			Dövüşü kazanırsan para ödülü alırsın.
			Kaybedersen eli boş dönersin.
		]];
		BusDriver = [[			Otobüs şoförü olarak Los Santos halkını bir yerden bir yere taşırsın.
			Gri üçgenli kırmızı işareti takip edip
			duraklarda kısa süre beklemen yeterli.

			Seferini bitirmek istersen
			otobüsten inip uzaklaş.
		]];
		Farmer = [[			Çiftçi olarak 3 işin var: ekmek, biçmek ve teslim etmek.
			Önce kırmızı işaretten bir traktör al ve işaretin arkasındaki tarlayı ek.
			Sonra bir biçerdöver alıp ekinini biç.
			Ardından yine kırmızı işaretten küçük kamyonetini al ve
			haritada gösterilen markete teslimat yap ("Waypoint" işareti).
		]];
		Logistician = [[			Lojistikçi olarak işin konteynerleri diğer yükleme merkezine götürmek.
			Bunun için kırmızı işaretten bir DFT-300 alabilirsin.
			Sonra vincin altına girip konteyner yüklenene kadar bekle.
			Hedefin haritada işaretlenir.
		]];
		Lumberjack = [[			Oduncu olarak tepedeki ağaçları (haritada sarı işaretli)
			kesip kereste fabrikasına götürmelisin.
			Yeterince ağaç kesince bir Flatbed al ve yanında kestiğin ağaçların biriktiği mavi işarete gir.
			Ağaçlar yüklenir. Sonra kereste fabrikasına (haritadaki kırmızı testere veya nokta) sür ve orada teslim et.
		]];
		Mechanic = [[			Tamirci olarak halkın arabalarını tamir edersin. Bunun için araca tıklayıp "tamir et" seçeneğini seç.

			DİKKAT: araçta bir sürücü olmalı!
		]];
		Police = [[			Polis olarak görevin suçluları yakalamak.
			Copunla onları hapse gönderebilirsin.
			Aranma seviyesini sen veremezsin, sistem kendisi verir.
			Oyuncuların aranma seviyesini görmek için polis bilgisayarını (F2) aç.

			DİKKAT: karman eksiye düşerse otomatik olarak kovulursun!
		]];
		RoadSweeper = [[			Sokak temizlikçisi olarak süpürge aracıyla Los Santos sokaklarını temiz tutarsın.
			Kırmızı işarete girip aracını al.
			Sonra yola çık ve yoldaki çöplerin üzerinden geçerek onları süpür.
		]];
		HeliTransport = [[			Bir helikopter pilotusun ve mal taşıman gerekiyor.
			Helikopterini kırmızı işaretten alırsın.
			Onunla LS limanında işaretli yere git, mallar seni orada bekliyor.
			Üzerine in, sonra gösterilen hedefe uç!
		]];
		Trashman = [[			Çöpçü olarak çöp kamyonunla kutuları ve konteynerleri toplarsın.
			Aracını kırmızı işaretten alırsın.
			Los Santos sokaklarında çöp kutuları var, yanlarında durmalısın.
			Sonra çöplüğe dönüp çöpünü boşaltma alanına bırak.
		]];
		ServiceTechnician = [[Todo]];
		PizzaDelivery = [[			Pizza kuryesi olarak Pizza Stack siparişlerini adreslere götürürsün.
			Siparişi Pizza Stack'ten (işaret) alıp hedefe (radardaki hedef simgesi) teslim et.
			Ne kadar hızlı olursan bonusun o kadar yüksek olur.
		]];
		ForkLift = [[			Forklift operatörü olarak forkliftinle kasaları yüklersin.
			Sonra bunları kamyonlara teslim etmelisin.
			Forkliftini kırmızı işaretten alabilirsin.
		]];
		TreasureSeeker = [[			Hazine avcısı olarak denize açılıp deniz dibinde değerli eşya ararsın.
			Bulduklarını gemine çeker ve limanda boşaltırsın!

			"Hazineyi" almak için boşluk tuşuna bas.
		]];
		Gravel = [[			Bu iş, farklı oyuncuların aynı anda yapabileceği 3 aşamadan oluşur.

			1.) Kazmayla kırma: Buldozer noktasının hemen yanındaki açık renkli kayaları kazmayla kır. (Kırmak için tıkla)

			2.) Depolama: Kırılan taşları buldozerle haznelere iterek depola.

			3.) Taşıma: Depolanan taşları damperli kamyonla ocaktan çıkar. Yüklemek için bir taşıma bandının altına gir.
		]];

	};
	Minigames = {
		ZombieSurvival = [[			Acı sonuna kadar zombilerle savaş! Bölgede sürekli iyi silahlar çıkar,
			hayatta kalmak için onlara çok ihtiyacın olacak!
		]];
		GoJump = [[
			Minigame: GoJump
		]];
		SideSwipe = [[			Mini oyun: SideSwipe (Henüz bitmediği için rekor tutulmuyor!)
		]];
		SniperGame = [[			Sarı çizgiyi geçmeden önce tüm karakterleri isabetli kafa atışlarıyla indir!
		]];
		TCars = [[			İki arabayı 'a' ve 'd' ya da sol ve sağ ok tuşlarıyla yönet. Kutulardan kaç ve tüm puanları topla.
		]];
		Roulette = [[			Amaç her şans oyununda olduğu gibi bahisle para kazanmaktır. Bir alana
			belirli bir tutar koyar ve şansına güvenirsin!
		]];

	};
};

SkinShops = {
	{
		Marker = Vector3(218.2, -98.5, 1004.3);
		MarkerInt = 15;
		PlayerPos = Vector3(217.922, -98.563, 1005.258);
		PlayerRot = Vector3(0.000, 0.000, 299);
		CameraMatrix = {216.056396484375, -99.181800842285156, 1006.8388061523437, 216.90571594238281, -98.900047302246094, 1006.3923950195312, 0, 70};
		Levels = {1, 5};
	};
	{
		Marker = Vector3(177.179, -86.714, 1000.805);
		MarkerInt = 18;
		PlayerPos = Vector3(181.724, -88.541, 1002.023);
		PlayerRot = Vector3(0.000, 0.000, 90);
		CameraMatrix = {177.40980529785, -87.031700134277, 1003.7614746094, 178.3257598877, -87.35213470459, 1003.5198974609, 0, 70};
		Levels = {6, 10};
	};
}

SHADERS = {
	["SkyBox"] = {["event"] = "switchSkyBox" },
	["Detail"] = {["event"] = "switchDetail" },
	["Contrast"] = {["event"] = "switchContrast" },
	["Carpaint"] = {["event"] = "switchCarPaint" },
	["Roadshine"] = {["event"] = "switchRoadshine" },
	["Water"] = {["event"] = "switchWaterRefract" },
	["WetRoads"] = {["event"] = "switchWetRoads" },
	["Bloom"] = {["event"] = "switchBloom" },
	--["Sun"] = {["event"] = "switchSunShader"},
	["DoF"] = {["event"] = "switchDoF"},
}

GUNBOX_CRATES = {
	createObject(2977, 1366.06, -1286.34, 12.4),
	createObject(2977, 2397.80, -1980.82, 12.4),
	createObject(2977, 1328.33, -1560.27, 12.6)
}

for i = 1,#GUNBOX_CRATES do
	setElementFrozen( GUNBOX_CRATES[i], true)
	setObjectBreakable( GUNBOX_CRATES[i], false)
end


AREA51_WARNING = createColCuboid(-32.87, 1667.50, -35, 450, 450, 135)
addEventHandler("onClientColShapeHit",AREA51_WARNING,function(hE)
	if hE == localPlayer then
		if ShortMessage then
			if not(localPlayer:getFaction() and localPlayer:getFaction():isStateFaction()) then
				ShortMessage:new(_"Yasak askeri bölgeye giriyorsun! Dikkatli ol!")
			end
		end
	end
end)

NOTIFICATION_TYPE_INVATION = 1
NOTIFICATION_TYPE_GAME     = 2

TEXTURE_SYSTEM_HELP =
{
	[1] = "Bu modda araç kaplamaları ancak ilgili araç yakınına gelince yüklenir. Böylece yalnızca ihtiyacın olan kaplamalar yüklenir.\nEkran kartı belleği az olanlara uygundur",
	[2] = "Bu modda girişte tüm araç kaplamaları yüklenir.\nDikkat: Ekran birkaç saniye donar! Sonrasında artık kaplama yüklenmez.\nEkran kartı belleği çok olanlara uygundur!",
	[3] = "Tüm isteğe bağlı kaplamalar (özel kaplamalar vb.) kapalıdır ve yüklenmez.",
}

TEXTURE_LOADING_MODE = {STREAM = 1, PERMANENT = 2, NONE = 3, [1] = "STREAM", [2] = "PERMANENT", [3] = "NONE"}
TEXTURE_LOADING_MODE.DEFAULT = dxGetStatus()["VideoCardRAM"] >= 256 and TEXTURE_LOADING_MODE.PERMANENT or TEXTURE_LOADING_MODE.NONE
FILE_TEXTURE_DEFAULT_STATE = dxGetStatus()["VideoCardRAM"] >= 256
HTTP_TEXTURE_DEFAULT_STATE = dxGetStatus()["VideoCardRAM"] >= 512

CUSTOM_RINGSOUND_PATH = "files/audio/Ringtones/custom.mp3"
CUSTOM_FACTION_RINGSOUND_PATH = "files/audio/Ringtones/customFaction.mp3"
CUSTOM_COMPANY_RINGSOUND_PATH = "files/audio/Ringtones/customCompany.mp3"
CUSTOM_GROUP_RINGSOUND_PATH = "files/audio/Ringtones/customGroup.mp3"
CUSTOM_TUNINGSOUND_PATH = "files/audio/vehicles/VehicleTuning.mp3"

PHONE_MODELS = {
	{Name = "Nexus 5", Image = "Nexus_5.png", IconPreset = "Android"},
	{Name = "iPhone siyah", Image = "iPhone_schwarz.png", IconPreset = "iPhone"},
	{Name = "iPhone beyaz", Image = "iPhone_weiss.png", IconPreset = "iPhone"},
}
for k, v in pairs(PHONE_MODELS) do if type(v) == "table" then PHONE_MODELS[v.Name] = k end end


--[[ EASTEREGG-ARCADE ]]
EASTEREGG_IMAGE_PATH = ":"..getResourceName(getThisResource()).."/files/images/arcade-game/"
EASTEREGG_FILE_PATH = ":"..getResourceName(getThisResource()).."/files/fonts/"
EASTEREGG_SFX_PATH = ":"..getResourceName(getThisResource()).."/files/audio/arcade-sfx/"
EASTEREGG_TICK_CAP = 1000/ 59.99
EASTEREGG_NATIVE_RATIO = {x=1024;y=512}
EASTEREGG_WINDOW_WIDTH, EASTEREGG_WINDOW_HEIGHT = screenWidth, screenHeight
EASTEREGG_FONT_SCALE = 1
EASTEREGG_JUMP_RATIO = 16
EASTEREGG_PROJECTILE_SPEED = 3
EASTEREGG_ARENA_IMAGE = "arena"
local w, h = screenWidth, screenHeight
if EASTEREGG_WINDOW_WIDTH >= 1600 then
	EASTEREGG_FONT_SCALE = 1
	EASTEREGG_WINDOW = {{x=(w*0.5)-512;y=(h*0.5)-256}, {x=1024, y=512}}
	EASTEREGG_JUMP_RATIO = 16
	EASTEREGG_PROJECTILE_SPEED = 1
elseif EASTEREGG_WINDOW_WIDTH >= 1024 then
	EASTEREGG_FONT_SCALE = 0.75
	EASTEREGG_WINDOW = {{x=(w*0.5)-256;y=(h*0.5)-128}, {x=512, y=256}}
	EASTEREGG_JUMP_RATIO = 8
	EASTEREGG_PROJECTILE_SPEED = 0.4
else
	EASTEREGG_FONT_SCALE = 0.75
	EASTEREGG_WINDOW = {{x=(w*0.5)-256;y=(h*0.5)-128}, {x=512, y=256}}
	EASTEREGG_JUMP_RATIO = 8
	EASTEREGG_PROJECTILE_SPEED = 0.25
end
EASTEREGG_RESOLUTION_RATIO = (EASTEREGG_WINDOW[2].x * EASTEREGG_WINDOW[2].y )  /  (EASTEREGG_NATIVE_RATIO.x*EASTEREGG_NATIVE_RATIO.y)
EASTEREGG_KEY_MOVES =
{
	["a"] = "left",
	["d"] = "right",
	["s"] = "crouch",
	["w"] = "jump",
	["space"] = "punch",
	["<"] = "strafe_left",
	[">"] = "strafe_right",
}
EASTEREGG_MAX_UPDATE_RATE = 80
EASTEREGG_SLEEP_UPDATETICK = 1000/ EASTEREGG_MAX_UPDATE_RATE
EASTEREGG_DISPLAY_SIZE = {x=512, y=256}

JobBoxerFights = { --Gewicht, Leben, erforderliches Boxerlevel
	{"Sinek sıklet", 50, 0},
	{"Hafif sıklet", 75, 10},
	{"Orta sıklet", 100, 25},
	{"Kruvazör sıklet", 150, 50},
	{"Ağır sıklet", 200, 100}
}

JobBoxerFightRandoms = { --maxRandom, punch, block, left, right
	{15, 6, 9, 11, 13},
	{15, 7, 10, 11, 13},
	{14, 8, 11, 12, 13},
	{16, 8, 13, 14, 15},
	{17, 10, 17, 17, 17}
}


METER_TO_FEET = 3.28084
KMH_TO_KNOTS = 0.539957


ELECTRONIC_FLIGHT_INSTRUMENT_SYSTEM = {
	PFD = {
		INDEX = 1,
		--//PRIMARY FLIGHT DISPLAY
		GROUNDSPEED_DISPLAY = 1;
		ARTIFICIAL_HORIZON = 2;
		ALTIMETER = 3;
	};
	SFD = {
		INDEX = 2;
		--//SECONDARY FLIGHT DISPLAY
		CAUTION_WARNING_DISPLAY = 1;
		HEADING_INDICATOR = 2;
	};
	ECAS = {
		INDEX = 3;
		--//ENGINE INDICATION AND CREW ALERTING SYSTEM
		ENGINE_PANEL = 1;
	};
}
