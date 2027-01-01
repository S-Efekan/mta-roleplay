QuestManager = inherit(Singleton)
QuestManager.Quests = {
	[1] = {
		["Name"] = "Noel koruması",
		["Description"] = "Noel Baba'yı Montgomery'de işaretli yere götür!",
		["Packages"] = 5,
	},
	
	[2] = {
		["Name"] = "Noel Baba ile öz çekim",
		["Description"] = "Noel Baba'yı bul (Los Santos'ta) ve fotoğrafını çek!",
		["Packages"] = 10,
	},
	[3] = {
		["Name"] = "Noel koruması",
		["Description"] = "Noel Baba'yı Montgomery'de işaretli yere götür!",
		["Packages"] = 5,
	},
	[4] = {
		["Name"] = "Paket taşıma",
		["Description"] = "Paketleri gösterilen yere teslim et! Römorka dikkat et!",
		["Packages"] = 5,
	},
	[5] = {
		["Name"] = "Noel fotoğrafçısı",
		["Description"] = "İçinde en az 3 oyuncu olan bir fotoğraf çek!",
		["Packages"] = 5,
	},
	[6] = {
		["Name"] = "Noel cinayetleri",
		["Description"] = "Turuncu işaretli bölgelerde hırsızları bul ve öldür!",
		["Packages"] = 5,
	},
	[7] = {
		["Name"] = "Paket avcısı",
		["Description"] = "5 paket bul ve onlara tıkla!",
		["Packages"] = 5,
	},
	[8] = {
		["Name"] = "Paket taşıma",
		["Description"] = "Paketleri gösterilen yere teslim et! Römorka dikkat et!",
		["Packages"] = 5,
	},
	[9] = {
		["Name"] = "Şans çarkı ustası",
		["Description"] = "Şans çarkını 3 kez çevir! Bu sırada görevi başlatmış olmalısın!",
		["Packages"] = 5,
	},
	[10] = {
		["Name"] = "Paydos",
		["Description"] = "Bugün yapılacak bir şey yok! İşte ödülün!",
		["Packages"] = 5,
	},
	[11] = {
		["Name"] = "Paket taşıma",
		["Description"] = "Paketleri gösterilen yere teslim et! Römorka dikkat et!",
		["Packages"] = 5,
	},
	[12] = {
		["Name"] = "Dönme dolap yolcusu",
		["Description"] = "Dönme dolapta iki tur at (kabin yeniden merdivende durmalı)!",
		["Packages"] = 5,
	},
	[13] = {
		["Name"] = "Noel cinayetleri",
		["Description"] = "Turuncu işaretli bölgelerde hırsızları bul ve öldür!",
		["Packages"] = 5,
	},
	[14] = {
		["Name"] = "Şapkalı fotoğraf",
		["Description"] = "İçinde Noel şapkalı en az 3 oyuncu olan bir fotoğraf çek!",
		["Packages"] = 5,
	},
	[15] = {
		["Name"] = "Noel koruması",
		["Description"] = "Noel Baba'yı Los Santos'ta işaretli yere götür!",
		["Packages"] = 5,
	},
	[16] = {
		["Name"] = "Paket taşıma",
		["Description"] = "Paketleri gösterilen yere teslim et! Römorka dikkat et!",
		["Packages"] = 5,
	},
	[17] = {
		["Name"] = "Bekleyiş",
		["Description"] = "Bugün yapılacak bir şey yok! İşte ödülün!",
		["Packages"] = 5,
	},
	[18] = {
		["Name"] = "Şans çarkı ustası",
		["Description"] = "Şans çarkını 3 kez çevir! Bu sırada görevi başlatmış olmalısın!",
		["Packages"] = 5,
	},
	[19] = {
		["Name"] = "Paket avcısı",
		["Description"] = "5 paket bul ve onlara tıkla!",
		["Packages"] = 5,
	},
	[20] = {
		["Name"] = "Yönetici fotoğrafı",
		["Description"] = "İçinde en az 1 ekip üyesi olan bir fotoğraf çek!",
		["Packages"] = 5,
	},
	[21] = {
		["Name"] = "Dönme dolap yolcusu",
		["Description"] = "Dönme dolapta iki tur at (kabin yeniden merdivende durmalı)!",
		["Packages"] = 5,
	},
	[22] = {
		["Name"] = "Noel cinayetleri",
		["Description"] = "Turuncu işaretli bölgelerde hırsızları bul ve öldür!",
		["Packages"] = 5,
	},
	[23] = {
		["Name"] = "Şans çarkı ustası",
		["Description"] = "Şans çarkını 3 kez çevir! Bu sırada görevi başlatmış olmalısın!",
		["Packages"] = 5,
	},
	[24] = {
		["Name"] = "Aile günü",
		["Description"] = "Bugün seni daha fazla tutmayalım! İşte ödülün!",
		["Packages"] = 5,
	},
}

function QuestManager:constructor()
	-- Also add it client side if the quest requires a clientside script
	-- The client side quest automatically starts on startQuestForPlayer if the class is setted on clientside Questmanager
	self.m_Quests = {
		[1] = QuestNPCTransport,
		[2] = QuestPhotography,
		[3] = QuestNPCTransport,
		[4] = QuestPackageTransport,
		[5] = QuestPhotography,
		[6] = QuestSantaKill,
		[7] = QuestPackageFind,
		[8] = QuestPackageTransport,
		[9] = QuestFortuneWheel,
		[10] = QuestNoQuest,
		[11] = QuestPackageTransport,
		[12] = QuestFerrisRide,
		[13] = QuestSantaKill,
		[14] = QuestPhotography,
		[15] = QuestNPCTransport,
		[16] = QuestPackageTransport,
		[17] = QuestNoQuest,
		[18] = QuestFortuneWheel,
		[19] = QuestPackageFind,
		[20] = QuestPhotography,
		[21] = QuestFerrisRide,
		[22] = QuestSantaKill,
		[23] = QuestFortuneWheel,
		[24] = QuestNoQuest,
	}
	self.m_CurrentQuest = false


	addRemoteEvents{"questOnPedClick", "questStartClick", "questShortMessageClick"}
	addEventHandler("questOnPedClick", root, bind(self.onPedClick, self))
	addEventHandler("questStartClick", root, bind(self.onStartClick, self))
	addEventHandler("questShortMessageClick", root, bind(self.onShortMessageClick, self))

	PlayerManager:getSingleton():getQuitHook():register(bind(self.onPlayerQuit, self))
	PlayerManager:getSingleton():getWastedHook():register(bind(self.onPlayerQuit, self))
	PlayerManager:getSingleton():getAFKHook():register(bind(self.onPlayerQuit, self))

	if DEBUG then
		addCommandHandler("quest", function(player, cmd, id)
			local id = tonumber(id)
			if (id and id >= 1 and id <= 24) then
				self:startQuest(id)
				player:sendInfo(_("%s görevi başladı", player, id))
			else
				player:sendError(_("Lütfen geçerli bir görev numarası (1-24) yaz!", player))
			end
		end)
	else
		self:getTodayQuest()
	end
	GlobalTimer:getSingleton():registerEvent(bind(self.getTodayQuest, self), "Christmas-Quests", nil, 00, 5)

end

function QuestManager:startQuest(questId)
	if not self.m_Quests[questId] then return end
	if self.m_CurrentQuest then self:stopQuest() end

	self.m_CurrentQuest = self.m_Quests[questId]:new(questId)
end

function QuestManager:getTodayQuest()
	local day = getRealTime().monthday
	local month = getRealTime().month+1

	if month ~= 12 then	return end
	if not self.m_Quests[day] then return end

	self:startQuest(day)
end

function QuestManager:startQuestForPlayer(player)
	if not self.m_CurrentQuest then
		return false
	end
	if table.find(self.m_CurrentQuest:getPlayers(), player) then
		player:sendError("Görevi zaten başlattın!")
		return
	end

	if self.m_CurrentQuest:isQuestDone(player) then
		player:sendError("Görevi zaten tamamladın!")
		return
	end

	self.m_CurrentQuest:addPlayer(player)
end

function QuestManager:endQuestForPlayer(player)
	self.m_CurrentQuest:removePlayer(player)
end


function QuestManager:onStartClick()
	if not self.m_CurrentQuest then
		client:sendError("Şu anda görev yok!")
		return false
	end
	self:startQuestForPlayer(client)
end

function QuestManager:onPedClick()
	if not self.m_CurrentQuest then
		client:sendError("Şu anda görev yok!")
		return false
	end
	self.m_CurrentQuest:onClick(client)
end

function QuestManager:stopQuest()
	for index, player in pairs(self.m_CurrentQuest:getPlayers()) do
		if player and isElement(player) then
			self:endQuestForPlayer(player)
		end
	end

	delete(self.m_CurrentQuest)
	self.m_CurrentQuest = false
end

function QuestManager:onShortMessageClick()
	QuestionBox:new(client, self.m_CurrentQuest.m_Name.." görevini bırakmak istiyor musun? İstediğin zaman yeniden başlatabilirsin.",
	function()
		self:endQuestForPlayer(client)
	end,
	function()
		self:endQuestForPlayer(client)
		self:startQuestForPlayer(client)
	end
)
end

function QuestManager:onPlayerQuit(player)
	if self.m_CurrentQuest then
		if table.find(self.m_CurrentQuest:getPlayers(), player) then
			self:endQuestForPlayer(player)
		end
	end
end

--[[
Quest System:

1.) Bringe den Weihnachtsmann an einem Punkt
2.) Fotografiere den Weihnachtsmann (Steht irgendwo auf der Map)
3.) Mache ein Foto mit mindestens 10 Spielern auf dem Bild
4.) Zeichne einen schönen Weihnachtsmann (Wird von Admins bestätigt)
5.) Bringe den Weihnachtsmann an einem Punkt
6.) Bringe das Päckchen an einen Abgabeort
7.) Finde 5 Päckchen (werden nur an diesem Tag verteilt)
8.) Töte 3 Weihnachtsmänner  (Spawnen an NPC-Positionen)
9.) Schaffe den Parcour (gemapt)
10.) Zeichne einen Schneemann (Wird von Admins bestätigt)
11.) Finde das Päckchen mithilfe des Radars (Radar aus Schatzsucher Job) mehrere zufällige Positionen die nach jedem Fund wechseln
12.) Fotografiere den Weihnachtsmann (Steht irgendwo auf der Map)
13.) Bringe ein Geschenkspapier zum Weihnachtsmann
14.) Spiele 5x am Glücksrad
15.) Schaffe den Parcour (gemapt)
16.) Mache ein Foto mit mindestens 5 Spielern mit Mütze auf dem Bild
17.) Bringe den Weihnachtsmann an einem Punkt
18.) Bringe das Päckchen an einen Abgabeort
19.) Töte 3 Weihnachtsmänner (Spawnen an NPC-Positionen)
20.) Spiele 5x am Glücksrad
21.) Bringe das Päckchen an einen Abgabeort
22.) Bekomme eine Alkoholvergiftung vom Glühwein
23.) Finde das Päckchen mithilfe des Radars (Radar aus Schatzsucher Job) mehrere zufällige Positionen die nach jedem Fund wechseln
24.) Heute keine Aufgabe, verbringe den Tag mit deiner Familie - Gratis Päckchen!


]]
