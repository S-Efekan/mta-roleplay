"""vrp'nin istemci dosyalarını taklit MTA fonksiyonlarıyla yükler ve eXo pencerelerini resme çizer.
pip install lupa pillow fonttools && python tests/arayuz/pencere_onizle.py [senaryo.lua cikti.png [genislek yukseklik]]
Senaryo verilmezse yalnız yükleme denenir. Oyunun kendisini denemez: yazı ve kutular gerçeğe yakın, 3B sahne ve CEF yoktur."""
import json
import re
import sys
from functools import lru_cache
from pathlib import Path

import lupa.lua51 as L
from fontTools.ttLib import TTFont
from PIL import Image, ImageDraw, ImageFont

KOK = Path(__file__).resolve().parents[2] / "resources" / "[exo]" / "vrp"
EN, BOY = (int(sys.argv[3]), int(sys.argv[4])) if len(sys.argv) > 4 else (1600, 900)
lua = L.LuaRuntime(unpack_returned_tuples=True, encoding="utf-8")
g = lua.globals()
ekran = Image.new("RGBA", (EN, BOY), (96, 108, 112, 255))
hedef, zaman, hatalar, kayitlar = [ekran], [0], [], []


# ---- toJSON / fromJSON ve arayuz'e giden çağrıların kaydı (ekranlar.lua kullanır) ----
def py(v):
    if L.lua_type(v) == "table":
        k = list(v.keys())
        return [py(v[i]) for i in k] if k == list(range(1, len(k) + 1)) else {str(i): py(v[i]) for i in k}
    return None if L.lua_type(v) in ("userdata", "function") else v


def lu(v):
    if isinstance(v, dict):
        return lua.table_from({int(k) if k.isdigit() else k: lu(x) for k, x in v.items()})
    return lua.table_from([lu(x) for x in v]) if isinstance(v, list) else v


# ---- Yazı: MTA hücre yüksekliğini (usWinAscent + usWinDescent) boyut * 1.75 piksel yapar ----
@lru_cache(None)
def olcu(yol):
    t = TTFont(KOK / yol)
    return (t["OS/2"].usWinAscent + t["OS/2"].usWinDescent) / t["head"].unitsPerEm


@lru_cache(None)
def yazi(yol, boy):
    hucre = int(boy * 1.75)
    return ImageFont.truetype(str(KOK / yol), max(4, round(hucre / olcu(yol)))), hucre


def tip(f):
    return yazi(*(VERI[f].yazi if f in VERI else ("files/fonts/EkMukta.ttf", 9)))


class Oge:
    """Lua'ya giden doku, yazı tipi, çizim yüzeyi"""

    def __init__(self, **k):
        self.__dict__.update(k)


def renk(c):
    c = int(c if c is not None else 0xFFFFFFFF) & 0xFFFFFFFF
    return (c >> 16) & 255, (c >> 8) & 255, c & 255, c >> 24


def yapistir(parca, x, y):
    y0, x0 = max(0, -y), max(0, -x)
    h = hedef[0]
    w2, h2 = min(parca.width, h.width - x), min(parca.height, h.height - y)
    if w2 <= x0 or h2 <= y0:
        return
    h.alpha_composite(parca.crop((x0, y0, w2, h2)), (x + x0, y + y0))


def dikdortgen(x, y, w, h, c=None, *_):
    w, h = round(w), round(h)
    if w > 0 and h > 0 and renk(c)[3]:
        yapistir(Image.new("RGBA", (min(w, 4000), min(h, 4000)), renk(c)), round(x), round(y))
    return True


@lru_cache(None)
def dosya(yol):
    return Image.open(KOK / yol.lstrip(":")).convert("RGBA")


def doku(d):
    return VERI[d].resim if d in VERI else dosya(d.replace(":vrp/", ""))


def resim(x, y, w, h, d, aci=0, *k):
    parca(x, y, w, h, 0, 0, None, None, d, aci, *k)
    return True


def parca(x, y, w, h, u, v, us, vs, d, aci=0, cx=0, cy=0, c=None, *_):
    try:
        r = doku(d)
    except Exception as e:
        hatalar.append(f"resim: {e}")
        return
    if r is None or w < 1 or h < 1:
        return
    if us:
        r = r.crop((int(u), int(v), int(u + us), int(v + vs)))
    r = r.resize((max(1, round(w)), max(1, round(h))), Image.LANCZOS)
    b = renk(c)
    if b != (255, 255, 255, 255):
        k = r.split()
        r = Image.merge("RGBA", [k[i].point(lambda p, m=b[i]: p * m // 255) for i in range(4)])
    if aci:
        r = r.rotate(-aci)
    yapistir(r, round(x), round(y))
    return True


def satirlar(m, f, en, sar):
    sonuc = []
    for s in str(m).split("\n"):
        if not sar or f.getlength(s) <= en:
            sonuc.append(s)
            continue
        kalan = ""
        for k in s.split(" "):
            dene = (kalan + " " + k) if kalan else k
            if f.getlength(dene) > en and kalan:
                sonuc.append(kalan)
                kalan = k
            else:
                kalan = dene
        sonuc.append(kalan)
    return sonuc


def yaz(m, l, t, r=None, b=None, c=None, olcek=1, f="default", ax="left", ay="top", kirp=False, sar=False, *_):
    if m is None or renk(c)[3] == 0:
        return False
    r, b = l if r is None else r, t if b is None else b
    ft, hucre = tip(f)
    s = satirlar(re.sub(r"#[0-9a-fA-F]{6}", "", str(m)), ft, max(1, r - l), sar)
    top = len(s) * hucre
    y = t if ay == "top" else (t + b) / 2 - top / 2 if ay == "center" else b - top
    kat = Image.new("RGBA", hedef[0].size, (0, 0, 0, 0))
    d = ImageDraw.Draw(kat)
    for i, x in enumerate(s):
        w = ft.getlength(x)
        px = l if ax == "left" else (l + r) / 2 - w / 2 if ax == "center" else r - w
        d.text((round(px), round(y + i * hucre + hucre * 0.8)), x, font=ft, fill=renk(c), anchor="ls")
    if kirp:
        bos = Image.new("RGBA", hedef[0].size, (0, 0, 0, 0))
        k = (max(0, int(l)), max(0, int(t)), max(1, int(r)), max(1, int(b)))
        if k[2] > k[0] and k[3] > k[1]:
            bos.paste(kat.crop(k), k[:2])
        kat = bos
    hedef[0].alpha_composite(kat)
    return True


VERI = {}  # "@5" -> doku, yazı tipi ya da yüzey; Lua tarafı elemanı bu adla yollar


def yeni(**k):
    e = f"@{len(VERI)}"
    VERI[e] = Oge(**k)
    return e


def cizgi(x, y, x2, y2, c=None, w=1, *_):
    kat = Image.new("RGBA", hedef[0].size, (0, 0, 0, 0))
    ImageDraw.Draw(kat).line((x, y, x2, y2), fill=renk(c), width=max(1, round(w)))
    hedef[0].alpha_composite(kat)
    return True


def yuzey(d=None, sil=False):
    hedef[0] = VERI[d].resim if d in VERI else ekran
    if sil:
        hedef[0].paste((0, 0, 0, 0), (0, 0, *hedef[0].size))
    return True


def tetik(ad, *a):
    g.Tetik(ad, *a)


def yazi_ac(yol, boy=9, *_):
    return yeni(yazi=(yol.replace(":vrp/", ""), int(boy)))


g.PY = lua.table_from({
    "dxDrawRectangle": dikdortgen, "dxDrawImage": resim, "dxDrawImageSection": parca, "dxDrawText": yaz, "dxDrawLine": cizgi, "dxSetRenderTarget": yuzey,
    "dxCreateFont": yazi_ac, "dxCreateRenderTarget": lambda w, h, *_: yeni(resim=Image.new("RGBA", (max(1, int(w)), max(1, int(h))), (0, 0, 0, 0))),
    "dxCreateTexture": lambda d, *_: yeni(resim=dosya(d.replace(":vrp/", ""))  if (KOK / d.replace(":vrp/", "")).exists() else Image.new("RGBA", (8, 8))),
    "dxGetTextWidth": lambda m, o=1, f="default", *_: max(tip(f)[0].getlength(s) for s in str(m).split("\n")) * (o or 1),
    "dxGetFontHeight": lambda o=1, f="default": tip(f)[1] * (o or 1),
    "guiGetScreenSize": lambda: (EN, BOY), "getTickCount": lambda: zaman[0],
    "fileExists": lambda y: (KOK / str(y).replace(":vrp/", "")).exists(), "hata": lambda s: hatalar.append(s),
    "kayit": lambda ad, *a: kayitlar.append([ad, [py(x) for x in a]]),
    "json": lambda v, *_: json.dumps([py(v)], ensure_ascii=False), "jsonoku": lambda s, *_: lu(json.loads(s)[0]) if s else False,
    "boyut": lambda d: VERI[d].resim.size if d in VERI and hasattr(VERI[d], "resim") else (0, 0),
})
lua.execute((Path(__file__).with_name("taklit_mta.lua")).read_text(encoding="utf8"))

yukle = lua.eval("function(kod, ad) local f, h = loadstring(kod, '=' .. ad) if not f then PY.hata(h) return end local ok, h = xpcall(f, function(m) return m .. '\\n' .. debug.traceback('', 2):sub(1, 400) end) if not ok then PY.hata(ad .. ': ' .. h) end end")
sayi = 0
for satir in (KOK / "meta.xml").read_text(encoding="utf8").splitlines():
    m = re.match(r'\s*<script src="([^"]+)"[^>]*type="(client|shared)"', satir)
    if m and "<!--" not in satir.split("<script")[0]:
        sayi += 1
        yukle((KOK / m[1]).read_text(encoding="utf8", errors="replace").lstrip("﻿"), m[1])
yukle("Hazirla()", "Hazirla")
print(f"{sayi} istemci dosyası yüklendi, {len(hatalar)} hata")
for h in hatalar[:12]:
    print("  ", h.strip()[:700])
kac = len(hatalar)

if len(sys.argv) > 2:
    yukle(Path(sys.argv[1]).read_text(encoding="utf8"), sys.argv[1])
    for _ in range(0 if kayitlar else 80):  # pencerelerin açılış hareketi bitsin
        zaman[0] += 50
        g.ZamanIlerle(zaman[0])
        tetik("onClientPreRender", 50)
    ekran.paste((96, 108, 112, 255), (0, 0, EN, BOY))
    tetik("onClientRender")
    if kayitlar:
        Path(sys.argv[2]).write_text(json.dumps(kayitlar, ensure_ascii=False), encoding="utf8")
    else:
        ekran.convert("RGB").save(sys.argv[2])
    for h in list(dict.fromkeys(hatalar[kac:]))[:20]:
        print("  ", h.strip()[:900])
sys.exit(1 if hatalar else 0)
