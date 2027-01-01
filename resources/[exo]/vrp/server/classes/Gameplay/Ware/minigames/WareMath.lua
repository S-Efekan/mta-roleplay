-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        server/classes/Gameplay/Ware/minigames/WareMath.lua
-- *  PURPOSE:     WareMath class
-- *
-- ****************************************************************************
WareMath = inherit(Object)
WareMath.modeDesc = "x + x kaç eder?"
WareMath.timeScale = 0.5
WareMath.Operators =
{
	"+",
	"-",
	"x",
	":" -- todo remove division that return rational numbers
}
function WareMath:constructor( super )
	self.m_Super = super
	self.m_Int1 = math.random(1,30)
	self.m_Int2 = math.random(1,30)
	local randomOperator= math.random(1,3)
	local operatorString = WareMath.Operators[randomOperator]
	WareMath.modeDesc = ("%d %s %d kaç eder?"):format(self.m_Int1, operatorString, self.m_Int2)
	if randomOperator == 1 then
		self.m_RightAnswer = self.m_Int1 + self.m_Int2
	elseif randomOperator == 2 then
		self.m_RightAnswer = self.m_Int1 - self.m_Int2
	elseif randomOperator == 3 then
		self.m_Int1 = math.random(1, 14)
		self.m_Int2 = math.random(1, 10)
		self.m_RightAnswer = self.m_Int1 * self.m_Int2
		WareMath.modeDesc = ("%d %s %d kaç eder?"):format(self.m_Int1, operatorString, self.m_Int2)
	end

	self.m_WrongPlayers = {}
	self.m_Winners = {}
end

function WareMath:onChat(player, text, type)
	if tonumber(text) and tonumber(text) == self.m_RightAnswer then
		if not self.m_WrongPlayers[player] then
			self.m_Super:addPlayerToWinners(player)
			self.m_Winners[player] = true
			outputChatBox("#ffffffCevabın: "..tonumber(text).." #00ff00Doğru!", player, 0, 255, 0, true)
		end
	else
		if not self.m_Winners[player] then
			self.m_WrongPlayers[player] = true
			player:triggerEvent("onClientWareFail")
			outputChatBox("#ffffffCevabın: "..text.." #ff0000Yanlış! #00ff00(Doğrusu: "..self.m_RightAnswer..")", player, 255, 0, 0, true)
		end
	end
	return true
end

function WareMath:destructor()

end
