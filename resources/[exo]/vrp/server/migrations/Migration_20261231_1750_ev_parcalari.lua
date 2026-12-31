Migration_20261231_1750_ev_parcalari = {}

Migration_20261231_1750_ev_parcalari.Database = MigrationManager.DATABASES.GAME;

Migration_20261231_1750_ev_parcalari.Up = function(game, logs, premium)
    return [[
        ALTER TABLE `vrp_plots` ADD COLUMN `Base` float DEFAULT NULL;
        CREATE TABLE `vrp_listings` (
            `Type` varchar(16) NOT NULL,
            `Id` int(11) NOT NULL,
            `Price` int(11) NOT NULL,
            `Office` int(11) NOT NULL DEFAULT 0,
            PRIMARY KEY (`Type`, `Id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]]
end
