Migration_20261231_1920_destek = {}

Migration_20261231_1920_destek.Database = MigrationManager.DATABASES.GAME;

-- State: 0 açık, 1 cevaplandı, 2 kapandı
Migration_20261231_1920_destek.Up = function(game, logs, premium)
    return [[
        CREATE TABLE `vrp_support` (
            `Id` int(11) NOT NULL AUTO_INCREMENT,
            `PlayerId` int(11) NOT NULL,
            `Kind` varchar(12) NOT NULL,
            `Text` varchar(240) NOT NULL,
            `Position` varchar(60) NOT NULL DEFAULT '',
            `Time` int(11) NOT NULL,
            `State` tinyint(1) NOT NULL DEFAULT 0,
            `AdminId` int(11) NOT NULL DEFAULT 0,
            `Answer` varchar(240) NOT NULL DEFAULT '',
            `Seen` tinyint(1) NOT NULL DEFAULT 1,
            PRIMARY KEY (`Id`),
            KEY `player` (`PlayerId`, `State`),
            KEY `state` (`State`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]]
end
