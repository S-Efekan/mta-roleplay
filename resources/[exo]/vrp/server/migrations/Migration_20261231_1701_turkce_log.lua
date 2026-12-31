Migration_20261231_1701_turkce_log = {}

Migration_20261231_1701_turkce_log.Database = MigrationManager.DATABASES.LOGS;

-- ı, ş, ğ ve İ latin1 kolonlarda saklanamıyor
Migration_20261231_1701_turkce_log.Up = function(game, logs, premium)
    return [[
        ALTER TABLE `vrpLogs_Actions` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_AdminActionVehicle` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_AdminDrun` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_Ammunation` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_AntiCheatKicks` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_Arrest` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_Damage` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_DrugHarvest` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_DrugPlants` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_DrugUse` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_Errors` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_EventHalloween` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_FireManager` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_GangwarDebugLog` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_GangwarStatistics` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_GangwarTopList` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_Groups` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_Heal` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_House` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_Kills` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_MagicButton` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_MoneyNew` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_PlayhousePlayers` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_PricePool` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_PunishLog` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_Roulette` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_WorldItemLog` CONVERT TO CHARACTER SET utf8mb4;
        ALTER TABLE `vrpLogs_propertiesfreed` CONVERT TO CHARACTER SET utf8mb4;
    ]]
end
