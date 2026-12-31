/* Legal taraf: iş ilanları, hal ve fiyat defteri, lokanta, emlak, inşa, meslek, taksi durağı, ilk adımlar */
(function () {
  'use strict';
  const A = Arayuz, e = A.e, ik = A.ikon, P = A.parca, YON = { ArrowUp: -1, ArrowDown: 1 };
  /* Haritadan küçük bir kesit: dünya koordinatının çevresi */
  A.kesit = (x, y, m, yuk) => { const o = 6000 / (m || 600); return '<div class="kesit" style="height:' + (yuk || 20) + 'rem"><i style="width:' + o * 100 + '%;left:' + (50 - (x + 3000) / 6000 * o * 100) + '%;--y:' + (3000 - y) / 6000 + '"><img src="' + (A.haritaYolu || '../harita/genel.png') + '" alt=""></i><b></b></div>'; };
  A.saatDk = dk => { dk = Math.max(0, Math.round(dk)); return (dk >= 60 ? Math.floor(dk / 60) + ' sa ' : '') + (dk % 60 || dk < 60 ? dk % 60 + ' dk' : ''); };

  /* ==== İŞ İLANLARI ==== */
  let I = null, Ii = 0;
  A.ekran('isler', {
    ac(v) { I = v; Ii = 0; }, guncelle(v) { Object.assign(I, v); },
    ciz() {
      const s = I.isler[Ii];
      return '<div class="pn" style="width:116rem;min-height:58rem">' + P.bas(I.baslik, I.alt) + '<div class="ikili" style="--s:62rem;--d:54rem"><div class="lst" data-kay="l">' + I.isler.map((x, i) => { const y = x.sart.find(q => !q.tamam); return P.satir({ ik: x.ik, ad: x.ad, alt: y ? y.kisa || y.m : x.kazanc, sag: y ? '' : 'Uygun', renk: 'yesil' }, i === Ii, 'sec:' + i); }).join('') + '</div><div class="yn"><h2 class="b2">' + e(s.ad) + '</h2><p>' + e(s.ozet) + '</p>' + P.degerler([['Kazanç', s.kazanc]].concat(s.seviye ? [['Seviyen', s.seviye]] : [])) + '<div><h3>Şartlar</h3>' + P.sartlar(s.sart.map(x => [x.m, x.tamam, x.d])) + '</div></div></div></div>';
    },
    tuslar() { const q = I.isler[Ii].sart.find(x => !x.tamam); return [{ k: ['ArrowUp', 'ArrowDown'], e: 'Seç' }, q ? { k: ['Enter'], e: q.git || 'Nerede olduğunu göster' } : { k: ['Enter'], e: 'İşe başla' }, { k: ['Backspace'], e: 'Kapat' }]; },
    tus(k) { if (YON[k]) { Ii = A.dongu(Ii + YON[k], I.isler.length); return true; } if (k !== 'Enter') return false; const s = I.isler[Ii], q = s.sart.find(x => !x.tamam); if (q) A.gonder('isler', 'sart', { id: s.id, is: s.ad, sart: q.m }); else { A.gonder('isler', 'basla', { id: s.id, is: s.ad }); A.kapat(); } return true; },
    tikla(is, a) { Ii = +a; }
  });

  /* ==== HAL ==== solda bu halin fiyatı, sağda başka hallerde ne ettiği. Oyuncu yalnız gezdiği halin fiyatını bilir. */
  const H = { v: null, i: 0, adet: 10, not: '' };
  const sut = () => H.v.haller.findIndex(h => h.ad === H.v.burasi), yas = s => s < 1 ? 'şimdi' : s < 24 ? Math.round(s) + ' sa önce' : Math.round(s / 24) + ' gün önce';
  const satirlar = m => H.v.haller.map((h, j) => ({ h, j, f: m.defter[j], kar: m.defter[j] == null ? null : (m.defter[j] - m.fiyat) * H.adet - h.yakit })).filter(x => x.j !== sut()).sort((a, b) => (b.kar == null ? -1e9 : b.kar) - (a.kar == null ? -1e9 : a.kar));
  const karsilastir = m => '<table class="tbl"><thead><tr><th>Başka haller</th><th>Birim</th><th>' + H.adet + ' birimden kalan</th></tr></thead><tbody>' + satirlar(m).map(x => '<tr class="' + (x.h.saat > 24 ? 'eski' : '') + '"><td>' + e(x.h.ad) + '<small>' + (x.f == null ? 'fiyatını bilmiyorsun' : yas(x.h.saat) + ', yol ' + x.h.dk + ' dk') + '</small></td><td>' + (x.f == null ? '' : A.para(x.f)) + '</td><td class="' + (x.kar > 0 ? 'r-yesil' : 'r-soluk') + '">' + (x.kar == null ? '' : A.para(x.kar, true)) + '</td></tr>').join('') + '</tbody></table>';
  A.ekran('hal', {
    ac(v) { H.v = v; H.i = v.sec || 0; H.adet = 40; H.not = ''; }, guncelle(v) { Object.assign(H.v, v); },
    ciz() {
      const v = H.v, m = v.mallar[H.i], yuk = v.mallar.reduce((a, x) => a + (x.bende || 0), 0); let onc = '';
      return '<div class="pn" style="width:134rem;height:84rem">' + P.bas(v.burasi + ' hali', v.soylenti, ['Araçta', yuk + ' / ' + v.sinir]) + '<div class="ikili" style="--s:70rem;--d:64rem"><div class="lst" data-kay="l">' + v.mallar.map((x, i) => { const g = x.tur !== onc ? '<div class="grup">' + (x.tur === 'ticaret' ? 'Ticaret malı' : 'Temel mal') + '</div>' : ''; onc = x.tur; const f = Math.round((x.fiyat / x.ort - 1) * 100); return g + P.satir({ ad: x.ad, alt: 'Haftalık ortalama ' + A.para(x.ort) + (x.bende ? ', sende ' + x.bende : ''), sag: A.para(x.fiyat), sagAlt: f ? (f > 0 ? '+' : '−') + '%' + Math.abs(f) : 'aynı' }, i === H.i, 'sec:' + i); }).join('') + '</div>' +
        '<div class="yn"><h2 class="b2">' + e(m.ad) + '</h2>' + karsilastir(m) + '<div class="alta"><p class="uy">' + e(H.not) + '</p><div class="msat">' + P.miktar(H.adet) + '<span class="buyuk">' + A.para(m.fiyat * H.adet) + '</span></div></div></div></div></div>';
    },
    tuslar() { const v = H.v, m = v.mallar[H.i]; return [{ k: ['ArrowUp', 'ArrowDown'], e: 'Mal' }, { k: ['ArrowLeft', 'ArrowRight'], e: 'Miktar' }, { k: ['Enter'], e: 'Satın al' }, { k: ['s'], e: 'Sat', kapali: !m.bende }, { k: ['f'], e: 'Fiyatları kaydet', kapali: v.haller[sut()].saat < 1 }, { k: ['Backspace'], e: 'Kapat' }]; },
    tus(k) {
      const v = H.v, m = v.mallar[H.i];
      if (YON[k]) { H.i = A.dongu(H.i + YON[k], v.mallar.length); H.not = ''; return true; }
      if (/^(ArrowRight|\+|=)$/.test(k)) { H.adet = Math.min(v.sinir, H.adet + 10); H.not = ''; return true; } if (/^(ArrowLeft|-|_)$/.test(k)) { H.adet = Math.max(10, H.adet - 10); H.not = ''; return true; }
      if (k === 'Enter') {
        const yuk = v.mallar.reduce((a, x) => a + (x.bende || 0), 0), t = m.fiyat * H.adet;
        if (yuk + H.adet > v.sinir) { H.not = 'Araca sığmaz, ' + (v.sinir - yuk) + ' birimlik yer var.'; return true; } if (t > A.durum.nakit) { H.not = 'Paran yetmiyor, en çok ' + Math.floor(A.durum.nakit / m.fiyat) + ' birim.'; return true; }
        if (!v.sunucu) m.bende = (m.bende || 0) + H.adet; A.gonder('hal', 'al', { mal: m.ad, id: m.id, adet: H.adet, tutar: t }); return true;
      }
      if (k === 's' && m.bende) { const a = Math.min(m.bende, H.adet); if (!v.sunucu) m.bende -= a; A.gonder('hal', 'sat', { mal: m.ad, id: m.id, adet: a, tutar: a * m.fiyat }); return true; }
      if (k === 'f' && v.haller[sut()].saat >= 1) { const j = sut(); v.haller[j].saat = 0; v.mallar.forEach(x => { x.defter[j] = x.fiyat; }); A.bildirim(v.burasi + ' fiyatları defterine yazıldı.', 'iyi'); A.gonder('hal', 'yaz', { hal: v.burasi }); return true; }
      return false;
    },
    tikla(is, a) { if (is === 'sec') { H.i = +a; H.not = ''; } if (is === 'az') this.tus('ArrowLeft'); if (is === 'cok') this.tus('ArrowRight'); }
  });
  /* Yolda bakılan fiyat defteri */
  A.ekran('defter', {
    yer: 'el', ac(v) { H.v = v; H.i = v.sec || 0; H.adet = 40; },
    ciz() { const m = H.v.mallar[H.i]; return '<div class="pn czd">' + P.bas('Fiyat defteri', '', [m.ad, H.adet + ' birim']) + '<div class="gv">' + karsilastir(m) + '</div></div>'; },
    tuslar: () => [{ k: ['ArrowUp', 'ArrowDown'], e: 'Mal' }, { k: ['ArrowLeft', 'ArrowRight'], e: 'Miktar' }, { k: ['Backspace'], e: 'Kapat' }],
    tus(k) { if (YON[k]) { H.i = A.dongu(H.i + YON[k], H.v.mallar.length); return true; } if (k === 'ArrowRight' || k === 'ArrowLeft') { H.adet = A.sinir(H.adet + (k === 'ArrowRight' ? 10 : -10), 10, H.v.sinir); return true; } return false; }
  });

  /* ==== LOKANTA ==== */
  const L = { v: null, s: 0, i: 0 };
  const talep = y => A.sinir(1 + (1 - y.fiyat / y.olagan) * 1.7, 0, 1.12);
  A.lokantaHesap = function (v) {
    const s = v.menu.reduce((a, y) => { const t = y.pay * talep(y); a.kisi += y.yan ? 0 : t; a.ciro += t * y.fiyat; a.mal += t * y.malzeme; return a; }, { kisi: 0, ciro: 0, mal: 0 }), kisi = Math.min(v.koltuk * 6, Math.round(s.kisi * v.misafir));
    return { kisi, ciro: s.ciro * v.misafir, kar: s.kisi ? (s.ciro - s.mal) * v.misafir - v.gider : -v.gider };
  };
  const TED = [['yok', 'Sipariş yok'], ['npc', 'NPC sürücü'], ['tuccar', 'Anlaşmalı tüccar'], ['pano', 'İş ilanı']];
  A.ekran('lokanta', {
    ac(v) { L.v = v; L.s = 0; L.i = 0; }, guncelle(v) { Object.assign(L.v, v); },
    ciz() {
      const v = L.v, h = A.lokantaHesap(v), z = v.z, m = L.s === 1 && v.kiler[L.i], y = L.s === 0 && v.menu[L.i];
      const sol = L.s === 0 ? v.menu.map((q, i) => P.satir({ ad: q.ad, alt: 'Malzemesi ' + A.para(q.malzeme), sag: A.para(q.fiyat) }, i === L.i, 'sec:' + i)) : L.s === 1 ? v.kiler.map((q, i) => P.satir({ ad: q.ad, alt: q.gun == null ? 'Bozulmaz' : q.gun <= 1 ? 'Yarın bozulur' : q.gun + ' gün dayanır', sag: q.var + ' / ' + q.sinir, renk: q.var / q.sinir < .2 ? 'kirmizi' : '' }, i === L.i, 'sec:' + i)) : z.satirlar.concat(z.alt).map((q, i) => P.satir({ ad: q[0], sag: q[1] }, i === L.i, 'sec:' + i));
      const r = y && y.fiyat / y.olagan;
      const sag = y ? '<h2 class="b2">' + e(y.ad) + '</h2><p>' + (r > 1.25 ? 'Pahalı bulunur, müşteri kaçar.' : r > 1.08 ? 'Biraz pahalı.' : r < .8 ? 'Çok ucuz, kâr bırakmaz.' : r < .93 ? 'Ucuz, çok satar.' : 'Fiyatı yerinde.') + '</p>' + P.degerler([['Olağan fiyat', A.para(y.olagan)], ['Porsiyon kârı', A.para(y.fiyat - y.malzeme)]]) + '<div class="kt">' + P.degerler([['Beklenen müşteri', h.kisi], ['Hepsinin kârı', A.para(h.kar), h.kar > 0 ? 'yesil' : 'kirmizi']]) + '</div>' :
        m ? '<h2 class="b2">' + e(m.ad) + '</h2>' + P.cubuk('Depoda', m.var / m.sinir, m.var + ' / ' + m.sinir, m.var / m.sinir < .2 ? 'kirmizi' : '') + P.degerler([['Kim getiriyor', TED.find(x => x[0] === m.kim)[1]], ['Günlük sipariş', m.kim === 'yok' ? 'yok' : m.siparis + ' birim']]) : '<h2 class="b2">Kasa</h2><div class="buyuk">' + A.para(z.kasa) + '</div><p class="nt">Kasadaki para bankaya kendiliğinden gitmez, sen alırsın.</p>';
      return '<div class="pn" style="width:116rem;min-height:56rem">' + P.bas(v.ad, v.yer || '', ['Kasada', A.para(z.kasa)]) + P.sekme(['Menü', 'Depo', 'Kasa'], L.s) + '<div class="ikili" style="--s:64rem;--d:52rem"><div class="lst" data-kay="l">' + sol.join('') + '</div><div class="yn">' + sag + '</div></div></div>';
    },
    tuslar() { const m = L.s === 1 && L.v.kiler[L.i]; return [{ k: ['q', 'e'], e: 'Sekme' }, { k: ['ArrowUp', 'ArrowDown'], e: 'Seç' }, L.s === 0 ? { k: ['ArrowLeft', 'ArrowRight'], e: 'Fiyat' } : L.s === 1 ? { k: ['ArrowLeft', 'ArrowRight'], e: 'Kim getirsin' } : null, L.s === 1 ? { k: ['-', '+'], e: 'Günlük miktar', kapali: m.kim === 'yok' } : null, { k: ['k'], e: 'Kasayı al', kapali: !L.v.z.kasa }, { k: ['Backspace'], e: 'Kapat' }]; },
    tus(k) {
      const v = L.v, l = [v.menu, v.kiler, v.z.satirlar.concat(v.z.alt)][L.s], m = l[L.i], yon = k === 'ArrowRight' ? 1 : k === 'ArrowLeft' ? -1 : 0;
      if (k === 'q' || k === 'e' || k === 'Tab') { L.s = A.dongu(L.s + (k === 'q' ? -1 : 1), 3); L.i = 0; return true; } if (YON[k]) { L.i = A.dongu(L.i + YON[k], l.length); return true; }
      if (yon && L.s === 0) { m.fiyat = A.sinir(m.fiyat + yon * 5, 5, 200); A.gonder('lokanta', 'fiyat', { id: m.id, yemek: m.ad, fiyat: m.fiyat }); return true; }
      if (yon && L.s === 1) { m.kim = TED[A.dongu(TED.findIndex(x => x[0] === m.kim) + yon, TED.length)][0]; if (!m.siparis) m.siparis = 40; A.gonder('lokanta', 'siparis', { id: m.id, mal: m.ad, adet: m.siparis, kim: m.kim }); return true; }
      if (L.s === 1 && /^[+=-]$/.test(k)) { m.siparis = A.sinir(m.siparis + (k === '-' ? -10 : 10), 10, m.sinir); A.gonder('lokanta', 'siparis', { id: m.id, mal: m.ad, adet: m.siparis, kim: m.kim }); return true; }
      if (k === 'k' && v.z.kasa) { const t = v.z.kasa; if (!v.sunucu) v.z.kasa = 0; A.gonder('lokanta', 'kasa', { tutar: t }); return true; }
      return false;
    },
    tikla(is, a) { if (is === 'sekme') { L.s = +a; L.i = 0; } else L.i = +a; }
  });

  /* ==== EMLAK ==== */
  let E = null, Ei = 0;
  A.ekran('emlak', {
    ac(v) { E = v; Ei = 0; }, guncelle(v) { Object.assign(E, v); },
    ciz() { const m = E.ilanlar[Ei]; return '<div class="pn" style="width:124rem;min-height:62rem">' + P.bas('Satılık mülkler', E.emlakci, ['Hesabında', A.para(E.banka)]) + '<div class="ikili" style="--s:62rem;--d:62rem"><div class="lst" data-kay="l">' + E.ilanlar.map((x, i) => P.satir({ ik: x.tur === 'dukkan' ? 'cuval' : 'anahtar', ad: x.yer, alt: x.cins, sag: A.para(x.fiyat), renk: x.fiyat > E.banka ? 'soluk' : '' }, i === Ei, 'sec:' + i)).join('') + '</div><div class="yn">' + (m.konum ? A.kesit(m.konum[0], m.konum[1], 500, 24) : '') + '<h2 class="b2">' + e(m.yer) + '</h2><p>' + e(m.oz.join('. ')) + '.</p>' + P.degerler([['Fiyat', A.para(m.fiyat)], ['İnşa hakkı', m.parca + ' parça'], ['Haftalık vergi', A.para(m.vergi) + (m.oran ? ', ' + m.oran : '')]]) + '</div></div></div>'; },
    tuslar() { const m = E.ilanlar[Ei]; return [{ k: ['ArrowUp', 'ArrowDown'], e: 'İlan' }, { k: ['g'], e: 'Gezmeye git' }, { k: ['Enter'], e: m.fiyat > E.banka ? 'Paran yetmiyor' : 'Satın al, ' + A.para(m.fiyat), tut: 1200, kapali: m.fiyat > E.banka, is() { A.gonder('emlak', 'satinal', { id: m.id, yer: m.yer, tutar: m.fiyat }); A.kapat(); } }, { k: ['Backspace'], e: 'Kapat' }]; },
    tus(k) { if (YON[k]) { Ei = A.dongu(Ei + YON[k], E.ilanlar.length); return true; } if (k === 'g') { A.gonder('emlak', 'gez', { id: E.ilanlar[Ei].id, yer: E.ilanlar[Ei].yer }); A.kapat(); return true; } return k === 'Enter'; },
    tikla(is, a) { Ei = +a; }
  });

  /* ==== İNŞA ==== parçayı oyun çizer; arayüz ölçüyü, fiyatı ve kalan hakkı gösterir */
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
  const B = A.insa = { v: null, i: 0, aci: 0, x: 0, z: 0 };
  A.ekran('insa', {
    yer: 'tam', ustunde: 1, haritasiz: 1, faresiz: 1, ac(v) { B.v = v; B.i = 0; B.aci = 0; B.x = v.x || 0; B.z = v.z || 0; }, guncelle(v) { Object.assign(B.v, v); },
    ciz() { const v = B.v, m = v.parcalar[B.i]; return '<div class="hayalet-yer"></div><div class="pn insp">' + P.bas(m.ad, v.yer, ['Fiyat', A.para(m.fiyat)]) + '<div class="gv">' + P.degerler([['Ölçü', [m.en, m.derin, m.boy].map(x => String(x).replace('.', ',')).join(' × ') + ' m']]) + '<div style="margin-top:1.6rem">' + P.cubuk('Parça', v.konan / v.sinir, v.konan + ' / ' + v.sinir) + '</div></div></div>'; },
    ciz2(s) { if (A.insaCiz) A.insaCiz(s.querySelector('.hayalet-yer'), B); },
    tuslar: () => [{ k: ['ArrowLeft', 'ArrowUp', 'ArrowDown', 'ArrowRight'], e: 'Taşı' }, { k: ['q', 'r'], e: 'Döndür' }, { k: ['Tab'], e: 'Sonraki parça' }, { k: ['Enter'], e: 'Yerine koy' }, { k: ['Backspace'], e: 'Bitir' }],
    tus(k) {
      const d = { ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1] }[k], v = B.v;
      if (d) { B.x = A.sinir(B.x + d[0] * .5, -4, 4); B.z = A.sinir(B.z + d[1] * .5, -3.5, 1.5); A.gonder('insa', 'tasi', { x: B.x, z: B.z }); return true; }
      if (k === 'q' || k === 'r') { B.aci += (k === 'q' ? 1 : -1) * Math.PI / 12; A.gonder('insa', 'dondur', { aci: B.aci }); return true; }
      if (k === 'Tab') { B.i = A.dongu(B.i + 1, v.parcalar.length); A.gonder('insa', 'parca', { ad: v.parcalar[B.i].ad }); return true; }
      if (k === 'Enter' && v.konan < v.sinir) { const m = v.parcalar[B.i]; v.konan++; A.gonder('insa', 'koy', { ad: m.ad, cisim: m.cisim, x: B.x, z: B.z, aci: B.aci, tutar: m.fiyat }); return true; }
      return false;
    }
  });

  /* ==== MESLEK SEVİYELERİ ==== */
  let M = null, Mi = 0;
  A.meslekYan = (v, x) => { const son = x.sv >= v.adlar.length; return '<h2 class="b2">' + e(x.ad) + '</h2>' + P.cubuk(v.adlar[x.sv - 1] + ', seviye ' + x.sv, son ? 1 : x.xp / x.hedef, son ? 'Son seviye' : A.sayi(x.xp) + ' / ' + A.sayi(x.hedef) + ' XP') + '<ol class="svy">' + v.adlar.map((ad, i) => '<li class="' + (i < x.sv ? 'var' : '') + '"><i>' + (i + 1) + '</i><span><b>' + e(ad) + (x.bonus && x.bonus[i] ? ', ' + e(x.bonus[i]) : '') + '</b><small>' + e(x.acilan[i]) + '</small></span></li>').join('') + '</ol>'; };
  A.ekran('meslek', {
    ac(v) { M = v; Mi = v.sec || 0; }, guncelle(v) { Object.assign(M, v); },
    ciz() { return '<div class="pn" style="width:116rem;min-height:58rem">' + P.bas('Meslekler', M.ad) + '<div class="ikili" style="--s:56rem;--d:60rem"><div class="lst" data-kay="l">' + M.isler.map((x, i) => P.satir({ ik: x.ik, ad: x.ad, alt: M.adlar[x.sv - 1], sag: x.sv + '. seviye' }, i === Mi, 'sec:' + i)).join('') + '</div><div class="yn">' + A.meslekYan(M, M.isler[Mi]) + '</div></div></div>'; },
    tuslar() { const x = M.isler[Mi]; return [{ k: ['ArrowUp', 'ArrowDown'], e: 'Meslek' }, x.sv >= M.adlar.length && x.buyuk ? { k: ['Enter'], e: x.buyuk.e } : null, { k: ['Backspace'], e: 'Kapat' }]; },
    tus(k) { if (YON[k]) { Mi = A.dongu(Mi + YON[k], M.isler.length); return true; } if (k === 'Enter') { const x = M.isler[Mi]; if (x.sv >= M.adlar.length && x.buyuk) { A.gonder('meslek', 'buyuk', { is: x.buyuk.is, meslek: x.ad }); A.kapat(); } return true; } return false; },
    tikla(is, a) { Mi = +a; }
  });

  /* ==== TAKSİ DURAĞI ==== çağrıyı seç, sayı tuşuyla taksiyi yolla */
  const D = { v: null, i: 0, sayac: 0, not: '' };
  function saniye() {
    const v = D.v; if (!v || v.sunucu) return;
    v.cagrilar.forEach(c => { c.bekle++; });
    const g = v.cagrilar.findIndex(c => c.bekle > c.sabir); if (g >= 0) { D.not = v.cagrilar[g].kim + ' beklemekten vazgeçti.'; v.cagrilar.splice(g, 1); D.i = A.sinir(D.i, 0, Math.max(0, v.cagrilar.length - 1)); }
    v.taksiler.forEach(t => { if (t.kalan > 0 && --t.kalan === 0) { const pay = Math.round(t.ucret * v.pay / 100); v.kasa += pay; D.not = t.sofor + ' döndü, durağa ' + A.para(pay) + ' kaldı.'; t.yer = ''; } });
    if (v.sirada && v.sirada.length && v.cagrilar.length < 4 && Math.random() < .16) v.cagrilar.push({ ...v.sirada.shift(), bekle: 0 });
    if (A.acik === 'durak') A.tazele();
  }
  A.ekran('durak', {
    ac(v) { D.v = v; D.i = 0; D.not = v.not || ''; clearInterval(D.sayac); D.sayac = setInterval(saniye, 1000); }, guncelle(v) { Object.assign(D.v, v); D.i = A.sinir(D.i, 0, Math.max(0, D.v.cagrilar.length - 1)); }, kapan() { clearInterval(D.sayac); },
    ciz() {
      const v = D.v;
      return '<div class="pn" style="width:124rem;min-height:54rem">' + P.bas(v.ad, 'Durak payı %' + v.pay, ['Bugünkü kasa', A.para(v.kasa)]) + '<div class="ikili" style="--s:62rem;--d:62rem"><div class="lst"><div class="grup">Çağrılar</div>' + (v.cagrilar.map((c, i) => P.satir({ ad: c.nereden + ' → ' + c.nereye, alt: c.kim + ', ' + A.sure(c.bekle) + ' bekliyor', sag: A.para(c.ucret), renk: c.bekle > c.sabir * .7 ? 'kirmizi' : '' }, i === D.i, 'sec:' + i)).join('') || '<div class="bos">Bekleyen çağrı yok.</div>') + '</div>' +
        '<div class="yn" style="padding:1rem;gap:0"><div class="grup">Taksiler</div>' + v.taksiler.map((t, n) => '<button class="st numr' + (t.sofor && !t.kalan ? '' : ' kpl') + '" data-tus="' + (n + 1) + '"><kbd>' + (n + 1) + '</kbd><span><b>' + e(t.plaka) + '</b><small>' + e(t.sofor || 'Şoför yok') + (t.npc ? ', NPC' : '') + '</small></span><em>' + (t.kalan ? A.sure(t.kalan) : t.sofor ? 'Boşta' : '') + '</em></button>').join('') + '<p class="nt" style="margin-top:auto;padding:1rem 1.8rem">' + e(D.not) + '</p></div></div></div>';
    },
    tuslar: () => [{ k: ['ArrowUp', 'ArrowDown'], e: 'Çağrı' }, { k: ['1'], y: '1–' + D.v.taksiler.length, e: 'Taksiyi yolla' }, { k: ['ArrowLeft', 'ArrowRight'], e: 'Durak payı' }, { k: ['Backspace'], e: 'Kapat' }],
    tus(k) {
      const v = D.v, n = v.cagrilar.length;
      if (YON[k]) { if (n) D.i = A.dongu(D.i + YON[k], n); return true; }
      if (k === 'ArrowLeft' || k === 'ArrowRight') { v.pay = A.sinir(v.pay + (k === 'ArrowLeft' ? -5 : 5), 10, 40); D.not = v.pay > 30 ? 'Şoförler %30 üstünde başka durağa bakar.' : ''; A.gonder('durak', 'pay', { pay: v.pay }); return true; }
      if (/^[1-9]$/.test(k)) {
        const t = v.taksiler[k - 1], c = v.cagrilar[D.i]; if (!t) return true;
        if (!t.sofor) D.not = 'Bu taksinin şoförü yok. Telefondan iş ilanı ver.'; else if (t.kalan) D.not = t.sofor + ' yolda.'; else if (!c) D.not = 'Bekleyen çağrı yok.';
        else { A.gonder('durak', 'yolla', { plaka: t.plaka, kim: c.kim, id: c.id }); if (!v.sunucu) { t.kalan = c.sure; t.ucret = c.ucret; t.yer = c.nereye; v.cagrilar.splice(D.i, 1); D.i = A.sinir(D.i, 0, Math.max(0, v.cagrilar.length - 1)); } D.not = t.sofor + ' çağrıya çıktı.'; }
        return true;
      }
      return false;
    },
    tikla(is, a) { D.i = +a; }
  });

  /* ==== İLK ADIMLAR ==== yeni oyuncunun yapılacakları ve soyulma koruması */
  let R = null, Ri = 0;
  const siradaki = () => Math.max(0, R.duraklar.findIndex(d => !d.tamam));
  A.ekran('tur', {
    ac(v) { R = v; Ri = siradaki(); }, guncelle(v) { Object.assign(R, v); Ri = siradaki(); },
    ciz() { const s = R.duraklar[Ri]; return '<div class="pn" style="width:112rem;min-height:54rem">' + P.bas('İlk adımlar', '', R.koruma > 0 ? ['Soyulma koruması', A.saatDk(R.koruma)] : '') + '<div class="ikili" style="--s:58rem;--d:54rem"><div class="lst">' + R.duraklar.map((d, i) => P.satir({ ik: d.ik, ad: d.ad, alt: d.baslik, sag: d.tamam ? 'Tamam' : d.dk + ' dk', renk: d.tamam ? 'yesil' : 'soluk' }, i === Ri, 'sec:' + i)).join('') + '</div><div class="yn"><h2 class="b2">' + e(s.baslik) + '</h2><p>' + e(s.ne) + '</p>' + P.degerler([['Karşılığı', s.al]]) + (s.tus ? '<p class="nt"><kbd>' + e(s.tus[0]) + '</kbd> ' + e(s.tus[1]) + '</p>' : '') + '<p class="nt" style="margin-top:auto">Suç işlersen koruma o an biter.</p></div></div></div>'; },
    tuslar: () => [{ k: ['ArrowUp', 'ArrowDown'], e: 'Seç' }, { k: ['Enter'], e: 'Yolu göster', kapali: R.duraklar[Ri].tamam }, { k: ['Backspace'], e: 'Kapat' }],
    tus(k) { if (YON[k]) { Ri = A.dongu(Ri + YON[k], R.duraklar.length); return true; } if (k === 'Enter') { const d = R.duraklar[Ri]; if (!d.tamam) { A.gonder('tur', 'git', { durak: d.ad, sira: Ri + 1 }); A.kapat(); } return true; } return false; },
    tikla(is, a) { Ri = +a; }
  });
})();
