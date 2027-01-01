-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        server/classes/Weather.lua
-- *  PURPOSE:     Weather managing class
-- *
-- ****************************************************************************
Weather = inherit(Singleton)
local WEATHER_CHANGE_INTERVAL = 120*60*1000 -- it will bug without this as setWeatherBlended will perform the interpolation for a 2 hours period ingame

Weather.Data = {
	{0, "Sıcak hava dalgası"},
	{1, "güneşli"},
	{2, "çok güneşli, sisli"},
	{3, "güneşli, sisli"},
	{4, "bulutlu"},
	{5, "güneşli"},
	{6, "çok güneşli"},
	{7, "çok bulutlu"},
	--{8, "Sturm"},
	--{9, "Neblig und Bewoelkt"},
	--{10, "Blauer Himmel"},
	--{11, "Hitzewelle"},
	--{12, "Grau und trist"},
	--{13, "Grau und trist"},
	--{14, "Grau und trist"},
	{15, "Gri ve kasvetli"},
	--{16, "Bewoelkt und verregnet"},
	{17, "Hafif sıcak"},
	{18, "Hafif sıcak"},
	--{19, "Sandsturm"},
	--{20, "Neblig und Bewoelkt"} <-- This is a buggy weather
}

-- TODO iterate this list randomly because you cannot iterate every weather in a 2 hours interval for a server that restarts every 24 hours

function Weather:constructor()
	self.m_CurrentWeather = Weather.Data[1]
	self:changeWeatherRandomly()

	setTimer(bind(self.changeWeatherRandomly, self), WEATHER_CHANGE_INTERVAL, 0)
end

function Weather:changeWeatherRandomly()
	self.m_NextWeather = Weather.Data[math.random(1, #Weather.Data)]
	CompanyManager:getSingleton():getFromId(CompanyStaticId.SANNEWS):sendShortMessage(("Hava durumu: Önümüzdeki bir saatte hava değişiyor, şu an %s, sonra %s"):format(self.m_CurrentWeather[2], self.m_NextWeather[2]))
	self:setWeather()
end

function Weather:setWeather()
	if self.m_CurrentWeather[1] ~= self.m_NextWeather[1] then
		self.m_CurrentWeather = self.m_NextWeather
		setWeatherBlended(self.m_CurrentWeather[1])
	end
end
