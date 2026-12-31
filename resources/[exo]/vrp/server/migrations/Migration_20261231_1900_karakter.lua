Migration_20261231_1900_karakter = {}

Migration_20261231_1900_karakter.Database = MigrationManager.DATABASES.GAME;

Migration_20261231_1900_karakter.Up = function(game, logs, premium)
    return [[
        CREATE TABLE `vrp_character_identity` (
            `Id` int(11) NOT NULL,
            `FirstName` varchar(24) NOT NULL,
            `LastName` varchar(24) NOT NULL,
            `BirthYear` smallint(6) NOT NULL,
            `BirthPlace` varchar(24) NOT NULL,
            `Gender` varchar(8) NOT NULL,
            `CreatedAt` datetime NOT NULL DEFAULT current_timestamp(),
            PRIMARY KEY (`Id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]]
end
