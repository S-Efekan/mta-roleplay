-- Giriş sinematiğini MTA olmadan, sahte MTA işlevleriyle baştan sona oynatır.
--   lua5.1 tests/giris_sinematigi_testi.lua "resources/[exo]/vrp"
local V=arg[1]
local now,log,timers,handlers,els=1000,{},{},{},{}
GANG_FOUNDER_COUNT,GANG_FOUNDER_COST=5,30000
screenWidth,screenHeight=1920,1080
root,localPlayer={},{t="player"}
local S={frozen=true,chat=true,fade=true,weather=9,fog=100,far=992,dim=0,cam=localPlayer,space=false,preload=0,cams={},maxStep=0,draw={}}
_G.S=S
function inherit(b) local c=setmetatable({},{__index=b}) c.new=function(k,...) local o=setmetatable({},{__index=k}) k.inst=o if k.constructor then o:constructor(...) end return o end c.getSingleton=function(k) return k.inst or k:new() end return c end
Singleton={}
function bind(f,o) return function(...) return f(o,...) end end
function addRemoteEvents() end
function toMoneyString(n) return "150.000$" end
function getTickCount() return now end
function setTimer(f,ms,n,...) local t={f=f,ms=ms,n=n,at=now+ms,a={...}} timers[#timers+1]=t return t end
function killTimer(t) t.dead=true end
function addEventHandler(e,r,f) handlers[e]=handlers[e] or {} table.insert(handlers[e],f) end
function removeEventHandler(e,r,f) for i,h in ipairs(handlers[e] or {}) do if h==f then table.remove(handlers[e],i) return true end end return false end
function fire(e,...) S.cancel=false for _,h in ipairs({unpack(handlers[e] or {})}) do h(...) end return S.cancel end
function cancelEvent() S.cancel=true end
function triggerServerEvent(n) log[#log+1]=n end
function addCommandHandler(n,f) S.cmd=f end
ErrorBox={new=function(_,m) S.err=m end} Tour={getSingleton=function() return {sor=function() S.tour=(S.tour or 0)+1 end} end}
LoginGUI={isInstantiated=function() return S.login end}
local function hud(n) return {getSingleton=function() return {show=function() S[n]=true end,hide=function() S[n]=false end} end} end
HUDRadar,HUDUI=hud"radar",hud"ui"
function setElementData(_,k,v) S[k]=v end
function getElementDimension() return S.dim end
function setElementDimension(e,d) if e==localPlayer then S.dim=d else assert(els[e]) end end
function getElementInterior() return 0 end function setCameraInterior() end
function getElementPosition() return 1480,-1765,18 end
function isElementFrozen() return S.frozen end
function setElementFrozen(e,b) if e==localPlayer then S.frozen=b end end
function getWeather() return S.weather end function setWeather(w) assert(w) S.weather=w end
function setTime(h,m) assert(h>=0 and h<24 and m>=0 and m<60 and h%1==0 and m%1==0) S.time=h*60+m end
function getFogDistance() return S.fog end function setFogDistance(v) S.fog=v end
function getFarClipDistance() return S.far end function setFarClipDistance(v) S.far=v end
function setOcclusionsEnabled(b) S.occ=b end
function isPedInVehicle() return false end function isPedDead() return false end function isPedOnGround() return true end
function getCameraTarget() return S.cam end function setCameraTarget(e) S.cam=e end
function setCameraMatrix(...) local a={...} for i=1,6 do assert(type(a[i])=="number" and a[i]==a[i],"kamera") end assert(#a==6,#a) S.cam=nil S.last=a end
function enginePreloadWorldArea(x,y,z) assert(x and y and z) S.preload=S.preload+1 end
function getGroundPosition(x,y,z) return z-2.9 end
function processLineOfSight() return false end
function getDistanceBetweenPoints3D(a,b,c,d,e,f) return math.sqrt((a-d)^2+(b-e)^2+(c-f)^2) end
local function mk(t,...) for i,v in ipairs({...}) do assert(v,t) end local e={t=t} els[e]=true return e end
function createPed(...) return mk("ped",...) end function createVehicle(...) return mk("arac",...) end function createObject(...) return mk("esya",...) end
function isElement(e) return els[e]==true end function destroyElement(e) assert(els[e]) els[e]=nil end
function isElementStreamedIn() return true end
function setPedAnimation(p,b,a) assert(els[p] and b and a) end
function setElementCollisionsEnabled()end function setVehicleColor()end function setVehicleSirensOn()end function setVehicleOverrideLights()end function setVehicleEngineState()end function warpPedIntoVehicle()end
function getElementBoundingBox() return -1,-1,-1,1,1,1 end
function getElementDistanceFromCentreOfMassToBaseOfModel() return 0.7 end
function setElementPosition(e,x,y,z) assert(els[e] and x and y and z) end
function fadeCamera(b,t) S.fade=b end
function setRadioChannel(c) S.radio=c S.radioCancel=fire("onClientPlayerRadioSwitch") end
function dxCreateFont(p) return mk("font",p) end function dxGetFontHeight(_,f) return ({30,21,70})[1] end
function dxGetTextWidth(s) return #s*11.5 end
function dxDrawRectangle(...) end
function dxDrawText(t,x,y,x2,y2,c,s,f) assert(t and x and y and x2 and y2 and c) S.draw[t]=(S.draw[t] or 0)+1 end
function tocolor(r,g,b,a) a=a or 255 assert(a>=0 and a<=255.01,a) return 1 end
function isChatVisible() return S.chat end function showChat(b) S.chat=b end
function getKeyState() return S.space end function isMainMenuActive() return false end function isConsoleActive() return false end
function outputDebugString(m) error(m) end
addEventHandler("onClientPlayerRadioSwitch",root,cancelEvent)
dofile(V.."/client/classes/Cutscene/GirisSinematigi.lua") dofile(V.."/client/classes/Cutscene/Cutscenes/GirisSahneleri.lua")
function run(ms) local e=now+ms while now<e do now=now+16
 for _,t in ipairs({unpack(timers)}) do if not t.dead and now>=t.at then if t.n==1 then t.dead=true else t.at=now+t.ms end t.f(unpack(t.a)) end end
 fire("onClientPreRender") fire("onClientRender") end end
local function els_n() local n=0 for _ in pairs(els) do n=n+1 end return n end
local function temizmi(ad) assert(not GirisSinematigi.Oynuyor,ad) assert(els_n()==0,ad.." kalan "..els_n()) assert(S.fade and S.chat and S.ui and S.radar and S.weather==9 and S.fog==100 and S.far==992 and S.occ and S.cam==localPlayer and S.radio==0 and not S.frozen,ad)
 for e,h in pairs(handlers) do local w=(e=="onClientPlayerRadioSwitch" or e=="giris:durum") and 1 or 0 assert(#h==w,ad.." "..e.." "..#h) end end
local g=GirisSinematigi:new() assert(log[1]=="giris:sor")
S.login=true fire("giris:durum",false) run(500) assert(not GirisSinematigi.Oynuyor)
S.login=false GirisSinematigi.beklet(true) run(500) assert(not GirisSinematigi.Oynuyor) GirisSinematigi.beklet(false) run(200) assert(GirisSinematigi.Oynuyor and S.sinematik and S.radio==4)
assert(S.radioCancel==false)
assert(fire("onClientKey","w",true)) assert(not fire("onClientKey","escape",true)) assert(not fire("onClientKey","w",false)) assert(fire("onClientPlayerDamage"))
S.frozen=false S.chat=true run(50) assert(S.frozen and not S.chat)
local t0=now while GirisSinematigi.Oynuyor do run(100) end print("toplam sn",(now-t0)/1000,"sahne",#GIRIS_SAHNELERI) run(700) temizmi("tam") assert(S.tour==1 and log[#log]=="giris:bitti")
for i,s in ipairs(GIRIS_SAHNELERI) do assert(S.draw[s.ad],s.ad) for _,y in ipairs(s.yazilar) do local n=0 for _ in y[1]:gmatch("[%z\1-\127\194-\244]") do n=n+1 end local l=#g:bol(y[1]) print(i,s.ad,n,("%.0f harf/sn"):format(n/y[2]*1000),l) end end
S.cmd() run(3000) assert(g.m_Sira==1) fire("onClientKey","enter",true) run(1300) assert(g.m_Sira==2,g.m_Sira) local n=#log
S.space=true fire("onClientKey","space",true) run(500) S.space=false run(1000) assert(GirisSinematigi.Oynuyor) S.space=true fire("onClientKey","space",true) run(2500) S.space=false temizmi("gec") for i=n+1,#log do assert(log[i]~="giris:bitti" and log[i]~="unfreezePlayer") end
S.cmd() run(2000) assert(not fire("onClientPlayerDamage")) run(1500) temizmi("hasar")
S.frozen=true S.cmd() assert(S.err and not GirisSinematigi.Oynuyor)
S.frozen=false fire("giris:durum",true) assert(S.tour==2) print("hepsi ok, on yukleme",S.preload)
