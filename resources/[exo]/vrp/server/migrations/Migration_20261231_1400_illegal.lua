Migration_20261231_1400_illegal = {}

Migration_20261231_1400_illegal.Database = MigrationManager.DATABASES.GAME

Migration_20261231_1400_illegal.Up = function(game, logs, premium)
	-- Eşya adları latin1 sütunlarda; ı, ş, ğ orada saklanamaz
	return [[
		ALTER TABLE `vrp_inventory_items` CONVERT TO CHARACTER SET utf8mb4;
		ALTER TABLE `vrp_inventory_slots` CONVERT TO CHARACTER SET utf8mb4;
		CREATE TABLE IF NOT EXISTS `vrp_illegal_players` (
			`Id` int(11) NOT NULL,
			`Since` int(11) NOT NULL DEFAULT 0,
			`Crimes` int(11) NOT NULL DEFAULT 0,
			`LastCrime` int(11) NOT NULL DEFAULT 0,
			`CleanAsked` int(11) NOT NULL DEFAULT 0,
			`LeftGang` int(11) NOT NULL DEFAULT 0,
			`Forged` int(11) NOT NULL DEFAULT 0,
			`Daily` varchar(1024) NOT NULL DEFAULT '',
			PRIMARY KEY (`Id`)
		) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
		CREATE TABLE IF NOT EXISTS `vrp_illegal_settings` (
			`Name` varchar(64) NOT NULL,
			`Value` varchar(255) NOT NULL,
			PRIMARY KEY (`Name`)
		) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
		CREATE TABLE IF NOT EXISTS `vrp_gangs` (
			`Id` int(11) NOT NULL,
			`Founded` int(11) NOT NULL DEFAULT 0,
			`Missed` int(11) NOT NULL DEFAULT 0,
			`DuesWeek` int(11) NOT NULL DEFAULT 0,
			`Stash` int(11) NOT NULL DEFAULT 0,
			`Arms` int(11) NOT NULL DEFAULT 0,
			`Plot` int(11) NOT NULL DEFAULT 0,
			`LastRaid` int(11) NOT NULL DEFAULT 0,
			`LastWar` int(11) NOT NULL DEFAULT 0,
			PRIMARY KEY (`Id`)
		) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
		CREATE TABLE IF NOT EXISTS `vrp_gang_base_parts` (
			`Id` int(11) NOT NULL AUTO_INCREMENT,
			`Gang` int(11) NOT NULL,
			`Type` varchar(32) NOT NULL,
			`X` float NOT NULL, `Y` float NOT NULL, `Z` float NOT NULL, `Rot` float NOT NULL,
			PRIMARY KEY (`Id`), KEY `Gang` (`Gang`)
		) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
		CREATE TABLE IF NOT EXISTS `vrp_turf_zones` (
			`Id` int(11) NOT NULL,
			`Owner` int(11) NOT NULL DEFAULT 0,
			`Protected` int(11) NOT NULL DEFAULT 0,
			`TributeDay` int(11) NOT NULL DEFAULT 0,
			`Walls` varchar(255) NOT NULL DEFAULT '',
			PRIMARY KEY (`Id`)
		) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
		CREATE TABLE IF NOT EXISTS `vrp_turf_wars` (
			`Id` int(11) NOT NULL AUTO_INCREMENT,
			`Zone` int(11) NOT NULL,
			`Attacker` int(11) NOT NULL,
			`Defender` int(11) NOT NULL,
			`StartsAt` int(11) NOT NULL,
			`Postponed` int(1) NOT NULL DEFAULT 0,
			`Result` varchar(16) NOT NULL DEFAULT '',
			PRIMARY KEY (`Id`)
		) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
		CREATE TABLE IF NOT EXISTS `vrp_house_security` (
			`House` int(11) NOT NULL,
			`LastRob` int(11) NOT NULL DEFAULT 0,
			`Alarm` int(1) NOT NULL DEFAULT 0,
			`InsuredUntil` int(11) NOT NULL DEFAULT 0,
			PRIMARY KEY (`House`)
		) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
		CREATE TABLE IF NOT EXISTS `vrp_fake_ids` (
			`Id` int(11) NOT NULL AUTO_INCREMENT,
			`Forger` int(11) NOT NULL,
			`Holder` int(11) NOT NULL DEFAULT 0,
			`Name` varchar(64) NOT NULL,
			`Level` int(11) NOT NULL,
			`Quality` float NOT NULL,
			`Expires` int(11) NOT NULL DEFAULT 0,
			PRIMARY KEY (`Id`), KEY `Holder` (`Holder`)
		) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
		INSERT INTO `vrp_inventory_items` (`Objektname`, `Tasche`, `stack_max`, `max_items`, `Info`, `wegwerfen`, `Handel`, `Icon`, `verbraucht`, `ModelID`, `MaxWear`) VALUES
			('Maymuncuk', 'Items', 10, 20, 'Kilit açmak için ince metal takım.', 1, 1, 'Items/Reparaturkit.png', 0, 0, NULL),
			('Sprey boya', 'Items', 5, 10, 'Yeraltındaki duvarlara çete işareti çizmek için.', 1, 1, 'Items/EmptyBottle.png', 0, 0, NULL),
			('Çalıntı eşya', 'Items', 100, 200, 'Evlerden çıkan küçük eşyalar. Çalıntı malcı alır.', 1, 1, 'Objekte/diebesgut.png', 0, 3915, NULL),
			('Kimyasal', 'Items', 50, 100, 'Laboratuvarda kristal pişirmek için ham madde.', 1, 1, 'Items/Kanne.png', 0, 0, NULL),
			('Esrar paketi', 'Drogen', 50, 100, 'Satışa hazır paket.', 1, 1, 'Drogen/Weed.png', 0, 1575, NULL),
			('Kristal paketi', 'Drogen', 50, 100, 'Satışa hazır paket.', 1, 1, 'Drogen/Koks.png', 0, 1575, NULL),
			('Faturasız mal', 'Objekte', 100, 100, 'Kara parayla alınmış mal. Kontrolde el konur.', 1, 0, 'Items/Paeckchen.png', 0, 0, NULL),
			('Boş kimlik kartı', 'Items', 10, 10, 'Üstü basılmamış kart.', 1, 1, 'Items/Clubcard.png', 0, 0, NULL),
			('Özel mürekkep', 'Items', 10, 10, 'Kimlik baskısı için mürekkep.', 1, 1, 'Items/Spinner.png', 0, 0, NULL);
	]]
end
