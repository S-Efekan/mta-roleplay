Migration_20261231_1730_insa = {}

Migration_20261231_1730_insa.Database = MigrationManager.DATABASES.GAME;

Migration_20261231_1730_insa.Up = function(game, logs, premium)
    return [[
        CREATE TABLE `vrp_build_objects` (
            `Id` int(11) NOT NULL AUTO_INCREMENT,
            `OwnerType` varchar(16) NOT NULL,
            `OwnerId` int(11) NOT NULL,
            `Model` smallint(5) unsigned NOT NULL,
            `PosX` float NOT NULL,
            `PosY` float NOT NULL,
            `PosZ` float NOT NULL,
            `Rotation` float NOT NULL,
            PRIMARY KEY (`Id`),
            KEY `Owner` (`OwnerType`, `OwnerId`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

        CREATE TABLE `vrp_plots` (
            `Id` int(11) NOT NULL,
            `OwnerId` int(11) NOT NULL,
            `Wood` int(11) NOT NULL DEFAULT 0,
            `Friends` text NOT NULL,
            PRIMARY KEY (`Id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

        CREATE TABLE `vrp_property_tax` (
            `Type` varchar(16) NOT NULL,
            `Id` int(11) NOT NULL,
            `Missed` tinyint(4) NOT NULL,
            PRIMARY KEY (`Type`, `Id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]]
end
