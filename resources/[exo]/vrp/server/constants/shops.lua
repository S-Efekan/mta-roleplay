SHOP_TYPES = {
	[1] = {
		["Name"] = "Burger Shot",
		["Interior"] = {10, Vector3(363.11, -74.88, 1001.5)},
		["Ped"] = {205, Vector3(376.53, -65.59, 1001.51), 180},
		["Marker"] = Vector3(376.60, -68.03, 1000.55),
		["Class"] = BurgerShot
	},
	[2] = {
		["Name"] = "Cluckin Bell",
		["Interior"] = {9, Vector3(365.67, -11.61, 1001.87)},
		["Ped"] = {167, Vector3(368.62, -4.49, 1001.85), 180},
		["Marker"] = Vector3(368.36, -6.42, 1000.9),
		["Class"] = CluckinBell
	},
	[3] = {
		["Name"] = "Pizza Stack",
		["Interior"] = {5, Vector3(372.25, -133.52, 1001.49)},
		["Ped"] = {155, Vector3(374.78, -117.28, 1001.49), 180},
		["Marker"] = Vector3(374.68, -118.80, 1000.6),
		["Class"] = PizzaStack
	},
	[4] = {
		["Name"] = "Rusty Brown",
		["Interior"] = {17, Vector3(377.08, -192.86, 1000.64)},
		["Ped"] = {209, Vector3(380.67, -189.11, 1000.63), 247},
		["Marker"] = Vector3(379.34, -190.71, 999.9),
		["Class"] = RustyBrown
	},
	[5] = {
		["Name"] = "24/7",
		["Interior"] = {18, Vector3(-30.98, -91.9, 1003.5)},
		["Ped"] = {202, Vector3(-28.15, -91.64, 1003.55), 0},
		--["Marker"] = Vector3(-28, -89.9, 1002.7),
		["Class"] = ItemShop
	},
	[6] = {
		["Name"] = "Gärtnerei",
		["Interior"] = {0, Vector3(0, 0, 0)},
		["Ped"] = {158, Vector3(2428.57, 123.81, 27.00), 180},
		["Marker"] = Vector3(2428.33, 122.54, 26.1),
		["Class"] = ItemShop
	},
	[7] = {
		["Name"] = "Stadthalle",
		["Interior"] = {0, Vector3(0, 0, 0)},
		["Class"] = ItemShop
	},
	[8] = {
		["Name"] = "Alhambra",
		["Marker"] = Vector3(1207.23, -28.55, 1000),
		["Ped"] = {256, Vector3(1206.23, -28.63, 1000.95), 270},
		["Interior"] = {3, Vector3(1212.27, -25.88, 1000.95)},
		["Class"] = BarShop
	},
	[9] = {
		["Name"] = "Green Bottle",
		["Marker"] = Vector3(496.88, -75.49, 997.9),
		["Ped"] = {201, Vector3(497.23, -77.57, 998.77), 0},
		["Interior"] = {11, Vector3(502.01, -67.75, 998.76)},
		["Class"] = BarShop
	},
	[10] = {
		["Name"] = "The Pig Pen",
		["Marker"] = Vector3(1214.61, -12.98, 1000),
		["Ped"] = {214, Vector3(1214.70, -15.26, 1000.92), 0},
		["Interior"] = {2, Vector3(1204.69, -13.85, 1000.92)},
		["Class"] = BarShop
	},
	[11] = {
		["Name"] = "Lil probe inn",
		["Marker"] = Vector3(-224.79, 1404.38, 27),
		["Ped"] = {201, Vector3(-223.31, 1404.32, 27.77), 90},
		["Interior"] = {18, Vector3(-229.29, 1401.25, 27.77)},
		["Class"] = BarShop
	},
	[12] = {
		["Name"] = "Pleasure domes",
		["Marker"] = Vector3(-2654.02, 1407.67, 905.4),
		["Ped"] = {214, Vector3(-2655.51, 1407.74, 906.27), 270},
		["Interior"] = {3, Vector3(-2636.64, 1402.46, 906.46)},
		["Class"] = BarShop
	},
	[13] = {
		["Name"] = "Tankstelle",
		--["Marker"] = Vector3(-23.37, -55.63, 1002.6),
		["Ped"] = {160, Vector3(-23.46, -57.32, 1003.55), 0},
		["Interior"] = {6, Vector3(-27.48, -58.27, 1003.55)},
		["Class"] = GasStationShop
	},
	[14] = {
		["Name"] = "Bank",
		["Marker"] = Vector3(809.09, 4231.10, 15),
		["Ped"] = {17, Vector3(808.28339, 4233.49902, 15.7443), 200},
		["Interior"] = {1, Vector3(802.9, 4225.1, 15.8)},
		["Class"] = ItemShop
	},
	[15] = {
		["Name"] = "CJ berberi",
		["ClothesMarker"] = {
			["Head"] = Vector3(421.82, -79.64, 1000.9),
		},
		["Ped"] = {123, Vector3(421.69, -78.22, 1001.80), 180},
		["Interior"] = {3, Vector3(418.64, -84.36, 1001.80)},
		["Class"] = CJClothes
	},
	[16] = {
		["Name"] = "CJ giysileri",
		["ClothesMarker"] = {
			["Shirt"] = Vector3(207.83, -45.32, 1000.9),
			["Trousers"] = Vector3(208.57, -34.43, 1001),
			["Shoes"] = Vector3(198.73, -46.37, 1000.9),
			["Hats"] = Vector3(199.54, -35.36, 1001.40),
		},
		["Ped"] = {29, Vector3(204.01, -41.67, 1001.80), 180},
		["Interior"] = {1, Vector3(203.63, -50.66, 1001.80)},
		["Class"] = CJClothes
	},
	[17] = {
		["Name"] = "CJ-Juwelier",
		["ClothesMarker"] = {
			["Glasses"] = Vector3(215.67, -9.55, 1000.4),
			["Watches"] = Vector3(208.27, -9.00, 1000.4),
			["Necklace"] = Vector3(217.51, -4.33, 1000.4),
		},
		["Ped"] = {29, Vector3(204.85, -7.52, 1001.21), 270},
		["Interior"] = {5, Vector3(227.44, -8.24, 1002.21)},
		["Class"] = CJClothes
	},
	[18] = {
		["Name"] = "CJ-Tattoo-Studio",
		["ClothesMarker"] = {
			["Tattoos"] = Vector3(-202.21, -6.92, 1001.6)
		},
		["Ped"] = {29, Vector3(-201.49, -4.85, 1002.27), 158},
		["Interior"] = {17, Vector3(-204.40, -9.08, 1002.27)},
		["Class"] = CJClothes
	},
	[19] = {
		["Name"] = "Angel- / Outdoor-Shop",
		["Marker"] = "blip_position",
		--["Ped"] = {158, Vector3(393.03, -1905.04, 7.87), 0},
		["Interior"] = {0, Vector3(0, 0, 0)},
		["Class"] = ItemShop
	},
	[20] = {
		["Name"] = "Marketsiz benzinlik",
		["Interior"] = {0, Vector3(0, 0, 0)},
		["Class"] = GasStationShop
	},
	[21] = {
		["Name"] = "Ammunation Central",
		["Marker"] = Vector3(1380.34, -1278, 12.6),
		["Ped"] = {158, Vector3(1380.34, -1280.79, 13.54), 0},
		["Interior"] = {0, Vector3(0, 0, 0)},
		["Class"] = Ammunation
	},
	[22] = {
		["Name"] = "Ammunation South",
		["Marker"] = Vector3(2379.96, -1986.57, 12.6),
		["Ped"] = {158, Vector3(2379.84, -1984.17, 13.56), 180},
		["Interior"] = {0, Vector3(0, 0, 0)},
		["Class"] = Ammunation
	},
	[23] = {
		["Name"] = "Halloween Shop",
		["Marker"] = Vector3(939.81, -1108.97, 23.3),
		["Ped"] = {205, Vector3(938.5, -1111.2, 24.2), 325.755},
		["Interior"] = {0, Vector3(0, 0, 0)},
		["Class"] = ItemShop,
		["disabled"] = not EVENT_HALLOWEEN
	},
	[24] = {
		["Name"] = "Weihnachtsmarkt",
		["Marker"] = Vector3(1473.05, -1676.86, 13.1),
		["Ped"] = {205, Vector3(1459.52, -1711.81, 14.55), 310},
		["PedAnimation"] = {"MISC", "Plyrlean_loop"},
		["Interior"] = {0, Vector3(0, 0, 0)},
		["Class"] = ItemShop,
		["disabled"] = not (EVENT_CHRISTMAS and EVENT_CHRISTMAS_MARKET)
	},
	[25] = {
		["Name"] = "Feuerwerks-Shop",
		["Marker"] = Vector3(1455.08, -1744.07, 12.6),
		["Ped"] = {32, Vector3(1452.87, -1745.18, 13.55), 300},
		["Interior"] = {0, Vector3(0, 0, 0)},
		["Class"] = ItemShop,
		["disabled"] = not FIREWORK_SHOP_ACTIVE
	}
}

SHOP_ITEMS = {
	["Gärtnerei"] = {
		["Weed-Samen"] = 20,
		["Kanne"] = 500,
		["Apfelbaum-Samen"] = 40,
		["Blumen-Samen"] = 80,
	};
	["24/7"] = {
		["Radio"] = 2000,
		["Zigarette"] = 10,
		["Wuerfel"] = 10,
		["Kanne"] = 500,
		["Mautpass"] = 250,
		["Reparaturkit"] = 1000,
		["Motorcross-Helm"] = 2500,
		["Pot-Helm"] = 3000,
		["Tragetasche"] = 1000,
	};
	["Tankstelle"] = {
		["Zigarette"] = 10,
		["Mautpass"] = 250,
		["Benzinkanister"] = 250,
		["Reparaturkit"] = 1000,
		["Helm"] = 5000,
		["Motorcross-Helm"] = 2500,
		["Pot-Helm"] = 3000,
		["Tragetasche"] = 1000,
	};
	["Stadthalle"] = {
		["Ausweis"] = 400,
		["Handelsvertrag"] = 200
	};
	["Bank"] = {
		["Handelsvertrag"] = 200
	};
	["Bar"] = {
		["Bier"] = 7,
		["Whiskey"] = 9,
		["Sex on the Beach"] = 15,
		["Pina Colada"] = 15,
		["Monster"] = 25,
		["Shot"] = 8,
		["Cuba-Libre"] = 12
	};
	["Angel- / Outdoor-Shop"] = {
		["Fischlexikon"] = 12500,
		["Bambusstange"] = 150,
		["Angelrute"] = 15000,
		["Profi Angelrute"] = 40000,
		["Legendäre Angelrute"] = 120000,
		["Kleine Kühltasche"] = 50,
		["Kühltasche"] = 100,
		["Kühlbox"] = 250,
		["Motorcross-Helm"] = 2000,
		["Radio"] = 1700,
		["Köder"] = 5,
		["Leuchtköder"] = 40,
		["Pilkerköder"] = 40,
		["Schwimmer"] = 2500,
		["Spinner"] = 5000,
	};
	["Halloween Shop"] = {
		["Kuheuter mit Pommes"] = 25,
		["Zombie-Burger"] = 15,
	},
	["Weihnachtsmarkt"] = {
		["Gluehwein"] = 15,
		["Shot"] = 20,
		--["Lebkuchen"] = 15,
		["Wuerstchen"] = 25,
	},
	["Feuerwerks-Shop"] = {
		["Rakete"] = 100,
		["Rohrbombe"] = 100,
		["Raketen Batterie"] = 200,
		["Römische Kerze"] = 150,
		["Römische Kerzen Batterie"] = 250,
		["Kugelbombe"] = 100,
		["Böller"] = 50,
	}
}

SHOP_ITEM_WEAPONS = {
	["Angel- / Outdoor-Shop"] = {
		--[weapon id] = price
		[2] = 500, -- Golfschläger
		[46] = 750, -- Fallschirm
	};
	["24/7"] = {
		[43] = 250, -- Kamera mit einem Film
	};
}

SHOP_ITEM_SORT = {
	["Angel- / Outdoor-Shop"] = {
		{"Fischlexikon"},
		{true, "Angelruten"}, --GridListItemNoClick
		{"Bambusstange"},
		{"Angelrute"},
		{"Profi Angelrute"},
		{"Legendäre Angelrute"},
		{true, "Soğutucu çantalar"}, --GridListItemNoClick
		{"Kleine Kühltasche"},
		{"Kühltasche"},
		{"Kühlbox"},
		{true, "Köder"},--GridListItemNoClick
		{"Köder"},
		{"Leuchtköder"},
		{"Pilkerköder"},
		{true, "Aksesuar"}, --GridListItemNoClick
		{"Schwimmer"},
		{"Spinner"},
		{true, "Outdoor"}, --GridListItemNoClick
		{"Motorcross-Helm"},
		{"Radio"},
	}
}

SHOP_OWNER_TYPES = {
	[1] = "Player",
	[2] = "Group"
}

for i, k in pairs(SHOP_OWNER_TYPES) do
	SHOP_OWNER_TYPES[k] = i
end

SHOP_ITEM_STRIPPER_PRICE = 10 -- price will be multiplied with the stripper count

SHOP_ITEM_STRIPPER_COUNT = {
	["Alhambra"] = 3,
	["The Pig Pen"] = 6,
	["Green Bottle"] = 3,
	["Lil probe inn"] = 2,
	["Pleasure domes"] = 10
}

SHOP_BAR_STRIP = {
	["Alhambra"] = {
		["Skins"] = {63, 92, 138, 139, 140, 152, 243, 238, 244, 178},
		[1] = { ["Pos"] = Vector3(1215.25, -33.73, 1001.39), ["Rot"] = 74 },
		[2] = { ["Pos"] = Vector3(1209.24, -35.90, 1001.48), ["Rot"] = 10 },
		[3] = { ["Pos"] = Vector3(1212.53, -40.42, 1001.48), ["Rot"] = 323 },
	},
	["The Pig Pen"] = {
		["Skins"] = {63, 92, 138, 139, 140, 152, 243, 238, 244, 178},
		[1] = { ["Pos"] = Vector3(1208.21, -7.46, 1001.33), ["Rot"] = 170 },
		[2] = { ["Pos"] = Vector3(1215.50, -7.15, 1001.33), ["Rot"] = 126 },
		[3] = { ["Pos"] = Vector3(1213.87, -4.31, 1001.33), ["Rot"] = 25 },
		[4] = { ["Pos"] = Vector3(1222.97, -2.31, 1001.33), ["Rot"] = 25 },
		[5] = { ["Pos"] = Vector3(1222.97, -11.57, 1001.33), ["Rot"] = 135 },
		[6] = { ["Pos"] = Vector3(1221.21, 8.31, 1001.34), ["Rot"] = 129 }
	},
	["Green Bottle"] = {
		["Skins"] = {246, 245, 64, 87, 257, 199},
		[1] = { ["Pos"] = Vector3(510.23, -84.41, 999.83), ["Rot"] = 18 },
		[2] = { ["Pos"] = Vector3(489.81, -79.76, 999.63), ["Rot"] = 342 },
		[3] = { ["Pos"] = Vector3(496.41, -73.17, 999.67), ["Rot"] = 196 },
	},
	["Lil probe inn"] = {
		["Skins"] = {246, 245, 64, 87, 257, 199},
		[1] = { ["Pos"] = Vector3(-223.71, 1408.43, 28.71), ["Rot"] = 14 },
		[2] = { ["Pos"] = Vector3(-228.64, 1404.52, 28.69), ["Rot"] = 254 },
	},
	["Pleasure domes"] = {
		["Skins"] = {63, 92, 138, 139, 140, 152, 243, 238, 244, 178},
		[1] = { ["Pos"] = Vector3(-2658.69, 1415.23, 907.39), ["Rot"] = 52 },
		[2] = { ["Pos"] = Vector3( -2663.70, 1410.26, 907.39), ["Rot"] = 51 },
		[3] = { ["Pos"] = Vector3( -2659.48, 1405.70, 907.39), ["Rot"] = 192 },
		[4] = { ["Pos"] = Vector3(-2671.01, 1409.99, 907.57), ["Rot"] = 280 },
		[5] = { ["Pos"] = Vector3(-2677.78, 1416.03, 907.56), ["Rot"] = 290 },
		[6] = { ["Pos"] = Vector3(-2670.72, 1428.26, 907.36), ["Rot"] = 160 },
		[7] = { ["Pos"] = Vector3(-2661.22, 1427.29, 907.36), ["Rot"] = 200 },
		[8] = { ["Pos"] = Vector3(-2654.14, 1427.75, 907.36), ["Rot"] = 180 },
		[9] = { ["Pos"] = Vector3(-2667.25, 1424.34, 912.41), ["Rot"] = 181 },
		[10]= { ["Pos"] = Vector3(-2660.93, 1424.44, 912.41), ["Rot"] = 182 }
	},

}

SHOP_BAR_STRIP_ANIMATIONS = {"STR_Loop_A", "STR_Loop_A", "STR_Loop_C"}

ROBABLE_SHOP_STATE_TARGETS = {
	Vector3(1579, -1629.14, 12.4), -- Los Santos
	Vector3(2303.26, 2426.27, 9.32), --Las venturas
	Vector3(-215.92, 986.28, 17.91), --Fort Carson
	Vector3(-1390.90, 2625.33, 54.98), --El Quebrados
	Vector3(-1622.05, 720.31, 13.61), --San Fierro
	Vector3(-2160.18, -2390.22, 29.63), --Whetstone
	Vector3(611.82, -589.71, 16.23), --Dillimore
}

ROBABLE_SHOP_EVIL_TARGETS = {
	Vector3(2862.30, -1439.80, 9), -- east beach
	Vector3(1955.00, -1095.44, 24.3), -- glen park
	Vector3(432.80, -1749.60, 7.5), -- santa maria beach
	Vector3(1225.90, -2346.14, 11.90), -- ls airport pond
	Vector3(797.73, -611.71, 15.34), -- dillimore camp
	Vector3(-2737.16, 132.01, 3.39), -- ocean flats garages
	Vector3(-2623.68, 1410.34, 6.09), -- battery point
	Vector3(-2380.17, -579.20, 131.11), -- missionary hill
	Vector3(-2518.65, 247.70, 10.09), -- queens
	Vector3(-1706.03, 13.11, 2.55), -- easter basin
	Vector3(1633.11, 666.71, 9.82), -- randoplh industrial estate
	Vector3(1097.93, 1605.59, 11.55), -- blackfield stadium
	Vector3(1064.40, 2345.10, 9.82), -- whitewood estates
	Vector3(1649.13, 1974.64, 9.82), -- redsands west
	Vector3(2497.33, 2320.85, 9.82), -- roca escalante
	Vector3(-1664.56, 2486.70, 86.14), -- tierra robada
	Vector3(-796.35, 1557.02, 26.12), -- las barrancas
}

ROBABLE_VEHICLE_SHOP_EVIL_TARGETS = {
	[2] = { -- Auto Bahn LV
		Vector3(-2245.34, -2310.53, 28.90),
		Vector3(-2861.89, 900.43, 42.51),
		Vector3(29.61, -2678.44, 39.24),
	},
	[6] = { -- Blueberry Cars
		Vector3(-1578.64, 2708.96, 54.82),
		Vector3(2887.56, 2317.29, 9.82),
		Vector3(-2479.06, -708.42, 137.17),
	},
	[7] = { -- Grotti LS
		Vector3(2059.39, 2431.28, 39.92),
		Vector3(-1578.64, 2708.96, 54.82),
		Vector3(-2335.56, -1594.93, 482.68),
	},
	[8] = { -- LS Slow & Used
		Vector3(1413.46, 2785.82, 9.82),
		Vector3(-742.66, 1638.84, 26.22),
		Vector3(-2861.89, 900.43, 42.51),
	},
	[9] = { -- LS Bikes & More
		Vector3(-1434.69, 1009.27, 6.19),
		Vector3(461.34, 966.91, 4.12),
		Vector3(1337.61, 1735.79, 9.82),
	},
	[10] = { -- Coutt and Schutz Tuning
		Vector3(29.61, -2678.44, 39.24),
		Vector3(-1341.26, 40.16, 5.00),
		Vector3(-249.49, 1132.42, 18.74),
	},
	[11] = { -- Ottos Autos
		Vector3(2859.93, -399.24, 6.5),
		Vector3(1270.39, 2652.09, 9.82),
		Vector3(1343.40, 482.87, 19.21),
	},
}

ROBABLE_VEHICLE_SHOP_MECHANIC_POSITION = {
	{Vector3(-1858.15, -1613.90, 20.76), {309, Vector3(-1861.55, -1610.55, 21.76), 225}},
	{Vector3(2320.44, 324.66, 25.72), {50, Vector3(2316.70, 327.09, 26.78), 233.81}},
	{Vector3(-1234.77, 1841.24, 39.23), {182, Vector3(-1231.95, 1836.87, 41.44), 50}},
	{Vector3(1785.30, -2350.97, 12.18), {182, Vector3(1782.32, -2346.71, 13.45), 232}},
	{Vector3(2462.55, 2490.02, 9.52), {309, Vector3(2459.54, 2483.51, 10.82), 317}},
}

CJ_CLOTHE_TYPES = {
	[0] = "Shirt",
	[1] = "Head",
	[2] = "Trousers",
	[3] = "Shoes",
	[4] = "TattoosLUA",
	[5] = "TattoosLLA",
	[6] = "TattoosRUA",
	[7] = "TattoosRLA",
	[8] = "TattoosB",
	[9] = "TattoosLC",
	[10] = "TattoosRC",
	[11] = "TattoosST",
	[12] = "TattoosLB",
	[13] = "Necklace",
	[14] = "Watches",
	[15] = "Glasses",
	[16] = "Hats",
	[17] = "Extra"
}
for i, v in pairs(CJ_CLOTHE_TYPES) do CJ_CLOTHE_TYPES[v] = i end
CJ_CLOTHE_TYPES["Head"] = 1 -- Work Arround, above not working - dont no why

CJ_CLOTHES = {
	["Shirt"] = {
		[0] = {["Name"] = "Üst yok", ["Price"] = 0},
		[1] = {["Name"] = "Siyah atlet", ["Price"] = 75},
		[2] = {["Name"] = "Beyaz atlet", ["Price"] = 75},
		[3] = {["Name"] = "Mavi beyaz çizgili tişört", ["Price"] = 100},
		[4] = {["Name"] = "Beyaz tişört (1)", ["Price"] = 100},
		[5] = {["Name"] = "I love LS T-Shirt", ["Price"] = 100},
		[6] = {["Name"] = "Homies T-Shirt", ["Price"] = 100},
		[7] = {["Name"] = "Kırmızı ekose gömlek", ["Price"] = 125},
		[8] = {["Name"] = "Mavi ekose gömlek", ["Price"] = 125},
		[9] = {["Name"] = "Parka", ["Price"] = 150},
		[10] = {["Name"] = "Yeşil tişört (1)", ["Price"] = 100},
		[11] = {["Name"] = "Turuncu tişört", ["Price"] = 100},
		[12] = {["Name"] = "Koşu ceketi (1)", ["Price"] = 125},
		[13] = {["Name"] = "Kolej ceketi (1)", ["Price"] = 150},
		[14] = {["Name"] = "Kolej ceketi (2)", ["Price"] = 150},
		[15] = {["Name"] = "Basketbol forması (1)", ["Price"] = 125},
		[16] = {["Name"] = "Basketbol forması (2)", ["Price"] = 125},
		[17] = {["Name"] = "Beyzbol forması (1)", ["Price"] = 125},
		[18] = {["Name"] = "Beyzbol forması (2)", ["Price"] = 125},
		[19] = {["Name"] = "Bordo tişört", ["Price"] = 100},
		[20] = {["Name"] = "Siyah tişört", ["Price"] = 100},
		[21] = {["Name"] = "Koşu ceketi (2)", ["Price"] = 125},
		[22] = {["Name"] = "Hockey Shirt", ["Price"] = 125},
		[23] = {["Name"] = "Beyaz yeşil forma", ["Price"] = 125},
		[24] = {["Name"] = "Eşofman üstü", ["Price"] = 125},
		[25] = {["Name"] = "Beyaz tişört (2)", ["Price"] = 100},
		[26] = {["Name"] = "Beyaz kırmızı tişört", ["Price"] = 100},
		[27] = {["Name"] = "Kırmızı kolej tişörtü", ["Price"] = 125},
		[28] = {["Name"] = "Beyaz tişört (3)", ["Price"] = 100},
		[29] = {["Name"] = "Beyaz yeşil tişört", ["Price"] = 100},
		[30] = {["Name"] = "Gri kapüşonlu", ["Price"] = 175},
		[31] = {["Name"] = "Yeşil kapüşonlular", ["Price"] = 175},
		[32] = {["Name"] = "Beyaz kapüşonlu", ["Price"] = 175},
		[33] = {["Name"] = "Mavi yelek", ["Price"] = 125},
		[34] = {["Name"] = "Yeşil uzun gömlek", ["Price"] = 150},
		[35] = {["Name"] = "Siyah uzun gömlek", ["Price"] = 150},
		[36] = {["Name"] = "Beyaz kazak", ["Price"] = 175},
		[37] = {["Name"] = "Mavi kapüşonlu", ["Price"] = 175},
		[38] = {["Name"] = "Siyah kapüşonlu", ["Price"] = 175},
		[39] = {["Name"] = "Yeşil kapüşonlu", ["Price"] = 175},
		[40] = {["Name"] = "Kahverengi uzun kollu", ["Price"] = 150},
		[41] = {["Name"] = "Açık mavi gömlek", ["Price"] = 125},
		[42] = {["Name"] = "Sarı gömlek", ["Price"] = 125},
		[43] = {["Name"] = "Gri gömlek", ["Price"] = 125},
		[44] = {["Name"] = "Yeşil gömlek", ["Price"] = 125},
		[45] = {["Name"] = "Krem tişört", ["Price"] = 100},
		[46] = {["Name"] = "Lila tişört", ["Price"] = 100},
		[47] = {["Name"] = "Kot gömlek, önü açık", ["Price"] = 175},
		[48] = {["Name"] = "Bowling gömleği", ["Price"] = 125},
		[49] = {["Name"] = "Kahverengi kapüşonlu", ["Price"] = 150},
		[50] = {["Name"] = "Basketbol forması (3)", ["Price"] = 125},
		[51] = {["Name"] = "Gri tişört", ["Price"] = 100},
		[52] = {["Name"] = "Açık gri tişört", ["Price"] = 100},
		[53] = {["Name"] = "Yeşil tişört (2)", ["Price"] = 100},
		[54] = {["Name"] = "Gri ceket", ["Price"] = 200},
		[55] = {["Name"] = "Siyah ceket (1)", ["Price"] = 200},
		[56] = {["Name"] = "Siyah deri ceket", ["Price"] = 175},
		[57] = {["Name"] = "Kot gömlek", ["Price"] = 150},
		[58] = {["Name"] = "Hawaii tişörtü (1)", ["Price"] = 100},
		[59] = {["Name"] = "Hawaii tişörtü (2)", ["Price"] = 100},
		[60] = {["Name"] = "Krem kolej ceketi", ["Price"] = 150},
		[61] = {["Name"] = "Kırmızı ceket", ["Price"] = 175},
		[62] = {["Name"] = "Açık mavi ceket", ["Price"] = 175},
		[63] = {["Name"] = "Sarı ceket", ["Price"] = 175},
		[64] = {["Name"] = "Koyu yeşil ceket", ["Price"] = 225},
		[65] = {["Name"] = "Siyah ceket (2)", ["Price"] = 250},
		[66] = {["Name"] = "Açık yeşil ceket", ["Price"] = 175},
		[67] = {["Name"] = "Mavi hırka", ["Price"] = 150},
	},
	["Head"] = {
		[0] = {["Name"] = "Kısa saç, siyah", ["Price"] = 50},
		[1] = {["Name"] = "Kısa saç, sarı", ["Price"] = 75},
		[2] = {["Name"] = "Kısa saç, kızıl", ["Price"] = 75},
		[3] = {["Name"] = "Kısa saç, mavi", ["Price"] = 75},
		[4] = {["Name"] = "Kısa saç yeşil ", ["Price"] = 75},
		[5] = {["Name"] = "Kısa saç, pembe", ["Price"] = 75},
		[6] = {["Name"] = "Kel", ["Price"] = 50},
		[7] = {["Name"] = "Kel, sakallı", ["Price"] = 70},
		[8] = {["Name"] = "Kel, bıyıklı", ["Price"] = 60},
		[9] = {["Name"] = "Kel, keçi sakallı", ["Price"] = 65},
		[10] = {["Name"] = "Boxer ", ["Price"] = 75},
		[11] = {["Name"] = "Yüksek afro", ["Price"] = 65},
		[12] = {["Name"] = "Köşeli", ["Price"] = 50},
		[13] = {["Name"] = "Kademeli", ["Price"] = 65},
		[14] = {["Name"] = "Kıvırcık ", ["Price"] = 80},
		[15] = {["Name"] = "Örgü", ["Price"] = 75},
		[16] = {["Name"] = "Örgü, sarı", ["Price"] = 80},
		[17] = {["Name"] = "Çizgili kesim", ["Price"] = 65},
		[18] = {["Name"] = "Oluklu kesim", ["Price"] = 65},
		[19] = {["Name"] = "Mohawk, siyah", ["Price"] = 45},
		[20] = {["Name"] = "Mohawk, sarı", ["Price"] = 50},
		[21] = {["Name"] = "Mohawk, pembe", ["Price"] = 50},
		[22] = {["Name"] = "Mohawk, sakallı", ["Price"] = 65},
		[23] = {["Name"] = "Afro", ["Price"] = 60},
		[24] = {["Name"] = "Afro, bıyıklı", ["Price"] = 70},
		[25] = {["Name"] = "Afro, sakallı", ["Price"] = 75},
		[26] = {["Name"] = "Afro, sarı", ["Price"] = 65},
		[27] = {["Name"] = "Yüksek düz kesim", ["Price"] = 60},
		[28] = {["Name"] = "Elvis", ["Price"] = 80},
		[29] = {["Name"] = "Sakal", ["Price"] = 45},
		[30] = {["Name"] = "Bıyık", ["Price"] = 35},
		[31] = {["Name"] = "Keçi sakalı", ["Price"] = 40},
		[32] = {["Name"] = "Afro, keçi sakallı", ["Price"] = 75},
	},
	["Trousers"] = {
		[0] = {["Name"] = "Pantolon yok", ["Price"] = 0},
		[1] = {["Name"] = "Yeşil kamuflaj", ["Price"] = 50},
		[2] = {["Name"] = "Gri kamuflaj pantolon", ["Price"] = 50},
		[3] = {["Name"] = "Gri kargo pantolon", ["Price"] = 50},
		[4] = {["Name"] = "Yeşil kargo pantolon", ["Price"] = 50},
		[5] = {["Name"] = "Gri eşofman altı", ["Price"] = 35},
		[6] = {["Name"] = "Koyu mavi eşofman altı", ["Price"] = 35},
		[7] = {["Name"] = "Mavi kot pantolon", ["Price"] = 35},
		[8] = {["Name"] = "Siyah iç çamaşırı", ["Price"] = 20},
		[9] = {["Name"] = "Kalpli don", ["Price"] = 20},
		[10] = {["Name"] = "Bej kumaş pantolon", ["Price"] = 100},
		[11] = {["Name"] = "Kırmızı eşofman altı", ["Price"] = 35},
		[12] = {["Name"] = "Koyu gri eşofman altı", ["Price"] = 35},
		[13] = {["Name"] = "Mavi eşofman altı", ["Price"] = 35},
		[14] = {["Name"] = "Yeşil eşofman altı", ["Price"] = 35},
		[15] = {["Name"] = "Beyaz şort", ["Price"] = 50},
		[16] = {["Name"] = "Boxer", ["Price"] = 50},
		[17] = {["Name"] = "Kırmızı şort (kısa)", ["Price"] = 50},
		[18] = {["Name"] = "Pembe eşofman altı", ["Price"] = 35},
		[19] = {["Name"] = "Gri şort (kısa)", ["Price"] = 50},
		[20] = {["Name"] = "Khaki Shorts", ["Price"] = 50},
		[21] = {["Name"] = "Gri şort (uzun)", ["Price"] = 50},
		[22] = {["Name"] = "Yeşil şort (uzun)", ["Price"] = 50},
		[23] = {["Name"] = "Kırmızı şort (uzun)", ["Price"] = 50},
		[24] = {["Name"] = "Mavi şort (uzun)", ["Price"] = 50},
		[25] = {["Name"] = "Yeşil şort (kısa)", ["Price"] = 50},
		[26] = {["Name"] = "Yeşil kot", ["Price"] = 35},
		[27] = {["Name"] = "Kırmızı kot pantolon", ["Price"] = 35},
		[28] = {["Name"] = "Bej keten pantolon", ["Price"] = 75},
		[29] = {["Name"] = "Khaki Chino", ["Price"] = 75},
		[30] = {["Name"] = "Haki keten şort", ["Price"] = 75},
		[31] = {["Name"] = "Mavi keten şort", ["Price"] = 75},
		[32] = {["Name"] = "Siyah keten pantolon", ["Price"] = 75},
		[33] = {["Name"] = "Mavi keten pantolon", ["Price"] = 75},
		[34] = {["Name"] = "Siyah deri pantolon", ["Price"] = 65},
		[35] = {["Name"] = "Siyah deri pantolon 2", ["Price"] = 65},
		[36] = {["Name"] = "Gri kumaş pantolon", ["Price"] = 100},
		[37] = {["Name"] = "Siyah kumaş pantolon", ["Price"] = 100},
		[38] = {["Name"] = "Mavi kot şort", ["Price"] = 35},
		[39] = {["Name"] = "Kırmızı kumaş pantolon", ["Price"] = 100},
		[40] = {["Name"] = "Mavi kumaş pantolon", ["Price"] = 100},
		[41] = {["Name"] = "Sarı kumaş pantolon", ["Price"] = 100},
		[42] = {["Name"] = "Koyu yeşil takım pantolonu", ["Price"] = 100},
		[43] = {["Name"] = "Siyah kumaş pantolon 2", ["Price"] = 100},
		[44] = {["Name"] = "Yeşil takım pantolonu", ["Price"] = 100},
	},
	["Shoes"] = {
		[0] = {["Name"] = "Yalın ayak", ["Price"] = 0},
		[1] = {["Name"] = "Kovboy çizmesi (1)", ["Price"] = 80},
		[2] = {["Name"] = "Basketbol ayakkabısı (1)", ["Price"] = 60},
		[3] = {["Name"] = "Basketbol ayakkabısı (2)", ["Price"] = 60},
		[4] = {["Name"] = "Spor ayakkabı (1)", ["Price"] = 75},
		[5] = {["Name"] = "Spor ayakkabı (2)", ["Price"] = 75},
		[6] = {["Name"] = "Spor ayakkabı (3)", ["Price"] = 75},
		[7] = {["Name"] = "Sandalet (1)", ["Price"] = 25},
		[8] = {["Name"] = "Sandalet (2)", ["Price"] = 25},
		[9] = {["Name"] = "Flip flops", ["Price"] = 20},
		[10] = {["Name"] = "Basketbol ayakkabısı (3)", ["Price"] = 60},
		[11] = {["Name"] = "Convers (1)", ["Price"] = 55},
		[12] = {["Name"] = "Convers (2)", ["Price"] = 55},
		[13] = {["Name"] = "Convers (3)", ["Price"] = 55},
		[14] = {["Name"] = "Convers (4)", ["Price"] = 55},
		[15] = {["Name"] = "Spor ayakkabı (4)", ["Price"] = 75},
		[16] = {["Name"] = "Spor ayakkabı (5)", ["Price"] = 75},
		[17] = {["Name"] = "Basketbol ayakkabısı (4)", ["Price"] = 60},
		[18] = {["Name"] = "Basketbol ayakkabısı (5)", ["Price"] = 60},
		[19] = {["Name"] = "Boks ayakkabısı", ["Price"] = 75},
		[20] = {["Name"] = "Convers (5)", ["Price"] = 55},
		[21] = {["Name"] = "Convers (6)", ["Price"] = 55},
		[22] = {["Name"] = "Convers (7)", ["Price"] = 55},
		[23] = {["Name"] = "Convers (8)", ["Price"] = 55},
		[24] = {["Name"] = "Spor ayakkabı (6)", ["Price"] = 75},
		[25] = {["Name"] = "Spor ayakkabı (7)", ["Price"] = 75},
		[26] = {["Name"] = "Basketbol ayakkabısı (6)", ["Price"] = 60},
		[27] = {["Name"] = "Basketbol ayakkabısı (7)", ["Price"] = 60},
		[28] = {["Name"] = "İş ayakkabısı (1)", ["Price"] = 50},
		[29] = {["Name"] = "İş ayakkabısı (2)", ["Price"] = 50},
		[30] = {["Name"] = "İş ayakkabısı (3)", ["Price"] = 50},
		[31] = {["Name"] = "İş ayakkabısı (4)", ["Price"] = 50},
		[32] = {["Name"] = "Kovboy çizmesi (2)", ["Price"] = 80},
		[33] = {["Name"] = "Motorcu botu (1)", ["Price"] = 80},
		[34] = {["Name"] = "Motorcu botu (2)", ["Price"] = 80},
		[35] = {["Name"] = "Klasik ayakkabı (1)", ["Price"] = 100},
		[36] = {["Name"] = "Klasik ayakkabı (2)", ["Price"] = 100},
		[37] = {["Name"] = "Klasik ayakkabı (3)", ["Price"] = 100},
	},
	["TattoosLUA"] = {
		[-1] = {["Name"] = "Dövme yok", ["Price"] = 0},
		[0] = {["Name"] = "Weed", ["Price"] = 70},
		[1] = {["Name"] = "Rest in peace", ["Price"] = 90},
		[2] = {["Name"] = "Spider", ["Price"] = 100},
	},
	["TattoosLLA"] = {
		[-1] = {["Name"] = "Dövme yok", ["Price"] = 0},
		[0] = {["Name"] = "Gun", ["Price"] = 70},
		[1] = {["Name"] = "Haç (1)", ["Price"] = 150},
		[2] = {["Name"] = "Haç (2)", ["Price"] = 125},
		[3] = {["Name"] = "Haç (3)", ["Price"] = 100},
	},
	["TattoosRUA"] = {
		[-1] = {["Name"] = "Dövme yok", ["Price"] = 0},
		[0] = {["Name"] = "Aztec", ["Price"] = 80},
		[1] = {["Name"] = "Taç (1)", ["Price"] = 150},
		[2] = {["Name"] = "Taç (2)", ["Price"] = 125},
		[3] = {["Name"] = "Africa", ["Price"] = 80},
	},
	["TattoosRLA"] = {
		[-1] = {["Name"] = "Dövme yok", ["Price"] = 0},
		[0] = {["Name"] = "Haç (1)", ["Price"] = 125},
		[1] = {["Name"] = "Haç (2)", ["Price"] = 150},
		[2] = {["Name"] = "Haç (3)", ["Price"] = 175},
		[3] = {["Name"] = "Mary", ["Price"] = 120},
	},
	["TattoosB"] = {
		[-1] = {["Name"] = "Dövme yok", ["Price"] = 0},
		[0] = {["Name"] = "SA (1)", ["Price"] = 200},
		[1] = {["Name"] = "SA (2)", ["Price"] = 215},
		[2] = {["Name"] = "SA (3)", ["Price"] = 215},
		[3] = {["Name"] = "West side", ["Price"] = 175},
		[4] = {["Name"] = "Santos", ["Price"] = 150},
		[5] = {["Name"] = "Poker", ["Price"] = 175},
		[6] = {["Name"] = "Gun", ["Price"] =200},
	},
	["TattoosLC"] = {
		[-1] = {["Name"] = "Dövme yok", ["Price"] = 0},
		[0] = {["Name"] = "Crown", ["Price"] = 100},
		[1] = {["Name"] = "Silah (1)", ["Price"] = 105},
		[2] = {["Name"] = "Silah (2)", ["Price"] = 105},
		[3] = {["Name"] = "Homeboy", ["Price"] = 125},
		[4] = {["Name"] = "Bullet", ["Price"] = 75},
		[5] = {["Name"] = "Rasta", ["Price"] = 60},
	},
	["TattoosRC"] = {
		[-1] = {["Name"] = "Dövme yok", ["Price"] = 0},
		[0] = {["Name"] = "LS (1)", ["Price"] = 75},
		[1] = {["Name"] = "Ls (2)", ["Price"] = 90},
		[2] = {["Name"] = "Ls (3)", ["Price"] = 100},
		[3] = {["Name"] = "Ls (4)", ["Price"] = 115},
		[4] = {["Name"] = "Ls (5)", ["Price"] = 110},
		[5] = {["Name"] = "OG", ["Price"] = 110},
		[6] = {["Name"] = "Weed", ["Price"] = 125},
	},
	["TattoosST"] = {
		[-1] = {["Name"] = "Dövme yok", ["Price"] = 0},
		[0] = {["Name"] = "Grove (1)", ["Price"] = 90},
		[1] = {["Name"] = "Grove (2)", ["Price"] = 100},
		[2] = {["Name"] = "Grove (3)", ["Price"] = 90},
		[3] = {["Name"] = "Zar (1)", ["Price"] = 80},
		[4] = {["Name"] = "Zar (2)", ["Price"] = 80},
		[5] = {["Name"] = "Jail", ["Price"] = 75},
		[6] = {["Name"] = "Godsgift", ["Price"] = 110},
	},
	["TattoosLB"] = {
		[-1] = {["Name"] = "Dövme yok", ["Price"] = 0},
		[0] = {["Name"] = "Angels", ["Price"] = 200},
		[1] = {["Name"] = "Mayabird", ["Price"] = 175},
		[2] = {["Name"] = "Dagger", ["Price"] = 210},
		[3] = {["Name"] = "Mask", ["Price"] = 150},
		[4] = {["Name"] = "Cross", ["Price"] = 135},
		[5] = {["Name"] = "Mayaface", ["Price"] = 165},
	},
	["Necklace"] = {
		[-1] = {["Name"] = "Kolye yok", ["Price"] = 0},
		[0] = {["Name"] = "Künye", ["Price"] = 50},
		[1] = {["Name"] = "Africa", ["Price"] = 50},
		[2] = {["Name"] = "Kronometre", ["Price"] = 55},
		[3] = {["Name"] = "Necksaints", ["Price"] = 50},
		[4] = {["Name"] = "Neckhash", ["Price"] = 75},
		[5] = {["Name"] = "Gümüş zincir", ["Price"] = 50},
		[6] = {["Name"] = "Altın zincir", ["Price"] = 80},
		[7] = {["Name"] = "Gümüş zincir 2", ["Price"] = 50},
		[8] = {["Name"] = "Altın zincir 2", ["Price"] = 150},
		[9] = {["Name"] = "Dolar kolyesi", ["Price"] = 250},
		[10] = {["Name"] = "Big Dollar", ["Price"] = 350},
		[11] = {["Name"] = "Haç", ["Price"] = 500},
	},
	["Watches"] = {
		[-1] = {["Name"] = "Saat yok", ["Price"] = 0},
		[0] = {["Name"] = "Spor saat, pembe", ["Price"] = 50},
		[1] = {["Name"] = "Spor saat, sarı", ["Price"] = 50},
		[2] = {["Name"] = "Mavi saat", ["Price"] = 100},
		[3] = {["Name"] = "Siyah saat", ["Price"] = 100},
		[4] = {["Name"] = "Siyah beyaz saat", ["Price"] = 115},
		[5] = {["Name"] = "Yeşil saat", ["Price"] = 115},
		[6] = {["Name"] = "Gümüş saat", ["Price"] = 250},
		[7] = {["Name"] = "Bronz saat", ["Price"] = 250},
		[8] = {["Name"] = "Altın siyah saat", ["Price"] = 2500},
		[9] = {["Name"] = "Gümüş beyaz saat", ["Price"] = 1500},
		[10] = {["Name"] = "Altın beyaz saat", ["Price"] = 2500},
		[11] = {["Name"] = "Gümüş siyah saat", ["Price"] = 1500},
	},
	["Glasses"] = {
		[-1] = {["Name"] = "Gözlük yok", ["Price"] = 0},
		[0] = {["Name"] = "Şaka gözlüğü", ["Price"] = 100},
		[1] = {["Name"] = "Maske", ["Price"] = 100},
		[2] = {["Name"] = "Göz bandı", ["Price"] = 100},
		[3] = {["Name"] = "Tasarım gözlük", ["Price"] = 150},
		[4] = {["Name"] = "Retro gözlük", ["Price"] = 75},
		[5] = {["Name"] = "Kırmızı yüz örtüsü", ["Price"] = 30},
		[6] = {["Name"] = "Mavi yüz örtüsü", ["Price"] = 30},
		[7] = {["Name"] = "Yeşil yüz bandanası", ["Price"] = 30},
		[8] = {["Name"] = "Siyah yüz örtüsü", ["Price"] = 30},
		[9] = {["Name"] = "Pilot gözlüğü", ["Price"] = 90},
		[10] = {["Name"] = "Tasarım güneş gözlüğü", ["Price"] = 150},
		[11] = {["Name"] = "Yeşil günlük gözlük", ["Price"] = 75},
		[12] = {["Name"] = "Kırmızı günlük gözlük", ["Price"] = 75},
		[13] = {["Name"] = "Mavi günlük gözlük", ["Price"] = 75},
		[14] = {["Name"] = "Günlük gözlük", ["Price"] = 75},
		[15] = {["Name"] = "Siyah günlük gözlük", ["Price"] = 75},
		[16] = {["Name"] = "İş gözlüğü", ["Price"] = 100},
	},
	["Hats"] = {
		[-1] = {["Name"] = "Başlık yok", ["Price"] = 0},
		[0] = {["Name"] = "Kırmızı bandana", ["Price"] = 40},
		[1] = {["Name"] = "Mavi bandana", ["Price"] = 40},
		[2] = {["Name"] = "Yeşil bandana", ["Price"] = 40},
		[3] = {["Name"] = "Siyah bandana", ["Price"] = 40},
		[4] = {["Name"] = "Kırmızı bağlı bandana", ["Price"] = 40},
		[5] = {["Name"] = "Mavi bağlı bandana", ["Price"] = 40},
		[6] = {["Name"] = "Siyah bağlı bandana", ["Price"] = 40},
		[7] = {["Name"] = "Yeşil bandana, düğümlü", ["Price"] = 40},
		[8] = {["Name"] = "Örgü bere", ["Price"] = 50},
		[9] = {["Name"] = "Trucker Cap", ["Price"] = 50},
		[10] = {["Name"] = "Kovboy şapkası (1)", ["Price"] = 50},
		[11] = {["Name"] = "Kovboy şapkası (2)", ["Price"] = 50},
		[12] = {["Name"] = "Kırmızı kask", ["Price"] = 70},
		[13] = {["Name"] = "Mavi kask", ["Price"] = 70},
		[14] = {["Name"] = "Boxer Cap", ["Price"] = 100},
		[15] = {["Name"] = "Hokey maskesi", ["Price"] = 100},
		[16] = {["Name"] = "Yeşil şapka (öne)", ["Price"] = 60},
		[17] = {["Name"] = "Yeşil şapka (arkaya)", ["Price"] = 60},
		[18] = {["Name"] = "Yeşil şapka (yana)", ["Price"] = 60},
		[19] = {["Name"] = "Yeşil şapka (hafif yana)", ["Price"] = 60},
		[20] = {["Name"] = "Yeşil şapka (yukarı)", ["Price"] = 60},
		[21] = {["Name"] = "Motorcu kaskı", ["Price"] = 100},
		[22] = {["Name"] = "Kırmızı şapka (önden)", ["Price"] = 60},
		[23] = {["Name"] = "Kırmızı şapka (arkadan)", ["Price"] = 60},
		[24] = {["Name"] = "Kırmızı şapka (yandan)", ["Price"] = 60},
		[25] = {["Name"] = "Kırmızı şapka (hafif yandan)", ["Price"] = 60},
		[26] = {["Name"] = "Kırmızı şapka (yukarı)", ["Price"] = 60},
		[27] = {["Name"] = "Mavi şapka (önden)", ["Price"] = 60},
		[28] = {["Name"] = "Mavi şapka (arkadan)", ["Price"] = 60},
		[29] = {["Name"] = "Mavi şapka (yandan)", ["Price"] = 60},
		[30] = {["Name"] = "Mavi şapka (hafif yandan)", ["Price"] = 60},
		[31] = {["Name"] = "Mavi şapka (yukarı)", ["Price"] = 60},
		[32] = {["Name"] = "Siyah yün bere", ["Price"] = 50},
		[33] = {["Name"] = "Yeşil yün bere", ["Price"] = 50},
		[34] = {["Name"] = "Siyah şapka", ["Price"] = 40},
		[35] = {["Name"] = "Ekose şapka", ["Price"] = 40},
		[36] = {["Name"] = "Sarı şapka (önden)", ["Price"] = 60},
		[37] = {["Name"] = "Sarı şapka (arkadan)", ["Price"] = 60},
		[38] = {["Name"] = "Sarı şapka (yandan)", ["Price"] = 60},
		[39] = {["Name"] = "Sarı şapka (hafif yandan)", ["Price"] = 60},
		[40] = {["Name"] = "Sarı şapka (yukarı)", ["Price"] = 60},
		[41] = {["Name"] = "Kırmızı bere", ["Price"] = 75},
		[42] = {["Name"] = "Siyah bere", ["Price"] = 75},
		[43] = {["Name"] = "Siyah şapka (önden)", ["Price"] = 60},
		[44] = {["Name"] = "Siyah şapka (arkadan)", ["Price"] = 60},
		[45] = {["Name"] = "Siyah şapka (yandan)", ["Price"] = 60},
		[46] = {["Name"] = "Siyah şapka (hafif yandan)", ["Price"] = 60},
		[47] = {["Name"] = "Siyah şapka (yukarı)", ["Price"] = 60},
		[48] = {["Name"] = "Koyu renk şapka", ["Price"] = 80},
		[49] = {["Name"] = "Açık renk şapka", ["Price"] = 80},
		[50] = {["Name"] = "Siyah yuvarlak şapka", ["Price"] = 60},
		[51] = {["Name"] = "Kırmızı yuvarlak şapka", ["Price"] = 60},
		[52] = {["Name"] = "Mavi yuvarlak şapka", ["Price"] = 60},
		[53] = {["Name"] = "Sarı yuvarlak şapka", ["Price"] = 60},
		[54] = {["Name"] = "Gri balıkçı şapkası", ["Price"] = 50},
		[55] = {["Name"] = "Yeşil yuvarlak şapka", ["Price"] = 60},
		[56] = {["Name"] = "Siyah balıkçı şapkası", ["Price"] = 50},
	},
	["Extra"] = {},
}
