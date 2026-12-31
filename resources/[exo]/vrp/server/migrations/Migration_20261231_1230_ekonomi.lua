Migration_20261231_1230_ekonomi = {}

Migration_20261231_1230_ekonomi.Database = MigrationManager.DATABASES.GAME;

Migration_20261231_1230_ekonomi.Up = function(game, logs, premium)
    return [[
        CREATE TABLE `vrp_player_economy` (
            `Id` int(11) NOT NULL,
            `BlackMoney` bigint(20) NOT NULL DEFAULT 0,
            `JobXP` text NOT NULL,
            `BadLuck` int(11) NOT NULL DEFAULT 0,
            `Permits` text NOT NULL,
            PRIMARY KEY (`Id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]]
end
