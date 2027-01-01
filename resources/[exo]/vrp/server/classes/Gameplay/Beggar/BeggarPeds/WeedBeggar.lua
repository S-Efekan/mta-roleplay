WeedBeggar = inherit(BeggarPed)

function WeedBeggar:constructor()

end

function WeedBeggar:sellWeed(player, amount)
	if self.m_Despawning then return end
	if not player.vehicle then
		if self.m_Robber == player:getId() then return self:sendMessage(player, BeggarPhraseTypes.NoTrust) end
		if player:getInventory():removeItem("Weed", amount) then
			player:giveCombinedReward("Evsizle alışveriş", {
				money = {
					mode = "give",
					bank = false,
					amount = amount*15,
					toOrFrom = self.m_BankAccountServer,
					category = "Gameplay",
					subcategory = "BeggarWeed"
				},
				points = math.ceil(20 * amount/200),
			})
			player:meChat(true, ("%s adlı kişiye %s veriyor"):format(self.m_Name, amount > 100 and "büyük bir torba" or "bir torba"))
			self:sendMessage(player, BeggarPhraseTypes.Thanks)
			-- Despawn the Beggar
			setTimer(
				function ()
					self:despawn()
				end, 50, 1
			)
		else
			player:sendError(_("Üstünde o kadar ot yok!", player))
		end
	else
		self:sendMessage(player, BeggarPhraseTypes.InVehicle)
	end
end
