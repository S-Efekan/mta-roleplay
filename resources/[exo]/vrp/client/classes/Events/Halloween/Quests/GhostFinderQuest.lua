-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/Events/Halloween/Quests/GhostFinderQuest.lua
-- *  PURPOSE:     Ghost Finder Quest class
-- *
-- ****************************************************************************

GhostFinderQuest = inherit(HalloweenQuest)

function GhostFinderQuest:constructor()
    self.m_Ghost = HalloweenGhost:new(Vector3(-50.91, 1399.30, 1084.43), 341, 8, 13, false, bind(self.onGhostKill, self))
    self.m_Ghost:setAttackMode(true)
end

function GhostFinderQuest:virtual_destructor()
    if self.m_Ghost then
        delete(self.m_Ghost)
    end
end

function GhostFinderQuest:startQuest()
    self:createDialog(bind(self.onStart, self), 
        "Sen! Yardımına ihtiyacım var!",
        "Evimde hayalet var ve ben onu kovamayacak kadar yaşlıyım!",
        "Al bu hayalet kovucuyu, hayaleti kov!"
    )
end

function GhostFinderQuest:onStart()
    triggerServerEvent("Halloween:giveGhostCleaner", localPlayer)
    self.m_QuestMessage = ShortMessage:new("Hayaleti yabancının evinden kov!", "Cadılar Bayramı: Görev", Color.Orange, -1, false, false, Vector2(2751.914, -1962.834), {{path="Marker.png", pos=Vector2(2751.914, -1962.834)}}, true)
end

function GhostFinderQuest:onGhostKill()
    delete(self.m_QuestMessage)
    self.m_QuestMessage = ShortMessage:new("Şimdi mezarlığa geri dön!", "Cadılar Bayramı: Görev", Color.Orange, -1, false, false, false, false, true)
    self:setSucceeded()
end

function GhostFinderQuest:endQuest()
    self:createDialog(false, 
        "Yardımın için çok teşekkür ederim!",
        "Al, emeğin için bir ödül!"
    )
end