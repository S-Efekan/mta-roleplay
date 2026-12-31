/* Legal taraf: iş panosu, hal ve fiyat defteri, lokanta, emlakçı ve tapu, inşa */
(function () {
  'use strict';
  const A = Arayuz, e = A.e, ik = A.ikon;

  /* ==== İŞ PANOSU ==== belediyenin camlı panosu: her iş bir ilan, altındaki şeridi koparan işe başlar */
  const P = { v: null, i: 0, kop: -1 };
  const serler = (adet, metin, kopuk, kopan) => '<div class="serler" aria-hidden="true">' + Array.from({ length: adet }, (_, i) => '<i class="' + (i === kopan ? 'kopan' : kopuk.includes(i) ? 'kopuk' : '') + '">' + e(metin) + '</i>').join('') + '</div>';
  A.ekran('isler', {
    ac(v) { P.v = v; P.i = 0; P.kop = -1; },
    ciz() {
      const s = P.v.isler[P.i], eksik = s.sart.filter(x => !x.tamam);
      return '<div class="pano"><div class="cam"><h2>' + e(P.v.baslik) + '<span>' + e(P.v.alt) + '</span></h2><div class="ilanlar">' + P.v.isler.map((x, i) => {
        const yok = x.sart.filter(q => !q.tamam);
        return '<button class="ilan' + (i === P.i ? ' sec' : '') + (yok.length ? ' eksik' : '') + '" data-e="sec:' + i + '" style="--d:' + (x.egim || 0) + 'deg;--k:' + (x.renk || '#fafaf6') + '"><strong>' + e(x.ad) + '</strong>' + ik(x.ik) + '<span class="u">' + (x.oran ? e(x.oran) : A.para(x.ucret)) + '<small>' + (x.oran ? 'satıştan' : 'saatte') + '</small></span>' +
          (yok.length ? '<span class="kase">' + e(yok[0].kisa || yok[0].m) + '</span>' : '<span class="s">' + e(x.kisa || '') + '</span>') + serler(7, x.ad, x.kopuk || [], -1) + '</button>';
      }).join('') + '</div></div>' +
        '<div class="buyuk-ilan">' + ik(s.ik, 'bik') + '<h3>' + e(s.ad) + '</h3><p class="ozet">' + e(s.ozet) + '</p><p class="kaz">' + (s.oran ? e(s.oran) + '<small>satış bedelinden</small>' : A.para(s.ucret) + '<small>saatte, ortalama</small>') + '</p><ul>' +
        s.sart.map(x => '<li class="' + (x.tamam ? '' : 'yok') + '"><b>' + A.im(x.tamam) + '</b><span>' + e(x.m) + (x.d ? '<small>' + e(x.d) + '</small>' : '') + '</span></li>').join('') + '</ul>' + serler(6, s.ad, s.kopuk || [], P.kop) + '</div></div>';
    },
    tuslar() { const s = P.v.isler[P.i], eksik = s.sart.find(x => !x.tamam); return [{ k: ['ArrowLeft', 'ArrowUp', 'ArrowDown', 'ArrowRight'], e: 'Seç' }, eksik ? { k: ['Enter'], e: eksik.git || 'Şartı haritada göster' } : { k: ['Enter'], e: 'Şeridi kopar, işe başla' }, { k: ['Backspace'], e: 'Kapat' }]; },
    tus(k) {
      const d = { ArrowLeft: -1, ArrowRight: 1, ArrowUp: -5, ArrowDown: 5 }[k], n = P.v.isler.length;
      if (P.kop >= 0) return true;
      if (d) { const y = P.i + d; if (y >= 0 && y < n) P.i = y; return true; }
      if (k !== 'Enter') return false;
      const s = P.v.isler[P.i], eksik = s.sart.find(x => !x.tamam);
      if (eksik) { A.gonder('isler', 'sart', { is: s.ad, sart: eksik.m }); return true; }
      P.kop = [0, 1, 2, 3, 4, 5].find(i => !(s.kopuk || []).includes(i)); A.tazele();
      setTimeout(() => { if (A.acik === 'isler') { A.gonder('isler', 'basla', { is: s.ad }); A.kapat(); } }, 620);
      return true;
    },
    tikla(is, a) { if (is === 'sec' && P.kop < 0) P.i = +a; }
  });

  /* ==== HAL ==== tahta kasaların üstünde manav etiketi. Sağdaki defter oyuncunundur: yalnız gezdiği halin fiyatı yazar. */
  const H = { v: null, i: 0, adet: 10, not: '', yaz: false };
  const sut = () => H.v.haller.findIndex(h => h.ad === H.v.burasi);
  const sol = s => s == null ? 0 : s <= 1 ? 1 : s <= 4 ? .86 : s <= 9 ? .66 : s <= 24 ? .46 : .3;
  const yas = s => s < 1 ? 'şimdi' : s < 24 ? Math.round(s) + ' sa' : Math.round(s / 24) + ' gün';
  function enIyi(m) {
    const bur = sut(); let iyi = null;
    H.v.haller.forEach((h, j) => { if (j === bur) return; const f = m.defter[j]; if (f == null) return; const kar = (f - m.fiyat) * H.adet - h.yakit; if (!iyi || kar > iyi.kar) iyi = { j, h, f, kar }; });
    return iyi;
  }
  function defterHtml(sadece) {
    const v = H.v, m = v.mallar[H.i], bur = sut(), en = enIyi(m), yazili = v.haller[bur].saat < 1;
    let s = '<div class="defter"><h2>Fiyat defteri</h2><table><thead><tr><th></th>' + v.haller.map(h => '<th>' + e(h.kisa || h.ad) + '<small>' + yas(h.saat) + '</small></th>').join('') + '</tr></thead><tbody>' +
      v.mallar.map((x, i) => '<tr class="' + (i === H.i ? 'sec' : '') + '"><td>' + e(x.ad) + '</td>' + x.defter.map((f, j) => '<td' + (H.yaz && j === bur ? ' class="yaz"' : '') + '>' + (f == null ? '' : '<span style="opacity:' + sol(v.haller[j].saat) + (H.yaz && j === bur ? ';animation-delay:' + i * 45 + 'ms' : '') + '" class="' + (i === H.i && j === bur && yazili ? 'enk' : i === H.i && en && j === en.j && en.kar > 0 ? 'ucz' : '') + '">' + f + '</span>') + '</td>').join('') + '</tr>').join('') + '</tbody></table>';
    if (en) {
      const al = m.fiyat * H.adet, sat = en.f * H.adet;
      s += '<div class="hesap"><p>' + H.adet + ' birim ' + e(m.ad.toLocaleLowerCase('tr')) + ', ' + e(en.h.ad) + '.<br>' + (en.kar > 0 ? 'Yol ' + en.h.dk + ' dakika. Oradaki fiyat ' + yas(en.h.saat) + ' öncesinin, tutmayabilir.' : 'Buradan alıp götürmek zarar. Başka mala bak.') + '</p><div class="tt"><div><span>satış</span><span>' + A.sayi(sat) + '</span></div><div><span>alış</span><span>−' + A.sayi(al) + '</span></div><div><span>yakıt</span><span>−' + en.h.yakit + '</span></div><div class="cz ' + (en.kar < 0 ? 'zarar' : '') + '"><span>kalan</span><span>' + A.para(en.kar) + '</span></div></div></div>';
    }
    return s + '</div>';
  }
  A.ekran('hal', {
    ac(v) { H.v = v; H.i = v.sec || 0; H.adet = 40; H.yaz = false; H.not = ''; },
    ciz() {
      const v = H.v, m = v.mallar[H.i], yuk = v.mallar.reduce((a, x) => a + (x.bende || 0), 0), et = (x, i) => '<button class="etiket' + (i === H.i ? ' sec' : '') + (x.bende ? ' bende' : '') + '" data-b="sende ' + (x.bende || 0) + '" data-e="sec:' + i + '"><b>' + e(x.ad) + '</b><small>7 gün ort. ' + x.ort + '</small><span class="f">' + x.fiyat + '</span></button>';
      const bol = v.mallar.findIndex(x => x.tur === 'ticaret');
      return '<div class="hal"><div class="tezgah"><h2>' + e(v.burasi) + ' hali<span>' + e(v.soylenti) + '</span></h2><div class="etler"><div class="ayrac">Lokanta ve tamirhane malı</div>' + v.mallar.slice(0, bol).map(et).join('') + '<div class="ayrac">Ticaret malı</div>' + v.mallar.slice(bol).map((x, i) => et(x, i + bol)).join('') + '</div>' +
        '<div class="pusula"><p>' + (H.not ? e(H.not) : e(m.ad) + '<br>araçta ' + yuk + ' / ' + v.sinir) + '</p><div class="mik"><button data-e="az" aria-label="Azalt">−</button><span>' + H.adet + '</span><button data-e="cok" aria-label="Artır">+</button></div><div class="tp">' + A.para(m.fiyat * H.adet) + '<small>nakit ' + A.para(A.durum.nakit) + '</small></div></div></div>' + defterHtml() + '</div>';
    },
    tuslar() { const v = H.v, m = v.mallar[H.i]; return [{ k: ['ArrowUp', 'ArrowDown'], e: 'Mal' }, { k: ['-', '+'], e: 'Miktar' }, { k: ['Enter'], e: 'Satın al' }, { k: ['s'], e: 'Sat', kapali: !m.bende }, { k: ['f'], e: 'Fiyatları deftere yaz', kapali: v.haller[sut()].saat < 1 }, { k: ['Backspace'], e: 'Kapat' }]; },
    tus(k) {
      const v = H.v, m = v.mallar[H.i], n = v.mallar.length, d = { ArrowLeft: -1, ArrowRight: 1, ArrowUp: -3, ArrowDown: 3 }[k]; H.yaz = false;
      if (d) { const y = H.i + d; if (y >= 0 && y < n) H.i = y; H.not = ''; return true; }
      if (k === '+' || k === '=') { H.adet = Math.min(v.sinir, H.adet + 10); H.not = ''; return true; }
      if (k === '-' || k === '_') { H.adet = Math.max(10, H.adet - 10); H.not = ''; return true; }
      if (k === 'Enter') {
        const yuk = v.mallar.reduce((a, x) => a + (x.bende || 0), 0), t = m.fiyat * H.adet;
        if (yuk + H.adet > v.sinir) { H.not = 'Araca sığmaz, ' + (v.sinir - yuk) + ' birimlik yer var.'; return true; }
        if (t > A.durum.nakit) { H.not = 'Paran yetmiyor. En çok ' + Math.floor(A.durum.nakit / m.fiyat) + ' birim.'; return true; }
        m.bende = (m.bende || 0) + H.adet; H.not = H.adet + ' birim ' + m.ad.toLocaleLowerCase('tr') + ' araca yüklendi.';
        A.gonder('hal', 'al', { mal: m.ad, adet: H.adet, tutar: t }); return true;
      }
      if (k === 's' && m.bende) { const a = Math.min(m.bende, H.adet); m.bende -= a; H.not = a + ' birim satıldı.'; A.gonder('hal', 'sat', { mal: m.ad, adet: a, tutar: a * m.fiyat }); return true; }
      if (k === 'f' && v.haller[sut()].saat >= 1) { const j = sut(); v.haller[j].saat = 0; v.mallar.forEach(x => x.defter[j] = x.fiyat); H.yaz = true; A.gonder('hal', 'yaz', { hal: v.burasi }); return true; }
      return false;
    },
    tikla(is, a) { H.yaz = false; if (is === 'sec') { H.i = +a; H.not = ''; } if (is === 'az') this.tus('-'); if (is === 'cok') this.tus('+'); }
  });
  /* Yolda bakılan defter: aynı sayfa, elde. Y ile açılır. */
  A.ekran('defter', {
    yer: 'el', ac(v) { H.v = v; H.i = v.sec || 0; H.adet = 40; H.yaz = false; },
    ciz: () => '<div class="elde-defter">' + defterHtml() + '</div>',
    tuslar: () => [{ k: ['ArrowUp', 'ArrowDown'], e: 'Mal' }, { k: ['-', '+'], e: 'Miktar' }, { k: ['y'], e: 'Kaldır' }],
    tus(k) {
      if (k === 'ArrowUp' || k === 'ArrowDown') { H.i = A.dongu(H.i + (k === 'ArrowUp' ? -1 : 1), H.v.mallar.length); return true; }
      if (k === '+' || k === '=') { H.adet = Math.min(H.v.sinir, H.adet + 10); return true; } if (k === '-') { H.adet = Math.max(10, H.adet - 10); return true; }
      if (k === 'y') { A.kapat(); return true; } return false;
    }
  });

  /* ==== LOKANTA ==== menü tahtası, kiler rafı, yazarkasa. Fiyatı değiştirince misafir ve kâr hemen yeniden hesaplanır. */
  const L = { v: null, yan: 0, i: 0 };
  const talep = y => A.sinir(1 + (1 - y.fiyat / y.olagan) * 1.7, 0, 1.12);
  A.lokantaHesap = function (v) {
    const s = v.menu.reduce((a, y) => { const t = y.pay * talep(y); a.kisi += y.yan ? 0 : t; a.ciro += t * y.fiyat; a.mal += t * y.malzeme; return a; }, { kisi: 0, ciro: 0, mal: 0 }), kisi = Math.min(v.koltuk * 6, Math.round(s.kisi * v.misafir));
    return { kisi, ciro: s.ciro * v.misafir, kar: s.kisi ? (s.ciro - s.mal) * v.misafir - v.gider : -v.gider };
  };
  const TED = [['yok', 'Sipariş yok'], ['npc', 'NPC sürücü'], ['tuccar', 'Rıfat Kolcu, tüccar'], ['pano', 'Sipariş panosu']];
  A.ekran('lokanta', {
    ac(v) { L.v = v; L.yan = 0; L.i = 0; },
    ciz() {
      const v = L.v, h = A.lokantaHesap(v), z = v.z;
      return '<div class="lok"><div class="tahta"><h2>' + e(v.ad) + '<small>bugünün menüsü</small></h2>' + v.menu.map((y, i) => { const s = !L.yan && i === L.i, r = y.fiyat / y.olagan; return '<button class="yemek' + (s ? ' sec' : '') + '" data-e="menu:' + i + '"><b>' + e(y.ad) + '</b><span class="f">' + A.para(y.fiyat) + '</span><small>malzemesi ' + A.para(y.malzeme) + ', ' + (r > 1.25 ? 'pahalı bulunur' : r > 1.08 ? 'biraz pahalı' : r < .8 ? 'çok ucuz, kâr bırakmaz' : r < .93 ? 'ucuz, çok gider' : 'fiyatı yerinde') + '</small></button>'; }).join('') +
        '<div class="tah"><div>Saatte misafir<b>' + h.kisi + '</b></div><div>Saatte kâr<b>' + A.para(h.kar) + '</b></div></div></div>' +
        '<div class="kiler"><h2>Kiler</h2>' + v.kiler.map((m, i) => { const oran = Math.round(m.var / m.sinir * 20), az = m.gun != null && m.gun <= 1 || m.var / m.sinir < .2, t = TED.find(x => x[0] === m.kim); return '<button class="raf' + (L.yan && i === L.i ? ' sec' : '') + (az ? ' az' : '') + '" data-e="kiler:' + i + '"><b>' + e(m.ad) + '</b><span class="kac">' + m.var + ' / ' + m.sinir + '</span><span class="yig">' + Array.from({ length: 20 }, (_, j) => '<i class="' + (j < oran ? '' : 'y') + '"></i>').join('') + '</span><span class="ne">' + (m.gun == null ? (az ? 'azaldı' : 'bozulmaz') : m.gun <= 1 ? 'yarın bozulur' : m.gun + ' gün dayanır') + '</span><span class="sip"><span>' + (m.kim === 'yok' ? 'Düzenli sipariş yok' : 'Her gün ' + m.siparis + ' birim') + '</span><span>' + (m.kim === 'yok' ? '' : e(t[1])) + '</span></span></button>'; }).join('') + '</div>' +
        '<div class="zrap"><div class="yazarkasa"></div><div class="kagit"><div class="or">' + e(v.ad) + '<br>Idlewood</div><hr>' + z.satirlar.map(x => '<div><span>' + e(x[0]) + '</span><span>' + e(x[1]) + '</span></div>').join('') + '<hr><div class="bu"><span>Kasada</span><span>' + A.para(z.kasa) + '</span></div><hr>' + z.alt.map(x => '<div><span>' + e(x[0]) + '</span><span>' + e(x[1]) + '</span></div>').join('') + '</div></div></div>';
    },
    tuslar() { const m = L.yan && L.v.kiler[L.i]; return [{ k: ['Tab'], e: L.yan ? 'Menüye geç' : 'Kilere geç' }, { k: ['ArrowUp', 'ArrowDown'], e: 'Seç' }, L.yan ? { k: ['ArrowLeft', 'ArrowRight'], e: 'Kim getirsin' } : { k: ['ArrowLeft', 'ArrowRight'], e: 'Fiyat' }, L.yan ? { k: ['-', '+'], e: 'Günlük miktar', kapali: m.kim === 'yok' } : null, { k: ['k'], e: 'Kasayı al', kapali: !L.v.z.kasa }, { k: ['Backspace'], e: 'Kapat' }]; },
    tus(k) {
      const v = L.v, l = L.yan ? v.kiler : v.menu, m = l[L.i], yon = k === 'ArrowRight' ? 1 : k === 'ArrowLeft' ? -1 : 0;
      if (k === 'Tab') { L.yan = 1 - L.yan; L.i = Math.min(L.i, (L.yan ? v.kiler : v.menu).length - 1); return true; }
      if (k === 'ArrowUp' || k === 'ArrowDown') { L.i = A.dongu(L.i + (k === 'ArrowUp' ? -1 : 1), l.length); return true; }
      if (yon && !L.yan) { m.fiyat = A.sinir(m.fiyat + yon * 5, 5, 200); A.gonder('lokanta', 'fiyat', { yemek: m.ad, fiyat: m.fiyat }); return true; }
      if (yon) { const i = A.dongu(TED.findIndex(x => x[0] === m.kim) + yon, TED.length); m.kim = TED[i][0]; if (!m.siparis) m.siparis = 40; A.gonder('lokanta', 'siparis', { mal: m.ad, adet: m.siparis, kim: m.kim }); return true; }
      if (L.yan && (k === '+' || k === '=' || k === '-')) { m.siparis = A.sinir(m.siparis + (k === '-' ? -10 : 10), 10, m.sinir); A.gonder('lokanta', 'siparis', { mal: m.ad, adet: m.siparis, kim: m.kim }); return true; }
      if (k === 'k' && v.z.kasa) { const t = v.z.kasa; v.z.kasa = 0; A.gonder('lokanta', 'kasa', { tutar: t }); return true; }
      return false;
    },
    tikla(is, a) { L.yan = is === 'kiler' ? 1 : 0; L.i = +a; }
  });

  /* ==== EMLAKÇI VİTRİNİ VE TAPU ==== tapu, tuş basılı tutulurken atılan imzayla geçer */
  const E = { v: null, i: 0, tapu: false, imzali: false };
  const RES = {
    ev: '<svg viewBox="0 0 400 210" preserveAspectRatio="xMidYMax slice"><rect width="400" height="210" fill="#bcd6df"/><path d="M0 60q50-30 110-10t130-14 160 12V0H0z" fill="#d5e6ea"/><rect y="158" width="400" height="60" fill="#7f9a55"/><path d="M88 86h204v80H88z" fill="#efe2c4"/><path d="M292 86l46 12v68h-46z" fill="#cdbd98"/><path d="M70 88L110 42h170l34 44z" fill="#a34732"/><path d="M280 42l70 56-36-12z" fill="#7e3323"/><path d="M168 106h34v60h-34z" fill="#5d3a24"/><circle cx="196" cy="138" r="2.500" fill="#e8c25a"/><path d="M108 104h40v32h-40zM222 104h50v32h-50z" fill="#2f4654" stroke="#fff" stroke-width="5"/><path d="M128 104v32M247 104v32" stroke="#fff" stroke-width="3"/><path d="M160 166h50l14 44h-78z" fill="#c9c0ab"/><path d="M0 168h72v14H0zM318 168h82v14h-82z" fill="#e9e5d6"/><path d="M8 160h5v30H8zM26 160h5v30h-5zM44 160h5v30h-5zM62 160h5v30h-5zM330 160h5v30h-5zM352 160h5v30h-5zM374 160h5v30h-5z" fill="#e9e5d6"/><path d="M366 158V70" stroke="#6b5136" stroke-width="7"/><path d="M366 78q-34-22-52 0 28-8 52 0 26-26 48-6-26-2-48 6-12-34-36-36 26 12 36 36 8-26 32-34-22 12-32 34z" fill="#3f6d3a"/></svg>',
    arsa: '<svg viewBox="0 0 400 210" preserveAspectRatio="xMidYMax slice"><rect width="400" height="210" fill="#c3d9de"/><path d="M0 104l60-34 70 26 78-46 84 44 60-20 48 24v20H0z" fill="#8fa08a"/><rect y="100" width="400" height="120" fill="#b7a25c"/><path d="M0 132h400M0 160h400M0 192h400" stroke="#a08b48" stroke-width="3"/><path d="M80 128l214-10 60 62-300 16z" fill="#c9b56b" stroke="#c4211b" stroke-width="4" stroke-dasharray="14 9"/><path d="M78 104v30M294 96v28M354 150v36M54 164v38" stroke="#fff" stroke-width="7"/><path d="M78 104v8M294 96v8M354 150v8M54 164v8" stroke="#c4211b" stroke-width="7"/><path d="M196 150v-62" stroke="#5d3a24" stroke-width="7"/><path d="M150 52h92v40h-92z" fill="#fff" stroke="#14171a" stroke-width="3"/><text x="196" y="80" font-family="Overpass" font-weight="900" font-size="22" text-anchor="middle" fill="#14171a">SATILIK</text></svg>',
    dukkan: '<svg viewBox="0 0 400 210" preserveAspectRatio="xMidYMax slice"><rect width="400" height="210" fill="#c9d6d4"/><path d="M20 0h360v180H20z" fill="#a8674a"/><path d="M20 22h360M20 44h360" stroke="#8f553b" stroke-width="3"/><path d="M50 58h300v36H50z" fill="#8d1f1a"/><text x="200" y="85" font-family="Overpass" font-weight="900" font-size="28" text-anchor="middle" fill="#fff">LOKANTA</text><path d="M50 94h300l14 22H36z" fill="#f3efe2"/><path d="M50 94h30l-6 22H36zM110 94h30l-2 22h-32zM170 94h30v22h-30zM230 94h30l6 22h-32zM290 94h30l10 22h-32z" fill="#c4211b"/><path d="M56 116h180v64H56z" fill="#2f4240" stroke="#ece6d4" stroke-width="6"/><path d="M146 116v64" stroke="#ece6d4" stroke-width="5"/><path d="M256 116h66v64h-66z" fill="#51331f"/><path d="M264 124h50v34h-50z" fill="#33484a"/><path d="M0 180h400v30H0z" fill="#8f8c84"/></svg>'
  };
  A.IMZA = 'M6 66c14-30 22-52 26-56-6 24-14 50-20 70 10-22 22-36 34-46-6 14-18 22-26 24 14 0 20 14 30 14 12 0 14-18 26-18-14 6-10 18-2 16 10-2 10-16 18-16 0 8-4 16 2 16 8 0 10-16 16-14 2 4-4 14 2 14 10 0 16-40 28-58-10 26-20 58-14 58 8 0 18-20 30-20-12 4-14 18-4 18 14 0 24-24 40-22-16 6-22 22-10 22 22 0 50-10 96-20C200 74 110 88 60 96';
  const tapuHtml = m => '<div class="belge tapu"><svg class="gil" viewBox="0 0 400 300" preserveAspectRatio="none"><g fill="none" stroke="#7fae93" stroke-width=".7">' + Array.from({ length: 14 }, (_, i) => '<ellipse cx="200" cy="150" rx="' + (190 - i * 6) + '" ry="' + (40 + i * 7) + '" transform="rotate(' + i * 13 + ' 200 150)"/>').join('') + '</g></svg><h2>Tapu senedi<small>San Andreas Tapu Sicili</small></h2><dl><dt>Yer</dt><dd>' + e(m.yer) + '</dd><dt>Sicil no</dt><dd>' + e(m.sicil) + '</dd><dt>Cinsi</dt><dd>' + e(m.cins) + '</dd><dt>İnşa hakkı</dt><dd>' + m.parca + ' parça</dd><dt>Haftalık vergi</dt><dd class="gen">' + A.para(m.vergi) + (m.oran ? ', ' + e(m.oran) : '') + '</dd></dl><div class="bed"><span>Satış bedeli</span><b>' + A.para(m.fiyat) + '</b></div><div class="alt"><div>Alıcı<br><b>' + e(E.v.ben) + '</b><svg class="imzayeri" viewBox="0 0 340 100" data-tutuluyor' + (E.imzali ? ' style="--p:1"' : '') + '><path pathLength="1" d="' + A.IMZA + '"/></svg></div><div>Aracı<br><b>' + e(E.v.emlakci) + '</b><svg class="imzayeri" viewBox="0 0 340 100" style="--p:1"><path pathLength="1" d="M10 70C30 20 60 10 50 40S20 90 60 60s30-40 50-30-30 40 0 30 40-50 60-40-20 40 10 30 50-30 120-40"/></svg></div></div>' + (E.imzali ? '<div class="muhur">Tescil edildi<br>' + e(E.v.gun) + '</div>' : '') + '</div>';
  A.ekran('emlak', {
    ac(v) { E.v = v; E.i = 0; E.tapu = E.imzali = false; E.not = ''; },
    ciz() {
      if (E.tapu) return tapuHtml(E.v.ilanlar[E.i]);
      return '<div class="emlak">' + E.v.ilanlar.map((m, i) => '<button class="afis' + (m.tur === 'dukkan' ? ' kira' : '') + (i === E.i ? ' sec' : '') + '" data-e="sec:' + i + '"><span class="bas">' + (m.tur === 'dukkan' ? 'DEVREN' : 'SATILIK') + '</span><span class="res" style="display:block">' + RES[m.tur] + '</span><span class="yer">' + e(m.yer) + '</span><span class="fy">' + A.para(m.fiyat) + '</span><span class="oz">' + m.oz.map(e).join('<br>') + '</span></button>').join('') + '</div>';
    },
    tuslar() {
      const m = E.v.ilanlar[E.i];
      if (E.tapu) return E.imzali ? [{ k: ['Enter'], e: 'Tapuyu al' }] : [{ k: ['Enter'], e: 'İmzala, ' + A.para(m.fiyat) + ' öde', tut: 1500, is() { E.imzali = true; A.gonder('emlak', 'satinal', { yer: m.yer, tutar: m.fiyat }); } }, { k: ['Backspace'], e: 'Vazgeç' }];
      return [{ k: ['ArrowLeft', 'ArrowRight'], e: 'İlan' }, { k: ['g'], e: 'Gezmek için randevu' }, { k: ['Enter'], e: m.fiyat > E.v.banka ? 'Paran yetmiyor' : 'Tapuyu iste', kapali: m.fiyat > E.v.banka }, { k: ['Backspace'], e: 'Kapat' }];
    },
    tus(k) {
      const n = E.v.ilanlar.length;
      if (E.tapu) { if (E.imzali && (k === 'Enter' || k === 'Backspace')) { A.kapat(); return true; } if (k === 'Backspace') { E.tapu = false; return true; } return k === 'Enter'; }
      if (k === 'ArrowLeft' || k === 'ArrowRight') { E.i = A.dongu(E.i + (k === 'ArrowLeft' ? -1 : 1), n); return true; }
      if (k === 'Enter') { if (E.v.ilanlar[E.i].fiyat <= E.v.banka) E.tapu = true; return true; }
      if (k === 'g') { A.gonder('emlak', 'gez', { yer: E.v.ilanlar[E.i].yer }); A.kapat(); return true; }
      return false;
    },
    tikla(is, a) { if (E.i === +a) this.tus('Enter'); else E.i = +a; }
  });

  /* ==== İNŞA ==== mobilya kurulum kitapçığı. Parçayı oyun çizer; arayüz ölçüyü, fiyatı ve parça sınırını gösterir. */
  A.CISIM = {
    koltuk: [[0, .22, 0, 2, .44, .9], [0, .62, -.36, 2, .5, .2], [-.92, .4, .05, .18, .5, .82], [.92, .4, .05, .18, .5, .82]],
    masa: [[0, .74, 0, 1.6, .06, .9], [-.72, .36, -.38, .07, .72, .07], [.72, .36, -.38, .07, .72, .07], [-.72, .36, .38, .07, .72, .07], [.72, .36, .38, .07, .72, .07]],
    dolap: [[0, 1, 0, 1.2, 2, .5], [0, 1, .27, .02, 1.9, .02], [-.08, 1, .28, .03, .3, .04], [.08, 1, .28, .03, .3, .04]],
    duvar: [[0, 1.4, 0, 3, 2.8, .16]],
    kapi: [[-.52, 1.05, 0, .1, 2.1, .2], [.52, 1.05, 0, .1, 2.1, .2], [0, 2.15, 0, 1.14, .1, .2], [0, 1.05, 0, .94, 2.1, .06], [.36, 1, .06, .05, .05, .08]],
    raf: [[0, .9, -.13, 1, 1.8, .03], [-.48, .9, 0, .04, 1.8, .3], [.48, .9, 0, .04, 1.8, .3], [0, .06, 0, .94, .04, .3], [0, .64, 0, .94, .04, .3], [0, 1.22, 0, .94, .04, .3], [0, 1.78, 0, .94, .04, .3]]
  };
  /* Kutuları verilen izdüşümle çizer: görünen yüzler, arkadan öne */
  A.kutuCiz = function (kutular, aci, izd, goz, stil) {
    const c = Math.cos(aci), s = Math.sin(aci), don = p => [p[0] * c + p[2] * s, p[1], -p[0] * s + p[2] * c], yuz = [];
    for (const [x, y, z, w, h, d] of kutular) {
      const n = [[0, 0, 1, [[-1, -1, 1], [1, -1, 1], [1, 1, 1], [-1, 1, 1]]], [0, 0, -1, [[1, -1, -1], [-1, -1, -1], [-1, 1, -1], [1, 1, -1]]], [1, 0, 0, [[1, -1, 1], [1, -1, -1], [1, 1, -1], [1, 1, 1]]], [-1, 0, 0, [[-1, -1, -1], [-1, -1, 1], [-1, 1, 1], [-1, 1, -1]]], [0, 1, 0, [[-1, 1, 1], [1, 1, 1], [1, 1, -1], [-1, 1, -1]]]];
      for (const [nx, ny, nz, k] of n) {
        const p = k.map(q => don([x + q[0] * w / 2, y + q[1] * h / 2, z + q[2] * d / 2])), N = don([nx, ny, nz]), m = p.reduce((a, q) => [a[0] + q[0] / 4, a[1] + q[1] / 4, a[2] + q[2] / 4], [0, 0, 0]), g = goz(m);
        if (N[0] * g[0] + N[1] * g[1] + N[2] * g[2] <= 0) continue;
        yuz.push({ u: Math.hypot(...g), ust: ny > 0, p: p.map(izd), yan: Math.abs(N[0]) });
      }
    }
    return yuz.sort((a, b) => b.u - a.u).map(f => '<path d="M' + f.p.map(q => q[0].toFixed(1) + ' ' + q[1].toFixed(1)).join('L') + 'Z" ' + stil(f) + '/>').join('');
  };
  const izo = (o, ox, oy) => p => [ox + (p[0] - p[2]) * .866 * o, oy + ((p[0] + p[2]) * .5 - p[1]) * o];
  const I = A.insa = { v: null, i: 0, aci: 0, x: 0, z: 0, izgara: true };
  A.ekran('insa', {
    yer: 'tam', ac(v) { I.v = v; I.i = 0; I.aci = 0; I.x = v.x || 0; I.z = v.z || 0; },
    ciz() {
      const v = I.v, m = v.parcalar[I.i], k = A.CISIM[m.cisim], b = Math.max(m.en + m.derin, m.boy * 1.5), o = 150 / b;
      return '<div class="insa"><div class="hayalet-yer"></div><div class="kitapcik"><h2>' + e(m.ad) + '<span>' + v.konan + ' / ' + v.sinir + '</span></h2><div class="cz"><svg viewBox="0 0 380 206">' + A.kutuCiz(k, 0, izo(o, 190, 152 - (m.boy < 1.2 ? 14 : 0)), () => [1, .8, 1], f => 'fill="' + (f.ust ? '#fff' : f.yan > .5 ? '#d9dcdc' : '#eef0ef') + '" stroke="#14171a" stroke-width="2.200" stroke-linejoin="round"') + '</svg></div><p><span>Ölçü</span><span>' + [m.en, m.derin, m.boy].map(x => String(x).replace('.', ',')).join(' × ') + ' m</span></p><p><span>Fiyat</span><span>' + A.para(m.fiyat) + '</span></p><p><span>Bu parçadan sonra</span><span>' + (v.sinir - v.konan - 1) + ' hak kalır</span></p></div></div>';
    },
    ciz2(s) { if (A.insaCiz) A.insaCiz(s.querySelector('.hayalet-yer'), I); },
    tuslar: () => [{ k: ['ArrowLeft', 'ArrowUp', 'ArrowDown', 'ArrowRight'], e: 'Taşı' }, { k: ['q', 'r'], e: 'Döndür' }, { k: ['Tab'], e: 'Sonraki parça' }, { k: ['Enter'], e: 'Yerine koy' }, { k: ['Backspace'], e: 'Bitir' }],
    tus(k) {
      const d = { ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1] }[k], v = I.v;
      if (d) { I.x = A.sinir(I.x + d[0] * .5, -4, 4); I.z = A.sinir(I.z + d[1] * .5, -3.5, 1.5); A.gonder('insa', 'tasi', { x: I.x, z: I.z }); return true; }
      if (k === 'q' || k === 'r') { I.aci += (k === 'q' ? 1 : -1) * Math.PI / 12; A.gonder('insa', 'dondur', { aci: I.aci }); return true; }
      if (k === 'Tab') { I.i = A.dongu(I.i + 1, v.parcalar.length); A.gonder('insa', 'parca', { ad: v.parcalar[I.i].ad }); return true; }
      if (k === 'Enter' && v.konan < v.sinir) { const m = v.parcalar[I.i]; v.konan++; A.gonder('insa', 'koy', { ad: m.ad, cisim: m.cisim, x: I.x, z: I.z, aci: I.aci, tutar: m.fiyat }); return true; }
      return false;
    }
  });
})();
