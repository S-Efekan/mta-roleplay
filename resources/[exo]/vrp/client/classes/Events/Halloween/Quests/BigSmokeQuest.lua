-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/Events/Halloween/Quests/BigSmokeQuest.lua
-- *  PURPOSE:     Ghost Finder Quest class
-- *
-- ****************************************************************************

BigSmokeQuest = inherit(HalloweenQuest)

function BigSmokeQuest:constructor()
    self.m_Ghost = HalloweenGhost:new(Vector3(2260.347, -1224.271, 1049.023), 180, 10, 13, false, false)
    self.m_ColShape = createColRectangle(2259.034, -1221.085, 3, 1)
    addEventHandler("onClientColShapeHit", self.m_ColShape, bind(self.onClientColShapeHit, self))
end

function BigSmokeQuest:virtual_destructor()
    if self.m_Ghost then
        delete(self.m_Ghost)
    end
end

function BigSmokeQuest:startQuest()
    self:createDialog(bind(self.onStart, self),
        "Tam zamanında geldin!",
        "Idlewood'da bir evde dolaşan bir hayalet hakkında bilgim var!",
        "Hayalet kovucuyu al ve onu kov!"
    )
end

function BigSmokeQuest:onStart()
    triggerServerEvent("Halloween:giveGhostCleaner", localPlayer)
    self.m_QuestMessage = ShortMessage:new("Hayaleti Idlewood'daki evden kov!", "Cadılar Bayramı: Görev", Color.Orange, -1, false, false, Vector2(2058.01, -1697.27), {{path="Marker.png", pos=Vector2(2058.01, -1697.27)}}, true)
end

function BigSmokeQuest:onClientColShapeHit(hitElement)
    if hitElement == localPlayer then
        toggleAllControls(false)
        self:createDialog(bind(self.removeDisguise, self), 
            "Geleceğini biliyordum.",
            "Planımızı engelleyemeyeceksin."
        )
        self.m_ColShape:destroy()
    end
end

function BigSmokeQuest:removeDisguise()
    fadeCamera(false, 0.1)
    setTimer(
        function()
            self.m_Ghost.m_Ped:setModel(311)
            self.m_Ghost.m_Ped:setAlpha(150)
        end
    , 200, 1)
    setTimer(
        function()
            fadeCamera(true, 0.1)
        end
    , 600, 1)
    setTimer(
        function()
            self:createDialog(bind(self.moveGhost, self), 
                "İzninle, artık gitmem gerek."
            )
        end
    , 700, 1)
end

function BigSmokeQuest:moveGhost()
    self.m_Ghost.m_MoveObject:move(4000, 2260.347, -1226.271, 1049.023)
    
    toggleAllControls(true)
    delete(self.m_QuestMessage)
    self.m_QuestMessage = ShortMessage:new("Şimdi mezarlığa geri dön!", "Cadılar Bayramı: Görev", Color.Orange, -1, false, false, false, false, true)
    self:setSucceeded()
end

function BigSmokeQuest:endQuest()
    self:createDialog(false, 
        "Hayalet bir plandan söz edip sonra kaçtı mı?",
        "Tuhaf...",
        "Yine de emeğin için bir ödül!"
    )
end