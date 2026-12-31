/* Yeraltı: kilit açma ve gürültü, mukavva bölge haritası, savaş göstergesi, aklama, çete kuruluşu.
   Bu dosyadaki ekranlar yalnız sunucu "yeraltı" iznini verince açılır; bölge verisi legal oyuncuya hiç gönderilmez. */
(function () {
  'use strict';
  const A = Arayuz, e = A.e;
  /* Keçeli kalem titremesi: aynı tohum her çizimde aynı çizgiyi verir */
  const tohum = s => () => (s = (s * 16807) % 2147483647) / 2147483647;

  /* ==== GÜRÜLTÜ ==== gürültü arttıkça komşu apartmanda ışıklar yanar, hepsi yanınca biri 112'yi arar */
  A.gostergeEk('gurultu', g => {
    if (!g) return '';
    const n = 16, yan = Math.round(A.sinir(g.v, 0, 1) * n), sira = [5, 12, 2, 9, 14, 7, 0, 10, 3, 15, 6, 11, 1, 8, 13, 4];
    let s = '<path d="M0-4h620v122l-14 12H14L0 118z" fill="#14161b" stroke="#000" stroke-width="3"/><path d="M0 118h620" stroke="#2a2d35" stroke-width="3"/>';
    for (let i = 0; i < n; i++) {
      const x = 22 + (i % 8) * 73, y = 12 + (i > 7 ? 54 : 0), on = sira.indexOf(i) < yan, son = on && sira.indexOf(i) === yan - 1 && yan > 8;
      s += '<rect class="' + (on ? 'pen' : '') + '" x="' + x + '" y="' + y + '" width="54" height="40" fill="' + (on ? '#ffd67a' : '#262a34') + '"/><path d="M' + (x + 27) + ' ' + y + 'v40M' + x + ' ' + (y + 20) + 'h54" stroke="#14161b" stroke-width="3"/>' + (son || (g.ihbar && on && i % 5 === 0) ? '<path d="M' + (x + 14) + ' ' + (y + 40) + 'v-8q0-8 9-9a8 8 0 1 1 8 0q9 1 9 9v8z" fill="#14161b"/>' : '');
    }
    const m = g.ihbar ? 'Biri 112’yi aradı' : yan === 0 ? 'Mahalle uyuyor' : yan < 6 ? 'Birkaç ışık yandı' : yan < 11 ? 'Komşular uyandı' : 'Perdeden bakan var';
    return '<div class="gurultu' + (g.ihbar ? ' ihbar' : '') + '"><svg viewBox="0 0 620 134">' + s + '</svg><p class="kontur">' + m + '</p></div>';
  });

  /* ==== KİLİT ==== pim ile üst pimin arası çizgiye gelince bırak. Fazla kaldırırsan takırdar. */
  const L = { p: 0, i: 0, kal: false, kur: [], hedef: [], don: 0, not: '', raf: 0, son: 0, hak: 0 };
  const PX = i => 236 + i * 92, KES = 168;
  A.ekran('kilit', {
    yer: 'tam',
    ac(v) { Object.assign(L, { p: 0, i: 0, kal: false, kur: [], don: 0, not: 'Üst pimle alt pimin arasını kesik çizgiye getir, bırak.', hak: v.maymuncuk || 3, hedef: v.pimler || [.42, .7, .3, .58, .82] }); cancelAnimationFrame(L.raf); L.son = performance.now(); const dn = t => { const d = Math.min(.05, (t - L.son) / 1000); L.son = t; if (L.kal) L.p = Math.min(1.12, L.p + d * .62); else L.p = Math.max(0, L.p - d * 3); if (L.kur.length === 5 && L.don < 1) { L.don = Math.min(1, L.don + d * 2.2); if (L.don === 1) { A.gonder('kilit', 'cozuldu', {}); A.kapat(); return; } } oynat(); L.raf = requestAnimationFrame(dn); }; L.raf = requestAnimationFrame(dn); },
    kapan() { cancelAnimationFrame(L.raf); },
    ciz() {
      let s = '<defs><linearGradient id="pir" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#e9c46a"/><stop offset=".5" stop-color="#c79a3a"/><stop offset="1" stop-color="#8d6a21"/></linearGradient><linearGradient id="cel" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#aeb6bb"/><stop offset="1" stop-color="#5d666c"/></linearGradient></defs>' +
        '<path d="M120 20h600q26 0 26 26v288q0 26-26 26H120q-26 0-26-26V46q0-26 26-26z" fill="url(#cel)" stroke="#23282c" stroke-width="5"/><path d="M94 ' + KES + 'h652v146H94z" fill="url(#pir)" stroke="#5a4313" stroke-width="4"/><path d="M60 ' + (KES + 18) + 'h40v110H60z" fill="url(#pir)" stroke="#5a4313" stroke-width="4"/>';
      for (let i = 0; i < 5; i++) s += '<path d="M' + (PX(i) - 25) + ' 44h50v' + (KES + 78 - 44) + 'h-50z" fill="#1b1e21"/>';
      s += '<path d="M60 ' + (KES + 78) + 'h640v36H60z" fill="#1b1e21"/>';
      for (let i = 0; i < 5; i++) s += '<g data-pim="' + i + '"><path data-yay stroke="#cfd5d8" stroke-width="4" fill="none"/><rect data-ust x="' + (PX(i) - 21) + '" width="42" height="46" rx="5" fill="#9aa4aa" stroke="#2d3438" stroke-width="3"/><path data-alt fill="#f0cf7c" stroke="#5a4313" stroke-width="3"/></g>';
      s += '<path d="M94 ' + KES + 'h652" stroke="#fff" stroke-width="4" stroke-dasharray="16 10"/><path data-may d="M0 0" fill="none" stroke="#dfe5e8" stroke-width="13" stroke-linecap="round" stroke-linejoin="round"/>';
      return '<div class="kilit-yer"><svg viewBox="0 0 840 400">' + s + '</svg><p class="kontur">' + e(L.not) + '</p></div>';
    },
    ciz2: oynat,
    tuslar: () => [{ k: ['ArrowUp'], e: 'Pimi kaldır, bırakınca oturur' }, { k: ['ArrowLeft', 'ArrowRight'], e: 'Pim seç' }, { k: ['Backspace'], e: 'Vazgeç' }],
    tus(k) {
      if (L.kur.length === 5) return true;
      if (k === 'ArrowUp') { L.kal = !L.kur.includes(L.i); return true; }
      if (k === 'ArrowLeft' || k === 'ArrowRight') { L.i = A.dongu(L.i + (k === 'ArrowLeft' ? -1 : 1), 5); L.p = 0; return true; }
      return false;
    },
    birak(k) {
      if (k !== 'ArrowUp' || !L.kal) return; L.kal = false; const f = L.p - L.hedef[L.i]; L.p = 0; /* yay pimi hemen indirir */
      if (Math.abs(f) < .085) { L.kur.push(L.i); L.not = ['İlki oturdu.', 'İki tamam.', 'Üç.', 'Bir pim kaldı.', 'Açıldı.'][L.kur.length - 1]; L.p = 0; for (let j = 0; j < 5; j++) if (!L.kur.includes(j)) { L.i = j; break; } }
      else if (f > 0) { L.hak--; L.not = L.hak > 0 ? 'Fazla kaldırdın, takırdadı. Maymuncuk eğildi.' : 'Maymuncuk kırıldı.'; A.gonder('kilit', 'takirti', { hak: L.hak }); if (L.hak <= 0) { A.gonder('kilit', 'kirildi', {}); A.kapat(); return; } }
      else L.not = 'Erken bıraktın, pim geri düştü.';
      A.tazele();
    }
  });
  function oynat() {
    const g = document.querySelectorAll('[data-pim]'); if (!g.length) return;
    g.forEach((x, i) => {
      const t = L.hedef[i], kur = L.kur.includes(i), p = kur ? t : i === L.i ? L.p : 0, dip = KES + 80, yuk = dip - (p * 78), boy = 80 - t * 78 + 0; /* alt pim boyu: hedefte tepesi çizgide */
      const tepe = yuk - boy, X = PX(i), us = kur ? KES - 50 : tepe - 48;
      x.querySelector('[data-alt]').setAttribute('d', 'M' + (X - 21) + ' ' + tepe + 'h42V' + (yuk - 12) + 'L' + X + ' ' + (yuk + 8) + 'L' + (X - 21) + ' ' + (yuk - 12) + 'z');
      x.querySelector('[data-ust]').setAttribute('y', us);
      let d = 'M' + (X - 14) + ' 46'; const a = us - 46; for (let j = 1; j <= 7; j++) d += 'L' + (X + (j % 2 ? 14 : -14)) + ' ' + (46 + a * j / 7).toFixed(1);
      x.querySelector('[data-yay]').setAttribute('d', d);
      x.style.opacity = kur || i === L.i ? 1 : .62;
    });
    const X = PX(L.i), y = KES + 96 - L.p * 78; document.querySelector('[data-may]').setAttribute('d', L.kur.length === 5 ? 'M0 0' : 'M-60 ' + (KES + 104) + 'L' + (X - 34) + ' ' + (KES + 104) + 'L' + X + ' ' + y);
  }

  /* ==== BÖLGE HARİTASI ==== sınırlar oyunun kendi mahalle sınırları, elle çizilmiş gibi */
  const B = {
    'Ganton': ['727 826', 'M522 932L522 708L932 708L932 932Z'], 'Idlewood': ['300 748', 'M112 932L112 529L424 529L424 574L522 574L522 932Z'], 'Jefferson': ['452 352', 'M424 529L296 529L296 430L356 430L356 206L485 206L485 234L581 234L581 452L566 452L566 574L424 574Z'],
    'Glen Park': ['214 318', 'M112 529L112 53L294 53L294 180L356 180L356 430L296 430L296 529Z'], 'East Los Santos': ['738 470', 'M566 574L566 452L581 452L581 215L881 215L881 534L932 534L932 708L522 708L522 574Z'], 'Las Colinas': ['800 118', 'M485 206L356 206L356 180L294 180L294 0L426 0L426 14L581 14L581 25L1259 25L1259 200L1047 200L1047 215L581 215L581 234L485 234Z'],
    'Willowfield': ['620 1042', 'M389 1259L270 1259L270 932L1003 932L1003 1139L624 1139L624 1175L501 1175L501 1310L389 1310Z'], 'Playa del Seville': ['1131 1078', 'M1003 1206L1003 932L1259 932L1259 1206Z']
  };
  const YAN = [['El Corona', '132 1100', 'M270 1259L0 1259L0 922L270 932Z'], ['East Beach', '1120 640', 'M932 473L1047 473L1047 200L1259 200L1259 932L932 932Z'], ['Los Flores', '966 330', 'M881 534L881 215L1047 215L1047 473L932 473L932 534Z'], ['Ocean Docks', '900 1262', 'M501 1175L624 1175L624 1139L1003 1139L1003 1206L1259 1206L1259 1310L501 1310Z']];
  const nokta = d => d.match(/-?\d+ -?\d+/g).map(q => q.split(' ').map(Number));
  function kalem(d, s, t) { /* köşeli sınırı elle çizilmiş iki kat çizgiye çevirir */
    const r = tohum(s), k = nokta(d); let o = '';
    for (let kat = 0; kat < (t || 2); kat++) k.forEach((a, i) => { const b = k[(i + 1) % k.length], j = () => (r() - .5) * 9, u = Math.hypot(b[0] - a[0], b[1] - a[1]) / 60 + 3, dx = Math.sign(b[0] - a[0]) * u, dy = Math.sign(b[1] - a[1]) * u; o += 'M' + (a[0] - dx + j()).toFixed(1) + ' ' + (a[1] - dy + j()).toFixed(1) + 'Q' + ((a[0] + b[0]) / 2 + j()).toFixed(1) + ' ' + ((a[1] + b[1]) / 2 + j()).toFixed(1) + ' ' + (b[0] + dx + j()).toFixed(1) + ' ' + (b[1] + dy + j()).toFixed(1); });
    return o;
  }
  function tarama(d, s) { const r = tohum(s + 9), k = nokta(d), x0 = Math.min(...k.map(q => q[0])), x1 = Math.max(...k.map(q => q[0])), y0 = Math.min(...k.map(q => q[1])), y1 = Math.max(...k.map(q => q[1])), h = y1 - y0; let o = ''; for (let x = x0 - h * .7; x < x1; x += 23 + r() * 5) o += 'M' + (x + r() * 6).toFixed(0) + ' ' + (y1 + 6) + 'L' + (x + h * .7 + r() * 10).toFixed(0) + ' ' + (y0 - 6); return o; }
  A.kalem = kalem; A.tohum = tohum;
  const M = { v: null, i: 0, ilan: null };
  const bol = () => M.v.bolgeler[M.i];
  function sartlar() {
    const v = M.v, b = bol(), biz = v.bolgeler.filter(x => x.sahip === v.biz).length;
    return [['Saat 19.00 ile 23.00 arası', v.saatte], ['En az 4 kişi çevrimiçi, şu an ' + v.cevrimici, v.cevrimici >= 4], ['Çete kasasında 5.000\u00a0$, var ' + A.para(v.kasa), v.kasa >= 5000], ['Bugünkü saldırı hakkı', !v.saldirdi && !M.ilan], ['En çok 3 bölge, elinizde ' + biz, biz < 3], b.koruma ? ['Korumada, ' + b.koruma + ' saat daha', false] : null].filter(Boolean);
  }
  A.ekran('harita', {
    ac(v) { M.v = v; M.i = Math.max(0, v.bolgeler.findIndex(b => b.ad === v.sec)); M.ilan = null; },
    ciz() {
      const v = M.v, s = bol(), biz = s.sahip === v.biz, C = i => v.ceteler[i].renk; let g = '';
      YAN.forEach((y, i) => { g += '<path d="' + kalem(y[2], 77 + i, 1) + '" fill="none" stroke="#3d3022" stroke-width="3.500" opacity=".5"/><text x="' + y[1].split(' ')[0] + '" y="' + y[1].split(' ')[1] + '" text-anchor="middle" font-size="38" fill="#3d3022" opacity=".75">' + y[0] + '</text>'; });
      v.bolgeler.forEach((b, i) => { const [, d] = B[b.ad]; g += '<g class="bol" data-e="sec:' + i + '"><path d="' + d + '" fill="#000" fill-opacity="0"/>' + (b.sahip != null ? '<g clip-path="url(#kb' + i + ')"><path d="' + tarama(d, 5 + i) + '" stroke="' + C(b.sahip) + '" stroke-width="13" stroke-opacity=".62" fill="none" stroke-linecap="round"/></g>' : '') + '<path d="' + kalem(d, 31 + i * 7) + '" fill="none" stroke="#1a1613" stroke-width="6.500" stroke-linecap="round"/></g>'; });
      g += '<path d="' + kalem(B[s.ad][1], 400 + M.i) + '" fill="none" stroke="#fff" stroke-width="11" stroke-linecap="round"/>';
      v.bolgeler.forEach(b => { const [x, y] = B[b.ad][0].split(' ').map(Number), ad = b.ad.split(' '), iki = b.ad.length > 11 && b.ad !== 'Las Colinas', l = iki ? [ad.slice(0, -1).join(' '), ad[ad.length - 1]] : [b.ad]; g += '<g pointer-events="none" font-size="' + (b.ad === 'Glen Park' || b.ad === 'Jefferson' ? 50 : 66) + '" text-anchor="middle" fill="#fff" stroke="#1a1613" stroke-width="13" stroke-linejoin="round" paint-order="stroke" transform="rotate(-3 ' + x + ' ' + y + ')">' + l.map((q, i) => '<text x="' + x + '" y="' + (y + i * 60 - (iki ? 22 : 0)) + '">' + q + '</text>').join('') + '</g>'; if (b.koruma) g += '<g transform="translate(' + (x - 22) + ' ' + (y + (iki ? 62 : 24)) + ') scale(1.5)" pointer-events="none"><path d="M5 14V9a9 9 0 0 1 18 0v5h2v16H3V14zm4 0h10V9a5 5 0 0 0-10 0z" fill="#fff" stroke="#1a1613" stroke-width="3" paint-order="stroke" fill-rule="evenodd"/></g>'; });
      if (M.ilan) { /* bizden hedefe keçeli ok, yanına saat */
        const [x, y] = B[M.ilan.ad][0].split(' ').map(Number), b = v.bolgeler.filter(q => q.sahip === v.biz).map(q => B[q.ad][0].split(' ').map(Number)).sort((a, c) => Math.hypot(a[0] - x, a[1] - y) - Math.hypot(c[0] - x, c[1] - y))[0];
        const u = Math.hypot(x - b[0], y - b[1]), ux = (x - b[0]) / u, uy = (y - b[1]) / u, s = b[0] - uy * 200 < 1200 ? 1 : -1, nx = -uy * s, ny = ux * s, p0 = [b[0] + nx * 210, b[1] + ny * 210], p1 = [x + nx * 118 - ux * 10, y + ny * 118 - uy * 10], c = [(p0[0] + p1[0]) / 2 + nx * 90, (p0[1] + p1[1]) / 2 + ny * 90], du = Math.hypot(p1[0] - c[0], p1[1] - c[1]), dx = (p1[0] - c[0]) / du, dy = (p1[1] - c[1]) / du, f = (k, m) => (p1[0] - dx * k + dy * m).toFixed(0) + ' ' + (p1[1] - dy * k - dx * m).toFixed(0);
        g += '<g stroke="' + C(v.biz) + '" stroke-width="19" fill="none" stroke-linecap="round" stroke-linejoin="round" pointer-events="none"><path class="ok-cizgi" pathLength="1" d="M' + p0.map(Math.round).join(' ') + 'Q' + c.map(Math.round).join(' ') + ' ' + p1.map(Math.round).join(' ') + '"/><path d="M' + f(52, 40) + 'L' + p1.map(Math.round).join(' ') + 'L' + f(58, -38) + '"/></g><text x="' + x + '" y="' + (y + 78) + '" text-anchor="middle" style="font-family:Kalam;font-weight:700" font-size="66" fill="' + C(v.biz) + '" stroke="#f4f1e6" stroke-width="12" paint-order="stroke" pointer-events="none">' + e(v.baslar) + '</text>';
      }
      const sr = sartlar();
      return '<div class="yharita"><div class="mukavva"><i class="koli" style="left:-2rem;top:3rem;width:11rem;height:4rem;transform:rotate(-41deg)"></i><i class="koli" style="right:-2rem;bottom:3rem;width:11rem;height:4rem;transform:rotate(-38deg)"></i><svg viewBox="-20 -14 1300 1340"><defs>' + v.bolgeler.map((b, i) => '<clipPath id="kb' + i + '"><path d="' + B[b.ad][1] + '"/></clipPath>').join('') + '</defs>' + g + '</svg></div>' +
        '<div class="kagitparca"><h2>' + e(s.ad) + '</h2><p class="kim" style="--c:' + (s.sahip == null ? '#cfc8b4' : C(s.sahip)) + '"><i></i>' + (s.sahip == null ? 'Sahipsiz' : biz ? 'Bizim' : e(v.ceteler[s.sahip].ad)) + '</p><ul><li><span>Savaş saatinde gelir</span><span>saatte 300\u00a0$</span></li><li><span>Satıştan pay</span><span>%10</span></li><li><span>Sahibinden çevrimiçi</span><span>' + (s.sahip == null ? 'yok' : s.kisi + ' kişi') + '</span></li></ul>' +
        (M.ilan ? '<h3>İlan edildi</h3><ul><li class="ol" style="grid-template-columns:1fr">' + e(M.ilan.ad) + ', bu akşam ' + e(v.baslar) + '. Herkes silahını ve sargısını alsın.</li></ul>' : biz ? '<h3>Savunma</h3><ul><li class="ol" style="grid-template-columns:1fr">Saldırı ilan edilirse telefonuna bir saat önceden mesaj düşer.</li></ul>' : '<h3>Saldırmak için</h3><ul>' + sr.map(x => '<li class="ol' + (x[1] ? '' : ' yok') + '"><b>' + A.im(x[1]) + '</b><span>' + e(x[0]) + '</span></li>').join('') + '</ul>') + '</div></div>';
    },
    tuslar() { const b = bol(), biz = b.sahip === M.v.biz; return [{ k: ['ArrowLeft', 'ArrowUp', 'ArrowDown', 'ArrowRight'], e: 'Bölge' }, { k: ['Enter'], e: 'Saldırıyı ilan et, 5.000\u00a0$', tut: 1400, kapali: biz || !sartlar().every(x => x[1]), is() { M.ilan = b; M.v.kasa -= 5000; A.gonder('harita', 'ilan', { bolge: b.ad, saat: M.v.baslar }); } }, { k: ['Backspace'], e: 'Kaldır' }]; },
    tus(k) {
      const yon = { ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1] }[k]; if (!yon) { if (k === 'j') { A.kapat(); return true; } return k === 'Enter'; }
      const p = i => B[M.v.bolgeler[i].ad][0].split(' ').map(Number), a = p(M.i); let en = null;
      M.v.bolgeler.forEach((_, i) => { if (i === M.i) return; const q = p(i), d = [q[0] - a[0], q[1] - a[1]], il = d[0] * yon[0] + d[1] * yon[1], yn = Math.abs(d[0] * yon[1]) + Math.abs(d[1] * yon[0]); if (il < 40) return; const u = il + yn * 1.8; if (!en || u < en.u) en = { u, i }; });
      if (en) M.i = en.i; return true;
    },
    tikla(is, a) { if (is === 'sec') M.i = +a; }
  });

  /* ==== SAVAŞ ==== duvara yazılan mahalle adı, tuttukça bizim boyayla dolar */
  A.gostergeEk('savas', s => {
    if (!s) return '';
    const cz = (t, c) => '<div class="cizik" style="--c:' + c + '">' + t.map((d, i) => '<i class="' + (d ? '' : 'oldu') + '" style="--r:' + ((i * 37 % 9) - 4) + 'deg"></i>').join('') + '</div>', yaz = 'x="440" y="116" text-anchor="middle" font-family="Sedgwick" font-size="' + (s.bolge.length > 11 ? 104 : 128) + '"', w = 300 + s.bolge.length * 18;
    return '<div class="savas"><svg viewBox="0 0 880 150"><defs><clipPath id="sv"><rect x="' + (440 - w) + '" y="-20" width="' + w * 2 * A.sinir(s.tutulan / s.gereken, 0, 1) + '" height="200"/></clipPath></defs><text ' + yaz + ' fill="#f4f1e6" stroke="#0b0d0f" stroke-width="20" stroke-linejoin="round" paint-order="stroke">' + e(s.bolge) + '</text><g clip-path="url(#sv)"><text ' + yaz + ' fill="' + s.biz.renk + '">' + e(s.bolge) + '</text></g></svg><div class="cet kontur"><div>' + e(s.biz.ad) + cz(s.biz.kisi, s.biz.renk) + '</div><div><span class="sayi">' + A.sure(s.gereken - s.tutulan) + '</span><br>' + (s.durum || 'daha tut') + '</div><div>' + e(s.onlar.ad) + cz(s.onlar.kisi, s.onlar.renk) + '</div></div></div>';
  });

  /* ==== AKLAMA ==== dört yol yan yana: ne kadarı kesilir, ne kadarı sende kalır */
  const K = { v: null, i: 0, t: 0 };
  const deste = (tutar, en, s) => { const r = tohum(s), n = tutar / 500; let o = ''; for (let i = 0; i < Math.ceil(n); i++) { const k = Math.min(1, n - i), sat = Math.floor(i / en); o += '<div class="deste" style="left:' + ((i % en) * 8.6 + r() * .5).toFixed(2) + 'rem;top:' + (sat * 4.5 + r() * .4).toFixed(2) + 'rem;width:' + (7.9 * k).toFixed(2) + 'rem;--r:' + ((r() - .5) * 5).toFixed(1) + 'deg"></div>'; } return '<div class="desteler">' + o + '</div>'; };
  const enCok = () => Math.min(K.v.yollar[K.i].sinir, Math.floor(K.v.kara / 500) * 500);
  A.ekran('aklama', {
    ac(v) { K.v = v; K.i = 0; K.t = Math.min(enCok(), 5000); },
    ciz() {
      const v = K.v, y = v.yollar[K.i], kes = K.t * y.oran / 100;
      return '<div class="mukavva akla"><h2>Kirli para<span>Üstünde ' + A.para(v.kara) + '</span></h2><div>' + v.yollar.map((x, i) => '<button class="yol' + (i === K.i ? ' sec' : '') + '" data-e="sec:' + i + '" style="--d:' + [-.6, .5, -.3, .7][i % 4] + 'deg"><b>' + e(x.ad) + '</b><em>%' + x.oran + '</em><small>' + e(x.kural) + '</small></button>').join('') + '</div>' +
        '<div class="yigin"><div><h3>Sana kalan</h3><div class="tut">' + A.para(K.t - kes) + '</div>' + deste(K.t - kes, 6, 11) + '</div><div class="sag kes"><h3>Kesilen</h3><div class="tut">' + A.para(kes) + '</div>' + deste(kes, 2, 23) + '</div><p class="not">' + e(y.risk) + '</p></div></div>';
    },
    tuslar() { const y = K.v.yollar[K.i]; return [{ k: ['ArrowUp', 'ArrowDown'], e: 'Yol' }, { k: ['ArrowLeft', 'ArrowRight'], e: 'Tutar' }, { k: ['Enter'], e: y.eylem + ', ' + A.para(K.t), tut: 1100, kapali: !K.t, is() { K.v.kara -= K.t; A.gonder('aklama', y.is, { yol: y.ad, tutar: K.t, kalan: K.t - K.t * y.oran / 100 }); A.kapat(); } }, { k: ['Backspace'], e: 'Vazgeç' }]; },
    tus(k) {
      if (k === 'ArrowUp' || k === 'ArrowDown') { K.i = A.dongu(K.i + (k === 'ArrowUp' ? -1 : 1), K.v.yollar.length); K.t = enCok(); return true; }
      if (k === 'ArrowLeft' || k === 'ArrowRight') { K.t = A.sinir(K.t + (k === 'ArrowLeft' ? -500 : 500), 500, enCok()); return true; }
      return k === 'Enter';
    },
    tikla(is, a) { K.i = +a; K.t = enCok(); }
  });

  /* ==== ÇETE KURMA ==== beş kurucu, beş parmak izi. Son parmak basılınca kâğıt geçerli olur. */
  const C = { v: null, renk: 0, yaz: false, ad: '', tamam: false };
  const RENK = ['#c4281c', '#1d4fa0', '#1f7a3c', '#e0a100', '#6b2f86', '#1c1c1c'];
  A.parmakIzi = function (s, basan) {
    const r = tohum(s * 131 + 7), cx = 60 + r() * 10 - 5, cy = 74 + r() * 14 - 7, eg = (r() - .5) * 24; let o = '';
    for (let i = 1; i < 15; i++) { const rx = i * 5.4, ry = i * 7.2; let d = ''; const a0 = i < 7 ? -200 : -190 - r() * 14, a1 = i < 4 ? 120 : 14 + r() * 10; for (let a = a0; a <= a1; a += 10) { const q = a * Math.PI / 180, w = 1 + Math.sin(a / 23 + i * .7) * .035; d += (d ? 'L' : 'M') + (cx + Math.cos(q) * rx * w).toFixed(1) + ' ' + (cy + Math.sin(q) * ry * w + (a > 0 ? a * .22 : 0)).toFixed(1); } o += '<path d="' + d + '" stroke-dasharray="' + (18 + r() * 30).toFixed(0) + ' ' + (1.5 + r() * 2).toFixed(1) + ' ' + (9 + r() * 20).toFixed(0) + ' ' + (1 + r() * 2.4).toFixed(1) + '"/>'; }
    for (let i = 0; i < 7; i++) o += '<path d="M' + (4 + i * 2) + ' ' + (104 + i * 9) + 'Q60 ' + (88 + i * 10 + r() * 4).toFixed(0) + ' ' + (116 - i * 2) + ' ' + (102 + i * 9) + '" stroke-dasharray="30 2 14 3"/>';
    return '<svg viewBox="0 0 120 160" class="' + (basan ? 'basan' : '') + '" ' + (basan ? 'data-tutuluyor' : '') + ' style="--r:' + eg.toFixed(0) + 'deg' + (basan === 2 ? ';--p:1' : '') + '"><defs><clipPath id="pi' + s + '"><ellipse cx="60" cy="80" rx="' + (47 + r() * 4).toFixed(0) + '" ry="' + (68 + r() * 5).toFixed(0) + '"/></clipPath></defs><g clip-path="url(#pi' + s + ')" fill="none" stroke="#23283a" stroke-width="2.900" stroke-linecap="round">' + o + '</g></svg>';
  };
  A.ekran('cete', {
    ac(v) { C.v = v; C.renk = v.renk || 0; C.yaz = false; C.ad = v.ad; C.tamam = false; },
    yaziyor: () => C.yaz,
    ciz() {
      const v = C.v, ad = C.ad || ' ', b = Math.min(170, 1500 / Math.max(6, ad.length));
      return '<div class="mukavva kurulus"><div class="etiketad"><svg viewBox="0 0 1400 210"><text x="700" y="' + (118 + b * .3) + '" text-anchor="middle" font-family="Sedgwick" font-size="' + b + '" fill="' + RENK[C.renk] + '" stroke="#f4f1e6" stroke-width="14" stroke-linejoin="round" paint-order="stroke">' + e(ad) + (C.yaz ? '<tspan class="imlec-yaz" fill="#1a1613">|</tspan>' : '') + '</text></svg></div><div class="kalemler">' + RENK.map((r, i) => '<button class="kalem' + (i === C.renk ? ' sec' : '') + '" data-e="renk:' + i + '" style="--c:' + r + '" aria-label="Renk ' + (i + 1) + '"></button>').join('') + '</div><div class="kurucular">' +
        v.kurucular.map((k, i) => '<div class="kurucu" style="--d:' + [-.8, .6, -.4, .9, -.6][i % 5] + 'deg"><b>' + e(k.ad) + '</b><div class="izyer">' + (k.basti ? A.parmakIzi(i + 1) : k.ben ? (C.tamam ? '' : '<span class="bas-yaz" data-tutuluyor>Parmağını<br>buraya bas</span>') + A.parmakIzi(i + 1, C.tamam ? 2 : 1) : 'Bekleniyor') + '</div>' + k.sart.map(s => '<p class="' + (s[1] ? '' : 'yok') + '"><span>' + e(s[0]) + '</span><i>' + A.im(s[1]) + '</i></p>').join('') + '</div>').join('') +
        '</div><footer><span>' + (C.tamam ? 'Çete kuruldu. 14 gün adaysınız: haftada en az 4 üye oynasın, yoksa dağılır.' : 'Haftalık aidat 10.000\u00a0$, en çok 16 üye, bütün izler tamamlanınca geçerli') + '</span><strong>' + A.para(150000) + '</strong></footer></div>';
    },
    tuslar() {
      if (C.yaz) return [{ k: ['Enter'], e: 'Adı yaz' }]; if (C.tamam) return [{ k: ['Enter'], e: 'Kâğıdı katla' }];
      const ben = C.v.kurucular.find(k => k.ben), hazir = C.v.kurucular.every(k => (k.basti || k.ben) && k.sart.every(s => s[1]));
      return [{ k: ['n'], e: 'Adı değiştir' }, { k: ['ArrowLeft', 'ArrowRight'], e: 'Boya' }, { k: ['Enter'], e: 'Parmak bas, 30.000\u00a0$', tut: 1600, kapali: !ben || !hazir || C.ad.trim().length < 3, is() { C.tamam = true; A.gonder('cete', 'kur', { ad: C.ad.trim(), renk: RENK[C.renk], tutar: 30000 }); } }, { k: ['Backspace'], e: 'Vazgeç' }];
    },
    tus(k) {
      if (C.yaz) { if (k === 'Enter' || k === 'Escape') { C.ad = C.ad.trim() || C.v.ad; C.yaz = false; } else if (k === 'Backspace') C.ad = C.ad.slice(0, -1); else if (k.length === 1 && C.ad.length < 16 && /[\p{L}\d .-]/u.test(k)) C.ad += C.ad ? k : k.toLocaleUpperCase('tr'); return true; }
      if (C.tamam) { if (k === 'Enter' || k === 'Backspace') { A.kapat(); return true; } return false; }
      if (k === 'n') { C.yaz = true; C.ad = ''; return true; }
      if (k === 'ArrowLeft' || k === 'ArrowRight') { C.renk = A.dongu(C.renk + (k === 'ArrowLeft' ? -1 : 1), RENK.length); return true; }
      return k === 'Enter';
    },
    tikla(is, a) { if (is === 'renk' && !C.tamam) C.renk = +a; }
  });
})();
