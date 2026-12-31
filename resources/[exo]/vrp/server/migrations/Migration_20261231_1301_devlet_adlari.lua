Migration_20261231_1301_devlet_adlari = {}
Migration_20261231_1301_devlet_adlari.Database = MigrationManager.DATABASES.GAME

-- Name_Short kodda karşılaştırıldığı için değişmez. Tablo latin1'di, İ ve ğ sığmıyordu.
Migration_20261231_1301_devlet_adlari.Up = function()
	return [[
		ALTER TABLE `vrp_factions` CONVERT TO CHARACTER SET utf8mb4;
		UPDATE `vrp_factions` SET `Name` = 'Polis' WHERE `Id` = 1;
		UPDATE `vrp_factions` SET `Name` = 'İstihbarat' WHERE `Id` = 2;
		UPDATE `vrp_factions` SET `Name` = 'Jandarma' WHERE `Id` = 3;
		UPDATE `vrp_factions` SET `Name` = 'Sağlık' WHERE `Id` = 4;
	]]
end
