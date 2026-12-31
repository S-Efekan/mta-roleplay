/* Yeraltı: gürültü ve savaş göstergesi, bölge haritası, aklama, çete kurma.
   Bu ekranlar yalnız sunucu izin verince açılır; bölge verisi legal oyuncuya hiç gönderilmez. */
(function () {
  'use strict';
  const A = Arayuz, e = A.e, P = A.parca, YON = { ArrowUp: -1, ArrowDown: 1 };

  /* gosterge({gurultu: 0.4}) ya da {v: 0.4, ihbar: true} */
  A.gostergeEk('gurultu', g => { if (g == null || g === false) return ''; const v = A.sinir(+(g.v == null ? g : g.v) || 0, 0, 1), ih = g.ihbar || v >= 1; return '<div class="gurultu' + (ih ? ' ihbar' : '') + '"><p class="kontur">' + (ih ? 'Biri 112’yi aradı' : 'Gürültü') + '</p><div class="cb" style="--v:' + v + ';--r:' + (v > .7 ? 'var(--kirmizi)' : v > .4 ? 'var(--sari)' : 'var(--yazi)') + '"><i></i></div></div>'; });
  /* gosterge({savas: {bolge, tutulan, gereken, durum, biz: {ad, renk, kisi: [1,0,…] ya da sayı}, onlar: {…}}}) */
  const say = k => Array.isArray(k) ? k.filter(Boolean).length : +k || 0;
  A.gostergeEk('savas', s => !s ? '' : '<div class="savas"><div class="kontur sv"><span><b>' + e(s.biz.ad) + '</b>' + say(s.biz.kisi) + ' kişi</span><strong>' + e(s.bolge) + '</strong><span><b>' + e(s.onlar.ad) + '</b>' + say(s.onlar.kisi) + ' kişi</span></div><div class="cb" style="--v:' + A.sinir(s.tutulan / s.gereken, 0, 1) + ';--r:' + e(s.biz.renk) + '"><i></i></div><p class="kontur">' + e(s.durum || A.sure(s.gereken - s.tutulan) + ' daha tut') + '</p></div>');

  /* ==== BÖLGE HARİTASI ==== bölge: { ad, sahip, kisi, koruma, sekil: [[x, y], …] } dünya koordinatı; şekli verilmeyen mahalle adından bulunur */
  const B = {
    'Ganton': 'M522 932L522 708L932 708L932 932Z', 'Idlewood': 'M112 932L112 529L424 529L424 574L522 574L522 932Z', 'Jefferson': 'M424 529L296 529L296 430L356 430L356 206L485 206L485 234L581 234L581 452L566 452L566 574L424 574Z',
    'Glen Park': 'M112 529L112 53L294 53L294 180L356 180L356 430L296 430L296 529Z', 'East Los Santos': 'M566 574L566 452L581 452L581 215L881 215L881 534L932 534L932 708L522 708L522 574Z', 'Las Colinas': 'M485 206L356 206L356 180L294 180L294 0L426 0L426 14L581 14L581 25L1259 25L1259 200L1047 200L1047 215L581 215L581 234L485 234Z',
    'Willowfield': 'M389 1259L270 1259L270 932L1003 932L1003 1139L624 1139L624 1175L501 1175L501 1310L389 1310Z', 'Playa del Seville': 'M1003 1206L1003 932L1259 932L1259 1206Z'
  };
  const MRK = { 'Jefferson': [2168, 1272], 'Las Colinas': [2500, 1038], 'Willowfield': [2250, 1960], 'East Los Santos': [2440, 1390] };
  const M = { v: null, i: 0, ilan: null }, bol = () => M.v.bolgeler[M.i];
  const sekil = b => b.sekil ? b.sekil.map(p => [p[0], -p[1]]) : (B[b.ad] || '').match(/-?\d+ -?\d+/g).map(q => { const [x, y] = q.split(' ').map(Number); return [x + 1700, y + 920]; });
  const orta = b => MRK[b.ad] && !b.sekil ? MRK[b.ad] : (s => [(Math.min(...s.map(p => p[0])) + Math.max(...s.map(p => p[0]))) / 2, (Math.min(...s.map(p => p[1])) + Math.max(...s.map(p => p[1]))) / 2])(sekil(b));
  const sartlar = () => { const v = M.v, s = bol(); return v.sartlar || [['Savaş saati, 20:00 ile 01:00 arası', !!v.saatte], ['Çeteden en az 5 kişi çevrimiçi', v.cevrimici >= 5], ['Kasada 5.000\u00a0$', v.kasa >= 5000], ['Bugün başka saldırı yapmadınız', !v.saldirdi], ['Bölge korumada değil', !s.koruma, s.koruma ? s.koruma + ' saat kaldı' : ''], ['Sahibinden en az 4 kişi çevrimiçi', s.sahip == null || s.kisi >= 4]]; };
  A.ekran('harita', {
    ac(v) { M.v = v; M.i = Math.max(0, v.bolgeler.findIndex(b => b.ad === v.sec)); M.ilan = null; }, guncelle(v) { Object.assign(M.v, v); },
    ciz() {
      const v = M.v, s = bol(), biz = s.sahip === v.biz, hep = v.bolgeler.flatMap(sekil), X = hep.map(p => p[0]), Y = hep.map(p => p[1]), x0 = Math.min(...X) - 60, y0 = Math.min(...Y) - 60, en = Math.max(...X) + 60 - x0, by = Math.max(...Y) + 60 - y0, pt = Math.max(en, by) / 1000;
      return '<div class="pn" style="width:146rem;height:86rem">' + P.bas('Bölgeler', v.ceteler[v.biz] ? v.ceteler[v.biz].ad : '', v.kasa != null ? ['Çete kasası', A.para(v.kasa)] : '') + '<div class="ikili" style="--s:94rem;--d:52rem"><svg class="bolm" viewBox="' + [x0, y0, en, by].join(' ') + '" preserveAspectRatio="xMidYMid slice"><image href="' + (A.haritaYolu || '../harita/genel.png') + '" x="-3000" y="-3000" width="6000" height="6000"/>' +
        v.bolgeler.map((b, i) => '<path data-e="sec:' + i + '" d="M' + sekil(b).map(p => p.join(' ')).join('L') + 'Z" fill="' + (b.sahip == null ? '#8a9198' : e(v.ceteler[b.sahip].renk)) + '" fill-opacity="' + (i === M.i ? .72 : .46) + '" stroke="' + (i === M.i ? '#fff' : '#0e1012') + '" stroke-width="' + (i === M.i ? 6 : 3) * pt + '" stroke-linejoin="round"/>').join('') + '<path d="M' + sekil(s).map(p => p.join(' ')).join('L') + 'Z" fill="none" stroke="#fff" stroke-width="' + 7 * pt + '" stroke-linejoin="round"/>' +
        v.bolgeler.map(b => { const o = orta(b); return '<text x="' + o[0] + '" y="' + o[1] + '" text-anchor="middle" font-size="' + 29 * pt + '" font-weight="700" fill="#fff" stroke="#0e1012" stroke-width="' + 7 * pt + '" stroke-linejoin="round" paint-order="stroke" pointer-events="none">' + e(b.ad) + (b.koruma ? '<tspan x="' + o[0] + '" dy="1.15em" font-weight="500" font-size="' + 24 * pt + '">korumada</tspan>' : '') + '</text>'; }).join('') + '</svg>' +
        '<div class="yn"><div><h2 class="b2">' + e(s.ad) + '</h2><p class="drm" style="color:' + (s.sahip == null ? 'var(--soluk)' : e(v.ceteler[s.sahip].renk)) + '"><span style="color:var(--yazi)">' + (s.sahip == null ? 'Sahipsiz' : biz ? 'Bizim' : e(v.ceteler[s.sahip].ad)) + '</span></p></div>' + P.degerler([['Savaş saatinde gelir', s.gelir || 'Saatte 300 $'], ['Satıştan pay', s.pay || '%10'], ['Sahibinden çevrimiçi', s.sahip == null ? 'Yok' : s.kisi + ' kişi']]) +
        (M.ilan ? '<p class="uy">' + e(M.ilan.ad) + ' için saldırı ' + e(v.baslar) + ' saatinde.</p>' : biz ? '<p class="nt">Saldırı ilan edilirse bir saat önceden telefonuna mesaj gelir.</p>' : '<div><h3>Saldırmak için</h3>' + P.sartlar(sartlar()) + '</div>') + '</div></div></div>';
    },
    tuslar() { const b = bol(), biz = b.sahip === M.v.biz; return [{ k: ['ArrowLeft', 'ArrowUp', 'ArrowDown', 'ArrowRight'], e: 'Bölge' }, { k: ['Enter'], e: 'Saldırı ilan et, 5.000\u00a0$', tut: 1400, kapali: biz || !!M.ilan || !sartlar().every(x => x[1]), is() { M.ilan = b; if (!M.v.sunucu) M.v.kasa -= 5000; A.gonder('harita', 'ilan', { bolge: b.ad, id: b.id, saat: M.v.baslar }); } }, { k: ['Backspace'], e: 'Kapat' }]; },
    tus(k) {
      const yon = { ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1] }[k]; if (!yon) { if (k === 'j') { A.kapat(); return true; } return k === 'Enter'; }
      const a = orta(bol()); let en = null;
      M.v.bolgeler.forEach((b, i) => { if (i === M.i) return; const q = orta(b), d = [q[0] - a[0], q[1] - a[1]], il = d[0] * yon[0] + d[1] * yon[1], yn = Math.abs(d[0] * yon[1]) + Math.abs(d[1] * yon[0]); if (il < 40) return; const u = il + yn * 1.8; if (!en || u < en.u) en = { u, i }; });
      if (en) M.i = en.i; return true;
    },
    tikla(is, a) { M.i = +a; }
  });

  /* ==== AKLAMA ==== */
  const K = { v: null, i: 0, t: 0 }, enCok = () => Math.max(0, Math.min(K.v.yollar[K.i].sinir, Math.floor(K.v.kara / 500) * 500));
  A.ekran('aklama', {
    ac(v) { K.v = v; K.i = 0; K.t = Math.min(enCok(), 5000); }, guncelle(v) { Object.assign(K.v, v); K.t = Math.min(K.t, enCok()); },
    ciz() { const v = K.v, y = v.yollar[K.i], kes = K.t * y.oran / 100; return '<div class="pn" style="width:116rem">' + P.bas('Para aklama', '', ['Kirli paran', A.para(v.kara)]) + '<div class="ikili" style="--s:62rem;--d:54rem"><div class="lst">' + v.yollar.map((x, i) => P.satir({ ad: x.ad, alt: x.kural, sag: '%' + x.oran + ' kesinti', kapali: x.kapali }, i === K.i, 'sec:' + i)).join('') + '</div><div class="yn"><div class="msat"><h2 class="b2">' + e(y.ad) + '</h2></div>' + P.miktar(K.t) + '<div class="kt">' + P.degerler([['Kesilen', A.para(kes), 'kirmizi'], ['Eline geçen', A.para(K.t - kes), 'yesil']]) + '</div><p class="nt">' + e(y.risk) + '</p></div></div></div>'; },
    tuslar() { const y = K.v.yollar[K.i]; return [{ k: ['ArrowUp', 'ArrowDown'], e: 'Yol' }, { k: ['ArrowLeft', 'ArrowRight'], e: 'Tutar' }, { k: ['Enter'], e: y.eylem + ', ' + A.para(K.t), tut: 1100, kapali: !K.t || !!y.kapali, is() { if (!K.v.sunucu) K.v.kara -= K.t; A.gonder('aklama', y.is, { yol: y.ad, tutar: K.t, kalan: K.t - K.t * y.oran / 100 }); A.kapat(); } }, { k: ['Backspace'], e: 'Vazgeç' }]; },
    tus(k) { if (YON[k]) { K.i = A.dongu(K.i + YON[k], K.v.yollar.length); K.t = enCok(); return true; } if (k === 'ArrowLeft' || k === 'ArrowRight') { K.t = A.sinir(K.t + (k === 'ArrowLeft' ? -500 : 500), Math.min(500, enCok()), enCok()); return true; } return k === 'Enter'; },
    tikla(is, a) { if (is === 'sec') { K.i = +a; K.t = enCok(); } else this.tus(is === 'az' ? 'ArrowLeft' : 'ArrowRight'); }
  });

  /* ==== ÇETE KURMA ==== beş kurucunun onayı gerekir */
  const C = { v: null, renk: 0, yaz: false, ad: '' }, RENK = ['#d8382a', '#2f6fd6', '#2f9a50', '#e6a700', '#8b45ad', '#e8e6df'];
  A.ekran('cete', {
    ac(v) { C.v = v; C.renk = v.renk || 0; C.yaz = !v.ad; C.ad = v.ad || ''; }, guncelle(v) { Object.assign(C.v, v); }, yaziyor: () => C.yaz,
    ciz() { const v = C.v; return '<div class="pn" style="width:100rem">' + P.bas('Çete kur', 'Haftalık aidat 10.000 $, en çok 16 üye', ['Senin payın', A.para(v.pay || 30000)]) + '<div class="gv" style="flex:none">' + A.alan('Adı', '<span style="color:' + (C.yaz ? 'inherit' : RENK[C.renk]) + '">' + e(C.ad) + '</span>' + (C.yaz ? '<i class="imlec"></i>' : ''), C.yaz, 'ad:') + '<div class="rnk"><span>Rengi</span><div>' + RENK.map((r, i) => '<button data-e="renk:' + i + '" class="' + (i === C.renk ? 'sec' : '') + '" style="--c:' + r + '" aria-label="Renk ' + (i + 1) + '"></button>').join('') + '</div></div></div><div class="grup" style="padding-left:2.8rem">Kurucular</div><div class="lst" style="padding-top:0">' + v.kurucular.map(k => { const y = k.sart.find(s => !s[1]); return P.satir({ yuz: k.yuz, ad: k.ad, alt: y ? 'Eksik: ' + y[0] : 'Şartları tamam', sag: k.ben ? 'Sen' : k.basti ? 'Onayladı' : 'Bekleniyor', renk: k.basti ? 'yesil' : 'soluk' }, false, 'yok:'); }).join('') + '</div></div>'; },
    tuslar() { if (C.yaz) return [{ k: ['Enter'], e: 'Tamam' }]; const hazir = C.v.kurucular.every(k => (k.basti || k.ben) && k.sart.every(s => s[1])); return [{ k: ['n'], e: 'Adı değiştir' }, { k: ['ArrowLeft', 'ArrowRight'], e: 'Renk' }, { k: ['Enter'], e: 'Kur, ' + A.para(C.v.pay || 30000), tut: 1600, kapali: !hazir || C.ad.trim().length < 3, is() { A.gonder('cete', 'kur', { ad: C.ad.trim(), renk: RENK[C.renk], tutar: C.v.pay || 30000 }); A.kapat(); } }, { k: ['Backspace'], e: 'Vazgeç' }]; },
    tus(k) {
      if (C.yaz) { if (k === 'Enter' || k === 'Escape') { C.ad = C.ad.trim() || C.v.ad || ''; C.yaz = false; } else if (k === 'Backspace') C.ad = C.ad.slice(0, -1); else if (k.length === 1 && C.ad.length < 16 && /[\p{L}\d .-]/u.test(k)) C.ad += C.ad ? k : k.toLocaleUpperCase('tr'); return true; }
      if (k === 'n') { C.yaz = true; return true; } if (k === 'ArrowLeft' || k === 'ArrowRight') { C.renk = A.dongu(C.renk + (k === 'ArrowLeft' ? -1 : 1), RENK.length); return true; } return k === 'Enter';
    },
    tikla(is, a) { if (is === 'renk') C.renk = +a; if (is === 'ad') C.yaz = true; }
  });
})();
