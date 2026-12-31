-- ****************************************************************************
-- *
-- *  PROJECT:     vRoleplay
-- *  FILE:        client/classes/Jobs/JobPizzaDelivery.lua
-- *  PURPOSE:     Pizza-Delivery Job class
-- *
-- ****************************************************************************

JobPizza = inherit(Job)
JobPizza.ValidVehicleModels = {509, 448}

addRemoteEvents{"nextPizzaDelivery", "pizzaReturn"}

local objID = 1582
function JobPizza:constructor()
	Job.constructor(self, 155, 2108.99, -1790.68, 13.55, 0, "Pizza.png", {170, 150, 100}, "files/images/Jobs/HeaderPizzaDelivery.png", _(HelpTextTitles.Jobs.PizzaDelivery):gsub("Job: ", ""), _(HelpTexts.Jobs.PizzaDelivery), LexiconPages.JobPizzaDelivery, self.onInfo)
	self:setJobLevel(JOB_LEVEL_PIZZA)

	addEventHandler("nextPizzaDelivery", root, bind(JobPizza.nextDeliver, self))
	addEventHandler("pizzaReturn", root, bind(JobPizza.returnToShop, self))
end


function JobPizza:start()
	HelpBar:getSingleton():setLexiconPage(LexiconPages.JobPizzaDelivery)
end

function JobPizza:throwPizza()
	local obj = getPedOccupiedVehicle( localPlayer ) or localPlayer
	local x, y, z = getElementPosition( obj )
	local _,_,rot = getElementRotation( obj )
	local x2, y2 = getPointFromDistanceRotation(x, y, 1.5, rot-90)
	self.m_PizzaObj = createObject ( objID, x, y , z+ 1)
	setElementCollisionsEnabled( self.m_PizzaObj, false)
	moveObject( self.m_PizzaObj, 500,x2, y2, z-0.5 ,0,0,0,"OutBack")
	setTimer( bind( JobPizza.destroyThrow, self), 700, 1 )
end

function JobPizza:destroyThrow()
	if self.m_PizzaObj then
		destroyElement( self.m_PizzaObj )
	end
end

function JobPizza:stop()
	self:clearMarker()
	HelpBar:getSingleton():setLexiconPage(nil)
end

function JobPizza:clearMarker()
	if self.m_PizzaJobBlip then
		self.m_PizzaJobBlip:delete()
		self.m_PizzaJobBlip = nil
	end
	if isElement(self.m_PizzaJobMarker) then
		destroyElement(self.m_PizzaJobMarker)
	end
end

-- Adresi, süreyi ve ödemeyi sunucu belirler; istemci yalnız işareti gösterir ve varışı bildirir.
function JobPizza:setTarget(x, y, z, name, color, onReach)
	self:clearMarker()
	self.m_PizzaJobMarker = createMarker(x, y, z, "checkpoint", 2, unpack(color))
	self.m_PizzaJobBlip = Blip:new("Marker.png", x, y, 9999)
	self.m_PizzaJobBlip:setColor(BLIP_COLOR_CONSTANTS.Red)
	self.m_PizzaJobBlip:setDisplayText(name)
	GPS:getSingleton():startNavigationTo(Vector3(x, y, z))
	addEventHandler("onClientMarkerHit", self.m_PizzaJobMarker, function(element, dim)
		local vehicle = getPedOccupiedVehicle(localPlayer)
		if element ~= localPlayer or not dim or not vehicle or not table.find(JobPizza.ValidVehicleModels, vehicle:getModel()) then return end
		if vehicle.velocity.length * 180 > 25 then
			WarningBox:new("Çok hızlısın! Yavaşlayıp yeniden yaklaş.")
			return
		end
		onReach()
	end)
end

function JobPizza:nextDeliver(x, y, z)
	self:setTarget(x, y, z, "Teslimat adresi", {0, 200, 200, 255}, function()
		self:clearMarker()
		self:throwPizza()
		triggerServerEvent("onPizzaDelivered", localPlayer)
	end)
end

function JobPizza:returnToShop(x, y, z)
	self:setTarget(x, y, z, "Pizzacı", {200, 200, 0, 255}, function()
		self:clearMarker()
		triggerServerEvent("onPizzaPickup", localPlayer)
	end)
end
