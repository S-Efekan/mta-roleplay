Migration_20261231_1740_isletmeler = {}

Migration_20261231_1740_isletmeler.Database = MigrationManager.DATABASES.GAME;

Migration_20261231_1740_isletmeler.Up = function(game, logs, premium)
    return [[
        CREATE TABLE `vrp_master_business` (
            `OwnerId` int(11) NOT NULL,
            `Job` varchar(16) NOT NULL,
            `Data` text NOT NULL,
            `LastWork` int(11) NOT NULL,
            PRIMARY KEY (`OwnerId`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]]
end
