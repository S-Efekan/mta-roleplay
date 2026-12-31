"""Arsadaki evin yapı parçalarını üretir: vrp/files/models/yapi/*.dff, *.col ve yapi.txd.
Biçim: GTA SA (RenderWare 3.6, COL3, DXT1). Dokular burada hesaplanır, dış dosya kullanılmaz.
Ölçü: hücre 4 x 4 m, duvar 3 m, kat arası 3,2 m. Her parçanın sıfırı, katın zemin yüzeyi.
Kullanım: python3 tools/yapi_uret.py   (numpy ister)"""
import math, os, struct
import numpy as np

HEDEF = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "resources", "[exo]", "vrp", "files", "models", "yapi")
SURUM = 0x1803FFFF


def parca(tur, veri):
    return struct.pack("<III", tur, len(veri), SURUM) + veri


def metin(s):
    b = s.encode() + b"\0"
    return parca(2, b + b"\0" * (-len(b) % 4))


# ---- Geometri ----
class Model:
    def __init__(self):
        self.nokta, self.uv, self.renk, self.ucgen, self.dokular = [], [], [], [], []
        self.kutular, self.carpisma = [], []

    def yuz(self, p, doku, olcek=2.0, uv=None):
        """Dışarıdan bakınca saat yönünün tersine sıralı 3 ya da 4 nokta."""
        p = [np.array(q, float) for q in p]
        n = np.cross(p[1] - p[0], p[2] - p[0])
        n /= np.linalg.norm(n)
        if doku not in self.dokular:
            self.dokular.append(doku)
        if uv is None:
            if abs(n[2]) > 0.9:
                uv = [(q[0] / olcek, -q[1] / olcek) for q in p]
            else:
                yatay = np.array([-n[1], n[0], 0.0])
                yatay /= np.linalg.norm(yatay)
                dik = np.cross(n, yatay)
                uv = [(q @ yatay / olcek, -(q @ dik) / olcek) for q in p]
        isik = 0.62 + 0.33 * max(n[2], 0) - 0.2 * max(-n[2], 0) + 0.1 * abs(n[0])
        ilk = len(self.nokta)
        for q, t in zip(p, uv):
            self.nokta.append(tuple(q)); self.uv.append(t); self.renk.append(int(255 * isik))
        for i in range(1, len(p) - 1):
            self.ucgen.append((ilk, ilk + i, ilk + i + 1, self.dokular.index(doku)))

    def kutu(self, a, b, dis, ic=None, ust=None, carpisma=True, olcek=2.0):
        """a-b köşeli kutu. dis: -y ve yan yüzler, ic: +y yüzü."""
        (x0, y0, z0), (x1, y1, z1) = a, b
        ic, ust = ic or dis, ust or dis
        self.yuz([(x0, y0, z0), (x1, y0, z0), (x1, y0, z1), (x0, y0, z1)], dis, olcek)
        self.yuz([(x1, y1, z0), (x0, y1, z0), (x0, y1, z1), (x1, y1, z1)], ic, olcek)
        self.yuz([(x1, y0, z0), (x1, y1, z0), (x1, y1, z1), (x1, y0, z1)], dis, olcek)
        self.yuz([(x0, y1, z0), (x0, y0, z0), (x0, y0, z1), (x0, y1, z1)], dis, olcek)
        self.yuz([(x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)], ust, olcek)
        self.yuz([(x0, y1, z0), (x1, y1, z0), (x1, y0, z0), (x0, y0, z0)], ic, olcek)
        if carpisma:
            self.kutular.append((a, b))

    def prizma(self, taban, y0, y1, dokular, carpisma=True):
        """x-z düzleminde (y0'dan bakınca saat yönünün tersine) çokgeni y boyunca uzatır. dokular: (yüz, kenar)"""
        n, ilk = len(taban), len(self.nokta)
        on = [(x, y0, z) for x, z in taban]
        arka = [(x, y1, z) for x, z in reversed(taban)]
        self.yuz(on, dokular[0]); self.yuz(arka, dokular[0])
        for i in range(n):
            (xa, za), (xb, zb) = taban[i], taban[(i + 1) % n]
            self.yuz([(xb, y0, zb), (xa, y0, za), (xa, y1, za), (xb, y1, zb)], dokular[1])
        if carpisma:
            self.carpisma += [tuple(self.nokta[k] for k in u[:3]) for u in self.ucgen if u[0] >= ilk]

    # ---- DFF ----
    def dff(self, ad):
        n = len(self.nokta)
        v = np.array(self.nokta)
        orta = (v.min(0) + v.max(0)) / 2
        yaricap = float(np.linalg.norm(v - orta, axis=1).max())
        bayrak = 0x02 | 0x04 | 0x08 | 0x40 | (1 << 16)		# konum, doku, ön ışık, malzeme rengi
        g = struct.pack("<IIII", bayrak, len(self.ucgen), n, 1)
        g += b"".join(struct.pack("<4B", r, r, r, 255) for r in self.renk)
        g += b"".join(struct.pack("<2f", *t) for t in self.uv)
        g += b"".join(struct.pack("<4H", b, a, m, c) for a, b, c, m in self.ucgen)
        g += struct.pack("<4f", *orta, yaricap) + struct.pack("<II", 1, 0)
        g += b"".join(struct.pack("<3f", *q) for q in self.nokta)
        malzeme = parca(1, struct.pack("<I", len(self.dokular)) + struct.pack("<i", -1) * len(self.dokular))
        for d in self.dokular:
            doku = parca(6, parca(1, struct.pack("<BBH", 6, 0x11, 1)) + metin(d) + metin("") + parca(3, b""))
            malzeme += parca(7, parca(1, struct.pack("<I4BII3f", 0, 255, 255, 255, 255, 0, 1, 1, 0, 1)) + doku + parca(3, b""))
        gruplar = [[k for u in self.ucgen if u[3] == i for k in u[:3]] for i in range(len(self.dokular))]
        ag = struct.pack("<III", 0, len(gruplar), sum(map(len, gruplar)))
        for i, grup in enumerate(gruplar):
            ag += struct.pack("<II", len(grup), i) + struct.pack("<%dI" % len(grup), *grup)
        gece = struct.pack("<I", 1) + b"".join(struct.pack("<4B", int(r * .34), int(r * .35), int(r * .42), 255) for r in self.renk)
        geometri = parca(0x0F, parca(1, g) + parca(8, malzeme) + parca(3, parca(0x50E, ag) + parca(0x253F2F9, gece)))
        cerceve = parca(1, struct.pack("<I", 1) + struct.pack("<9f3fiI", 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, -1, 0)) + parca(3, parca(0x253F2FE, ad.encode()))
        atomik = parca(0x14, parca(1, struct.pack("<4I", 0, 0, 5, 0)) + parca(3, b""))
        return parca(0x10, parca(1, struct.pack("<III", 1, 0, 0)) + parca(0x0E, cerceve) + parca(0x1A, parca(1, struct.pack("<I", 1)) + geometri) + atomik + parca(3, b""))

    # ---- COL3 ----
    def col(self, ad, yuzey):
        kose = np.array([k for kutu in self.kutular for k in kutu] + [k for u in self.carpisma for k in u])
        kucuk, buyuk = kose.min(0), kose.max(0)
        orta = (kucuk + buyuk) / 2
        govde = struct.pack("<10f", *kucuk, *buyuk, *orta, float(np.linalg.norm(buyuk - orta)))
        baslik = 116		# konumlar dosyanın 4. baytından sayılır
        kutular = b"".join(struct.pack("<6f4B", *a, *b, yuzey, 0, 0, 0x7C) for a, b in self.kutular)
        noktalar = list(dict.fromkeys(k for u in self.carpisma for k in u))
        sira = {k: i for i, k in enumerate(noktalar)}
        nv = b"".join(struct.pack("<3h", *(round(c * 128) for c in k)) for k in noktalar)
        nv += b"\0" * (-len(nv) % 4)
        yz = b"".join(struct.pack("<3H2B", *(sira[k] for k in u), yuzey, 0x7C) for u in self.carpisma)
        o_kutu = baslik
        o_nokta = o_kutu + len(kutular)
        o_yuz = o_nokta + len(nv)
        son = o_yuz + len(yz)
        govde += struct.pack("<HHHBBI6I3I", 0, len(self.kutular), len(self.carpisma), 0, 0, 2, 0, o_kutu if self.kutular else 0, 0,
                             o_nokta if yz else 0, o_yuz if yz else 0, 0, 0, son, son)
        govde += kutular + nv + yz
        return b"COL3" + struct.pack("<I22sH", len(govde) + 24, ad.encode(), 0) + govde


# ---- Doku ----
rng = np.random.default_rng(7)
B = 256


def gurultu(hucre):
    """Kenarları birleşen yumuşak gürültü, -1..1"""
    k = rng.uniform(-1, 1, (hucre, hucre))
    t = np.arange(B) * hucre / B
    i = t.astype(int); f = t - i; f = f * f * (3 - 2 * f); j = (i + 1) % hucre
    ust = k[np.ix_(i, i)] * (1 - f) + k[np.ix_(i, j)] * f
    alt = k[np.ix_(j, i)] * (1 - f) + k[np.ix_(j, j)] * f
    return ust * (1 - f[:, None]) + alt * f[:, None]


def boya(renk, *katlar):
    r = np.ones((B, B, 3)) * np.array(renk, float)
    for k in katlar:
        r *= (1 + k)[:, :, None]
    return np.clip(r, 0, 255)


def tahta(renk, adet, dikey=False):
    en = B // adet
    y = np.arange(B)
    damar = np.repeat(gurultu(64)[:, :1], B, 1) * .05 + gurultu(8) * .04
    ton = rng.uniform(-.1, .1, adet)[y // en][:, None] * np.ones((1, B))
    bosluk = np.where((y % en) < 2, -.55, np.where((y % en) == 2, .12, 0))[:, None] * np.ones((1, B))
    r = boya(renk, damar, ton, bosluk)
    return r.transpose(1, 0, 2) if dikey else r


def tugla():
    y, x = np.mgrid[0:B, 0:B]
    sira = y // 16
    kay = (x + (sira % 2) * 16) % B
    ton = rng.uniform(-.16, .16, (16, 8))[sira, kay // 32]
    harc = ((y % 16) < 2) | ((kay % 32) < 2)
    r = boya((150, 78, 60), ton, gurultu(64) * .08)
    r[harc] = boya((176, 168, 156), gurultu(64) * .08)[harc]
    return r


def kiremit():
    y, x = np.mgrid[0:B, 0:B]
    ton = rng.uniform(-.12, .12, (8, 8))[y // 32, x // 32]
    kavis = np.sin((x % 32) / 32 * math.pi) * .35 - .2
    golge = np.where((y % 32) > 27, -.45, 0)
    return boya((158, 74, 48), ton, kavis, golge, gurultu(64) * .06)


def kapi():
    r = tahta((104, 66, 40), 8, True)
    for y0, y1 in ((20, 112), (136, 236)):
        for x0, x1 in ((26, 116), (140, 230)):
            r[y0:y1, x0:x1] *= .86
            r[y0:y0 + 4, x0:x1] *= .6; r[y0:y1, x0:x0 + 4] *= .6
            r[y1 - 4:y1, x0:x1] *= 1.25; r[y0:y1, x1 - 4:x1] *= 1.25
    return np.clip(r, 0, 255)


DOKULAR = {
    "yapi_tahta": lambda: tahta((148, 116, 82), 8),
    "yapi_tugla": tugla,
    "yapi_siva": lambda: boya((206, 198, 182), gurultu(8) * .04, gurultu(128) * .04),
    "yapi_beton": lambda: boya((150, 148, 143), gurultu(4) * .07, gurultu(32) * .05, gurultu(128) * .06),
    "yapi_parke": lambda: tahta((134, 92, 56), 8),
    "yapi_kiremit": kiremit,
    "yapi_kapi": kapi,
    "yapi_cerceve": lambda: boya((226, 222, 212), gurultu(64) * .03),
    "yapi_cam": lambda: boya((112, 140, 152), gurultu(4) * .15),
}


def dxt1(r):
    h, w, _ = r.shape
    b = r.reshape(h // 4, 4, w // 4, 4, 3).transpose(0, 2, 1, 3, 4).reshape(-1, 16, 3)
    olcek = np.array([31, 63, 31])
    def kod(c):
        q = np.round(c / 255 * olcek).astype(np.uint32)
        return (q[:, 0] << 11) | (q[:, 1] << 5) | q[:, 2], q / olcek * 255
    parlak = b @ np.array([.3, .59, .11])
    s = np.arange(len(b))
    k0, c0 = kod(b[s, parlak.argmax(1)])
    k1, c1 = kod(b[s, parlak.argmin(1)])
    ters = k0 < k1		# dört renkli kip için ilk renk büyük olmalı
    k0, k1 = np.where(ters, k1, k0), np.where(ters, k0, k1)
    c0, c1 = np.where(ters[:, None], c1, c0), np.where(ters[:, None], c0, c1)
    palet = np.stack([c0, c1, (2 * c0 + c1) / 3, (c0 + 2 * c1) / 3], 1)
    sec = ((b[:, :, None] - palet[:, None]) ** 2).sum(-1).argmin(-1).astype(np.uint32)
    sec[k0 == k1] = 0
    bit = (sec << (np.arange(16, dtype=np.uint32) * 2)).sum(1).astype(np.uint32)
    return np.rec.fromarrays([k0.astype("<u2"), k1.astype("<u2"), bit.astype("<u4")]).tobytes()


def txd(resimler):
    govde = b""
    for ad, r in resimler.items():
        seviyeler = []
        while r.shape[0] >= 4:
            seviyeler.append(dxt1(r))
            r = r.reshape(r.shape[0] // 2, 2, r.shape[1] // 2, 2, 3).mean((1, 3))
        v = struct.pack("<IBBH32s32s", 9, 6, 0x11, 0, ad.encode(), b"")
        v += struct.pack("<I4sHHBBBB", 0x8200, b"DXT1", B, B, 16, len(seviyeler), 4, 8)
        v += b"".join(struct.pack("<I", len(s)) + s for s in seviyeler)
        govde += parca(0x15, parca(1, v) + parca(3, b""))
    return parca(0x16, parca(1, struct.pack("<HH", len(resimler), 2)) + govde + parca(3, b""))


# ---- Parçalar ----
K, Y, KAT = .1, 3.0, 3.2		# duvarın yarı kalınlığı, duvar yüksekliği, kat arası


def cerceve(m, x0, x1, z0, z1, alt=True):
    e, d = .08, K + .03
    m.kutu((x0, -d, z0), (x0 + e, d, z1), "yapi_cerceve", carpisma=False)
    m.kutu((x1 - e, -d, z0), (x1, d, z1), "yapi_cerceve", carpisma=False)
    m.kutu((x0, -d, z1 - e), (x1, d, z1), "yapi_cerceve", carpisma=False)
    if alt:
        m.kutu((x0, -d - .04, z0), (x1, d + .04, z0 + e), "yapi_cerceve", carpisma=False)


def duvar(dis):
    m = Model(); m.kutu((-2, -K, 0), (2, K, Y), dis, "yapi_siva"); return m


def pencereli(dis):
    m = Model()
    for a, b in (((-2, 0), (-.8, Y)), ((.8, 0), (2, Y)), ((-.8, 0), (.8, .95)), ((-.8, 2.25), (.8, Y))):
        m.kutu((a[0], -K, a[1]), (b[0], K, b[1]), dis, "yapi_siva", carpisma=False)
    cerceve(m, -.8, .8, .95, 2.25)
    m.kutu((-.03, -.04, 1.0), (.03, .04, 2.2), "yapi_cerceve", carpisma=False)
    m.kutu((-.75, -.01, 1.0), (.75, .01, 2.2), "yapi_cam", carpisma=False)
    m.kutular.append(((-2, -K, 0), (2, K, Y)))
    return m


def kapili(dis):
    m = Model()
    for a, b in (((-2, 0), (-.6, Y)), ((.6, 0), (2, Y)), ((-.6, 2.2), (.6, Y))):
        m.kutu((a[0], -K, a[1]), (b[0], K, b[1]), dis, "yapi_siva")
    cerceve(m, -.6, .6, 0, 2.2, False)
    return m


def zemin(doku, kalinlik):
    m = Model(); m.kutu((-2, -2, -kalinlik), (2, 2, 0), doku, "yapi_beton" if kalinlik > .5 else doku); return m


def duz_cati():
    m = Model(); m.kutu((-2, -2, -.2), (2, 2, 0), "yapi_siva", ust="yapi_beton"); return m


def egimli_cati():
    # Alçak kenar -y, yüksek kenar +y: iki parça sırt sırta gelince beşik çatı olur.
    m = Model()
    sacak, yuk = .35, 2.0
    egim = yuk / 4
    a = (-2 - sacak, -.2 - sacak * egim)
    alt = [a, (2, -.2 + yuk), (2, -.05 + yuk), (a[0], a[1] + .15)]
    # x-z'de kurulan prizmayı y eksenine döndür
    m.prizma(alt, -2, 2, ("yapi_tahta", "yapi_kiremit"))
    cevir = lambda q: (-q[1], q[0], q[2])
    m.nokta = [cevir(q) for q in m.nokta]
    m.carpisma = [tuple(cevir(q) for q in u) for u in m.carpisma]
    return m


def ucgen(dis):
    # Beşik çatının altındaki üçgen duvarın yarısı; diğer yarısı 180 derece dönmüş hâlidir.
    m = Model(); m.prizma([(-2, -.2), (2, -.2), (2, 1.8)], -K, K, (dis, "yapi_siva")); return m


def merdiven():
    m = Model()
    n = 16
    for i in range(n):
        x = -2 + 4 * i / n
        z = KAT * (i + 1) / n
        m.kutu((x, -.7, max(z - .45, 0)), (x + 4 / n, .7, z), "yapi_parke", carpisma=False)
    ilk = len(m.ucgen)
    m2 = Model(); m2.prizma([(-2, 0), (2, KAT - .4), (2, KAT), (-2, .05)], -.7, .7, ("yapi_parke", "yapi_parke"))
    m.carpisma = m2.carpisma
    return m


def kapi_kanadi():
    # Menteşe sıfır noktasındadır, kapı oradan döner.
    m = Model()
    m.kutu((0, -.03, .02), (1.04, .03, 2.12), "yapi_kapi")
    for i, u in enumerate((0, 4)):
        m.uv[u:u + 4] = [(0, 1), (1, 1), (1, 0), (0, 0)]
    m.kutu((.9, -.09, 1.0), (.96, .09, 1.06), "yapi_cerceve", carpisma=False)
    return m


def kolon():
    m = Model(); m.kutu((-.12, -.12, 0), (.12, .12, Y), "yapi_tahta"); return m


PARCALAR = {		# ad: (model, çarpışma yüzeyi)
    "duvar_ahsap": (lambda: duvar("yapi_tahta"), 0), "pencere_ahsap": (lambda: pencereli("yapi_tahta"), 0), "kapili_ahsap": (lambda: kapili("yapi_tahta"), 0),
    "duvar_tugla": (lambda: duvar("yapi_tugla"), 0), "pencere_tugla": (lambda: pencereli("yapi_tugla"), 0), "kapili_tugla": (lambda: kapili("yapi_tugla"), 0),
    "temel": (lambda: zemin("yapi_beton", 1.0), 4), "kat": (lambda: zemin("yapi_parke", .2), 0), "duz_cati": (duz_cati, 4), "egimli_cati": (egimli_cati, 0),
    "ucgen_ahsap": (lambda: ucgen("yapi_tahta"), 0), "ucgen_tugla": (lambda: ucgen("yapi_tugla"), 0), "merdiven": (merdiven, 0), "kapi": (kapi_kanadi, 0), "kolon": (kolon, 0),
}

if __name__ == "__main__":
    os.makedirs(HEDEF, exist_ok=True)
    def yaz(ad, veri):
        with open(os.path.join(HEDEF, ad), "wb") as f:
            f.write(veri)
        print(ad, len(veri))
    for ad, (kur, yuzey) in PARCALAR.items():
        m = kur()
        yaz(ad + ".dff", m.dff("yapi_" + ad)); yaz(ad + ".col", m.col("yapi_" + ad, yuzey))
    yaz("yapi.txd", txd({ad: f() for ad, f in DOKULAR.items()}))
