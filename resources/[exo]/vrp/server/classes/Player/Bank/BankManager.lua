-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        server/classes/Player/BankManager.lua
-- *  PURPOSE:     Bank manager class
-- *
-- ****************************************************************************
BankManager = inherit(Singleton)

function BankManager:constructor()
	addRemoteEvents{"bankWithdraw", "bankDeposit", "bankTransfer", "bankMoneyBalanceRequest"}

	addEventHandler("bankWithdraw", root, bind(self.Event_Withdraw, self))
	addEventHandler("bankDeposit", root, bind(self.Event_Deposit, self))
	addEventHandler("bankTransfer", root, bind(self.Event_Transfer, self))
	addEventHandler("bankMoneyBalanceRequest", root, bind(self.Event_bankMoneyBalanceRequest, self))
end

function BankManager:Event_Withdraw(amount)
	amount = tonumber(amount)
	if not amount or amount <= 0 then return end
	if isNan(amount) then return end

	if client:getBankMoney() < amount then
		client:sendError(_("Hesabında o kadar para yok!", client))
		return
	end

	if client:transferBankMoney(client, amount, "Bankadan çekme", "Bank", "Withdraw", {bank = true, silent = true}) then
		client:triggerEvent("bankMoneyBalanceRetrieve", client:getBankMoney())
	end
end

function BankManager:Event_Deposit(amount)
	if FactionEvil:getSingleton().m_Raids[client:getName()] and not timestampCoolDown(FactionEvil:getSingleton().m_Raids[client:getName()], 15) then
		client:sendError(_("Soygun sırasında para yatıramazsın!", client))
		return
	end
	amount = tonumber(amount)
	if not amount or amount <= 0 then return end
	if isNan(amount) then return end

	if client:getMoney() < amount then
		client:sendError(_("O kadar paran yok!", client))
		return
	end

	if client:transferMoney({client, true, true}, amount, "Bankaya yatırma", "Bank", "Deposit") then
		client:triggerEvent("bankMoneyBalanceRetrieve", client:getBankMoney())
	end
end

function BankManager:Event_Transfer(toPlayerName, amount, purpose)
	local client = client
	if tonumber(amount) and amount > 0 then
		if isNan(amount) then return end
		purpose = purpose or "-"

		if client:getBankMoney() < amount then
			client:sendError(_("Yeterli para yok!", client))
			return
		end
		if toPlayerName == "San News" then
			client:transferBankMoney(CompanyManager:getSingleton():getFromId(CompanyStaticId.SANNEWS), amount, ("San News bağışı, gönderen: %s\nAçıklama: %s"):format(client:getName(), purpose), "Gameplay", "SanNewsDonation")
			client:triggerEvent("bankMoneyBalanceRetrieve", client:getBankMoney())
			CompanyManager:getSingleton():getFromId(CompanyStaticId.SANNEWS):addLog(client, "Bağış", ("%d$ bağışladı! (Açıklama: %s)"):format(amount, purpose))
		elseif toPlayerName == "Etkinlik ekibi" then
			client:transferBankMoney(Admin:getSingleton().m_BankAccount, amount, ("Etkinlik ekibine bağış, gönderen: %s"):format(client:getName()), "Gameplay", "eXoTeamDonation")
			client:triggerEvent("bankMoneyBalanceRetrieve", client:getBankMoney())
		else
			local id = Account.getIdFromName(toPlayerName)
			if not id or id == 0 then
				client:sendError(_("Bu oyuncu yok!", client))
				return
			end

			if client:transferBankMoney({"player", id, true}, amount, ("Havale, gönderen: %s, alan: %s\nAçıklama: %s"):format(client:getName(), toPlayerName, purpose), "Bank", "Transfer") then

				local toPlayer, offline = DatabasePlayer.get(id)
				if not offline then
					toPlayer:triggerEvent("bankMoneyBalanceRetrieve", toPlayer:getBankMoney())
					toPlayer:sendShortMessage(_("%s sana %d$ havale etti!\nAçıklama: %s", toPlayer, client:getName(), amount, purpose))
				end

				client:sendShortMessage(_("%s adlı oyuncuya %d$ havale ettin!\nAçıklama: %s", client, toPlayerName, amount, purpose))
				client:triggerEvent("bankMoneyBalanceRetrieve", client:getBankMoney())

				if offline then
					toPlayer:addOfflineMessage(("Çevrimdışıyken %s$ havale aldın, gönderen: %s.\nAçıklama: %s"):format(amount, client.name, purpose), 1)
					delete(toPlayer)
				end
			end
		end
	else
		client:sendError(_("Geçersiz tutar!", client))
	end
end

function BankManager:Event_bankMoneyBalanceRequest()
	client:triggerEvent("bankMoneyBalanceRetrieve", client:getBankMoney())
end
