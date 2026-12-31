Migration_20261231_1910_telefon = {}

Migration_20261231_1910_telefon.Database = MigrationManager.DATABASES.GAME;

Migration_20261231_1910_telefon.Up = function(game, logs, premium)
    return [[
        CREATE TABLE `vrp_phone_messages` (
            `Id` int(11) NOT NULL AUTO_INCREMENT,
            `Sender` int(11) NOT NULL,
            `Receiver` int(11) NOT NULL,
            `Text` varchar(200) NOT NULL,
            `Time` int(11) NOT NULL,
            `Seen` tinyint(1) NOT NULL DEFAULT 0,
            PRIMARY KEY (`Id`),
            KEY `sender` (`Sender`),
            KEY `receiver` (`Receiver`, `Seen`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

        CREATE TABLE `vrp_phone_ads` (
            `Id` int(11) NOT NULL AUTO_INCREMENT,
            `PlayerId` int(11) NOT NULL,
            `Title` varchar(40) NOT NULL,
            `Text` varchar(160) NOT NULL,
            `Number` int(11) NOT NULL,
            `Time` int(11) NOT NULL,
            PRIMARY KEY (`Id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]]
end
