"""Büyük haritayı (arayuz/istemci/sehirharita.lua) taklit dx fonksiyonlarıyla dener ve resme çizer.
pip install lupa pillow && python tests/arayuz/harita_testi.py [cikti.png]"""
import sys
from pathlib import Path

import lupa.lua51 as L
from PIL import Image, ImageDraw, ImageFont

KOK = Path(__file__).resolve().parents[2] / "resources" / "[exo]"
A, EN, BOY = KOK / "arayuz", 1920, 1080
lua = L.LuaRuntime(unpack_returned_tuples=True, encoding="utf-8")
g = lua.globals()
olay, doku, sayac, fare, zaman = {}, {}, {"cizim": 0, "yukle": 0}, [0.5, 0.5], [0]
giden, zamanlayici = [], []
ekran = Image.new("RGBA", (EN, BOY))


def renk(c):
    c = int(c) & 0xFFFFFFFF
    return (c >> 16 & 255, c >> 8 & 255, c & 255, c >> 24)


def yol(p):
    return KOK / p[1:] if p.startswith(":") else A / p


def doku_ac(p, *a):
    sayac["yukle"] += 1
    doku[len(doku)] = Image.open(yol(p)).convert("RGBA")
    return lua.table_from({"n": len(doku) - 1})


def resim(x, y, w, h, t, aci=0, *a):
    sayac["cizim"] += 1
    im = doku[t["n"]]
    w, h = max(1, round(w)), max(1, round(h))
    if w > 400:  # yalnız görünen parça büyütülür
        k = im.width / w
        x0, y0 = max(0, -x), max(0, -y)
        x1, y1 = min(w, EN - x), min(h, BOY - y)
        if x1 <= x0 or y1 <= y0:
            return
        im = im.resize((max(1, round(x1 - x0)), max(1, round(y1 - y0))), Image.BILINEAR, (x0 * k, y0 * k, x1 * k, y1 * k))
        ekran.alpha_composite(im, (round(x + x0), round(y + y0)))
        return
    im = im.resize((w, h))
    if a and len(a) > 2 and a[2] not in (-1, None):
        r = renk(a[2])
        im = Image.merge("RGBA", [k.point(lambda v, m=m: v * m // 255) for k, m in zip(im.split(), r)])
    if aci:
        im = im.rotate(-aci)
    ust = Image.new("RGBA", ekran.size)
    ust.paste(im, (round(x), round(y)))
    ekran.alpha_composite(ust)


def kutu(x, y, w, h, c, *a):
    sayac["cizim"] += 1
    ust = Image.new("RGBA", ekran.size)
    ImageDraw.Draw(ust).rectangle((x, y, x + w, y + h), fill=renk(c))
    ekran.alpha_composite(ust)


def yazi_tipi(p, boy, *a):
    doku[len(doku)] = ImageFont.truetype(str(yol(p)), round(boy * 4 / 3))
    return lua.table_from({"n": len(doku) - 1})


def tip(t):
    return doku[t["n"]]


def yazi(m, x, y, x2, y2, c, olcek, t, *a):
    sayac["cizim"] += 1
    ImageDraw.Draw(ekran).text((x, y), m, font=tip(t), fill=renk(c), anchor="mm")


def cizgi(x, y, a, b, c, w, *k):
    sayac["cizim"] += 1
    ImageDraw.Draw(ekran).line((x, y, a, b), fill=renk(c), width=max(1, round(w)))


g.guiGetScreenSize = lambda: (EN, BOY)
g.tocolor = lambda r, gr, b, a=255: int(a) << 24 | int(r) << 16 | int(gr) << 8 | int(b)
g.dxCreateTexture, g.dxCreateFont, g.dxDrawImage, g.dxDrawRectangle = doku_ac, yazi_tipi, resim, kutu
g.dxDrawText, g.dxDrawLine = yazi, cizgi
g.dxDrawCircle = lambda *a: sayac.__setitem__("cizim", sayac["cizim"] + 1)
g.dxGetTextWidth = lambda m, o, t: tip(t).getlength(m)
g.getCursorPosition = lambda: (fare[0], fare[1], 0, 0, 0)
g.getTickCount = lambda: zaman[0]
g.fileExists = lambda p: yol(p).exists()
g.addEventHandler = lambda ad, k, f, *a: olay.setdefault(ad, []).append(f)
g.triggerEvent = lambda ad, k, ekran, eylem, veri: giden.append((eylem, dict(veri.items())))
g.setTimer = lambda f, ms, n, *a: zamanlayici.append((f, a, n)) or True
g.getElementInterior = lambda e: 0
g.getElementPosition = lambda e: (1481.0, -1750.0, 13.0)
g.getDistanceBetweenPoints2D = lambda a, b, c, d: ((a - c) ** 2 + (b - d) ** 2) ** .5
g.isElement = lambda e: False
g.haritaGorunur = lambda: False
g.destroyElement = lambda e: True
dosya = {}
g.fileOpen = lambda p, *a: dosya.setdefault(p, lua.table_from({"y": p}))
g.fileGetSize = lambda d: 0
g.fileRead = lambda d, n: yol(d["y"]).read_text()
g.fileClose = lambda d: True
g.localPlayer, g.root, g.resourceRoot = lua.table(), lua.table(), lua.table()
for d in ("harita", "sehirharita"):
    lua.execute((A / f"istemci/{d}.lua").read_text(encoding="utf-8"))


def kare():
    sayac["cizim"] = 0
    zaman[0] += 16
    for f in olay["onClientRender"]:
        f()


def tablo(v):
    if isinstance(v, dict):
        return lua.table_from({k: tablo(x) for k, x in v.items()})
    return lua.table_from([tablo(x) for x in v]) if isinstance(v, list) else v


B = "http://mta/vrp/files/images/Radar/Blips/"
yerler = {"Balıkçı": ("Fishing.png", "#ffffff", [[393, -1902, "Santa Maria Beach"], [-2057, -2464, "Angel Pine"]]), "Pizzacı": ("Pizza.png", "#aa9664", [[2109, -1790, "Idlewood"]]), "Giyim": ("Skinshop.png", "#ffffff", [[1102, -1440, "Market"]])}
veri = {"ben": {"x": 1481, "y": -1750, "yon": 40}, "hedef": False, "alanlar": [[1600, -1600, 200, 150, "#3a8eff", False]], "gruplar": [{"ad": "Dükkânlar", "satirlar": [{"id": a, "ad": a, "resim": B + r, "renk": c, "gizli": False, "yerler": y} for a, (r, c, y) in yerler.items()]}]}

# Liste açık harita
g.sehirAc(tablo(veri))
fare[:] = [0.9, 0.5]
kare()
ilk = sayac["yukle"]
for _ in range(60):
    kare()
assert sayac["yukle"] == ilk, "durağan harita yeniden doku yüklememeli"
g.sehirEylem(tablo({"kat": 3}))
yuk = []
for _ in range(40):
    once = sayac["yukle"]
    kare()
    yuk.append(sayac["yukle"] - once)
assert max(yuk) <= 2, f"bir karede çok doku yükleniyor: {yuk}"
# Sürükleme: harita kayar, tıklama sayılmaz
g.sehirEylem(tablo({"bas": True}))
fare[:] = [0.8, 0.5]
kare()
for f in olay["onClientClick"]:
    f("left", "up")
assert not giden, giden
# Tıklanan yere yol tarifi
g.haritaYol(393, -1902)
g.sehirEylem(tablo({"x": 900, "y": -1750, "sec": "Balıkçı"}))
g.sehirEylem(tablo({"bas": True}))
for f in olay["onClientClick"]:
    f("left", "up")
assert giden and giden[-1][0] == "yol", giden
g.sehirGuncelle(tablo({"hedef": {"x": 393, "y": -1902}}))
kare()
print("çizim çağrısı:", sayac["cizim"], "yüklenen doku:", sayac["yukle"])
if len(sys.argv) > 1:
    ekran.convert("RGB").save(sys.argv[1])
g.sehirKapat()
# Yer seçme
veri["secim"] = "Haritada bir yere tıkla"
once = sayac["yukle"]
g.sehirAc(tablo(veri))
fare[:] = [0.5, 0.5]
kare()
g.sehirEylem(tablo({"bas": True}))
for f in olay["onClientClick"]:
    f("left", "up")
assert giden[-1][0] == "sec" and 1200 < giden[-1][1]["x"] < 1490, giden[-1]
assert sayac["yukle"] - once <= 1, "ikinci açılış önbellekten gelmeli"
if len(sys.argv) > 1:
    kare()
    ekran.convert("RGB").save(sys.argv[1].replace(".png", "-secim.png"))
print("harita tamam")
