-- Karakterin giriş tanıtımını izleyip izlemediğini tutar.
-- eXo'nun kullanmadığı character.TutorialStage kolonu: 0 izlemedi, 1 izledi.
GirisSinematigi = inherit(Singleton)
addRemoteEvents{"giris:sor", "giris:bitti"}

function GirisSinematigi:constructor()
	addEventHandler("giris:sor", root, bind(self.sor, self))
	addEventHandler("giris:bitti", root, bind(self.bitti, self))
end

function GirisSinematigi:sor()
	local id = client and client:getId()
	if not id then return end
	local satir = sql:queryFetchSingle("SELECT TutorialStage FROM ??_character WHERE Id = ?", sql:getPrefix(), id)
	client:triggerEvent("giris:durum", not satir or (tonumber(satir.TutorialStage) or 0) > 0)
end

function GirisSinematigi:bitti()
	local id = client and client:getId()
	if not id then return end
	sql:queryExec("UPDATE ??_character SET TutorialStage = 1 WHERE Id = ?", sql:getPrefix(), id)
end
