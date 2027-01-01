-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        server/classes/GroupManager.lua
-- *  PURPOSE:     Group manager class
-- *
-- ****************************************************************************
GroupManager = inherit(Singleton)
GroupManager.Map = {}
GroupManager.ActiveMap = {}
GroupManager.GroupTypes = {[1] = "Gang", [2] = "Firma"}
for i, v in pairs(GroupManager.GroupTypes) do
	GroupManager.GroupTypes[v] = i
end

function GroupManager:constructor()
	self:loadGroups()
	self.m_BankAccountServer = BankServer.get("group")

	-- Events
	addRemoteEvents{"groupRequestInfo", "groupRequestMoney", "groupCreate", "groupQuit", "groupDelete", "groupDeposit", "groupWithdraw", "groupAddPlayer", "groupDeleteMember", "groupInvitationAccept", "groupInvitationDecline", "groupRankUp", "groupRankDown", "groupChangeName",	"groupSaveRank", "groupConvertVehicle", "groupRemoveVehicle", "groupRespawnAllVehicles", "groupOpenBankGui", "groupRequestBusinessInfo", "groupChangeType", "groupSetVehicleForSale", "groupBuyVehicle", "groupStopVehicleForSale", "groupToggleLoan", "groupSetVehicleForRent", "groupRentVehicle", "groupStopVehicleForRent", "groupShowRentedVehicles"}

	addEventHandler("groupRequestInfo", root, bind(self.Event_RequestInfo, self))
	addEventHandler("groupRequestMoney", root, bind(self.Event_RequestMoney, self))
	addEventHandler("groupCreate", root, bind(self.Event_Create, self))
	addEventHandler("groupQuit", root, bind(self.Event_Quit, self))
	addEventHandler("groupDelete", root, bind(self.Event_Delete, self))
	addEventHandler("groupDeposit", root, bind(self.Event_Deposit, self))
	addEventHandler("groupWithdraw", root, bind(self.Event_Withdraw, self))
	addEventHandler("groupAddPlayer", root, bind(self.Event_AddPlayer, self))
	addEventHandler("groupDeleteMember", root, bind(self.Event_DeleteMember, self))
	addEventHandler("groupInvitationAccept", root, bind(self.Event_InvitationAccept, self))
	addEventHandler("groupInvitationDecline", root, bind(self.Event_InvitationDecline, self))
	addEventHandler("groupRankUp", root, bind(self.Event_RankUp, self))
	addEventHandler("groupRankDown", root, bind(self.Event_RankDown, self))
	addEventHandler("groupChangeName", root, bind(self.Event_ChangeName, self))
	addEventHandler("groupSaveRank", root, bind(self.Event_SaveRank, self))
	addEventHandler("groupConvertVehicle", root, bind(self.Event_ConvertVehicle, self))
	addEventHandler("groupRemoveVehicle", root, bind(self.Event_RemoveVehicle, self))
	addEventHandler("groupRespawnAllVehicles", root, bind(self.Event_RespawnAllVehicles, self))
	addEventHandler("groupRequestBusinessInfo", root, bind(self.Event_GetShopInfo, self))
	addEventHandler("groupSetVehicleForSale", root, bind(self.Event_SetVehicleForSale, self))
	addEventHandler("groupBuyVehicle", root, bind(self.Event_BuyVehicle, self))
	addEventHandler("groupStopVehicleForSale", root, bind(self.Event_StopVehicleForSale, self))
	addEventHandler("groupSetVehicleForRent", root, bind(self.Event_SetVehicleForRent, self))
	addEventHandler("groupRentVehicle", root, bind(self.Event_RentVehicle, self))
	addEventHandler("groupStopVehicleForRent", root, bind(self.Event_StopVehicleForRent, self))
	addEventHandler("groupChangeType", root, bind(self.Event_ChangeType, self))
	addEventHandler("groupToggleLoan", root, bind(self.Event_ToggleLoan, self))
	addEventHandler("groupShowRentedVehicles", root, bind(self.Event_ShowRentedVehicles, self))

	self.m_RentedVehicle = {}

	self.m_PaydayPulse = TimedPulse:new(60000)
	self.m_PaydayPulse:registerHandler(bind(self.checkPayDay, self))

	self.m_RentedVehiclePulse = TimedPulse:new(60000)
	self.m_RentedVehiclePulse:registerHandler(bind(self.rentedVehiclePulse, self))
end

function GroupManager:destructor()
	for k, v in pairs(GroupManager.Map) do
		v:save()
		delete(v)
	end
end

function GroupManager:loadGroups()
	local st, count = getTickCount(), 0
	local result = sql:queryFetch("SELECT Id, Name, Money, PlayTime, lastNameChange, Type, RankNames, RankLoans, RankPermissions FROM ??_groups WHERE Deleted IS NULL", sql:getPrefix())
	for k, row in ipairs(result) do
		local group = Group:new(row.Id, row.Name, GroupManager.GroupTypes[row.Type], row.Money, row.PlayTime, row.lastNameChange, row.RankNames, row.RankLoans, row.RankPermissions)
		GroupManager.Map[row.Id] = group
		count = count + 1
	end
	--Load Group Members
	local result = sql:queryFetch("SELECT Id, GroupId, GroupRank, GroupLoanEnabled, GroupPermissions FROM ??_character WHERE GroupId > 0", sql:getPrefix())
	for k, row in ipairs(result) do
		if GroupManager.Map[row.GroupId] then
			GroupManager.Map[row.GroupId]:insertPlayer(row.Id, row.GroupRank, row.GroupLoanEnabled, row.GroupPermissions)
		end
	end
	--Initalize Activity and sync Ranknames
	for id, group in pairs(GroupManager.Map) do
		group:initalizePlayers()
	end

	if DEBUG_LOAD_SAVE then outputServerLog(("Created %s groups in %sms"):format(count, getTickCount()-st)) end
end


function GroupManager:loadFromId(Id)
	if not GroupManager.Map[Id] then
		local row = sql:queryFetchSingle("SELECT Id, Name, Money, lastNameChange, Type, RankNames, RankLoans, VehicleTuning FROM ??_groups WHERE Id = ? AND Deleted IS NULL", sql:getPrefix(), Id)
		if row then
			local result2 = sql:queryFetch("SELECT Id, GroupRank FROM ??_character WHERE GroupId = ?", sql:getPrefix(), row.Id)
			local players = {}
			for i, groupRow in ipairs(result2) do
				players[groupRow.Id] = groupRow.GroupRank
			end
			GroupManager.Map[row.Id] = Group:new(row.Id, row.Name, GroupManager.GroupTypes[row.Type], row.Money, players, row.lastNameChange, row.RankNames, row.RankLoans, toboolean(row.VehicleTuning))
		end
	end
end

function GroupManager:getFromId(Id)
	return GroupManager.Map[Id]
end

function GroupManager:addRef(ref)
	GroupManager.Map[ref:getId()] = ref
end

function GroupManager:removeRef(ref)
	GroupManager.Map[ref:getId()] = nil
end

function GroupManager:getByName(groupName)
	for k, group in pairs(GroupManager.Map) do
		if group:getName() == groupName then
			return group
		end
	end
	return false
end

function GroupManager:getGangActionState(group)
	local temp = {}
	temp["houseRob"] = 0 -- ev soyma sınırı artık kişi ve ev başına (HouseRobbery)
	temp["shopRob"] = ROBSHOP_LAST_ROB+ROBSHOP_PAUSE
	temp["shopVehicleRob"] = {SHOP_VEHICLE_ROB_LAST_ROB+SHOP_VEHICLE_ROB_PAUSE, SHOP_VEHICLE_ROB_IS_STARTABLE}
	return temp
end

function GroupManager:sendInfosToClient(player)
	local group = player:getGroup()

	if group then --use triggerLatentEvent to improve serverside performance
		local vehicles = {}
		for _, vehicle in pairs(group:getVehicles() or {}) do
			vehicles[vehicle:getId()] = {vehicle, vehicle:getPositionType()}
		end
		if group:getPlayerRank(player) < GroupRank.Manager and not PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "editLoan") and not PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "changeGroupType") and not PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "changeRankNames") then
			player:triggerLatentEvent("groupRetrieveInfo", group:getId(), group:getName(), group:getPlayerRank(player), group:getMoney(), group:getPlayTime(), group:getPlayers(), group:getType(), vehicles, group:canVehiclesBeModified(), self:getGangActionState(group), group.m_RankNames)
		else
			player:triggerLatentEvent("groupRetrieveInfo", group:getId(), group:getName(), group:getPlayerRank(player), group:getMoney(), group:getPlayTime(), group:getPlayers(), group:getType(), vehicles, group:canVehiclesBeModified(), self:getGangActionState(group), group.m_RankNames, group.m_RankLoans)
		end
		VehicleManager:getSingleton():syncVehicleInfo(player)
	else
		player:triggerEvent("groupRetrieveInfo")
	end
end

function GroupManager:sendMoneyToClient(player)
	local group = player:getGroup()
	if group then
		player:triggerEvent("groupMoneyBalanceRetrieve", group:getMoney())
	end
end

function GroupManager:Event_RequestInfo()
	self:sendInfosToClient(client)
end

function GroupManager:Event_RequestMoney()
	self:sendMoneyToClient(client)
end

function GroupManager:Event_Create(name, type)
	if type ~= "Gang" and type ~= "Firma" then return end
	if type == "Firma" and client:getMoney() < GROUP_CREATE_COSTS then
		client:sendError(_("Yeterince paran yok!", client))
		return
	end

	if client:getGroup() then
		client:sendError(_("Zaten bir firmada veya çetedesin!", client))
		return
	end

	if string.find(name, " ") == 1 then
		client:sendError(_("İsim boşlukla başlayamaz.", client))
		return
	end

	if string.len(name) < GROUP_NAME_MIN then
		client:sendError(_("İsim en az 5 karakter olmalı!", client))
		return
	end

	if string.len(name) > GROUP_NAME_MAX then
		client:sendError(_("Girdiğin isim çok uzun! (En fazla 24 karakter)", client))
		return
	end

	if not name:match(GROUP_NAME_MATCH) then
		client:sendError(_("Ad geçersiz karakter içeriyor!", client))
		return
	end

	-- Does the group already exist?
	if self:getByName(name) then
		client:sendError(_("Bu isimde bir çete veya firma zaten var!", client))
		return
	end

	-- Çete tek başına kurulamaz: şartlar ve ücret GangFounding içinde
	if type == "Gang" then
		GangFounding.start(client, name)
		return
	end

	-- Check Group Type
	if not GroupManager.GroupTypes[type] then
		client:sendError(_("Geçersiz tür!", client))
		return false
	end
	local typeInt = GroupManager.GroupTypes[type]

	-- Create the group and the the client as leader (rank 2)
	local group = Group.create(name, typeInt)
	if group then
		client:giveAchievement(60)

		group:addPlayer(client, GroupRank.Leader)
		client:transferMoney(self.m_BankAccountServer, GROUP_CREATE_COSTS, "Firma/çete kuruluşu", "Group", "Creation")
		client:sendSuccess(_("Tebrikler! Artık liderisin: %s %s", client, type, name))
		group:addLog(client, "Çete/firma", name.." grubunu kurdu ("..type..")!")
		self:sendInfosToClient(client)

		self:addActiveGroup(group)
	else
		client:sendError(_("Oluşturulurken iç hata oldu: %s", client, type))
	end
end

function GroupManager:Event_Quit()
	local group = client:getGroup()
	if not group then return end

	if group:getPlayerRank(client) == GroupRank.Leader then
		client:sendWarning(_("Lider olarak ayrılamazsın: %s!", client, group:getType()))
		return
	end
	group:sendMessage(_("%s az önce ayrıldı, grubunuz: %s!", client, getPlayerName(client), group:getType()))
	group:addLog(client, "Çete/firma", "ayrıldı ("..group:getType()..")!")
	group:removePlayer(client)

	if #group:getOnlinePlayers() == 0 then
		self:removeActiveGroup(group)
	end

	client:sendSuccess(_("Firmadan/çeteden ayrıldın!", client))
	self:sendInfosToClient(client)
end

function GroupManager:Event_Delete()
	local group = client:getGroup()
	if not group then return end

	if not PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "deleteGroup") then
		client:sendError(_("Firmayı/çeteyi silme yetkin yok!", client))
		-- Todo: Report possible cheat attempt
		return
	end

	local leaderCount = 0
	for i, playerRank in pairs(group.m_Players) do
		if playerRank == GroupRank.Leader then
			leaderCount = leaderCount + 1
		end
	end

	local money = group:getMoney()
	local leaderAmount = money/(1 + leaderCount)
	money = money - leaderAmount
	local memberAmount = 0
	local groupSize = table.size(group.m_Players)
	if groupSize == leaderCount then
		leaderAmount = (leaderAmount + money)/leaderCount
	else
		memberAmount = money/(groupSize - leaderCount)
	end

	-- Distribute group's money
	for playerId, playerRank in pairs(group.m_Players) do
		local amount = memberAmount

		if playerRank == GroupRank.Leader then
			amount = leaderAmount
		end

		group:transferMoney({"player", playerId, true}, amount, "Çete/firma kapatma", "Group", "Delete")
	end
	group:addLog(client, "Çete/firma", "grubu sildi ("..group:getType()..")!")

	client:sendShortMessage(_("Grubun az önce silindi ("..group:getType()..")", client))

	self:removeActiveGroup(group)
	group:purge()
	client:triggerEvent("groupRetrieveInfo")
end

function GroupManager:Event_Deposit(amount)
	local group = client:getGroup()
	if not group then return end
	if not amount then return end

	if client:getMoney() < amount then
		client:sendError(_("Yeterince paran yok!", client))
		return
	end

	client:transferMoney(group, amount, "Firma/çete para yatırma", "Group", "Deposit")
	group:addLog(client, "Kasa", toMoneyString(amount).." kasaya koydu!")
	self:sendInfosToClient(client)
	self:sendMoneyToClient(client)
end

function GroupManager:Event_Withdraw(amount)
	local group = client:getGroup()
	if not group then return end
	if not amount then return end

	if not PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "withdrawMoney") then
		client:sendError(_("Para çekme yetkin yok!", client))
		-- Todo: Report possible cheat attempt
		return
	end

	if group:getMoney() < amount then
		client:sendError(_("Firma/çete kasasında yeterli para yok!", client))
		return
	end

	group:transferMoney(client, amount, "Firma/çete para çekme", "Group", "Deposit")
	group:addLog(client, "Kasa", toMoneyString(amount).." kasadan aldı!")

	self:sendInfosToClient(client)
	self:sendMoneyToClient(client)
end

function GroupManager:Event_AddPlayer(player)
	if not player then return end
	local group = client:getGroup()
	if not group then return end

	if not PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "invite"	) then
		client:sendError(_("Firma/çete üyesi ekleme yetkin yok!", client))
		-- Todo: Report possible cheat attempt
		return
	end

	if player:getGroup() then
		client:sendError(_("Bu kullanıcı zaten bir firmada veya çetede!", client))
		return
	end

	if not group:isPlayerMember(player) then
		if not group:hasInvitation(player) then
			group:invitePlayer(player)
			group:addLog(client, "Çete/firma", player:getName().." adlı oyuncuyu davet etti ("..group:getType()..")!")
		else
			client:sendError(_("Bu kullanıcının zaten bir daveti var!", client))
		end
		--group:addPlayer(player)
		--client:triggerEvent("groupRetrieveInfo", group:getName(), group:getPlayerRank(client), group:getMoney(), group:getPlayers())
	else
		client:sendError(_("Bu oyuncu zaten firmanda/çetende!", client))
	end
end

function GroupManager:Event_DeleteMember(playerId)
	if not playerId then return end
	local group = client:getGroup()
	if not group then return end

	if not PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "uninvite") then
		client:sendError(_("Para çekme yetkin yok!", client))
		-- Todo: Report possible cheat attempt
		return
	end

	if group:getPlayerRank(client) <= group:getPlayerRank(playerId) then
		client:sendError(_("Bu oyuncuyu atamazsın!", client))
		return
	end

	if group:getPlayerRank(playerId) == GroupRank.Leader then
		client:sendError(_("Firma/çete liderini atamazsın!", client))
		return
	end

	group:removePlayer(playerId)
	group:addLog(client, "Çete/firma", Account.getNameFromId(playerId).." adlı oyuncuyu attı ("..group:getType()..")!")

	self:sendInfosToClient(client)
end

function GroupManager:Event_InvitationAccept(groupId)
	local group = self:getFromId(groupId)
	if not group then return end

	if group:hasInvitation(client) then
		if not client:getGroup() then
			local problem = group:getType() == "Gang" and GangManager:getSingleton():getJoinProblem(client, group)
				or group:getType() ~= "Gang" and client:isIllegal() and "İllegal taraf firmaya giremez."
			if problem then return client:sendError(problem) end
			group:addPlayer(client)
			group:removeInvitation(client)
			group:sendMessage(_("%s az önce katıldı: %s!", client, getPlayerName(client), group:getType()),200,200,200)
			group:addLog(client, "Çete/firma", "katıldı ("..group:getType()..")!")
			self:sendInfosToClient(client)
		else
			client:sendError(_("Zaten bir firmada veya çetedesin!", client))
		end
	else
		client:sendError(_("Bunun için davetin yok: %s", client, group:getType()))
	end
end

function GroupManager:Event_InvitationDecline(groupId)
	local group = self:getFromId(groupId)
	if not group then return end

	if group:hasInvitation(client) then
		group:removeInvitation(client)
		group:sendMessage(_("%s daveti reddetti: %s", client, getPlayerName(client), group:getType()))
		group:addLog(client, "Çete/firma", "daveti reddetti!")

	else
		client:sendError(_("Bunun için davetin yok: %s", client, group:getType()))
	end
end

function GroupManager:Event_RankUp(playerId)
	if not playerId then return end
	local group = client:getGroup()
	if not group then return end

	if not group:isPlayerMember(client) or not group:isPlayerMember(playerId) then
		return
	end

	if client:getId() == playerId then
		client:sendError(_("Kendi rütbeni değiştiremezsin!", client))
		return
	end

	if not PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "changeRank") then
		client:sendError(_("Rütbe değiştirme yetkin yok!", client))
		-- Todo: Report possible cheat attempt
		return
	end

	if group:getPlayerRank(client) ~= GroupRank.Leader and group:getPlayerRank(client) <= group:getPlayerRank(playerId) + 1 then
		client:sendError(_("Rütbe değiştirme yetkin yok!", client))
		return
	end

	if group:getPlayerRank(playerId) < GroupRank.Leader then
		if group:getPlayerRank(playerId) < group:getPlayerRank(client:getId()) then
			group:setPlayerRank(playerId, group:getPlayerRank(playerId) + 1)
			group:addLog(client, "Çete/firma", Account.getNameFromId(playerId).." adlı oyuncuyu "..group:getPlayerRank(playerId)..". rütbeye yükseltti!")
			local player = DatabasePlayer.getFromId(playerId)
			if player and isElement(player) and player:isActive() then
				player:sendShortMessage(_("%s seni %d. rütbeye yükseltti!", player, client:getName(), group:getPlayerRank(playerId)), group:getName())
				player:setPublicSync("GroupRank", group:getPlayerRank(playerId) or 0)
			end
			self:sendInfosToClient(client)
			PermissionsManager:getSingleton():onRankChange("up", client, playerId, "group")
		else
			client:sendError(_("Oyuncunun rütbesini yükseltemezsin!", client))
		end
	else
		client:sendError(_("Oyuncuları 6. rütbeden yukarı çıkaramazsın!", client))
	end
end

function GroupManager:Event_RankDown(playerId)
	if not playerId then return end
	local group = client:getGroup()
	if not group then return end

	if not group:isPlayerMember(client) or not group:isPlayerMember(playerId) then
		return
	end

	if client:getId() == playerId then
		client:sendError(_("Kendi rütbeni değiştiremezsin!", client))
		return
	end

	if not PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "changeRank") then
		client:sendError(_("Rütbe değiştirme yetkin yok!", client))
		-- Todo: Report possible cheat attempt
		return
	end

	if group:getPlayerRank(client) ~= GroupRank.Leader and group:getPlayerRank(client) <= group:getPlayerRank(playerId) then
		client:sendError(_("Rütbe değiştirme yetkin yok!", client))
		return
	end

	if group:getPlayerRank(playerId)-1 >= GroupRank.Normal then
		if group:getPlayerRank(client:getId()) == GroupRank.Leader or group:getPlayerRank(playerId) < group:getPlayerRank(client:getId()) then
			group:setPlayerRank(playerId, group:getPlayerRank(playerId) - 1)
			group:addLog(client, "Çete/firma", Account.getNameFromId(playerId).." adlı oyuncuyu "..group:getPlayerRank(playerId)..". rütbeye düşürdü!")
			local player = DatabasePlayer.getFromId(playerId)
			if player and isElement(player) and player:isActive() then
				player:sendShortMessage(_("%s seni %d. rütbeye düşürdü!", player, client:getName(), group:getPlayerRank(playerId)), group:getName())
				player:setPublicSync("GroupRank", group:getPlayerRank(playerId) or 0)
			end
			self:sendInfosToClient(client)
			PermissionsManager:getSingleton():onRankChange("down", client, playerId, "group")
		else
			client:sendError(_("Oyuncunun rütbesini düşüremezsin!", client))
		end
	end
end

function GroupManager:Event_ChangeName(name)
	if not name then return end
	local group = client:getGroup()
	if not group then return end

	if not group:isPlayerMember(client) then
		return
	end

	if not PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "renameGroup") then
		client:sendError(_("Grup adını değiştirme yetkin yok!", client))
		-- Todo: Report possible cheat attempt
		return
	end

	if self:getByName(name) then
		client:sendError(_("Bu isimde bir firma/çete zaten var!", client))
		return
	end

	if client:getMoney() < GROUP_RENAME_COSTS then
		client:sendError(_("Yeterince paran yok!", client))
		return
	end

	if string.find(name, " ") == 1 then
		client:sendError(_("İsim boşlukla başlayamaz.", client))
		return
	end

	if name:len() < GROUP_NAME_MIN then
		client:sendError(_("İsim en az 5 karakter olmalı!", client))
		return
	end

	if name:len() > GROUP_NAME_MAX then
		client:sendError(_("Girdiğin isim çok uzun! (En fazla 24 karakter)", client))
		return
	end

	if not name:match(GROUP_NAME_MATCH) then
		client:sendError(_("Ad geçersiz karakter içeriyor!", client))
		return
	end

	if (getRealTime().timestamp - group.m_LastNameChange) < GROUP_RENAME_TIMEOUT then
		client:sendError(_("%s adını yalnızca %d günde bir değiştirebilirsin!", client, group:getType(), GROUP_RENAME_TIMEOUT/24/60/60))
		return
	end

	if group:setName(name) then
		client:transferMoney(self.m_BankAccountServer, GROUP_RENAME_COSTS, "Firma/çete değişikliği", "Group", "Rename")
		client:sendSuccess(_("Yeni ad (%s):\n%s!", client, group:getType(), group:getName()))
		group:addLog(client, "Çete/firma", "grubun adını değiştirdi, yeni ad: "..group:getName())

		self:sendInfosToClient(client)
	else
		client:sendError(_("Bilinmeyen bir hata oluştu!", client))
	end
end

function GroupManager:Event_SaveRank(rank,name,loan)
	local group = client:getGroup()
	if group then

		if group.m_RankNames[tostring(rank)] ~= name then
			if PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "changeRankNames") then
				if group:getPlayerRank(client) > rank or group:getPlayerRank(client) == GroupRank.Leader then
					group:setRankName(rank, name)
				else
					client:sendError(_("Bu rütbenin adını değiştiremezsin!", client))
				end
			else
				client:sendError(_("Rütbe adlarını değiştirme yetkin yok", client))
			end
		end
		
		if tonumber(group.m_RankLoans[tostring(rank)]) ~= tonumber(loan) then
			if PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "editLoan") then
				if group:getPlayerRank(client) >= rank then
					group:setRankLoan(rank,loan)
				else
					client:sendError(_("Bu rütbenin maaşını değiştiremezsin!", client))
				end
			else
				client:sendError(_("Maaş değiştirme yetkin yok", client))
				return
			end
		end

		group:saveRankSettings()
		client:sendInfo(_(rank..". rütbenin ayarları kaydedildi!", client))
		group:addLog(client, "Çete/firma", rank..". rütbenin ayarlarını değiştirdi!")
		group:updateRankNameSync()
		self:sendInfosToClient(client)
	end
end

function GroupManager:Event_ConvertVehicle(veh)
	local group = client:getGroup()
	if group then
		if veh then
			if veh:getOwner() == client:getId() then
				if PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "addVehicle") then
					if not veh:getData("RcVehicleUser") or #veh:getData("RcVehicleUser") == 0 then
						local status, newVeh = GroupVehicle.convertVehicle(veh, group)
						if status then
							client:sendInfo(_("Araç artık firmanın/çetenin!", client))
							group:addLog(client, "Fahrzeuge", newVeh.getNameFromModel(newVeh:getModel()).." aracını ekledi!")
							group.m_VehiclesSpawned = true
							self:sendInfosToClient(client)
						else
							client:sendError(_("Bir hata oluştu (araç kullanımda mı?)!", client))
						end
					else
						client:sendError(_("Araç kullanımda!", client))
					end
				else
					client:sendError(_("Bunun için yetkin yok!", client))
				end
			else
				client:sendError(_("Bu senin aracın değil!", client))
			end
		else
			client:sendError(_("Hata: araç yok!", client))
		end
	end
end


function GroupManager:Event_RespawnAllVehicles(veh)
	local group = client:getGroup()
	if group then
		if not PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "vehicleRespawnAll") then
			client:sendError(_("Bunun için yetkin yok!", client))
			return
		end
		group:respawnVehicles(client)
	end
end

function GroupManager:Event_RemoveVehicle(veh)
	local group = client:getGroup()
	if group and veh then
		if not PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "removeVehicle") then
			client:sendError(_("Bunun için yetkin yok!", client))
			return
		end

		if veh:isGroupPremiumVehicle() then
			if veh.m_Premium and veh.m_PremiumId ~= client:getId() then
				client:sendError(_("Bu Premium aracı çıkaramazsın!", client))
				return
			end
		end
		
		if veh:getData("RcVehicleUser") and #veh:getData("RcVehicleUser") ~= 0 then
			client:sendError(_("Araç kullanımda!", client))
			return
		end

		local status, newVeh = PermanentVehicle.convertVehicle(veh, client, group)
		if status then
			client:sendInfo(_("Araç artık senin!", client))
			group:addLog(client, "Fahrzeuge", newVeh.getNameFromModel(newVeh:getModel()).." aracını çıkardı!")
			self:sendInfosToClient(client)
		else
			client:sendError(_("Araç kullanımda ya da araç yerlerin dolu!", client))
		end
	end
end

function GroupManager:Event_GetShopInfo()
	local group = client:getGroup()
	if group then
		local info = {}
		for i, shop in pairs(group:getShops()) do
			table.insert(info, {id = shop:getId(), name = shop:getName(), money = shop:getMoney(), position = {shop.m_Position.x, shop.m_Position.y, shop.m_Position.z}, lastRob = shop.m_LastRob})
		end

		client:triggerEvent("groupRetriveBusinessInfo", info)
	end
end

function GroupManager:Event_SetVehicleForSale(amount)
	local group = client:getGroup()
	if source:getOccupant(0) then
		client:sendError(_("Araçta biri oturuyor!", client))
		return
	end
	if source.m_ForRent or source.m_ForSale or source.m_IsRented then
		client:sendInfo(_("Bir hata oluştu!", client))
		return
	end
	if group and group == source:getGroup() and tonumber(amount) > 0 and tonumber(amount) <= 15000000 then
		if not PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "setVehicleForSale") then
			client:sendError(_("Bunun için yetkin yok!", client))
			return
		end
		if source:isGroupPremiumVehicle() then
			client:sendError(_("Premium araçlar satışa çıkarılamaz!", client))
			return
		end
		if getVehicleEngineState(source) then
			source:setEngineState(false)
		end
		group:addLog(client, "Araç satışı", source.getNameFromModel(source:getModel()).." aracını "..amount.."$ fiyatla satışa çıkardı!")
		client:sendInfo(_("Aracı %d$ fiyatla satışa çıkardın!", client, amount))
		source:setForSale(true, tonumber(amount))
	end
end

function GroupManager:Event_StopVehicleForSale()
	local group = client:getGroup()
	if group and group == source:getGroup() then
		if PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "stopVehicleForSale") then
			source:setForSale(false, 0)
		else
			client:sendError(_("Bunun için yetkin yok!", client))
		end
	end
end

function GroupManager:Event_BuyVehicle()
	local group = client:getGroup()
	for i, player in pairs(source:getOccupants()) do
		player:removeFromVehicle()
	end
	source:buy(client)
end

function GroupManager:Event_SetVehicleForRent(amount)
	local group = client:getGroup()
	if source:getOccupant(0) then
		client:sendError(_("Araçta biri oturuyor!", client))
		return
	end
	if source.m_ForRent or source.m_ForSale or source.m_IsRented then
		client:sendInfo(_("Bir hata oluştu!", client))
		return
	end
	if group and group == source:getGroup() and tonumber(amount) > 0 and tonumber(amount) <= 25000 then
		if not PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "setVehicleForRent") then
			client:sendError(_("Bunun için yetkin yok!", client))
			return
		end
		if source:isGroupPremiumVehicle() then
			client:sendError(_("Premium araçlar kiraya verilemez!", client))
			return
		end
		if getVehicleEngineState(source) then
			source:setEngineState(false)
		end
		group:addLog(client, "Araç kiralama", source.getNameFromModel(source:getModel()).." aracını saatlik "..amount.."$ ücretle kiraya çıkardı!")
		client:sendInfo(_("Aracı saatlik %d$ ücretle kiraya çıkardın!", client, amount))
		source:setForRent(true, tonumber(amount))
	end
end

function GroupManager:Event_StopVehicleForRent()
	local group = client:getGroup()
	if group and group == source:getGroup() then
		if PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "stopVehicleForRent") then
			source:setForRent(false)
		else
			client:sendError(_("Bunun için yetkin yok!", client))
		end
	end
end

function GroupManager:Event_RentVehicle(duration)
	local group = client:getGroup()
	source:rent(client, duration)
end

function GroupManager:Event_ChangeType()
	local group = client:getGroup()
	if not PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "changeGroupType") then
		client:sendError(_("Grup türünü değiştirme yetkin yok!", client))
		return
	end
	if group:getType() == "Firma" then
		-- Yoksa firma kurup 20.000$ ile çeteye çevirerek kuruluş şartı atlanırdı
		client:sendError(_("Firma çeteye dönüştürülemez. Çete 5 kurucuyla kurulur.", client))
		if true then return end

		if #group:getShops() > 0 then
			client:sendError(_("Firmanın hâlâ dükkânları var! Önce onları sat!", client))
			return
		end

		for key, vehicle in pairs(group:getVehicles() or {}) do
			if vehicle.m_ForSale == true then
				client:sendError(_("Hâlâ satışta araçların var! Önce satışı durdur!", client))
				return
			end
		end
	end
	--[[
	if #GroupPropertyManager:getSingleton():getPropsForPlayer(client) > 0 then
		client:sendError(_("Deine %s besitzt noch eine Immobilie! Bitte verkaufe diese erst!", client, group:getType()))
		return
	end
	]]

	if group:getMoney() < 20000 then
		client:sendError(_("Kasada yeterli para yok! (20.000$)", client))
		return
	end

	local oldType = group:getType()
	local newType = oldType == "Firma" and "Gang" or "Firma"
	group:transferMoney(self.m_BankAccountServer, 20000, "Tür değişikliği", "Group", "TypeChange")
	group:setType(newType)
	group:addLog(client, "Çete/firma", "grup türünü değiştirdi: "..oldType..", yeni: "..newType)
	group:sendShortMessage(_("%s türü değiştirdi: %s artık %s!", client, client:getName(), oldType, newType))
	self:sendInfosToClient(client)

	local typeInt = GroupManager.GroupTypes[newType]
	sql:queryExec("UPDATE ??_groups SET Type = ? WHERE Id = ?", sql:getPrefix(), typeInt, group.m_Id)
end

function GroupManager:Event_ToggleLoan(playerId)
	if not playerId then return end
	local group = client:getGroup()
	if not group then return end

	if not group:isPlayerMember(client) or not group:isPlayerMember(playerId) then
		return
	end

	if not PermissionsManager:getSingleton():hasPlayerPermissionsTo(client, "group", "toggleLoan") then
		client:sendError(_("Bunun için yetkin yok!", client))
		return
	end

	local current = group:isPlayerLoanEnabled(playerId)

	if group:getPlayerRank(client) <= group:getPlayerRank(playerId) and group:getPlayerRank(client) ~= GroupRank.Leader then
		client:sendError(_("Oyuncunun maaşını %saçamazsın", client, current and "de" or ""))
		return
	end

	group:setPlayerLoanEnabled(playerId, current and 0 or 1)
	self:sendInfosToClient(client)

	group:addLog(client, "Çete/firma", ("maaş ayarını değiştirdi: %s, %saçıldı!"):format(Account.getNameFromId(playerId), current and "de" or ""))
end

function GroupManager:checkPayDay()
	for id, group in pairs(GroupManager.ActiveMap) do
		local time = group:addPlayTime(1)

		if time % 60 == 0 then
			group:payDay()
		end
	end
end

function GroupManager:rentedVehiclePulse()
	for key, vehicle in pairs(self.m_RentedVehicle) do
		if vehicle and isElement(vehicle) then
			if vehicle.m_RentedUntil < getRealTime().timestamp then
				vehicle:rentEnd()
			else
				if vehicle.m_RentedUntil < getRealTime().timestamp + 60 * 10 then
					local player = DatabasePlayer.Map[vehicle.m_RentedBy]
					local minutes = math.ceil((vehicle.m_RentedUntil - getRealTime().timestamp) / 60)
					if minutes == 10 or minutes == 5 or minutes == 2 then
						if player and isElement(player) then
							outputChatBox(_("Kiraladığın araç %s dakika sonra kaybolacak.", player, minutes), player, 244, 182, 66)
						end
					end
				end
			end
		end
	end
end

function GroupManager:addRentedVehicle(vehicle)
	table.insert(self.m_RentedVehicle, vehicle)
end

function GroupManager:removeRentedVehicle(vehicle)
	table.removevalue(self.m_RentedVehicle, vehicle)
end

function GroupManager:Event_ShowRentedVehicles()
	for k, vehicle in pairs(self.m_RentedVehicle) do
		if vehicle.m_RentedBy == client.m_Id then
			local name = vehicle:getName()
			local groupName = vehicle:getGroup():getName()

			if vehicle:getPositionType() == VehiclePositionType.World then
				if not isVehicleBlown(vehicle) then
					local x, y, z = getElementPosition(vehicle)
					local blip = Blip:new("Marker.png", x, y, client, 9999, {200, 0, 0})
					blip:setZ(z)

					client:sendShortMessage(_("Araç (%s, sahibi %s) şurada: %s!", client, name, groupName, getZoneName(x, y, z, false)))
					setTimer(function () delete(blip) end, 60000, 1)
				else
					client:sendShortMessage(_("Araç (%s, sahibi %s) hasar görüp yok oldu!", client, name, groupName))
				end
			elseif vehicle:getPositionType() == VehiclePositionType.Garage then
				client:sendShortMessage(_("Araç (%s, sahibi %s) garajında!", client, name, groupName))
			elseif vehicle:getPositionType() == VehiclePositionType.Mechanic then
				client:sendShortMessage(_("Araç (%s, sahibi %s) çekici otoparkında (tamirci üssü)!", client, name, groupName))
			elseif vehicle:getPositionType() == VehiclePositionType.Hangar then
				client:sendShortMessage(_("Araç (%s, sahibi %s) hangarda!", client, name, groupName))
			elseif vehicle:getPositionType() == VehiclePositionType.Harbor then
				client:sendShortMessage(_("Tekne (%s, sahibi %s) sanayi limanında (nakliyeci işi)!", client, name, groupName))
			else
				client:sendShortMessage(_("Bir iç hata oluştu!", client))
			end
		end
	end
end

function GroupManager:addActiveGroup(group)
	GroupManager.ActiveMap[group:getId()] = group
end

function GroupManager:removeActiveGroup(group)
	GroupManager.ActiveMap[group:getId()] = nil
end

function GroupManager:getFromName(name)
	for k, group in pairs(GroupManager.Map) do
		if group:getName() == name then
			return group
		end
	end
	return false
end
