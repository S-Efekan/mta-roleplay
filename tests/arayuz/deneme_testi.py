"""arayuz-deneme'nin istemci ve sunucu Lua'sını taklit MTA ile çalıştırır: her sahne kurulur, çizilir, fotoğraf turu sonuna kadar gider.
pip install lupa && python tests/arayuz/deneme_testi.py
Oyunun kendisini denemez; yazım hatasını, nil değeri ve yarım kalan akışı yakalar."""
from pathlib import Path
import math
import lupa.lua51 as L

KOK = Path(__file__).resolve().parents[2] / "resources" / "[exo]" / "arayuz-deneme"


def ortam(dosyalar, ek):
    lua = L.LuaRuntime(unpack_returned_tuples=True)
    g = lua.globals()
    d = {"olay": {}, "zaman": [], "cagri": {}, "g": g, "lua": lua}
    g.root, g.resourceRoot, g.localPlayer = (lua.table_from({"tur": t}) for t in ("root", "res", "player"))

    def bagla(ad, el, f, *a):
        d["olay"].setdefault(ad, []).append(f)
        return True

    def zamanla(f, ms, n=1, *a):
        t = lua.table_from({"tur": "timer"})
        d["zaman"].append([f, ms, n, a, t])
        return t
    g.addEventHandler, g.setTimer = bagla, zamanla
    g.isElement = lambda e: L.lua_type(e) == "table" and e.tur not in (None, "timer")
    g.isTimer = lambda e: L.lua_type(e) == "table" and e.tur == "timer"
    g.destroyElement = lambda e: e.__setitem__("tur", None)

    def oldur(t):
        d["zaman"][:] = [z for z in d["zaman"] if z[4] != t]
    g.killTimer = oldur
    for k, v in ek(lua, g, d).items():
        g[k] = v

    def bilinmeyen(_, ad):
        def f(*a):
            d["cagri"].setdefault(ad, []).append(a)
            return True
        return f if ad not in ("source", "client", "Radar", "Dekor", "SKIN", "YERLER", "SIRA", "exports") else None
    lua.eval("function(f) setmetatable(_G, {__index = function(t, ad) return f(t, ad) end}) end")(bilinmeyen)
    for x in dosyalar:
        try:
            lua.execute((KOK / x).read_text(encoding="utf-8"))
        except L.LuaError as h:
            raise SystemExit(f"{x}: {h}")
    return d


def tetik(d, ad, *a, kaynak=None):
    d["g"].source = kaynak or d["g"].resourceRoot
    for f in d["olay"].get(ad, []):
        f(*a)


def ilerle(d, saat, ms):
    """Zamanlayıcıları 40 ms adımlarla yürütür."""
    for _ in range(ms // 40):
        saat[0] += 40
        for z in list(d["zaman"]):
            z.append(0) if len(z) == 5 else None
            z[5] += 40
            if z[5] >= z[1] and z in d["zaman"]:
                z[5] = 0
                z[0](*z[3])
                if z[2] == 1 and z in d["zaman"]:
                    d["zaman"].remove(z)
        tetik(d, "onClientRender")


saat, sunucuya, arayuz, hatalar = [0], [], [], []


def istemci(lua, g, d):
    konum = [0.0, 0.0, 0.0]
    u = lua.table_from({k: (lambda ad: lambda s, *a: arayuz.append((ad, a)))(k) for k in ("senaryo", "hedefYer", "gizle", "gostergeAc", "kapat")})
    u.acikEkran = lambda s: None
    eleman = lambda tur: lambda *a: lua.table_from({"tur": tur})
    bagil = lambda x, y, z: (x + 1, y + 1, z)
    d["konum"] = konum
    return dict(exports=lua.table_from({"arayuz": u}), triggerServerEvent=lambda ad, k, *a: sunucuya.append((ad, a)),
                guiGetScreenSize=lambda: (1920, 1080), getTickCount=lambda: saat[0], tocolor=lambda *a: 1,
                createPed=eleman("ped"), createVehicle=eleman("vehicle"), createObject=eleman("object"), createEffect=eleman("effect"),
                dxCreateTexture=eleman("texture"), dxCreateRenderTarget=eleman("texture"),
                getGroundPosition=lambda x, y, z: z - 2.4, getElementPosition=lambda e: tuple(konum), getElementInterior=lambda e: 0, getElementDimension=lambda e: 0,
                setElementPosition=lambda e, x, y, z, *a: konum.__setitem__(slice(None), [x, y, z]) if e == g.localPlayer else True,
                getCameraMatrix=lambda: (0.0, -5.0, 2.0, 0.0, 0.0, 1.0), getElementRotation=lambda e: (0, 0, 90), getPedOccupiedVehicle=lambda e: None,
                getPedBonePosition=lambda e, b: (1.0, 2.0, 3.0), getScreenFromWorldPosition=lambda *a: (900.0, 500.0, 4.0), getZoneName=lambda *a: "Idlewood",
                getElementHealth=lambda e: 86.0, getElementData=lambda e, k: False, isPlayerMapVisible=lambda: False, isMainMenuActive=lambda: False,
                isConsoleActive=lambda: False, getElementBoundingBox=lambda e: (-1.0, -.5, 0.0, 1.0, .5, .9), getElementDistanceFromCentreOfMassToBaseOfModel=lambda e: .6,
                outputDebugString=lambda *a: hatalar.append(a))


i = ortam(["yerler.lua", "istemci/radar.lua", "istemci/dekor.lua", "istemci/deneme.lua"], istemci)
lt = i["lua"].table_from
SIRA = list(i["g"].SIRA.values())
assert all(i["g"].YERLER[a] for a in SIRA)
assert all(y.dekor is None or i["g"].Dekor.kur[y.dekor] for y in i["g"].YERLER.values())


def istek(eylem, **v):
    tetik(i, "onArayuzDeneme", "senaryo", eylem, lt(v))


def kur(ad):
    istek("sahne", ad=ad)
    istek("kuruldu", ad=ad, can=86, zirh=0, saat="18:24", radar=lt(dict(x=24, y=816, w=408, h=240, r=12)))
    assert sunucuya[-1][0] == "deneme:git" and sunucuya[-1][1][0] == ad, sunucuya[-1]
    tetik(i, "deneme:kuruldu", ad)


tetik(i, "onClientResourceStart")
for ad in SIRA + ["soygun_ic", "soygun_dis"]:
    n = len(sunucuya)
    if ad == "insa":
        tetik(i, "onArayuzDeneme", "insa", "acildi", lt({}))
    kur(ad) if ad in SIRA else tetik(i, "deneme:kuruldu", ad)
    ilerle(i, saat, 5000)
    yeni = sunucuya[n:]
    assert ("deneme:goruntu", (ad,)) in yeni, (ad, yeni)
    bozuk = [y for y in yeni if y[0] == "deneme:gunluk" and ("dekor" in y[1][0] or "yüklenmedi" in y[1][0])]
    assert not bozuk, bozuk
    if ad == "insa":
        for e, v in (("tasi", dict(x=.5, z=-1)), ("dondur", dict(aci=.26)), ("parca", dict(ad="RAF")), ("koy", {}), ("tasi", dict(x=2, z=-1))):
            tetik(i, "onArayuzDeneme", "insa", e, lt(v))
            ilerle(i, saat, 120)
        tetik(i, "onArayuzDeneme", "insa", "kapandi", lt({}))
istek("arka", ad="ic")
assert sunucuya[-1][1][0] == "soygun_ic"
for t in "mlg,.":
    istek("tus", tus=t)

# Fotoğraf turu: her yer iki kez çekilir, sonunda sokağa dönülür
cekilen = []
tetik(i, "onClientKey", "F6", True)
for _ in SIRA:
    ad = arayuz[-1][1][0]
    kur(ad)
    n = len(sunucuya)
    ilerle(i, saat, 5000)
    for beklenen in (ad, ad + "_bos"):
        if beklenen != ad:
            ilerle(i, saat, 400)
        assert ("deneme:goruntu", (beklenen,)) in sunucuya[n:], (beklenen, sunucuya[n:])
        cekilen.append(beklenen)
        tetik(i, "deneme:cekildi", beklenen)
assert len(cekilen) == 2 * len(SIRA) and arayuz[-1] == ("senaryo", ("sokak",)), arayuz[-3:]
assert not hatalar, hatalar


def sunucu(lua, g, d):
    d["dosya"] = []
    return dict(createVehicle=lambda *a: lua.table_from({"tur": "vehicle"}), createPed=lambda *a: lua.table_from({"tur": "ped"}), isPedInVehicle=lambda p: True,
                isPedDead=lambda p: False, getPlayerName=lambda p: "Deneme", getPlayerVersion=lambda p: "1.6.0-9.22", fileExists=lambda y: False, fileGetSize=lambda f: 0,
                getRealTime=lambda: lua.table_from({"hour": 1, "minute": 2, "second": 3}), fileCreate=lambda y: (d["dosya"].append(y), lua.table_from({"tur": "file"}))[1])


s = ortam(["yerler.lua", "sunucu/deneme.lua"], sunucu)
oyuncu = s["g"].client = s["lua"].table_from({"tur": "player"})
tetik(s, "onResourceStart")
tetik(s, "deneme:hazir", 1920, 1080)
for ad in SIRA:
    tetik(s, "deneme:git", ad, 86, 0)
    assert s["cagri"]["triggerClientEvent"][-1][3] == ad
n = len(s["cagri"]["triggerClientEvent"])
tetik(s, "deneme:git", "yokboyle", 1, 1)
tetik(s, "deneme:goruntu", "../../acl")
assert len(s["cagri"]["triggerClientEvent"]) == n and "takePlayerScreenShot" not in s["cagri"]
tetik(s, "deneme:goruntu", "sokak")
assert s["cagri"]["takePlayerScreenShot"][-1][1:4] == (1600, 900, "sokak")
tetik(s, "onPlayerScreenShot", s["g"].resourceRoot, "ok", "JPEG", 0, "sokak", kaynak=oyuncu)
assert "goruntu/sokak.jpg" in s["dosya"]
tetik(s, "onPlayerQuit", kaynak=oyuncu)
print("deneme tamam:", len(SIRA), "sahne")
