-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        server/classes/Faction/Actions/MWeaponTruck.lua
-- *  PURPOSE:     Weapon Truck Manager Class
-- *
-- ****************************************************************************

MWeaponTruck = inherit(Singleton)


function MWeaponTruck:constructor()
	self:createStartPoint(-1869.14, 1421.49, 6.2, "evil")
	self:createStartPoint(117.28, 1884.58, 17, "state")
	self.m_CurrentWT = false
	self.m_CurrentType = ""
	self.m_BankAccount = BankServer.get("action.trucks")
	addRemoteEvents{"onWeaponTruckLoad"}
	addEventHandler("onWeaponTruckLoad", root, bind(self.Event_onWeaponTruckLoad, self))
end

function MWeaponTruck:destructor()
end

function MWeaponTruck:createStartPoint(x, y, z, type)
	--self.m_Blip = Blip:new("Waypoint.png", x, y, self.m_Driver)
	local marker = createMarker(x, y, z, "cylinder",1)
	marker.type = type
	addEventHandler("onMarkerHit", marker, bind(self.onStartPointHit, self))
	self.m_HelpColShape = createColSphere(x, y, z, 5)
	self.m_HelpColShape.type = type
	addEventHandler("onColShapeHit", self.m_HelpColShape, bind(self.onHelpColHit, self))
	addEventHandler("onColShapeLeave", self.m_HelpColShape, bind(self.onHelpColLeave, self))

end

function MWeaponTruck:onHelpColHit(hitElement, matchingDimension)
	if hitElement:getType() == "player" and matchingDimension then
		hitElement:triggerEvent("setHelpBarLexiconPage", LexiconPages.ActionWeaponTruck)
	end
end

function MWeaponTruck:onHelpColLeave(hitElement, matchingDimension)
	if hitElement:getType() == "player" and matchingDimension then
		hitElement:triggerEvent("resetHelpBar")
	end
end

function MWeaponTruck:onStartPointHit(hitElement, matchingDimension)
	if hitElement:getType() == "player" and matchingDimension then
		local faction = hitElement:getFaction()
		if faction then
			if (faction:isEvilFaction() and source.type == "evil") or (faction:isStateFaction() and source.type == "state" and hitElement:isFactionDuty()) then
				if PermissionsManager:getSingleton():isPlayerAllowedToStart(hitElement, "faction", source.type == "evil" and "WeaponTruck" or "WeaponTruckState") then
					if ActionsCheck:getSingleton():isActionAllowed(hitElement) then
						hitElement:triggerEvent("showFactionWTLoadGUI")
						self.m_CurrentType = source.type
					end
				else
					hitElement:sendError(_("%s silah kamyonu başlatma yetkin yok!", hitElement, source.type == "state" and "Devlet" or ""))
				end
			else
				if source.type == "evil" then
					hitElement:sendError(_("Silah kamyonunu yalnızca yasa dışı birlik üyeleri başlatabilir!",hitElement))
				elseif source.type == "state" then
					hitElement:sendError(_("Devlet silah kamyonunu yalnızca görevdeki devlet birliği üyeleri başlatabilir!",hitElement))
				end
			end
		else
			hitElement:sendError(_("Silah kamyonunu yalnızca birlik üyeleri başlatabilir!",hitElement))
		end
	end
end

function MWeaponTruck:Event_onWeaponTruckLoad(boxContentTable)
	if ActionsCheck:getSingleton():isActionAllowed(client) then
		local faction = client:getFaction()

		if faction:isEvilFaction() then
			if client:isFactionDuty() then
				if FactionState:getSingleton():countPlayers() < WEAPONTRUCK_MIN_MEMBERS["evil"] and not DEBUG then
					client:sendError(_("En az 3 devlet birliği üyesi çevrimiçi olmalı!", client))
					return
				end
				self.m_CurrentType = "evil"
			else
				client:sendError(_("Birliğinin renklerini giymiyorsun!",client))
				return
			end
		elseif faction:isStateFaction() then
			if client:isFactionDuty() then
				if FactionEvil:getSingleton():countPlayers() < WEAPONTRUCK_MIN_MEMBERS["state"] and not DEBUG then
					client:sendError(_("Yasa dışı birliklerden en az 3 oyuncu çevrimiçi olmalı!", client))
					return
				end
				self.m_CurrentType = "state"
			else
				client:sendError(_("Görevde değilsin!",client))
				return
			end
		else
			client:sendError(_("Geçersiz birlik!",client))
		end

		if not PermissionsManager:getSingleton():isPlayerAllowedToStart(client, "faction", self.m_CurrentType == "evil" and "WeaponTruck" or "WeaponTruckState") then
			client:sendError(_("%s silah kamyonu başlatma yetkin yok!", client, self.m_CurrentType == "state" and "Devlet" or ""))
			return
		end
		
		local totalAmount = 0
		if faction then
			for boxId, weaponTable in pairs(boxContentTable) do
				for weaponID,v in pairs(weaponTable) do
					for typ,amount in pairs(weaponTable[weaponID]) do
						if amount > 0 then
							if typ == "Waffe" then
								totalAmount = totalAmount + faction.m_WeaponDepotInfo[weaponID]["WaffenPreis"] * amount
							elseif typ == "Munition" then
								totalAmount = totalAmount + faction.m_WeaponDepotInfo[weaponID]["MagazinPreis"] * amount
							end
						end
					end
				end
			end
			if faction:getMoney() >= totalAmount then
				if totalAmount > 0 then
					if ActionsCheck:getSingleton():isActionAllowed(client) then

						if self.m_CurrentType == "evil" then
							faction:transferMoney(self.m_BankAccount, totalAmount, "Waffen-Truck", "Action", "WeaponTruck")
						elseif self.m_CurrentType == "state" then
							if not client:isFactionDuty() then
								client:sendError(_("Görevde değilsin!",client))
								return
							end
							faction:transferMoney(self.m_BankAccount, totalAmount, "Waffen-Truck", "Action", "WeaponTruck")
						end
						ActionsCheck:getSingleton():setAction(WEAPONTRUCK_NAME[self.m_CurrentType])
						FactionState:getSingleton():sendMoveRequest(TSConnect.Channel.STATE)
						if self.m_CurrentWT then delete(self.m_CurrentWT) end
						client:sendInfo(_("Yük hazır! Kasalara tıkla ve silah kamyonuna taşı! Toplam maliyet: %d$",client,totalAmount))
						self.m_CurrentWT = WeaponTruck:new(client, boxContentTable, totalAmount, self.m_CurrentType)
						PlayerManager:getSingleton():breakingNews("Yükleniyor: %s", WEAPONTRUCK_NAME[self.m_CurrentType])
						Discord:getSingleton():outputBreakingNews(string.format("Yükleniyor: %s", WEAPONTRUCK_NAME[self.m_CurrentType]))
						if self.m_CurrentType == "evil" then
							FactionState:getSingleton():sendWarning("Yükleniyor: %s", "Yeni görev", true, WeaponTruck.spawnPos[self.m_CurrentType], WEAPONTRUCK_NAME[self.m_CurrentType])
						else
							FactionEvil:getSingleton():sendWarning("Yükleniyor: %s", "Yeni eylem", true, WeaponTruck.spawnPos[self.m_CurrentType], WEAPONTRUCK_NAME[self.m_CurrentType])
						end
						StatisticsLogger:getSingleton():addActionLog(WEAPONTRUCK_NAME[self.m_CurrentType], "start", client, client:getFaction(), "faction")
					end
				else
					client:sendError(_("Çok az yükledin! En az: %d$",client,self.m_AmountPerBox))
				end
			else
				client:sendError(_("Birlik kasanızda yeterli para yok! (%d$)",client,totalAmount))
			end
		else
			client:sendError(_("Bir birlikte değilsin!",client))
		end
	end
end
