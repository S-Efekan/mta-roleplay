-- Yerleştirme sistemi. Oyuncu parçayı istemcide koyar; yerini, sınırı ve ücreti burada denetlenir.
-- Yeni bir alan (ör. çete üssü) eklemek için: BUILD_AREAS satırı + Building:addArea(tür, function(id) return alan end)
-- alan = {canEdit = function(player), x, y, z, interior, dimension, square = karenin kenarı (yoksa BUILD_AREAS.range), account = kasa, wood = arsa kaydı}
Building = inherit(Singleton)
addRemoteEvents{"buildPlace", "buildRemove", "buildStop"}

function Building:constructor()
	self.m_Bank = BankServer.get("server.building")
	self.m_Objects = {}		-- [tür][id] = {nesne, ...}
	self.m_Areas = {}
	self.m_Editing = {}		-- [oyuncu] = {type, id}

	self:addArea("house", function(id)
		local house = HouseManager:getSingleton().m_Houses[id]
		if not house or not HOUSE_INTERIOR_TABLE[house.m_InteriorID] then return end
		local interior, x, y, z = unpack(HOUSE_INTERIOR_TABLE[house.m_InteriorID])
		return {canEdit = function(player) return house:getOwner() == player:getId() end, x = x, y = y, z = z, interior = interior, dimension = id}
	end)
	self:addArea("restaurant", function(id)
		local restaurant = RestaurantManager:getSingleton().m_Restaurants[id]
		if not restaurant then return end
		local shop = restaurant.m_Shop
		return {canEdit = function(player) return restaurant:isOwner(player) end, x = shop.m_EntryPosition.x, y = shop.m_EntryPosition.y, z = shop.m_EntryPosition.z, interior = shop.m_Interior, dimension = shop.m_Dimension}
	end)

	addEventHandler("buildPlace", root, bind(self.onPlace, self))
	addEventHandler("buildRemove", root, bind(self.onRemove, self))
	addEventHandler("buildStop", root, function() if client then self.m_Editing[client] = nil end end)
	PlayerManager:getSingleton():getQuitHook():register(function(player) self.m_Editing[player] = nil end)
	addCommandHandler("insa", function(player) if player:isLoggedIn() then self:startHere(player) end end)
end

function Building:addArea(type, getter)
	self.m_Areas[type] = getter
	self.m_Objects[type] = {}
	for _, row in ipairs(sql:queryFetch("SELECT * FROM ??_build_objects WHERE OwnerType = ?", sql:getPrefix(), type)) do
		self:createObject(type, row.OwnerId, row.Id, row.Model, row.PosX, row.PosY, row.PosZ, row.Rotation)
	end
end

function Building:getArea(type, id) return self.m_Areas[type] and self.m_Areas[type](id) end
function Building:getObjects(type, id) return self.m_Objects[type] and self.m_Objects[type][id] or {} end
function Building:countObjects(type, id) return #self:getObjects(type, id) end

function Building:createObject(type, id, rowId, model, x, y, z, rotation)
	local area = self:getArea(type, id)
	if not area then return end
	local object = createObject(model, x, y, z, 0, 0, rotation)
	object:setInterior(area.interior)
	object:setDimension(area.dimension)
	object:setData("yapi", type, true)
	object.m_Build = {id = rowId, type = type, owner = id, part = BUILD_PART_BY_MODEL[model]}
	self.m_Objects[type][id] = self.m_Objects[type][id] or {}
	table.insert(self.m_Objects[type][id], object)
	local part = object.m_Build.part
	if part and (part.gate or part.interior or part.door) and type == "plot" then
		object:setData("clickable", true, true)
		addEventHandler("onElementClicked", object, function(button, state, player)
			if button == "left" and state == "down" and not self.m_Editing[player] and (player:getPosition() - object:getPosition()).length < 15 then RealEstate:getSingleton():onPlotObject(player, object) end
		end)
	end
	return object
end

-- Düzenleme -------------------------------------------------------------------------

-- /insa: oyuncunun durduğu yerde düzenleyebileceği alanı bulur.
function Building:startHere(player)
	local interior, dimension = player:getInterior(), player:getDimension()
	if player.m_CurrentHouse and interior > 0 and dimension == player.m_CurrentHouse.m_Id then return self:start(player, "house", dimension) end
	if dimension > PLOT_INTERIOR_DIMENSION and PLOTS[dimension - PLOT_INTERIOR_DIMENSION] then return self:start(player, "plotHouse", dimension - PLOT_INTERIOR_DIMENSION) end
	if interior > 0 then
		local shop = RestaurantManager:getSingleton():getShopAround(player)
		if shop then return self:start(player, "restaurant", shop:getId()) end
	elseif dimension == 0 then
		local plot = RealEstate:getSingleton():getPlotAt(player:getPosition())
		if plot then return self:start(player, "plot", plot) end
	end
	player:sendInfo("Evinin içinde, arsanda ya da mekânında /insa yazabilirsin. Arsa için belediyedeki emlak bürosuna git.")
end

function Building:start(player, type, id)
	local area, definition = self:getArea(type, id), BUILD_AREAS[type]
	if not area or not area.canEdit(player) then player:sendError("Burayı düzenleme hakkın yok.") return false end
	if not self:isInside(type, area, player:getPosition(), 10) or player:getDimension() ~= area.dimension then player:sendError("Düzenlemek için orada olmalısın.") return false end
	self.m_Editing[player] = {type = type, id = id}
	self:openCatalogue(player)
	return true
end

function Building:openCatalogue(player, tab)
	local editing = self.m_Editing[player]
	if not editing then return end
	local definition, area = BUILD_AREAS[editing.type], self:getArea(editing.type, editing.id)
	local tabs = {}
	for _, category in ipairs(BUILD_CATEGORIES) do
		if table.find(definition.categories, category.key) then
			local rows = {}
			for _, part in ipairs(BUILD_PARTS) do
				if part.category == category.key then table.insert(rows, {id = part.model, ik = "yapi", ad = part.name, alt = part.wood and area.plot and ("%d birim kereste"):format(part.wood) or nil, sag = toMoneyString(part.price)}) end
			end
			table.insert(tabs, {ad = category.name, satirlar = rows, tuslar = {{k = "Enter", e = "Yerleştir", is = "koy"}, {k = "Delete", e = "Kaldırma modu", is = "kaldir"}}})
		end
	end
	ScreenManager:getSingleton():open(player, "liste", {ad = "insa", yer = "sag", baslik = definition.name, alt = ("%d / %d parça%s"):format(self:countObjects(editing.type, editing.id), definition.limit, area.plot and (", depoda %d kereste"):format(area.plot.Wood) or ""), sekmeler = tabs, sekme = tab},
		function(player, action, data)
			local part = BUILD_PART_BY_MODEL[tonumber(data.id)]
			if not self.m_Editing[player] or (action == "koy" and not part) or (action ~= "koy" and action ~= "kaldir") then return end
			ScreenManager:getSingleton():close(player, "insa")
			local plot = self:getArea(editing.type, editing.id).plot
			player:triggerEvent("buildMode", action == "koy" and part.model or false, editing.type, plot and {x = PLOTS[plot.Id].x, y = PLOTS[plot.Id].y, base = plot.Base})
		end)
end

function Building:isInside(type, area, position, margin)
	margin = margin or 0
	if area.square then
		return math.abs(position.x - area.x) <= area.square / 2 + margin and math.abs(position.y - area.y) <= area.square / 2 + margin and math.abs(position.z - area.z) <= PLOT_HEIGHT
	end
	return getDistanceBetweenPoints3D(position.x, position.y, position.z, area.x, area.y, area.z) <= BUILD_AREAS[type].range + margin
end

function Building:getEditing(player)
	local editing = self.m_Editing[player]
	local area = editing and self:getArea(editing.type, editing.id)
	if not area or not area.canEdit(player) or player:isDead() or player:getInterior() ~= area.interior or player:getDimension() ~= area.dimension then
		self.m_Editing[player] = nil
		player:triggerEvent("buildMode", nil)
		return
	end
	return editing, area
end

function Building:onPlace(model, x, y, z, rotation)
	local player = client
	if not player then return end
	local editing, area = self:getEditing(player)
	if not editing then return end
	self:place(player, editing, area, model, x, y, z, rotation)
end

function Building:place(player, editing, area, model, x, y, z, rotation)
	local part, definition = BUILD_PART_BY_MODEL[model], BUILD_AREAS[editing.type]
	for _, number in ipairs{x or false, y or false, z or false, rotation or false} do if type(number) ~= "number" or isNan(number) then return end end
	if not part or not table.find(definition.categories, part.category) then return end
	if part.module then
		local error
		x, y, z, rotation, error = self:placeModule(editing, area, part, x, y, z, rotation)
		if error then player:sendError(error) return end
	end
	local position = Vector3(x, y, z)
	if not self:isInside(editing.type, area, position) or (player:getPosition() - position).length > 40 then player:sendError("Burası alanın dışında.") return end
	if self:countObjects(editing.type, editing.id) >= definition.limit then player:sendError(("Burada en çok %d parça olabilir."):format(definition.limit)) return end
	if part.interior then
		for _, object in ipairs(self:getObjects(editing.type, editing.id)) do if object.m_Build.part and object.m_Build.part.interior then player:sendError("Arsada tek ev olabilir.") return end end
	end
	-- Kereste depodan düşer; eksik kısmı hazır alınır.
	local wood = area.plot and part.wood or 0
	local stored = area.plot and math.min(wood, area.plot.Wood) or 0
	-- Oyuncunun kereste fabrikasında mal varsa oradan, yoksa pahalıya hazır alınır.
	local factoryWood = Mastery:getSingleton():getAvailable("kereste", wood - stored)
	local factoryPrice = math.ceil(factoryWood * MARKET_GOODS.kereste.base * MASTER_WOOD_FACTOR)
	local price = part.price + factoryPrice + math.ceil((wood - stored - factoryWood) * MARKET_GOODS.kereste.base * BUILD_WOOD_READY_FACTOR)
	if not player:transferBankMoney(self.m_Bank, price, "İnşa: " .. part.name, "Building", "Place") then player:sendError(("Bankanda %s olmalı."):format(toMoneyString(price))) return end
	if factoryWood > 0 then Mastery:getSingleton():takeGoods("kereste", factoryWood, factoryPrice) end
	if part.module and not area.plot.Base then
		area.plot.Base = z
		area.plot.save()
		player:triggerEvent("buildBase", z)
	end
	if stored > 0 then area.plot.Wood = area.plot.Wood - stored area.plot.save() end
	sql:queryExec("INSERT INTO ??_build_objects (OwnerType, OwnerId, Model, PosX, PosY, PosZ, Rotation) VALUES (?, ?, ?, ?, ?, ?, ?)", sql:getPrefix(), editing.type, editing.id, model, x, y, z, rotation % 360)
	return self:createObject(editing.type, editing.id, sql:lastInsertId(), model, x, y, z, rotation % 360)
end

-- Ev parçası: ızgara ve kat yüksekliği sunucuda yeniden hesaplanır. İlk temel evin zemin yüksekliğini belirler.
function Building:placeModule(editing, area, part, x, y, z, rotation)
	if not area.plot then return x, y, z, rotation, "Ev parçaları yalnız arsaya konur." end
	x, y, rotation = snapBuildModule(part, area.x, area.y, x, y, rotation)
	local base = area.plot.Base
	if not base then
		if part.module ~= "temel" then return x, y, z, rotation, "Önce beton temel koy." end
		return x, y, z, rotation
	end
	local floor = math.max(0, math.min(BUILD_FLOORS - 1, math.floor((z - base) / BUILD_FLOOR_HEIGHT + 0.5)))
	if part.module == "temel" then floor = 0 end
	z = base + floor * BUILD_FLOOR_HEIGHT
	for _, object in ipairs(self:getObjects(editing.type, editing.id)) do
		local other = object.m_Build.part
		if other and other.slot == part.slot and getDistanceBetweenPoints3D(object:getPosition(), x, y, z) < 0.5 then return x, y, z, rotation, "Burada zaten bir parça var." end
	end
	return x, y, z, rotation
end

function Building:onRemove(object)
	local player = client
	if not player then return end
	local editing = self:getEditing(player)
	if not editing or not isElement(object) or not object.m_Build or object.m_Build.type ~= editing.type or object.m_Build.owner ~= editing.id then return end
	self:remove(player, object)
end

function Building:remove(player, object)
	local build = object.m_Build
	if build.part then
		if build.part.interior and self:countObjects("plotHouse", build.owner) > 0 then player:sendError("Önce evin içindeki eşyayı kaldır.") return false end
		self.m_Bank:transferMoney({player, true}, math.floor(build.part.price * BUILD_REFUND), "Kaldırılan: " .. build.part.name, "Building", "Remove")
	end
	sql:queryExec("DELETE FROM ??_build_objects WHERE Id = ?", sql:getPrefix(), build.id)
	table.removevalue(self.m_Objects[build.type][build.owner], object)
	object:destroy()
	if build.part and build.part.module then
		-- Son ev parçası da kalkınca yeni ev başka yükseklikte kurulabilir.
		local plot = self:getArea(build.type, build.owner).plot
		for _, other in ipairs(self:getObjects(build.type, build.owner)) do if other.m_Build.part and other.m_Build.part.module then return true end end
		plot.Base = nil
		plot.save()
		player:triggerEvent("buildBase", false)
	end
	return true
end

-- Mülk devlete dönünce çağrılır.
function Building:removeAll(type, id)
	for _, object in ipairs(self:getObjects(type, id)) do object:destroy() end
	self.m_Objects[type][id] = nil
	sql:queryExec("DELETE FROM ??_build_objects WHERE OwnerType = ? AND OwnerId = ?", sql:getPrefix(), type, id)
end
