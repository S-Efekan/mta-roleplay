/* İlerleme: yeni oyuncunun ilk yarım saati, meslek karnesi, son seviyede açılan taksi durağı */
(function () {
  'use strict';
  const A = Arayuz, e = A.e, ik = A.ikon;

  /* ==== ŞEHİR REHBERİ ==== nüfus müdürlüğünün verdiği katlanır broşür. İlk işler bir dolmuş hattının durakları gibi dizilir. */
  const R = { v: null, i: 0 };
  const palmiye = (x, y, b, eg) => { let o = '<path d="M' + x + ' ' + y + 'q' + eg * .3 + ' ' + -b * .55 + ' ' + eg + ' ' + -b + '" stroke-width="' + (b / 24).toFixed(1) + '" fill="none"/>'; for (let i = 0; i < 9; i++) { const a = Math.PI * (1.05 + i * .115) + (i > 4 ? .12 : -.12), r = b * .4, tx = x + eg, ty = y - b, sx = tx + Math.cos(a) * r, sy = ty + Math.sin(a) * r * .55 + r * .32; o += '<path d="M' + tx + ' ' + ty + 'Q' + ((tx + sx) / 2).toFixed(0) + ' ' + (ty - r * .42 + Math.abs(i - 4) * 3).toFixed(0) + ' ' + sx.toFixed(0) + ' ' + sy.toFixed(0) + 'Q' + ((tx + sx) / 2).toFixed(0) + ' ' + (ty - r * .16 + Math.abs(i - 4) * 4).toFixed(0) + ' ' + tx + ' ' + (ty + 5) + 'z" stroke="none"/>'; } return '<g fill="#1d2a33" stroke="#1d2a33" stroke-linecap="round">' + o + '</g>'; };
  const KAPAK = '<svg viewBox="0 0 500 820" preserveAspectRatio="xMidYMax slice" aria-hidden="true"><path fill="#e8663a" d="M0 0h500v820H0z"/><path fill="#f08a3c" d="M0 300h500v520H0z"/><path fill="#f7b24a" d="M0 440h500v380H0z"/><circle cx="318" cy="520" r="112" fill="#fde9b0"/><path fill="#8c4a4a" d="M0 560l70-46 62 28 88-60 74 52 66-24 140 62v248H0z"/><path fill="#3d4650" d="M0 640h500v180H0z"/><path fill="#26313a" d="M222 640h56l182 180H40z"/><path fill="#f4b30f" d="M247 652h6l3 26h-12zM243 694h14l5 40h-24zM236 754h28l8 66h-44z"/>' +
    [[0, 608, 66], [62, 596, 52], [408, 600, 92], [360, 612, 46]].map(q => '<path fill="#1d2a33" d="M' + q[0] + ' ' + (q[1] + 14) + 'l' + q[2] / 2 + ' -20 ' + q[2] / 2 + ' 20v36h-' + q[2] + 'z"/><path fill="#fde9b0" d="M' + (q[0] + q[2] * .2) + ' ' + (q[1] + 22) + 'h10v11h-10z"/>').join('') + palmiye(96, 700, 330, 34) + palmiye(420, 676, 236, -22) + palmiye(178, 656, 128, 10) + '</svg>';
  const simdi = () => R.v.duraklar.findIndex(d => !d.tamam);
  A.ekran('tur', {
    ac(v) { R.v = v; R.i = Math.max(0, simdi()); },
    guncelle(v) { Object.assign(R.v, v); R.i = Math.max(0, simdi()); },
    ciz() {
      const v = R.v, s = v.duraklar[R.i], son = simdi(), kalan = v.duraklar.filter(d => !d.tamam).reduce((a, d) => a + d.dk, 0);
      return '<div class="brosur"><div class="kapak">' + KAPAK + '<h2>Los Santos’a hoş geldin</h2></div>' +
        '<div class="hat"><h3><b>1</b>Yeni gelen hattı<small>' + (son < 0 ? 'Bitti' : 'Kalan ' + kalan + ' dk') + '</small></h3><ol>' + v.duraklar.map((d, i) => '<li class="' + (d.tamam ? 'gecti' : i === son ? 'burada' : '') + (i === R.i ? ' sec' : '') + '"><button data-e="sec:' + i + '"><i></i><span><b>' + e(d.ad) + '</b><small>' + (d.tamam ? 'tamam' : d.dk + ' dk') + '</small></span></button></li>').join('') + '</ol></div>' +
        '<div class="ayrinti"><h3>' + e(s.baslik) + '</h3><p>' + e(s.ne) + '</p><div class="al">' + ik(s.ik) + '<span><b>' + e(s.al) + '</b>' + e(s.alt) + '</span></div>' + (s.tus ? '<p class="tusla"><kbd>' + e(s.tus[0]) + '</kbd>' + e(s.tus[1]) + '</p>' : '') +
        '<div class="korumalev"><strong>Seni soyamazlar</strong><span>' + e(A.saatDk(v.koruma)) + ' daha</span><small>Sen suç işlersen koruma o an biter.</small></div></div></div>';
    },
    tuslar() { const d = R.v.duraklar[R.i]; return [{ k: ['ArrowUp', 'ArrowDown'], e: 'Durak' }, { k: ['Enter'], e: 'Yolu çiz', kapali: d.tamam }, { k: ['Backspace'], e: 'Katla' }]; },
    tus(k) {
      if (k === 'ArrowUp' || k === 'ArrowDown') { R.i = A.dongu(R.i + (k === 'ArrowUp' ? -1 : 1), R.v.duraklar.length); return true; }
      if (k === 'Enter') { const d = R.v.duraklar[R.i]; if (!d.tamam) { A.gonder('tur', 'git', { durak: d.ad, sira: R.i }); A.kapat(); } return true; }
      return false;
    },
    tikla(is, a) { R.i = +a; }
  });

  /* ==== MESLEK KARNESİ ==== esnaf odasının karnesi. Seviye atlamak, odada damga bastırmaktır. */
  const M = { v: null, i: 0, vur: false };
  A.damga = (ust, alt, renk, eg) => { const n = 'd' + ust + renk.slice(1); return '<svg class="damga" viewBox="0 0 200 200" style="--r:' + eg + 'deg" aria-hidden="true"><defs><path id="' + n + '" d="M100 100m-70 0a70 70 0 1 1 140 0a70 70 0 1 1-140 0"/></defs><g fill="none" stroke="' + renk + '"><circle cx="100" cy="100" r="94" stroke-width="7"/><circle cx="100" cy="100" r="60" stroke-width="3"/></g><g fill="' + renk + '" font-family="Overpass" font-weight="800"><text font-size="21" letter-spacing="1"><textPath href="#' + n + '" startOffset="3%">Esnaf Odası</textPath><textPath href="#' + n + '" startOffset="53%">Los Santos</textPath></text><path d="M20 88h160v32H20z" fill="#f7f3e4"/><text x="100" y="' + (alt ? 96 : 111) + '" text-anchor="middle" font-size="34">' + e(ust) + '</text>' + (alt ? '<text x="100" y="121" text-anchor="middle" font-size="21">' + e(alt) + '</text>' : '') + '</g></svg>'; };
  const is = () => M.v.isler[M.i], hazir = x => x.sv < 5 && x.xp >= x.hedef;
  A.ekran('meslek', {
    ac(v) { M.v = v; M.i = v.sec || 0; M.vur = false; },
    ciz() {
      const v = M.v, x = is(), sv = v.adlar[x.sv - 1], dol = x.sv === 5 ? 1 : Math.min(1, x.xp / x.hedef);
      return '<div class="karne"><div class="yaprak"><header>Los Santos Esnaf ve Sanatkârlar Odası<span>Karne no ' + e(v.no) + '</span></header><div class="kim">' + A.yuz(v.yuz, 15) + '<div><small>Adı soyadı</small><b>' + e(v.ad) + '</b><small>Mesleği</small><b>' + e(x.ad) + '</b><small>Derecesi</small><b>' + e(sv) + ', ' + x.sv + '. seviye</b></div></div>' +
        '<div class="delik">' + Array.from({ length: 20 }, (_, i) => '<i class="' + (i < Math.floor(dol * 20) ? 'd' : '') + '"></i>').join('') + '</div><p class="xp"><b>' + A.sayi(x.xp) + ' XP</b><span>' + (x.sv === 5 ? 'Son seviye' : hazir(x) ? 'Damgan hazır' : e(v.adlar[x.sv]) + ' için ' + A.sayi(x.hedef - x.xp) + ' XP daha') + '</span></p>' +
        '<ul class="son">' + x.son.map(s => '<li><span>' + e(s[0]) + '</span><span>+' + s[1] + '</span></li>').join('') + '</ul></div>' +
        '<div class="yaprak sag">' + v.adlar.map((ad, i) => { const var_ = i < x.sv, yeni = M.vur && i === x.sv - 1; return '<div class="sev' + (var_ ? ' var' : '') + (i === x.sv && hazir(x) ? ' sira' : '') + '"><div class="kutu"' + (i === x.sv && hazir(x) ? ' data-tutuluyor' : '') + '>' + (var_ ? '<div class="' + (yeni ? 'vur' : '') + '">' + A.damga(ad, x.tarih[i] || v.bugun, ['#2748a0', '#6a3490', '#2748a0', '#a3281f', '#a3281f'][i], [-9, 6, -4, 11, -7][i]) + '</div>' : '<span>' + (i + 1) + '</span>') + '</div><div><b>' + e(ad) + '</b>' + (i ? '<em>+%' + i * 5 + ' kazanç</em>' : '') + '<p>' + e(x.acilan[i]) + '</p></div></div>'; }).join('') + '</div>' +
        '<div class="ayrac">' + v.isler.map((q, i) => '<button class="' + (i === M.i ? 'sec' : '') + '" data-e="sec:' + i + '" style="--k:' + q.renk + '">' + ik(q.ik) + '<span>' + e(q.ad) + '</span></button>').join('') + '</div></div>';
    },
    tuslar() {
      const x = is();
      return [{ k: ['ArrowUp', 'ArrowDown'], e: 'Meslek' }, hazir(x) ? { k: ['Enter'], e: M.v.adlar[x.sv] + ' damgasını bastır', tut: 1100, is() { x.sv++; x.tarih[x.sv - 1] = M.v.bugun; M.vur = true; A.gonder('meslek', 'damga', { is: x.ad, seviye: x.sv }); setTimeout(() => { M.vur = false; }, 600); } } : x.sv === 5 && x.buyuk ? { k: ['Enter'], e: x.buyuk.e } : null, { k: ['Backspace'], e: 'Kapat' }];
    },
    tus(k) {
      if (k === 'ArrowUp' || k === 'ArrowDown') { M.i = A.dongu(M.i + (k === 'ArrowUp' ? -1 : 1), M.v.isler.length); M.vur = false; return true; }
      if (k === 'Enter') { const x = is(); if (x.sv === 5 && x.buyuk) { A.gonder('meslek', 'buyuk', { is: x.buyuk.is, meslek: x.ad }); A.kapat(); } return true; }
      return false;
    },
    tikla(is, a) { M.i = +a; M.vur = false; }
  });

  /* ==== TAKSİ DURAĞI ==== duvardaki anahtar tahtası ve çağrı defteri. Sayı tuşu, seçili çağrıya o taksiyi yollar. */
  const D = { v: null, i: 0, sayac: 0, not: '' };
  const ANAHTAR = '<svg viewBox="0 0 120 96" aria-hidden="true"><circle cx="60" cy="20" r="15" fill="none" stroke="#c9cdd0" stroke-width="4"/><g fill="#c3a04a" stroke="#6b531b" stroke-width="2.500" stroke-linejoin="round"><path d="M52 32h15l3 11-4 6v38l-6 6-6-6v-7l4-4-4-4v-5l4-4-4-4V49l-5-6z" transform="rotate(14 60 32)"/><path d="M52 32h15l3 11-4 6v34l-6 6-6-6v-9l4-4-4-4v-9l-5-6z" transform="rotate(-12 60 32)" fill="#d8dcde" stroke="#5c656a"/></g></svg>';
  function saniye() {
    const v = D.v; if (!v) return;
    v.cagrilar.forEach(c => { c.bekle++; });
    const giden = v.cagrilar.findIndex(c => c.bekle > c.sabir); if (giden >= 0) { D.not = v.cagrilar[giden].kim + ' beklemekten vazgeçti.'; v.cagrilar.splice(giden, 1); D.i = A.sinir(D.i, 0, Math.max(0, v.cagrilar.length - 1)); }
    v.taksiler.forEach(t => { if (t.kalan > 0 && --t.kalan === 0) { const pay = Math.round(t.ucret * v.pay / 100); v.kasa += pay; D.not = t.sofor + ' döndü, durağa ' + A.para(pay) + ' bıraktı.'; A.gonder('durak', 'dondu', { plaka: t.plaka, pay }); t.yer = ''; } });
    if (v.sirada.length && v.cagrilar.length < 4 && Math.random() < .16) v.cagrilar.push({ ...v.sirada.shift(), bekle: 0 });
    if (A.acik === 'durak') A.tazele();
  }
  function yolla(n) {
    const v = D.v, t = v.taksiler[n], c = v.cagrilar[D.i]; if (!t) return;
    if (!t.sofor) { D.not = t.plaka + ' için şoför yok. Telefondan iş ilanı ver.'; return; } if (t.kalan) { D.not = t.sofor + ' yolda, ' + A.sure(t.kalan) + ' sonra döner.'; return; } if (!c) { D.not = 'Bekleyen çağrı yok.'; return; }
    t.kalan = c.sure; t.ucret = c.ucret; t.yer = c.nereye; v.cagrilar.splice(D.i, 1); D.i = A.sinir(D.i, 0, Math.max(0, v.cagrilar.length - 1)); D.not = t.sofor + ', ' + c.nereden + ' çağrısına çıktı.'; A.gonder('durak', 'yolla', { plaka: t.plaka, kim: c.kim });
  }
  A.ekran('durak', {
    ac(v) { D.v = v; D.i = 0; D.not = v.not || ''; clearInterval(D.sayac); D.sayac = setInterval(saniye, 1000); },
    kapan() { clearInterval(D.sayac); },
    ciz() {
      const v = D.v;
      return '<div class="durak"><div class="tahta"><h2><i></i>' + e(v.ad) + '<i></i></h2><div class="kancalar">' + v.taksiler.map((t, n) => '<button class="kanca' + (t.kalan ? ' yolda' : '') + (t.sofor ? '' : ' bos') + '" data-tus="' + (n + 1) + '"><kbd>' + (n + 1) + '</kbd><div class="ana">' + (t.kalan ? '<span>' + A.sure(t.kalan) + '</span>' : ANAHTAR) + '</div><div class="pl">' + e(t.plaka) + '</div><div class="bant">' + (t.sofor ? e(t.sofor) : 'Şoför aranıyor') + '</div><small>' + (t.kalan ? e(t.yer) + ' yolunda' : t.sofor ? (t.npc ? 'NPC, durakta' : 'durakta') : 'boşta') + '</small></button>').join('') + '</div></div>' +
        '<div class="cagri"><h2>Çağrılar</h2><ol>' + (v.cagrilar.map((c, i) => '<li class="' + (i === D.i ? 'sec' : '') + (c.bekle > c.sabir * .7 ? ' gec' : '') + '"><button data-e="sec:' + i + '"><b>' + e(c.nereden) + '</b><em>' + A.sure(c.bekle) + '</em><span>' + e(c.kim) + ', ' + e(c.nereye) + '</span><span>' + A.para(c.ucret) + '</span></button></li>').join('') || '<li class="yok">Telefon susuyor.</li>') + '</ol><p class="not">' + e(D.not) + '</p>' +
        '<footer><div><span>Durak payı</span><b>%' + v.pay + '</b></div><div><span>Bugünkü kasa</span><b>' + A.para(v.kasa) + '</b></div></footer></div></div>';
    },
    tuslar: () => [{ k: ['ArrowUp', 'ArrowDown'], e: 'Çağrı' }, { k: ['1'], y: '1–6', e: 'Taksiyi yolla' }, { k: ['ArrowLeft', 'ArrowRight'], e: 'Durak payı' }, { k: ['Backspace'], e: 'Kapat' }],
    tus(k) {
      const n = D.v.cagrilar.length;
      if (k === 'ArrowUp' || k === 'ArrowDown') { if (n) D.i = A.dongu(D.i + (k === 'ArrowUp' ? -1 : 1), n); return true; }
      if (k === 'ArrowLeft' || k === 'ArrowRight') { D.v.pay = A.sinir(D.v.pay + (k === 'ArrowLeft' ? -5 : 5), 10, 40); D.not = D.v.pay > 30 ? 'Şoförler %30 üstünde başka durağa bakar.' : ''; A.gonder('durak', 'pay', { pay: D.v.pay }); return true; }
      if (/^[1-6]$/.test(k)) { yolla(k - 1); return true; }
      return false;
    },
    tikla(is, a) { D.i = +a; }
  });
})();
