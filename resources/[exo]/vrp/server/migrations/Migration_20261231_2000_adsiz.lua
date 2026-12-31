Migration_20261231_2000_adsiz = {}
Migration_20261231_2000_adsiz.Database = MigrationManager.DATABASES.GAME

-- Oyuncunun gördüğü hazır kayıtlardan eXo adını çıkarır
Migration_20261231_2000_adsiz.Up = function()
	return [[
		UPDATE IGNORE `vrp_account` SET `Name` = 'Sistem', `EMail` = 'sistem@sunucu.invalid' WHERE `Id` = 1 AND `Name` = 'eXo';
		UPDATE `vrp_companies` SET `Creator` = 'Sistem' WHERE `Creator` = 'eXo';
		UPDATE `vrp_companies` SET `Name` = 'Toplu Taşıma' WHERE `Name` = 'eXo Public Transport';
		UPDATE `vrp_fires` SET `Creator` = 'Sistem' WHERE `Creator` = 'eXo';
		UPDATE `vrp_groups` SET `Name` = 'Sunucu Ekibi' WHERE `Name` = 'eXo Team';
		UPDATE `vrp_achievements` SET `desc` = 'Beta sürümüne katıl' WHERE `id` = 83;
		UPDATE `vrp_inventory_items` SET `Objektname` = 'Tablet', `Info` = 'Sunucunun tableti' WHERE `Objektname` = 'eXoPad';
		UPDATE `vrp_skribble` SET `Word` = 'Harita' WHERE `Word` = 'eXo';
	]]
end
