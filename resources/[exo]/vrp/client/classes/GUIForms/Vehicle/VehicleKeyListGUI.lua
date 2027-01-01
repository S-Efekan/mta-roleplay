-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/GUIForms/VehicleKeyListGUI.lua
-- *  PURPOSE:     Vehicle owning key management GUI
-- *
-- ****************************************************************************
VehicleKeyListGUI = inherit(GUIForm)
inherit(Singleton, VehicleKeyListGUI)
addRemoteEvents{"showKeyList"}

function VehicleKeyListGUI:constructor()	

    GUIWindow.updateGrid()
	self.m_Width = grid("x", 13)
	self.m_Height = grid("y", 11)
	GUIForm.constructor(self, screenWidth/2-self.m_Width/2, screenHeight/2-self.m_Height/2, self.m_Width, self.m_Height, true, false, nil)

	self.m_Window = GUIWindow:new(0, 0, self.m_Width, self.m_Height, _"Ödünç alınan yedek anahtarlar", true, true, self)
	self.m_Window:addBackButton(function () delete(self) SelfGUI:getSingleton():show() end)

    GUIGridLabel:new(1,1,12,1, "BİLGİ: Çift tıklayarak aracın yerini bulabilirsin.", self.m_Window):setColor(Color.Accent)

    triggerServerEvent("requestKeyList", localPlayer)
    addEventHandler("showKeyList", localPlayer, bind(self.updateList, self))
end

function VehicleKeyListGUI:updateList(vehicle)
    if self.m_KeyListGrid then delete(self.m_KeyListGrid) end

    self.m_KeyListGrid = GUIGridGridList:new(1,2, 12, 9, self.m_Window)
    self.m_KeyListGrid:addColumn(_"Name", 0.3)
    self.m_KeyListGrid:addColumn(_"Konum", 0.4)
    self.m_KeyListGrid:addColumn(_"Besitzer", 0.3)
    for i, vehData in pairs(vehicle) do
        local veh = vehData[1]
        local posType = vehData[2]

        if VehiclePositionTypeName[posType] then
            if VehiclePositionTypeName[posType] == VehiclePositionTypeName[0] then
                positionType = getZoneName(veh.position, false)
            else
                positionType =VehiclePositionTypeName[posType]
            end
        else
            positionType = _"Unbekannt"
        end

        local item = self.m_KeyListGrid:addItem(veh:getName(), positionType, veh:getData("OwnerName"))
        item.onLeftDoubleClick = function()
            if posType == VehiclePositionType.World then

                if not isVehicleBlown(veh) then
                    local x, y, z = getElementPosition(veh)
                    local blip = Blip:new("Marker.png", x, y, 9999, {200, 0, 0})
                    blip:setZ(z)
                    ShortMessage:new(_("Bu araç şurada: %s!\n(Haritadaki işareti silmek için buraya tıkla!)", getZoneName(x, y, z, false)), "Araç bulma", Color.DarkLightBlue, -1, false, false, Vector2(x, y), {{path="Marker.png", pos=Vector2(x, y)}})
                        .m_Callback = function (this)
                            if blip then
                                delete(blip)
                            end
                            delete(this)
                        end
                else ShortMessage:new(_("Bu araç hurda olmuş."))
                end
            elseif posType == VehiclePositionType.Garage then
                 ShortMessage:new(_"Bu araç bir garajda!", "Araç bulma", Color.DarkLightBlue)
            elseif posType == VehiclePositionType.Mechanic then
                ShortMessage:new(_"Bu araç çekici otoparkında (tamirci üssü)!", "Araç bulma", Color.DarkLightBlue)
            elseif posType == VehiclePositionType.Hangar then
                ShortMessage:new(_"Bu uçak hangarda!", "Araç bulma", Color.DarkLightBlue)
            elseif posType == VehiclePositionType.Harbor then
                ShortMessage:new(_"Bu tekne sanayi limanında (lojistik işi)!", "Araç bulma", Color.DarkLightBlue)
            elseif posType == VehiclePositionType.Unregistered then
                ShortMessage:new(_"Bu aracın kaydı silinmiş!", "Araç bulma", Color.DarkLightBlue)
            else
                ErrorBox:new(_"Bir iç hata oluştu!")
            end
        end
    end
end
