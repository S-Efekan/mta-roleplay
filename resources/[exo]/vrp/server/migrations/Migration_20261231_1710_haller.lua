Migration_20261231_1710_haller = {}

Migration_20261231_1710_haller.Database = MigrationManager.DATABASES.GAME;

Migration_20261231_1710_haller.Up = function(game, logs, premium)
    return [[
        CREATE TABLE `vrp_market` (
            `Hall` varchar(8) NOT NULL,
            `Good` varchar(16) NOT NULL,
            `Stock` double NOT NULL,
            `Average` double NOT NULL,
            PRIMARY KEY (`Hall`, `Good`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

        CREATE TABLE `vrp_price_book` (
            `PlayerId` int(11) NOT NULL,
            `Hall` varchar(8) NOT NULL,
            `Prices` text NOT NULL,
            `Time` int(11) NOT NULL,
            PRIMARY KEY (`PlayerId`, `Hall`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

        CREATE TABLE `vrp_vehicle_cargo` (
            `VehicleId` int(11) NOT NULL,
            `Cargo` text NOT NULL,
            PRIMARY KEY (`VehicleId`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

        CREATE TABLE `vrp_supply_orders` (
            `Id` int(11) NOT NULL AUTO_INCREMENT,
            `ShopId` int(11) NOT NULL,
            `Good` varchar(16) NOT NULL,
            `Amount` int(11) NOT NULL,
            `Price` int(11) NOT NULL,
            PRIMARY KEY (`Id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]]
end
