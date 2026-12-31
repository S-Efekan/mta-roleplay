Migration_20261231_1300_devlet = {}
Migration_20261231_1300_devlet.Database = MigrationManager.DATABASES.GAME

Migration_20261231_1300_devlet.Up = function(gameDatabase, logsDatabase, premiumDatabase)
	return [[
		CREATE TABLE IF NOT EXISTS `vrp_state_career` (
			`PlayerId` int(11) NOT NULL,
			`Track` varchar(16) NOT NULL DEFAULT '',
			`Stage` varchar(16) NOT NULL DEFAULT '',
			`ExamLock` int(11) NOT NULL DEFAULT 0,
			`Lessons` int(11) NOT NULL DEFAULT 0,
			`JoinedAt` int(11) NOT NULL DEFAULT 0,
			`Tasks` int(11) NOT NULL DEFAULT 0,
			`WeekStart` int(11) NOT NULL DEFAULT 0,
			`WeekTasks` int(11) NOT NULL DEFAULT 0,
			`Passive` tinyint(1) NOT NULL DEFAULT 0,
			`LeftAt` int(11) NOT NULL DEFAULT 0,
			`OfficerWanteds` int(11) NOT NULL DEFAULT 0,
			PRIMARY KEY (`PlayerId`)
		) DEFAULT CHARSET=utf8mb4;
		CREATE TABLE IF NOT EXISTS `vrp_state_rewards` (
			`Kind` varchar(16) NOT NULL,
			`Target` int(11) NOT NULL,
			`Day` int(11) NOT NULL,
			PRIMARY KEY (`Kind`, `Target`, `Day`)
		) DEFAULT CHARSET=utf8mb4;
		CREATE TABLE IF NOT EXISTS `vrp_criminal_records` (
			`Id` int(11) NOT NULL AUTO_INCREMENT,
			`PlayerId` int(11) NOT NULL,
			`OfficerId` int(11) NOT NULL DEFAULT 0,
			`Crimes` text NOT NULL,
			`Wanteds` int(11) NOT NULL DEFAULT 0,
			`Minutes` int(11) NOT NULL DEFAULT 0,
			`Lawyer` tinyint(1) NOT NULL DEFAULT 0,
			`WorkSeconds` int(11) NOT NULL DEFAULT 0,
			`Date` int(11) NOT NULL,
			`Cleared` tinyint(1) NOT NULL DEFAULT 0,
			PRIMARY KEY (`Id`),
			KEY `PlayerId` (`PlayerId`)
		) DEFAULT CHARSET=utf8mb4;
		CREATE TABLE IF NOT EXISTS `vrp_fugitives` (
			`PlayerId` int(11) NOT NULL,
			`Minutes` int(11) NOT NULL,
			`Date` int(11) NOT NULL,
			PRIMARY KEY (`PlayerId`)
		) DEFAULT CHARSET=utf8mb4;
		CREATE TABLE IF NOT EXISTS `vrp_police_queries` (
			`Id` int(11) NOT NULL AUTO_INCREMENT,
			`OfficerId` int(11) NOT NULL,
			`Kind` varchar(16) NOT NULL,
			`Query` varchar(64) NOT NULL,
			`Date` int(11) NOT NULL,
			PRIMARY KEY (`Id`)
		) DEFAULT CHARSET=utf8mb4;
		CREATE TABLE IF NOT EXISTS `vrp_stolen_vehicles` (
			`VehicleId` int(11) NOT NULL,
			`Reason` varchar(128) NOT NULL DEFAULT '',
			`ReporterId` int(11) NOT NULL DEFAULT 0,
			`Date` int(11) NOT NULL,
			PRIMARY KEY (`VehicleId`)
		) DEFAULT CHARSET=utf8mb4;
		CREATE TABLE IF NOT EXISTS `vrp_informant_tips` (
			`Id` int(11) NOT NULL AUTO_INCREMENT,
			`PlayerId` int(11) NOT NULL,
			`Kind` varchar(16) NOT NULL,
			`Info` varchar(64) NOT NULL,
			`Date` int(11) NOT NULL,
			`Status` varchar(16) NOT NULL DEFAULT 'bekliyor',
			`Applied` tinyint(1) NOT NULL DEFAULT 0,
			PRIMARY KEY (`Id`),
			KEY `PlayerId` (`PlayerId`)
		) DEFAULT CHARSET=utf8mb4;
		CREATE TABLE IF NOT EXISTS `vrp_state_vars` (
			`Name` varchar(32) NOT NULL,
			`Value` varchar(255) NOT NULL,
			PRIMARY KEY (`Name`)
		) DEFAULT CHARSET=utf8mb4;
	]]
end
