"""istemci/*.lua dosyalarını taklit MTA fonksiyonlarıyla çalıştırır: kuyruk, tuş yönlendirme, fare, yazı odağı, gösterge.
pip install lupa && python tests/arayuz/kopru_testi.py
Oyunun kendisini denemez; yalnız köprünün mantığını denetler."""
import json
from pathlib import Path
import lupa.lua51 as L

KOK = Path(__file__).resolve().parents[2] / "resources" / "[exo]" / "arayuz" / "istemci"
lua = L.LuaRuntime(unpack_returned_tuples=True)
g = lua.globals()
js, olaylar, dinleyen, komut, zaman, kayit, iptal = [], [], {}, {}, [], {}, [0]


def py(v):
    if L.lua_type(v) == "table":
        k = list(v.keys())
        return [py(v[i]) for i in k] if k == list(range(1, len(k) + 1)) else {str(i): py(v[i]) for i in k}
    return v


def lu(v):
    if isinstance(v, dict):
        return lua.table_from({k: lu(x) for k, x in v.items()})
    return lua.table_from([lu(x) for x in v]) if isinstance(v, list) else v


def tetik(ad, kaynak, *a):
    iptal[0], g.source = 0, kaynak
    for f in dinleyen.get(ad, []):
        f(*a)
    return iptal[0]


def tut(ad):
    def f(*a):
        kayit.setdefault(ad, []).append(a)
        return True
    return f


TAR, KOKEL, RES, BEN, ARAC = (lua.table_from({"ad": a}) for a in ("tarayici", "root", "res", "ben", "arac"))
g.root, g.resourceRoot, g.localPlayer = KOKEL, RES, BEN
g.toJSON = lambda v, c=None: json.dumps([py(v)], ensure_ascii=False)
g.fromJSON = lambda s: lu(json.loads(s))
g.addEventHandler = lambda ad, el, f: dinleyen.setdefault(ad, []).append(f)
g.triggerEvent = lambda ad, kaynak, *a: olaylar.append((ad, [py(x) for x in a]))
g.cancelEvent = lambda: iptal.__setitem__(0, 1)
g.addCommandHandler = lambda ad, f: komut.__setitem__(ad, f)
g.executeBrowserJavascript = lambda b, s: js.append(s)
g.createBrowser, g.guiGetScreenSize = (lambda *a: TAR), (lambda: (1920, 1080))
basili = {}
g.getKeyState = lambda k: basili.get(k, False)
g.setTimer = lambda f, ms, n: (zaman.append(f), lua.table_from({"t": 1}))[1]
for ad in ("addEvent setBrowserRenderingPaused showCursor focusBrowser guiSetInputEnabled injectBrowserMouseMove injectBrowserMouseDown "
           "injectBrowserMouseUp injectBrowserMouseWheel loadBrowserURL dxSetBlendMode dxDrawImage outputChatBox outputDebugString killTimer").split():
    g[ad] = tut(ad)
for ad in "isMainMenuActive isConsoleActive isChatBoxInputActive isPlayerMapVisible getResourceFromName getPedControlState".split():
    g[ad] = lambda *a: False
g.getElementsByType = lambda t: lua.table_from([BEN])
g.getElementDimension = g.getElementInterior = g.getPedArmor = lambda e: 0
g.getElementPosition = lambda e: (2000.0, -1500.0, 13.4)
g.getZoneName = lambda x, y, z, sehir=False: "Los Santos" if sehir else "Idlewood"
g.getPedOccupiedVehicle = lambda p: ARAC
g.getElementVelocity = lambda e: (0.3, 0.2, 0.0)
veri = {"fuel": 61.4, "mileage": 82417300}
g.getElementData = lambda e, k: veri.get(k, False)
g.getVehicleCurrentGear, g.getVehicleOverrideLights = (lambda v: 3), (lambda v: 2)
g.getElementHealth, g.getTime, g.getPlayerMoney = (lambda e: 86.0), (lambda: (18, 24)), (lambda: 12480)

lua.execute("function kisi() return localPlayer end") # harita.lua içinde; burada yüklenmiyor
lua.execute("""
function getPedOccupiedVehicleSeat() return 0 end
function getVehicleType() return "Automobile" end
function getVehicleEngineState() return true end
function getPedControlState() return false end
function isElementInWater() return false end
function getPedArmor() return 0 end
function isElementFrozen() return false end
function getPedOxygenLevel() return 1000 end
function getPedStat() return 0 end
""")
for dosya in ("kopru.lua", "gosterge.lua"):
    lua.execute((KOK / dosya).read_text(encoding="utf-8"))


def eylem(ekran, ad, veri=None):
    tetik("arayuz:eylem", TAR, ekran, ad, json.dumps(veri or {}))


MASA, ELDE = {"fare": True, "harita": False}, {"fare": False, "harita": True}


def tus(ad, basili=True):
    return tetik("onClientKey", KOKEL, ad, basili)


tetik("onClientResourceStart", RES)
tetik("onClientBrowserCreated", TAR)
assert kayit["loadBrowserURL"][0][1] == "http://mta/local/ui/index.html"

g.ac("telefon", lu({"saat": "18:24"}))
assert not js, "sayfa hazır olmadan çağrı gitti"
eylem("arayuz", "hazir")
assert js == ['Kopru("ac",[["telefon", {"saat": "18:24"}]][0])'], js

eylem("telefon", "acildi", ELDE)
eylem("arayuz", "tuslar", {"tuslar": ["ArrowUp", "Enter", "Backspace"]})
assert "showCursor" not in kayit, "telefon elde: fare açılmamalı"
assert tus("arrow_u") and js[-1] == 'Kopru("tus",[["ArrowUp", true]][0])'
assert not tus("w"), "telefon elde: yürüme tuşu oyunda kalmalı"
tus("arrow_u", False)
assert js[-1] == 'Kopru("tus",[["ArrowUp", false]][0])'
eylem("telefon", "kapandi", {"sessiz": False})

eylem("hal", "acildi", MASA)
assert not g.kapat("liste") and g.acikEkran() == "hal" and not g.haritaGorunur()
assert kayit["showCursor"][-1][0] is True and tus("w") and not tus("t")
eylem("hal", "al", {"mal": "Un", "adet": 40})
assert olaylar[-1] == ("onArayuz", ["hal", "al", {"mal": "Un", "adet": 40}])
eylem("hal", "kapandi", {"sessiz": False})
assert kayit["showCursor"][-1][0] is False

eylem("gbt", "acildi", MASA)
eylem("arayuz", "yazi", {"acik": True})
n = len(js)
assert tus("a") and tus("t") and len(js) == n and kayit["guiSetInputEnabled"][-1][0] is True, "yazarken harf tuşu oyuna gitmemeli"
tetik("onClientCharacter", KOKEL, "ş")
assert js[-1] == 'Kopru("yaz",[["ş"]][0])', js[-1]
basili["backspace"] = True
assert tus("backspace") and js[-1] == 'Kopru("tus",[["Backspace", true]][0])'
zaman[-1]()
assert js[-1] == 'Kopru("tus",[["Backspace", true, true]][0])', "basılı tutulan silme tuşu yinelenmeli"
basili.clear()
tus("backspace", False)
basili["lctrl"] = True
assert not tus("v"), "Ctrl+V oyuna kalmalı ki yapıştırma olayı gelsin"
basili.clear()
n = len(js)
eylem("gbt", "kapandi", {"sessiz": False})
tetik("onClientCharacter", KOKEL, "a")
assert len(js) == n, "yazı alanı yokken harf gitmemeli"
assert kayit["guiSetInputEnabled"][-1][0] is False

g.ac("onay", lu({"ad": "sat"}))
eylem("sat", "acildi", MASA)
eylem("sat", "evet")
eylem("sat", "kapandi", {"sessiz": True, "cevap": True})
assert olaylar[-1][1][:2] == ["sat", "evet"] and g.acikEkran() is None, "cevaptan sonra ayrıca kapandi gitmemeli"

komut["arayuz"]("arayuz", "atm")
n = len(olaylar)
eylem("atm", "acildi", MASA)
eylem("atm", "cek", {"tutar": 10000})
eylem("atm", "kapandi", {"sessiz": False})
assert all(o[0] == "onArayuzDeneme" for o in olaylar[n:]) and len(olaylar) == n + 3, "deneme ekranının olayı gerçek olay adıyla çıktı"
assert g.ac("oyun", lu({"ad": "mg", "tur": "yok"})) is False and g.ac("oyun", lu({"ad": "mg", "tur": "balik"})) is True
g.ac("hal")
eylem("hal", "al", {"mal": "Un"})
assert olaylar[-1][0] == "onArayuz", "gerçek ekran açılınca olaylar yine gerçek adıyla çıkmalı"

komut["arayuz"]("arayuz", "gosterge")
n = len(js)
for _ in range(20):
    zaman[-1]()
assert len(js) - n == 2, "gösterge değişmeyen veriyi yeniden yollamamalı"
assert '"hiz": 70' in js[n] and '"ad": "Idlewood"' in js[n + 1], js[n:]
tetik("onClientRender", KOKEL)
assert kayit["dxSetBlendMode"][-2][0] == "add"
veri["sinematik"], n = True, len(kayit["dxDrawImage"])
tetik("onClientRender", KOKEL)
assert len(kayit["dxDrawImage"]) == n and not g.haritaGorunur(), "giriş sinematiğinde arayüz gizlenmeli"
veri["sinematik"] = False
print("köprü tamam")
