-- ****************************************************************************
-- *
-- * PROJECT: vRoleplay
-- * FILE: client/classes/Tour.lua
-- * PURPOSE: Tour Class (client)
-- *
-- ****************************************************************************

Tour = inherit(Singleton)

function Tour:constructor()
  self.m_Active = false
  addRemoteEvents{"tourShow", "tourStop"}
  addEventHandler("tourShow", root, bind(self.show, self))
  addEventHandler("tourStop", root, bind(self.stop, self))

  self.m_updateArrow = bind(self.updateArrow, self)
  bindKey("F6", "down", function() self:secenekler() end)
  addCommandHandler("turubitir", function() if self.m_Active then triggerServerEvent("tourStop", localPlayer) end end)
end

-- Giriş sinematiği bitince (ya da daha önce izlendiyse girişte) sorulur
function Tour:sor()
  if core:get("Tour", "done", false) == false then
    Arayuz.ac("onay", {ad = "tur.basla", baslik = "Şehri tanı", evet = "Tura başla", hayir = "İstemiyorum",
      metin = "Beş adımda şehrin kurallarını, telefonu, ehliyeti, ilk işini ve bankayı öğrenirsin. Sonunda toplam 1.000 $ kazanırsın. Turu istediğin an F6 ile bitirebilirsin."}, function(eylem)
      if eylem == "evet" then return triggerServerEvent("tourStart", localPlayer) end
      if eylem == "hayir" then
        core:set("Tour", "done", true)
        Arayuz.bildirim("Turu istediğin zaman F1 menüsünde Ayarlar'dan başlatabilirsin.", "bilgi")
      end
    end)
  end
end

-- F6: adımı geç ya da turu bitir
function Tour:secenekler()
	if not self.m_Active or not Arayuz.bosMu() then return end
	Arayuz.ac("liste", {ad = "tur", yer = "orta", baslik = "Tur", satirlar = {
		{id = "devam", ad = "Tura devam et"},
		{id = "gec", ad = "Bu adımı geç", alt = "Adımın ödülünü almazsın"},
		{id = "bitir", ad = "Turu bitir", alt = "Sonra F1 menüsünden sürdürebilirsin"}
	}, tuslar = {{k = "Enter", e = "Seç", is = "sec"}}}, function(eylem, v)
		if eylem ~= "sec" then return end
		Arayuz.kapat("tur")
		if v.id == "gec" then triggerServerEvent("tourSkip", localPlayer) elseif v.id == "bitir" then triggerServerEvent("tourStop", localPlayer) end
	end)
end

function Tour:stop()
	if isElement(self.m_Arrow) then self.m_Arrow:destroy() end
	if isElement(self.m_TargetMarker) then self.m_TargetMarker:destroy() end
	if self.m_TargetBlip then delete(self.m_TargetBlip) self.m_TargetBlip = nil end
	if TourGUI:isInstantiated() then delete(TourGUI:getSingleton()) end
	if SelfGUI:getSingleton():isVisible() then showCursor(true) end
	removeEventHandler("onClientPreRender", root, self.m_updateArrow)
	core:set("Tour", "done", true)
	self.m_Active = false
end

function Tour:isActive()
	return self.m_Active
end

function Tour:show(id, title, description, success, x, y, z)
  if self.m_Active then self:stop() end -- önceki adımın işaretleri kalmasın
  self.m_Active = true
  self.m_TargetPos = Vector3(x, y, z)
  self.m_CurrentId = id
  self.m_TargetBlip = Blip:new("Marker.png", x, y, 9999)
  self.m_TargetBlip:setZ(z)
  self.m_TargetBlip:setColor(BLIP_COLOR_CONSTANTS.Red)
  self.m_TargetBlip:setDisplayText("Turun sıradaki yeri")
  self.m_TargetMarker = createMarker(self.m_TargetPos, "cylinder", 2, 50, 200, 255)

  addEventHandler("onClientMarkerHit", self.m_TargetMarker, function(hitElement, dim)
      if localPlayer == hitElement and dim then
	  	if self.m_TargetBlip then delete(self.m_TargetBlip) self.m_TargetBlip = nil end
		self.m_TargetMarker:destroy()
		self:hideArrow()
        self:onTargetHit(title, success)
      end
    end)
  self:showGUI(title, description)
  self:showArrow()
end

function Tour:onTargetHit(title, success)
	self:showGUI(title, success)
	triggerServerEvent("tourSuccess", localPlayer, self.m_CurrentId)
end

function Tour:showGUI(title, description)
	if TourGUI:isInstantiated() then delete(TourGUI:getSingleton()) end
	TourGUI:new(title, description)
end

function Tour:showArrow(position)
	if not isElement(self.m_Arrow) then
		self.m_Arrow = createObject(1318, localPlayer:getPosition())
		addEventHandler("onClientPreRender", root, self.m_updateArrow)
  	end
end

function Tour:hideArrow()
	if isElement(self.m_Arrow) then destroyElement(self.m_Arrow) end
	removeEventHandler("onClientPreRender", root, self.m_updateArrow)
end

function Tour:updateArrow()
  	if isElement(self.m_Arrow) then
		local scale, pos
		if localPlayer.vehicle then
		pos = localPlayer:getOccupiedVehicle():getPosition()
		pos.z = pos.z + 2
		scale = 1.5
		else
		pos = localPlayer:getPosition()
		pos.z = pos.z + 1
		scale = 0.5
		end

		self.m_Arrow:setScale(scale)

		local horizontalRotation = findRotation(pos.x, pos.y, self.m_TargetPos.x, self.m_TargetPos.y) - 90
		local verticalRotation = math.deg(math.asin((self.m_TargetPos.z - pos.z) / getDistanceBetweenPoints3D(pos, self.m_TargetPos)))

		self.m_Arrow:setPosition(pos)
		self.m_Arrow:setRotation(0, 90 + verticalRotation, horizontalRotation)
	end
end
