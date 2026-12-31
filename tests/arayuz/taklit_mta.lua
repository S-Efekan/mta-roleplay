-- pencere_onizle.py için taklit MTA: bilinmeyen her fonksiyon sessizce false döner.
local TUR, OZ = setmetatable({}, {__mode = "k"}), setmetatable({}, {__mode = "k"})
local zamanlayicilar = {}

function YeniEl(tur)
	local e = newproxy(true)
	local mt = getmetatable(e)
	mt.__index = function(_, k) local v = OZ[e] and OZ[e][k] if v ~= nil then return v end return ElemanOku(e, k) end
	mt.__newindex = function(_, k, v) OZ[e] = OZ[e] or {} OZ[e][k] = v end
	TUR[e] = tur
	return e
end

root, resourceRoot, localPlayer = YeniEl("root"), YeniEl("resource"), YeniEl("player")
resource = resourceRoot

local M, KIM = {}, setmetatable({}, {__mode = "k"})
for ad, tur in pairs({dxDrawRectangle = 1, dxDrawImage = 1, dxDrawImageSection = 1, dxDrawText = 1, dxDrawLine = 1, dxSetRenderTarget = 1, dxCreateFont = "dx-font", dxCreateRenderTarget = "render-target", dxCreateTexture = "texture", dxGetTextWidth = 1, dxGetFontHeight = 1,
	guiGetScreenSize = 1, getTickCount = 1, fileExists = 1, boyut = 1}) do
	local f = PY[ad]
	M[ad] = function(...)
		local a, n = {...}, select("#", ...)
		for i = 1, n do if type(a[i]) == "userdata" then a[i] = KIM[a[i]] end end
		if tur == 1 then return f(unpack(a, 1, n)) end
		local e = YeniEl(tur)
		KIM[e] = f(unpack(a, 1, n))
		return e
	end
end
M.dxGetMaterialSize = M.boyut

-- Olaylar
local dinleyen = {}
function M.addEventHandler(ad, kim, f) dinleyen[ad] = dinleyen[ad] or {} table.insert(dinleyen[ad], f) return true end
function M.removeEventHandler(ad, kim, f) for i, x in ipairs(dinleyen[ad] or {}) do if x == f then table.remove(dinleyen[ad], i) return true end end return false end
function Tetik(ad, ...)
	source = root
	for _, f in ipairs({unpack(dinleyen[ad] or {})}) do
		local a = {...}
		local ok, h = xpcall(function() f(unpack(a)) end, function(m) return tostring(m) .. debug.traceback("", 2):sub(1, 500) end)
		if not ok then PY.hata(ad .. ": " .. h) end
	end
end
function M.triggerEvent(ad, _, ...) Tetik(ad, ...) return true end

function M.isElement(e) return TUR[e] ~= nil end
function M.getElementType(e) return TUR[e] end
function M.getUserdataType(e) return TUR[e] end
function M.destroyElement(e) TUR[e] = nil return true end
function M.dxGetTexturePixels() return "" end
function M.tocolor(r, g, b, a) return (a or 255) * 16777216 + math.floor(r) * 65536 + math.floor(g) * 256 + math.floor(b) end
function M.bitExtract(n, k, w) return math.floor((n % 4294967296) / 2 ^ k) % 2 ^ (w or 1) end
function M.bitReplace(n, v, k, w) n = n % 4294967296 w = w or 1 return n - M.bitExtract(n, k, w) * 2 ^ k + (math.floor(v) % 2 ^ w) * 2 ^ k end
local function ikili(f) return function(a, b) local r, k = 0, 1 a, b = a % 4294967296, b % 4294967296 for _ = 1, 32 do if f(a % 2, b % 2) then r = r + k end a, b, k = math.floor(a / 2), math.floor(b / 2), k * 2 end return r end end
M.bitAnd, M.bitOr, M.bitXor = ikili(function(a, b) return a + b == 2 end), ikili(function(a, b) return a + b > 0 end), ikili(function(a, b) return a ~= b end)
function M.bitLShift(a, n) return (a * 2 ^ n) % 4294967296 end
function M.bitRShift(a, n) return math.floor(a % 4294967296 / 2 ^ n) end
function M.setTimer(f, sure, kac, ...) local t = YeniEl("timer") zamanlayicilar[t] = {f = f, sure = sure, kac = kac, son = PY.getTickCount(), a = {...}} return t end
function M.killTimer(t) zamanlayicilar[t] = nil TUR[t] = nil return true end
function M.isTimer(t) return t and zamanlayicilar[t] ~= nil or false end
function M.getTimerDetails() return 1000, 1, 1000 end
function ZamanIlerle(simdi)
	local l = {}
	for t, z in pairs(zamanlayicilar) do l[#l + 1] = {t, z} end
	for _, k in ipairs(l) do
		local t, z = k[1], k[2]
		if simdi - z.son >= z.sure then
			z.son, z.kac = simdi, z.kac - 1
			if z.kac == 0 then zamanlayicilar[t] = nil end
			local ok, h = pcall(z.f, unpack(z.a))
			if not ok then PY.hata("setTimer: " .. tostring(h)) end
		end
	end
end
function M.getRealTime() return {timestamp = 1798700000, hour = 18, minute = 24, second = 0, weekday = 4, monthday = 31, month = 11, year = 126, yearday = 364} end
function M.getResourceName() return "vrp" end
function M.getThisResource() return resource end
function M.getResourceFromName() return false end
function M.getElementsByType() return {} end
function M.getPlayerName() return "Efekan" end
function M.getCursorPosition() return false end
function M.getZoneName() return "Idlewood" end
function M.getElementPosition() return 0, 0, 0 end
function M.getElementRotation() return 0, 0, 0 end
function M.getCameraMatrix() return 0, 0, 0, 0, 0, 0 end
function M.getElementData(e, k) return OZ[e] and OZ[e]["veri:" .. k] or false end
function M.getDistanceBetweenPoints2D(a, b, c, d) return math.sqrt((a - c) ^ 2 + (b - d) ^ 2) end
function M.getDistanceBetweenPoints3D(a, b, c, d, e, f) return math.sqrt((a - d) ^ 2 + (b - e) ^ 2 + (c - f) ^ 2) end
function M.interpolateBetween(a, b, c, d, e, f, p) return a + (d - a) * p, b + (e - b) * p, c + (f - c) * p end
function M.getEasingValue(p) return p end
function M.getColorFromString(s) local r, g, b = s:match("#(%x%x)(%x%x)(%x%x)") return tonumber(r or "0", 16), tonumber(g or "0", 16), tonumber(b or "0", 16), 255 end
function M.split(s, a) local l = {} for x in s:gmatch("[^" .. (type(a) == "number" and string.char(a) or a) .. "]+") do l[#l + 1] = x end return l end
function M.gettok(s, n, a) return M.split(s, a)[n] or false end
function M.toJSON() return "[ [ ] ]" end
function M.fromJSON() return {} end
function M.outputDebugString(m) end
function M.outputConsole() end
function M.getVehicleNameFromModel(m) return "Sultan" end
function M.getVehicleModelFromName() return 560 end
function M.getWeaponNameFromID() return "Colt 45" end
function M.getPlayerSerial() return "0" end
function M.getLocalPlayer() return localPlayer end
function M.getRootElement() return root end
function M.getResourceRootElement() return resourceRoot end
function M.getVersion() return {number = 262, mta = "1.6.0", sortable = "1.6.0"} end
function M.dxGetStatus() return {VideoCardFreeMemory = 1000, VideoCardRAM = 1024, SettingAspectRatio = "16:9"} end
function M.createColSphere() return YeniEl("colshape") end
M.createColCuboid, M.createColRectangle, M.createColPolygon = M.createColSphere, M.createColSphere, M.createColSphere
function M.fileExists(y) return not tostring(y):match("%.po$") and PY.fileExists(y) end -- po dosyası okunamaz, TR tablosu yeter
for ad, tur in pairs({createPed = "ped", createObject = "object", createMarker = "marker", createBlip = "blip", createVehicle = "vehicle", createPickup = "pickup"}) do M[ad] = function() return YeniEl(tur) end end
function M.isTransferBoxActive() return false end
function M.isConsoleActive() return false end
function M.isChatVisible() return true end
function M.fileOpen() return false end
function M.xmlLoadFile() return false end
function M.pregMatch() return {} end
M.utfLen = function(s) local _, n = s:gsub("[^\128-\191]", "") return n end
local function harfler(s) local l = {} for h in s:gmatch("[%z\1-\127\194-\244][\128-\191]*") do l[#l + 1] = h end return l end
M.utfSub = function(s, a, b) local l = harfler(s) b = b or #l if b < 0 then b = #l + b + 1 end a = math.max(a, 1) return table.concat(l, "", a, math.min(b, #l)) end
utf8 = {len = M.utfLen, sub = M.utfSub, upper = string.upper, lower = string.lower, char = string.char, find = string.find, gsub = string.gsub, match = string.match, gmatch = string.gmatch}

-- Vektörler
local V = {}
V.__index = function(v, k) if k == "length" then return math.sqrt((v.x or 0) ^ 2 + (v.y or 0) ^ 2 + (v.z or 0) ^ 2) end return V[k] end
local function vek(x, y, z) if type(x) == "table" then x, y, z = x.x, x.y, x.z end return setmetatable({x = x or 0, y = y or 0, z = z}, V) end
V.__add = function(a, b) return vek(a.x + b.x, a.y + b.y, a.z and a.z + (b.z or 0)) end
V.__sub = function(a, b) return vek(a.x - b.x, a.y - b.y, a.z and a.z - (b.z or 0)) end
V.__mul = function(a, b) if type(a) == "number" then a, b = b, a end return vek(a.x * b, a.y * b, a.z and a.z * b) end
V.__div = function(a, b) return vek(a.x / b, a.y / b, a.z and a.z / b) end
V.__unm = function(a) return vek(-a.x, -a.y, a.z and -a.z) end
for _, ad in ipairs({"Vector2", "Vector3", "Vector4", "Matrix"}) do _G[ad] = setmetatable({}, {__call = function(_, ...) return vek(...) end}) end

function V:transformPosition(a) return a or vek(0, 0, 0) end
function V:getPosition() return vek(0, 0, 0) end
function V:getLength() return self.length end

-- MTA'nın OOP sınıfları
local SINIF = {"Element", "Player", "Ped", "Vehicle", "Object", "Pickup", "Marker", "ColShape", "Blip", "Camera", "Resource", "Sound", "Sound3D", "Browser", "GuiElement", "GuiBrowser", "Timer", "XML", "File", "Team", "Water", "Weapon", "Projectile", "Effect", "Light", "SearchLight", "RadarArea", "TextDisplay",
	"DxTexture", "DxRenderTarget", "DxShader", "DxFont", "DxScreenSource", "EngineTXD", "EngineDFF", "EngineCOL", "Material", "Connection", "ACL", "ACLGroup", "Account", "Ban"}
for _, ad in ipairs(SINIF) do
	debug.getregistry().mt = debug.getregistry().mt or {}
	_G[ad] = setmetatable({}, {__call = function() return YeniEl(ad:lower()) end, __index = function(_, k) if k == "create" then return function() return YeniEl(ad:lower()) end end end})
end
DxTexture = setmetatable({}, {__call = function(_, ...) return M.dxCreateTexture(...) end})

-- Elemanların alanları ve metotları: önce sınıfı (eXo'nun Player, LocalPlayer… sınıfları), sonra taklit
function ElemanOku(e, k)
	if k == "position" or k == "rotation" then return vek(0, 0, 0) end
	if k == "vehicle" then return false end
	if k == "getPosition" or k == "getRotation" then return function() return vek(0, 0, 0) end end
	if TUR[e] == "player" then
		local s = rawget(_G, "TaklitOyuncu") or {}
		if s[k] ~= nil then return s[k] end
		for _, ad in ipairs({"LocalPlayer", "Player"}) do
			local c = rawget(_G, ad)
			local v = type(c) == "table" and c[k]
			if v ~= nil then return v end
		end
	end
	if type(k) == "string" and k:match("^m_") then return nil end
	return function() return false end
end

math.random = (function() local n = 7 return function(a, b) n = (n * 16807) % 2147483647 local r = n / 2147483647 if not a then return r end if not b then a, b = 1, a end return a + math.floor(r * (b - a + 1)) end end)()
local bos = function() return false end
setmetatable(_G, {__index = function(_, k)
	if M[k] then return M[k] end
	if type(k) == "string" and k:match("^%l+%u") then return bos end -- ortaHarfi büyük adlar MTA fonksiyonudur
end})

-- Core:constructor'ın pencereler için gereken kısmı
function Hazirla()
	core = {get = function(_, _, _, d) return d end, set = function() end, getConfig = function(s) return s end}
	Cursor = GUICursor:new()
	ClickHandler:new() HoverHandler:new()
end
