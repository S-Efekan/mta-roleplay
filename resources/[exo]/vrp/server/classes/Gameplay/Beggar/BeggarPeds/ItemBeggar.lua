ItemBeggar = inherit(BeggarPed)

function ItemBeggar:constructor()
end

function ItemBeggar:giveItem(player, item)
	if self.m_Despawning then return end
	if not player.vehicle then
		if self.m_Robber == player:getId() then return self:sendMessage(player, BeggarPhraseTypes.NoTrust) end
		if player:getInventory():getItemAmount(item) >= 1 then
			player:getInventory():removeItem(item, 1)
			player:giveCombinedReward("Evsizle alışveriş", {
				points = 5,
			})
			self:sendMessage(player, BeggarPhraseTypes.Thanks)
			player:meChat(true, ("%s adlı kişiye bir torba veriyor"):format(self.m_Name))
			setTimer(
				function ()
					self:despawn()
				end, 50, 1
			)
		else
			player:sendError(_("Üstünde %s yok!", player, item))
		end
	else
		client:sendError(_("Önce aracından in!", client))
	end
end

function ItemBeggar:buyItem(player, item)
	if self.m_Despawning then return end
	if not BeggarItemBuy[item] then return end

	if not player.vehicle then
		if self.m_Robber == player:getId() then return self:sendMessage(player, BeggarPhraseTypes.NoTrust) end
		if player:getInventory():getFreePlacesForItem(item) >= BeggarItemBuy[item]["amount"] then
			local price = BeggarItemBuy[item]["amount"] * BeggarItemBuy[item]["pricePerAmount"]
			if player:getMoney() >= price then
				player:giveCombinedReward("Evsizle alışveriş", {
					money = {
						mode = "take",
						bank = false,
						amount = price,
						toOrFrom = self.m_BankAccountServer,
						category = "Gameplay",
						subcategory = "BeggarTrade"
					},
					points = 5,
				})
				player:getInventory():giveItem(item, BeggarItemBuy[item]["amount"])
				self:sendMessage(player, BeggarPhraseTypes.Thanks)
				player:meChat(true, ("%s adlı kişiden bir torba alıyor!"):format(self.m_Name))
				setTimer(
					function ()
						self:despawn()
					end, 50, 1
				)
			else
				player:sendError(_("Üstünde yeterli para yok! (%d$)", player, price, item))
			end
		else
			player:sendError(_("Envanterinde %d %s için yeterli yer yok!", player, BeggarItemBuy[item]["amount"], item))
		end
	else
		client:sendError(_("Önce aracından in!", client))
	end
end

function ItemBeggar:giveLoot(player)
	if not #BeggarItemBuyTypes[self.m_Type] or #BeggarItemBuyTypes[self.m_Type] == 0 then
		return
	end

	local item = BeggarItemBuyTypes[self.m_Type][math.random(1, #BeggarItemBuyTypes[self.m_Type])]
	local amount = math.floor(BeggarItemBuy[item]["amount"]/2)
	player:getInventory():giveItem(item, math.floor(BeggarItemBuy[item]["amount"]/2))
	player:sendInfo(_("%s %s aldın, veren: %s.", player, amount, item, self.m_Name))
end
