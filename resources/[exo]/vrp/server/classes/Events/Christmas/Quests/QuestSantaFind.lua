QuestSantaFind = inherit(Quest)

QuestSantaFind.Targets = {
	[2] = {
		["SantaClaus"] = 1,
	},
	[3] = {
		["Players"] = 10,
	},
	[16] = {
		["PlayersWithHat"] = 5,
	}
}

function QuestSantaFind:constructor(id)
	Quest.constructor(self, id)

	self.m_Target = QuestSantaFind.Targets[id]

	self.m_TakePhotoBind = bind(self.onTakePhoto, self)

	addRemoteEvents{"questPhotograpyTakePhoto"}
	addEventHandler("questPhotograpyTakePhoto", root, self.m_TakePhotoBind)
end

function QuestSantaFind:destructor(id)
	Quest.destructor(self)
	removeEventHandler("questPhotograpyTakePhoto", root, self.m_TakePhotoBind)
end

function QuestSantaFind:addPlayer(player)
	Quest.addPlayer(self, player)
	player:giveWeapon(43, 50)
end

function QuestSantaFind:onTakePhoto(playersOnPhoto, pedsOnPhoto)

	if self.m_Target["SantaClaus"] then
		for index, ped in pairs(pedsOnPhoto) do
			if ped:getModel() == 244 then
				client:sendSuccess(_("Tebrikler! Noel Baba'nın fotoğrafını çektin!", client))
				self:success(client)
				return
			end
		end
		client:sendError(_("Fotoğrafında Noel Baba yok!", client))
		return
	elseif self.m_Target["Players"] then
		if #playersOnPhoto >= self.m_Target["Players"] then
			client:sendSuccess(_("10 oyuncunun fotoğrafını çektin!", client))
			self:success(client)
			return
		else
			client:sendError(_("Fotoğrafında yeterli oyuncu yok (%d/%d)", client, #playersOnPhoto, self.m_Target["Players"]))
			return
		end
	elseif self.m_Target["PlayersWithHat"] then
		local count = 0
		for index, player in pairs(playersOnPhoto) do
			if player.m_IsWearingHelmet and player.m_IsWearingHelmet == "Weihnachtsmütze" then
				count = count +1
			end
		end
		if count > self.m_Target["PlayersWithHat"] then
			client:sendSuccess(_("Noel şapkalı 5 oyuncunun fotoğrafını çektin!", client))
			self:success(client)
			return
		else
			client:sendError(_("Fotoğrafında yeterli Noel şapkalı oyuncu yok! (%d/%d)", client, count, self.m_Target["PlayersWithHat"]))
			return
		end
	end

	client:sendError(_("Fotoğrafın göreve uymuyor!", client))
end
