"""Oyunun yol verisinden (sa_nodes.json) ve radar resminden modern, koyu bir harita üretir: 500 m'lik döşemeler ve genel harita.
pip install numpy scipy pycairo pillow && python tools/harita_uret.py [önizleme: x y yarıçap]
Yollar vektör çizilir; kıyı, yeşil alan, bina ve tren hattı radar resminden yumuşatılarak alınır."""
import json
import math
import sys
from multiprocessing import Pool
from pathlib import Path

import cairo
import numpy as np
from PIL import Image
from scipy import ndimage as nd

KOK = Path(__file__).resolve().parents[1] / "resources" / "[exo]"
V = KOK / "vrp" / "files"
CIKTI = KOK / "arayuz" / "harita"
RENK = dict(su=(24, 46, 60), kara=(38, 43, 48), yesil=(38, 58, 48), bina=(54, 61, 68), sokak=(104, 115, 125), cadde=(150, 161, 170), otoyol=(214, 160, 62),
            kenar=(24, 28, 32), ray=(120, 96, 88), toprak=(92, 88, 78))
PM = 2.0  # metre başına piksel
METRE, PAY = 500, 6  # döşeme kenarı ve her yana taşma (metre)

r = np.asarray(Image.open(V / "images/Radar/Radar_GTA/Radar.jpg").convert("RGB")).astype(int)
R, G, B = r[..., 0], r[..., 1], r[..., 2]
isik = r.sum(2)
siyah = isik < 150
ray = (R > 60) & (G < 45) & (B < 45)
su = (B > R + 30) & (B > G + 12)
su = np.pad(su, 8, mode="edge")
su = nd.binary_closing(nd.binary_opening(su, iterations=1), iterations=2)
su[:4] = su[-4:] = True
su[:, :4] = su[:, -4:] = True
su = nd.binary_closing(su, iterations=2)[8:-8, 8:-8]
su[:3], su[-3:], su[:, :3], su[:, -3:] = su[3], su[-4], su[:, 3:4], su[:, -4:-3]
yesil = (G > B + 22) & (G > R - 12) & ~siyah
yesil = nd.binary_closing(yesil, iterations=1)
bina = (isik > 700)
bina = nd.binary_opening(bina, structure=np.ones((2, 2)))
genis = nd.maximum_filter(nd.distance_transform_edt(nd.binary_closing(siyah | ray, iterations=1)), size=3)


def yumusak(m, s):
    return nd.gaussian_filter(m.astype(np.float32), s)


KATMAN = [("yesil", yumusak(yesil & ~su, 1.1)), ("bina", yumusak(bina & ~su, .55)), ("su", yumusak(su, 1.0))]

dugum = {q["id"]: (q["x"], q["y"], q["z"]) for q in json.load(open(V / "paths/sa_nodes.json")) if -2 < q["z"] < 500}
ham = {q["id"]: [k for k, _ in q["edges"] if k in dugum] for q in json.load(open(V / "paths/sa_nodes.json")) if q["id"] in dugum}


def piksel(x, y):
    return min(1535, max(0, int((3000 - y) * 1536 / 6000))), min(1535, max(0, int((x + 3000) * 1536 / 6000)))


# Yolu kavşaktan kavşağa parçalara ayır; genişlik parça boyunca ortanca olsun ki çizgi titremesin
komsu = {}
for a, l in ham.items():
    for b in l:
        komsu.setdefault(a, set()).add(b)
        komsu.setdefault(b, set()).add(a)
gorulen, parcalar = set(), []
for a in komsu:
    if len(komsu[a]) == 2:
        continue
    for b in komsu[a]:
        if (a, b) in gorulen:
            continue
        zincir = [a, b]
        gorulen |= {(a, b), (b, a)}
        while len(komsu[zincir[-1]]) == 2:
            s = next((k for k in komsu[zincir[-1]] if k != zincir[-2]), None)
            if s is None or (zincir[-1], s) in gorulen:
                break
            gorulen |= {(zincir[-1], s), (s, zincir[-1])}
            zincir.append(s)
        parcalar.append(zincir)
# Kavşakta en düz devam eden parçaları aynı yol say; sınıf yolun tamamına verilsin, kavşaktan kavşağa renk değişmesin
def dogrultu(z, bas):
    a, b = (z[0], z[1]) if bas else (z[-1], z[-2])
    (x0, y0, _), (x1, y1, _) = dugum[a], dugum[b]
    return math.atan2(y1 - y0, x1 - x0)


def boyu(n):
    return sum(math.dist(p[:2], q[:2]) for p, q in zip(n, n[1:]))


uclar = {}
for i, z in enumerate(parcalar):
    uclar.setdefault(z[0], []).append((i, dogrultu(z, True)))
    uclar.setdefault(z[-1], []).append((i, dogrultu(z, False)))
kok = list(range(len(parcalar)))


def bul(i):
    while kok[i] != i:
        kok[i] = kok[kok[i]]
        i = kok[i]
    return i


for l in uclar.values():
    aday = sorted((abs(math.pi - abs((a - b + math.pi) % (2 * math.pi) - math.pi)), i, k) for n, (i, a) in enumerate(l) for k, b in l[n + 1:])
    dolu = set()
    for sapma, i, k in aday:
        if sapma < .6 and i not in dolu and k not in dolu:
            dolu |= {i, k}
            kok[bul(i)] = bul(k)
yol_grubu = {}
for i, z in enumerate(parcalar):
    yol_grubu.setdefault(bul(i), []).append(z)

# Otoyol: yanında ona paralel ikinci şerit giden uzun yol
kutu = {}
for a, l in komsu.items():
    x, y, h = dugum[a]
    for b in l:
        d = math.atan2(dugum[b][1] - y, dugum[b][0] - x) % math.pi
        kutu.setdefault((int(x // 30), int(y // 30)), []).append((x, y, h, d, a))


def cift(a, b):
    (x, y, h), (x1, y1, _) = dugum[a], dugum[b]
    d = math.atan2(y1 - y, x1 - x)
    for i in (-1, 0, 1):
        for j in (-1, 0, 1):
            for qx, qy, qh, qd, q in kutu.get((int(x // 30) + i, int(y // 30) + j), ()):
                yan = abs(-(qx - x) * math.sin(d) + (qy - y) * math.cos(d))
                boyuna = abs((qx - x) * math.cos(d) + (qy - y) * math.sin(d))
                if q not in (a, b) and 9 < yan < 28 and boyuna < 20 and abs(qh - h) < 6 and abs((qd - d + math.pi / 2) % math.pi - math.pi / 2) < .25:
                    return True
    return False


yollar = []
for grup in yol_grubu.values():
    n = [k for z in grup for k in z]
    uzun = sum(boyu([dugum[k] for k in z]) for z in grup)
    w = float(np.median([genis[piksel(*dugum[k][:2])] for k in n])) * 2 * 6000 / 1536
    oran = np.mean([cift(a, b) for z in grup for a, b in zip(z, z[1:])])
    tur = "otoyol" if uzun > 500 and oran > .55 and w > 22 else "cadde" if w > 21 and uzun > 120 else "sokak"
    for z in grup:
        q = [dugum[k] for k in z]
        if boyu(q) < 14 and (len(komsu[z[-1]]) == 1 or len(komsu[z[0]]) == 1):
            continue  # park yeri girişleri
        if np.mean([su[piksel(x, y)] and h < 1.5 for x, y, h in q]) > .5:
            continue  # tekne rotası
        yollar.append((tur, sum(e[2] for e in q) / len(q), q))
CIZGI = dict(otoyol=11, cadde=11, sokak=7)
SIRA = dict(sokak=0, cadde=1, otoyol=2)
yollar.sort(key=lambda y: SIRA[y[0]])


def ciz(x0, y1, metre, pm, bina_ciz=True):
    """Sol üst köşesi (x0, y1) olan kare."""
    n = round(metre * pm)
    k = 1536 / 6000
    satir = ((3000 - y1) + (np.arange(n) + .5) / pm) * k - .5
    sutun = ((x0 + 3000) + (np.arange(n) + .5) / pm) * k - .5
    im = np.empty((n, n, 3), np.float32)
    im[:] = RENK["kara"]
    for ad, m in KATMAN:
        if ad == "bina" and not bina_ciz:
            continue
        v = nd.map_coordinates(m, np.meshgrid(satir, sutun, indexing="ij"), order=1 if pm < .5 else 3, mode="nearest", cval=0)
        keskin = pm / k * 1.1
        a = np.clip((v - (.5 if ad != "bina" else .45)) * keskin + .5, 0, 1)[..., None]
        im = im * (1 - a) + np.array(RENK[ad], np.float32) * a
    buf = np.zeros((n, n, 4), np.uint8)
    buf[..., :3] = im[..., ::-1].round()
    buf[..., 3] = 255
    yuz = cairo.ImageSurface.create_for_data(buf, cairo.FORMAT_RGB24, n, n)
    c = cairo.Context(yuz)
    c.scale(pm, -pm)
    c.translate(-x0, -y1)
    c.set_line_cap(cairo.LINE_CAP_ROUND)
    c.set_line_join(cairo.LINE_JOIN_ROUND)
    goster = [y for y in yollar if any(x0 - 60 < q[0] < x0 + metre + 60 and y1 - metre - 60 < q[1] < y1 + 60 for q in y[2])]

    def yol(n):
        c.move_to(*n[0][:2])
        for q in n[1:]:
            c.line_to(*q[:2])
    # Alçaktakiler önce: köprü üstten geçer, kenar çizgisi alttakini keser
    for kat in (lambda z: z < 0, lambda z: z >= 0):
        for kenar in (True, False):
            for tur, z, n_ in goster:
                if not kat(z):
                    continue
                w = CIZGI[tur] * (1 if pm > .5 else 1.25)
                c.set_source_rgb(*[q / 255 for q in RENK["kenar" if kenar else tur]])
                c.set_line_width(w + 3.2 if kenar else w)
                yol(n_)
                c.stroke()
    yuz.flush()
    return Image.fromarray(buf[..., 2::-1].copy(), "RGB")


def seyrelt(n, pay=1.2):
    """Douglas-Peucker: düz yolda ara noktalar atılır."""
    if len(n) < 3:
        return n
    (ax, ay), (bx, by) = n[0][:2], n[-1][:2]
    L = math.hypot(bx - ax, by - ay) or 1e-6
    d = [abs((bx - ax) * (ay - q[1]) - (ax - q[0]) * (by - ay)) / L if L > 1e-3 else math.dist(q[:2], n[0][:2]) for q in n[1:-1]]
    i = int(np.argmax(d))
    return seyrelt(n[:i + 2], pay)[:-1] + seyrelt(n[i + 1:], pay) if d[i] > pay else [n[0], n[-1]]


def yollari_yaz():
    """Oyundaki yol tarifi için: satır başına bir yol parçası, 'uç uç x y x y ...'. Uçlar kavşak numarası."""
    kavsak, satir = {}, []
    for _, _, q in yollar:
        u = [kavsak.setdefault((round(k[0], 1), round(k[1], 1)), len(kavsak) + 1) for k in (q[0], q[-1])]
        satir.append(" ".join(map(str, u + [round(v) for k in seyrelt(q) for v in k[:2]])))
    (CIKTI / "yollar.txt").write_text("\n".join(satir) + "\n")
    print("yol parçası:", len(satir), "kavşak:", len(kavsak))


def kaydet(im, yol):
    im.quantize(64, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE).save(yol, optimize=True)


def doseme(ij):
    i, j = ij
    im = ciz(-3000 + j * METRE - PAY, 3000 - i * METRE + PAY, METRE + 2 * PAY, PM)
    if np.asarray(im).std(axis=(0, 1)).max() < .6:
        return 1  # yalnız deniz: Lua düz renk çizer
    kaydet(im, CIKTI / f"{i}_{j}.png")
    return 0


if __name__ == "__main__":
    if len(sys.argv) == 4:
        x, y, m = map(float, sys.argv[1:])
        ciz(x - m, y + m, 2 * m, PM).save("/tmp/harita.png")
        print({t: sum(1 for y in yollar if y[0] == t) for t in CIZGI})
        raise SystemExit
    CIKTI.mkdir(exist_ok=True)
    for f in CIKTI.glob("*.png"):
        f.unlink()
    with Pool() as havuz:
        bos = sum(havuz.map(doseme, [(i, j) for i in range(12) for j in range(12)]))
    kaydet(ciz(-3000, 3000, 6000, 2048 / 6000, False), CIKTI / "genel.png")
    yollari_yaz()
    print("deniz döşemesi atlandı:", bos, "toplam KB:", sum(f.stat().st_size for f in CIKTI.glob("*.png")) // 1024)
