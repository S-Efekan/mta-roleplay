Migration_20261231_1720_lokantalar = {}

Migration_20261231_1720_lokantalar.Database = MigrationManager.DATABASES.GAME;

Migration_20261231_1720_lokantalar.Up = function(game, logs, premium)
    return [[
        CREATE TABLE `vrp_restaurants` (
            `ShopId` int(11) NOT NULL,
            `OwnerId` int(11) NOT NULL,
            `Data` text NOT NULL,
            `LastRent` int(11) NOT NULL,
            `LastOpen` int(11) NOT NULL,
            PRIMARY KEY (`ShopId`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]]
end
