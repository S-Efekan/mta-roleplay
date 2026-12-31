JobHunter = inherit(Job)
addRemoteEvents{"hunterFindGround"}

function JobHunter:constructor()
	Job.constructor(self, 161, -1632.5, -2239.5, 31.5, 90, "Marker.png", {140, 110, 60}, "files/images/Jobs/HeaderLumberjack.png", "Avcı",
		"Üç izi sırayla takip et, hayvanı bulunca nefesini tutup nişan al. Et hale, deri tüccara gider. Tüfek yalnız av bölgesinde verilir.\n\nŞart: av ruhsatı.", LexiconPages.JobLumberjack)

	addEventHandler("hunterFindGround", root, function(x, y)
		triggerServerEvent("hunterTrackPosition", localPlayer, JobHunter.findGround(x, y))
	end)
	self:snapPed()
end

-- Kulübenin zemini sunucuda bilinmiyor; oyuncu yaklaşınca ped yere oturtulur.
function JobHunter:snapPed()
	addEventHandler("onClientElementStreamIn", self.m_Ped, function()
		local x, y = getElementPosition(source)
		local z = JobHunter.findGround(x, y)
		if z then setElementPosition(source, x, y, z + 1) end
	end)
end

function JobHunter.findGround(x, y)
	local hit, _, _, z = processLineOfSight(x, y, 300, x, y, -10, true, false, false, true, false)
	if not hit then return false end
	local water = getWaterLevel(x, y, z + 1)
	if water and water > z then return false end
	return z
end

function JobHunter:start() end
