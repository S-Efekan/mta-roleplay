/* Suçun öteki yüzü: sahte kimlik, hapis, ifade, ortak kaçış, duvar yazısı */
(function () {
  'use strict';
  const A = Arayuz, e = A.e, ik = A.ikon;
  const IMZA = 'M14 78C40 20 76 6 70 34S22 82 44 86s62-30 84-58c-12 34-14 56 6 48s32-42 50-42c-18 6-20 34-2 30s26-32 44-30-6 34 12 30 30-22 48-26 22 12 40 6';
  const imza = tamam => '<svg class="imzayeri" viewBox="0 0 340 100" ' + (tamam ? 'style="--p:1"' : 'data-tutuluyor') + '><path pathLength="1" d="' + IMZA + '"/></svg>';

  /* ==== SAHTE KİMLİK ==== kesim matının üstünde yapılan kart. Para yalnız nakit alınır. */
  const S = { v: null, i: 0, bitti: false };
  const YER = ['Los Santos', 'San Fierro', 'Las Venturas', 'Blueberry', 'Angel Pine'], kalite = () => S.v.isler[S.v.is];
  A.ekran('sahteci', {
    ac(v) { S.v = v; S.i = 0; S.bitti = false; },
    yaziyor: () => S.i === 0 && !S.bitti,
    ciz() {
      const v = S.v, q = kalite(), ad = v.ad.trim().split(' '), son = ad.length > 1 ? ad.pop() : '', im = S.i === 0 && !S.bitti ? '<i class="imlec"></i>' : '';
      const sat = [['Ad soyad', e(v.ad) + im], ['Doğum yılı', v.yil], ['Memleket', YER[v.yer]], ['Fotoğraf', (v.yuz + 1) + ' / 8'], ['İşçilik', e(q.ad)]];
      return '<div class="sahteci"><div class="mat"><div class="kartyer ' + q.tur + (S.bitti ? ' pres' : '') + '">' + A.kart({ tur: 'kimlik', no: v.no, ad: ad.join(' '), soyad: son, dogum: v.yil, memleket: YER[v.yer], yuz: v.yuz }) + '</div>' +
        '<div class="serit8">' + Array.from({ length: 8 }, (_, i) => '<button data-e="yuz:' + i + '" class="' + (i === v.yuz ? 'sec' : '') + '">' + A.yuz(i, 9) + '</button>').join('') + '</div>' +
        '<svg class="bicak" viewBox="0 0 300 40" aria-hidden="true"><path d="M4 12l62-6v28L22 32z" fill="#cfd5d8" stroke="#5c656a" stroke-width="2"/><path d="M22 8l-6 25M36 7l-6 26M50 6l-6 27" stroke="#5c656a" stroke-width="1.500"/><path d="M64 3h206q26 0 26 17t-26 17H64z" fill="#d4551f" stroke="#7a2d0d" stroke-width="2"/><path d="M92 15h96v10H92z" fill="#23282c"/></svg></div>' +
        '<div class="kagitparca"><h2>' + e(v.kim) + '</h2><ul class="kf">' + sat.map((s, i) => '<li><button data-e="sat:' + i + '" class="' + (i === S.i && !S.bitti ? 'sec' : '') + '"><span>' + s[0] + '</span><b>' + s[1] + '</b></button></li>').join('') + '</ul>' +
        '<dl><dt>Sokakta</dt><dd>' + e(q.sokak) + '</dd><dt>Terminalde</dt><dd>' + e(q.terminal) + '</dd></dl><p class="fi"><b>' + A.para(q.fiyat) + '</b><span>' + (S.bitti ? q.gun + ' gün geçer' : 'nakit, ' + q.gun + ' gün geçer') + '</span></p></div></div>';
    },
    tuslar() {
      const q = kalite(); if (S.bitti) return [{ k: ['Enter'], e: 'Kimliği cebine koy' }];
      return [{ k: ['ArrowUp', 'ArrowDown'], e: 'Satır' }, { k: ['ArrowLeft', 'ArrowRight'], e: 'Değiştir', kapali: S.i === 0 }, { k: ['Enter'], e: q.fiyat > S.v.nakit ? 'Üstünde ' + A.para(S.v.nakit) + ' var, yetmiyor' : 'Nakit öde, ' + A.para(q.fiyat), tut: q.fiyat > S.v.nakit ? 0 : 1100, kapali: !/\S+ \S+/.test(S.v.ad), is() { S.bitti = true; A.gonder('sahteci', 'ode', { ad: S.v.ad.trim(), yil: S.v.yil, yer: YER[S.v.yer], yuz: S.v.yuz, is: q.ad, tutar: q.fiyat }); } }, { k: ['Backspace'], e: 'Kalk', kapali: S.i === 0 }];
    },
    tus(k) {
      const v = S.v; if (S.bitti) { if (k === 'Enter' || k === 'Backspace') { A.kapat(); return true; } return false; }
      if (k === 'ArrowUp' || k === 'ArrowDown') { S.i = A.dongu(S.i + (k === 'ArrowUp' ? -1 : 1), 5); return true; }
      if (k === 'ArrowLeft' || k === 'ArrowRight') { const d = k === 'ArrowLeft' ? -1 : 1; if (S.i === 1) v.yil = A.sinir(v.yil + d, 1945, 2008); if (S.i === 2) v.yer = A.dongu(v.yer + d, 5); if (S.i === 3) v.yuz = A.dongu(v.yuz + d, 8); if (S.i === 4) v.is = A.dongu(v.is + d, v.isler.length); return true; }
      if (S.i === 0 && k === 'Backspace') { v.ad = v.ad.slice(0, -1); return true; }
      if (S.i === 0 && /^[a-zA-ZçğıöşüÇĞİÖŞÜâî ]$/.test(k) && v.ad.length < 20) { v.ad += !v.ad || v.ad.endsWith(' ') ? k.toLocaleUpperCase('tr').trim() : k.toLocaleLowerCase('tr'); return true; }
      return k === 'Enter';
    },
    tikla(is, a) { if (S.bitti) return; if (is === 'yuz') { S.v.yuz = +a; S.i = 3; } else if (+a === S.i && S.i) this.tus('ArrowRight'); else S.i = +a; }
  });

  /* ==== HAPİS ==== yaprak takvim: her yaprak bir dakika. Yanında cezayı kısaltan işler. */
  const H = { v: null, i: 0, sayac: 0, yirt: 0, not: '' };
  const dus = dk => { H.v.kalan = Math.max(0, H.v.kalan - dk * 60); H.yirt = dk; setTimeout(() => { H.yirt = 0; }, 900); };
  function tik() { const v = H.v, o = Math.ceil(v.kalan / 60); v.kalan = Math.max(0, v.kalan - 1); if (Math.ceil(v.kalan / 60) !== o) { H.yirt = 1; setTimeout(() => { H.yirt = 0; }, 900); if (A.acik === 'hapis') A.tazele(); } const s = document.querySelector('.takvim .sn'); if (s) s.textContent = v.kalan % 60 + ' sn'; if (v.kalan <= 0) { clearInterval(H.sayac); A.gonder('hapis', 'tahliye', {}); } }
  const yaprak = (dk, c) => '<div class="yap ' + (c || '') + '"><header>31 Aralık<span>Perşembe</span></header><strong>' + dk + '</strong><p>dakika kaldı</p></div>';
  A.ekran('hapis', {
    ac(v) { H.v = v; H.i = v.sec || 0; H.not = v.not || ''; H.yirt = v.dus || 0; if (H.yirt) setTimeout(() => { H.yirt = 0; }, 900); clearInterval(H.sayac); H.sayac = setInterval(tik, 1000); },
    kapan() { clearInterval(H.sayac); },
    ciz() {
      const v = H.v, dk = Math.ceil(v.kalan / 60);
      return '<div class="hapis"><div class="takvim"><div class="tel2"></div>' + yaprak(dk) + (H.yirt ? yaprak(dk + H.yirt, 'dusen') : '') + '<div class="alt"><span class="sn">' + v.kalan % 60 + ' sn</span><span>' + e(v.suc) + '</span></div><p class="soz">Sayılı gün çabuk geçer.</p></div>' +
        '<div class="cizelge"><h2>Koğuş çizelgesi<span>Los Santos Cezaevi, B koğuşu</span></h2><ol>' + v.yollar.map((y, i) => '<li class="' + (i === H.i ? 'sec' : '') + (y.bitti ? ' bitti' : '') + '"><button data-e="sec:' + i + '"' + (i === H.i ? ' data-tutuluyor' : '') + '>' + ik(y.ik) + '<span><b>' + e(y.ad) + '</b><small>' + e(y.bitti ? y.sonra || 'Bugünlük bitti' : y.ne) + '</small></span><em>' + e(y.kaz) + '</em></button></li>').join('') + '</ol><p class="not">' + e(H.not) + '</p></div></div>';
    },
    tuslar() {
      const y = H.v.yollar[H.i];
      return [{ k: ['ArrowUp', 'ArrowDown'], e: 'Seç' }, y.bitti ? null : y.ac ? { k: ['Enter'], e: y.e } : { k: ['Enter'], e: y.e, tut: y.tut || 2200, is() { y.bitti = 1; dus(y.oran ? Math.round(H.v.kalan / 60 * y.oran / 100) : y.dk); H.not = y.son; A.gonder('hapis', 'is', { ad: y.ad, tutar: y.tutar || 0 }); } }, { k: ['Backspace'], e: 'Ranzaya dön' }];
    },
    tus(k) {
      if (k === 'ArrowUp' || k === 'ArrowDown') { H.i = A.dongu(H.i + (k === 'ArrowUp' ? -1 : 1), H.v.yollar.length); return true; }
      if (k === 'Enter') { const y = H.v.yollar[H.i]; if (y.ac && !y.bitti) A.gonder('hapis', 'ac', { ekran: y.ac, kalan: H.v.kalan }); return true; }
      return false;
    },
    tikla(is, a) { H.i = +a; }
  });

  /* ==== İFADE ==== daktiloyla yazılmış tutanak. Ne kadar çok anlatırsan o kadar az yatarsın, adın o kadar kolay sızar. */
  const I = { v: null, sec: new Set(), i: 0, imzali: false };
  const topla = a => [...I.sec].reduce((t, n) => t + I.v.bilgiler[n][a], 0);
  A.ekran('ifade', {
    ac(v) { I.v = v; I.sec = new Set(); I.i = 0; I.imzali = false; },
    ciz() {
      const v = I.v, dk = topla('dk'), risk = Math.min(90, topla('risk'));
      return '<div class="ifade"><div class="tutanak"><header><b>San Andreas Savcılığı</b><span>İfade tutanağı</span><span>' + e(v.dosya) + '</span></header><p>Ben, ' + e(v.ben) + ', aşağıda işaretlediğim bilgileri kendi isteğimle veriyorum.</p><ol>' +
        v.bilgiler.map((b, i) => '<li><button data-e="b:' + i + '" class="' + (I.sec.has(i) ? 'var' : '') + (i === I.i ? ' sec' : '') + '"><i>' + (I.sec.has(i) ? 'X' : '') + '</i><span>' + (i + 1) + '. ' + e(b.m) + '</span><em>-' + b.dk + ' dk</em></button></li>').join('') +
        '</ol><p class="top">Kalan ceza ' + v.kalan + ' dk. İfadeden sonra <b>' + Math.max(1, v.kalan - dk) + ' dk</b>.</p><footer><div>Cumhuriyet savcısı<b>N. Aydın</b></div><div class="im">' + (I.sec.size ? imza(I.imzali) : '') + '<span>İfade veren</span><b>' + e(v.ben) + '</b></div></footer></div>' +
        '<div class="kagitparca"><h2>Koğuşta</h2><p class="risk"><b>%' + risk + '</b> adın sızabilir</p><div class="fis" aria-hidden="true">' + Array.from({ length: 10 }, (_, i) => '<i class="' + (i < Math.round(risk / 10) ? 'd' : '') + '"></i>').join('') + '</div><ul>' + (risk ? '<li class="ol" style="grid-template-columns:1fr">Sızarsa Rıhtım konuştuğunu öğrenir ve çeteden atılırsın.</li><li class="ol" style="grid-template-columns:1fr">Verdiğin bilgi yanlış çıkarsa cezan ikiye katlanır.</li>' : '<li class="ol" style="grid-template-columns:1fr">Kimseyi söylemezsen kimse de seni bilmez.</li>') + '</ul></div></div>';
    },
    tuslar() { return I.imzali ? [{ k: ['Enter'], e: 'Koğuşa dön' }] : [{ k: ['ArrowUp', 'ArrowDown'], e: 'Bilgi' }, { k: [' '], e: 'İşaretle' }, { k: ['Enter'], e: 'İmzala', tut: 1500, kapali: !I.sec.size, is() { I.imzali = true; A.gonder('ifade', 'imzala', { bilgi: [...I.sec].sort(), dk: topla('dk') }); } }, { k: ['Backspace'], e: 'Konuşma, geri dön' }]; },
    tus(k) {
      if (I.imzali) { if (k === 'Enter' || k === 'Backspace') { A.gonder('ifade', 'don', { dk: topla('dk') }); return true; } return false; }
      const n = I.v.bilgiler.length, cev = i => I.sec.has(i) ? I.sec.delete(i) : I.sec.add(i);
      if (k === 'ArrowUp' || k === 'ArrowDown') { I.i = A.dongu(I.i + (k === 'ArrowUp' ? -1 : 1), n); return true; }
      if (k === ' ') { cev(I.i); return true; } if (/^[1-9]$/.test(k) && k <= n) { I.i = k - 1; cev(I.i); return true; }
      if (k === 'Backspace') { A.gonder('ifade', 'don', { dk: 0 }); return true; }
      return k === 'Enter';
    },
    tikla(is, a) { if (I.imzali) return; I.i = +a; I.sec.has(+a) ? I.sec.delete(+a) : I.sec.add(+a); }
  });

  /* ==== ORTAK KAÇIŞ ==== çamaşır listesinin arkasına çizilmiş plan. Dört rol dört ayrı oyuncu ister, tuşa hep birlikte basılır. */
  const K = { v: null, ben: -1, sayac: 0, gitti: false };
  const RYER = [[596, 214], [330, 300], [150, 604], [690, 712]];
  const kutu = (x, y, w, h, s, k) => '<path d="' + A.kalem('M' + x + ' ' + y + 'L' + (x + w) + ' ' + y + 'L' + (x + w) + ' ' + (y + h) + 'L' + x + ' ' + (y + h) + 'Z', s, 2) + '" stroke-width="' + (k || 4) + '"/>';
  function plan() {
    const yz = (x, y, m, b) => '<text x="' + x + '" y="' + y + '" font-size="' + (b || 27) + '">' + m + '</text>';
    const g = kutu(40, 40, 700, 610, 11, 7) + kutu(74, 76, 300, 160, 12) + kutu(74, 236, 380, 110, 13) + kutu(74, 346, 210, 268, 14) + kutu(454, 76, 250, 538, 15) + kutu(640, 34, 110, 104, 16, 5) + '<path d="' + A.kalem('M0 742L800 742', 17, 2) + A.kalem('M0 812L800 812', 18, 1) + '" stroke-width="4"/><path d="M118 76v160M162 76v160M206 76v160M250 76v160M294 76v160M338 76v160" stroke-width="3" opacity=".7"/><path d="M640 740h112l-14-32h-24l-10-20h-42l-12 20h-20z" stroke-width="5"/><path d="M664 742a11 11 0 1 0 .1 0M728 742a11 11 0 1 0 .1 0" stroke-width="5"/>';
    return '<svg viewBox="0 0 800 850"><g fill="none" stroke="#23324f" stroke-linecap="round">' + g + '</g><path class="kac-ok" pathLength="1" d="M226 160Q214 268 330 292Q210 330 170 470Q150 560 96 640Q80 720 250 776Q460 800 612 758" fill="none" stroke="#c4281c" stroke-width="10" stroke-linecap="round" stroke-dasharray=".018 .014"/><path d="M582 738l34 18-30 26" fill="none" stroke="#c4281c" stroke-width="10" stroke-linecap="round" stroke-linejoin="round"/><g font-family="Kalam" font-weight="700" fill="#23324f">' + yz(96, 118, '') + yz(372, 214, '', 24) + yz(390, 330, '') + yz(300, 268, 'koridor') + yz(92, 392, 'çamaşırhane') + yz(500, 420, 'avlu', 34) + yz(652, 96, 'kule', 27) + yz(470, 806, 'arka yol') + '</g><g font-family="Kalam" font-weight="700"><path d="M392 84h50v-10" fill="none"/>' + '<text x="388" y="112" font-size="27" fill="#23324f">B</text><text x="380" y="142" font-size="25" fill="#23324f">koğuşu</text></g>' +
      K.v.roller.map((r, i) => { const [x, y] = RYER[i], o = r.kim || K.ben === i; return '<g data-e="rol:' + i + '" class="rolno"><circle cx="' + x + '" cy="' + y + '" r="27" fill="' + (o ? '#c4281c' : '#f3ecd6') + '" stroke="#c4281c" stroke-width="5"/><text x="' + x + '" y="' + (y + 13) + '" text-anchor="middle" font-family="Kalam" font-weight="700" font-size="38" fill="' + (o ? '#fff' : '#c4281c') + '">' + (i + 1) + '</text></g>'; }).join('') + '</svg>';
  }
  const dolu = () => K.v.roller.filter((r, i) => r.kim || i === K.ben).length;
  A.ekran('kacis', {
    ac(v) { K.v = v; K.ben = -1; K.gitti = false; clearInterval(K.sayac); let t = 0; K.sayac = setInterval(() => { t++; const g = v.gelen.find(x => x.t <= t && !x.oldu); if (!g || K.gitti) return; const i = v.roller.findIndex((r, n) => !r.kim && n !== K.ben && (g.dis ? r.dis : !r.dis)); if (K.ben < 0 && !g.dis && v.roller.filter(r => !r.kim && !r.dis).length < 2) return; g.oldu = 1; if (i >= 0) { v.roller[i].kim = g.kim; A.gonder('kacis', 'katildi', { kim: g.kim, rol: v.roller[i].ad }); if (A.acik === 'kacis') A.tazele(); } }, 1000); },
    kapan() { clearInterval(K.sayac); },
    ciz() {
      const v = K.v, n = dolu(), ek = v.roller.length - n;
      return '<div class="kacis"><div class="krokiyer">' + plan() + '</div><div class="roller"><h2>Dört kişilik iş</h2><ol>' + v.roller.map((r, i) => { const kim = i === K.ben ? v.ben : r.kim; return '<li class="' + (i === K.ben ? 'ben' : kim ? 'dolu' : '') + '"><button data-e="rol:' + i + '"><kbd>' + (i + 1) + '</kbd><span><b>' + e(r.ad) + '</b><small>' + e(r.ne) + '</small><em>' + (kim ? e(kim) : 'aranıyor') + '</em></span><i class="basi"' + (kim ? ' data-tutuluyor' : '') + '></i></button></li>'; }).join('') + '</ol><p class="not">' + (ek ? (K.ben < 0 ? 'Rolünü seç. ' : '') + 'Tek başına çıkılmaz, ' + ek + ' kişi eksik.' : 'Herkes hazır. Tuşa dördünüz birden basacaksınız, biri bırakırsa plan bozulur.') + '</p><p class="ceza">Yakalanırsanız herkese 20 dk ek ceza</p></div></div>';
    },
    tuslar() { return [{ k: ['1'], y: '1–4', e: K.ben < 0 ? 'Rol seç' : 'Rol değiştir' }, { k: ['Enter'], e: 'Hep birlikte başlayın', tut: 2600, kapali: K.ben < 0 || dolu() < K.v.roller.length, is() { K.gitti = true; A.gonder('kacis', 'basla', { kisi: K.v.roller.map((r, i) => i === K.ben ? K.v.ben : r.kim) }); A.kapat(); } }, { k: ['Backspace'], e: 'Yastığın altına koy' }]; },
    tus(k) {
      if (/^[1-4]$/.test(k)) { rol(k - 1); return true; }
      if (k === 'Backspace') { A.gonder('kacis', 'don', {}); return true; }
      return k === 'Enter';
    },
    tikla(is, a) { rol(+a); }
  });
  function rol(i) { const r = K.v.roller[i]; if (!r || r.kim) return; if (r.dis) return; K.ben = K.ben === i ? -1 : i; A.gonder('kacis', 'rol', { rol: r.ad }); }

  /* ==== DUVAR YAZISI ==== boya sıktıkça yazı ortaya çıkar. Kutunun basıncı düşer, çalkalamak gerekir; devriye geçerken durulur. */
  const B = { v: null, p: 0, b: 1, sik: false, raf: 0, son: 0, dev: 0, not: '', sal: 0, nok: 0, bitti: false };
  const yol = t => { const n = 11, x = 420 + t * 780, f = (t * n) % 2; return [x, 250 + (f < 1 ? f : 2 - f) * 330]; };
  A.ekran('boya', {
    yer: 'tam',
    ac(v) { Object.assign(B, { v, p: 0, b: 1, sik: false, dev: 0, not: 'E’yi basılı tut, yazı kendiliğinden yürür.', sal: 0, nok: 0, bitti: false, son: performance.now() }); cancelAnimationFrame(B.raf); const dn = t => { const d = Math.min(.05, (t - B.son) / 1000); B.son = t; akis(d, t); if (A.acik === 'boya') B.raf = requestAnimationFrame(dn); }; B.raf = requestAnimationFrame(dn); },
    kapan() { cancelAnimationFrame(B.raf); },
    ciz() {
      const v = B.v, yz = 'x="800" y="520" text-anchor="middle" font-family="Sedgwick"', r = A.tohum(77); let sac = ''; for (let i = 0; i < 46; i++) sac += '<circle cx="' + (360 + r() * 880).toFixed(0) + '" cy="' + (220 + r() * 430).toFixed(0) + '" r="' + (1.5 + r() * 5).toFixed(1) + '"/>'; let ak = ''; for (let i = 0; i < 9; i++) ak += 'M' + (470 + i * 82 + r() * 40).toFixed(0) + ' ' + (505 + r() * 20).toFixed(0) + 'v' + (30 + r() * 85).toFixed(0);
      return '<div class="boya"><svg viewBox="0 0 1920 1080" class="duvar"><defs><filter id="bul" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="9"/></filter><mask id="bm" maskUnits="userSpaceOnUse" x="250" y="100" width="1120" height="700"><g data-dab fill="#fff" filter="url(#bul)"></g></mask></defs>' +
        '<text x="800" y="500" text-anchor="middle" font-family="Sedgwick" font-size="230" fill="' + v.eski.renk + '" stroke="#14120f" stroke-width="12" paint-order="stroke" opacity=".62" transform="rotate(-3 800 480)">' + e(v.eski.ad) + '</text>' +
        '<g mask="url(#bm)"><text ' + yz + ' font-size="330" fill="#efe6cf" stroke="#efe6cf" stroke-width="96" stroke-linejoin="round" paint-order="stroke">' + e(v.biz.ad) + '</text><text ' + yz + ' font-size="330" fill="' + v.biz.renk + '" stroke="#14120f" stroke-width="22" stroke-linejoin="round" paint-order="stroke">' + e(v.biz.ad) + '</text><path d="' + ak + '" stroke="' + v.biz.renk + '" stroke-width="7" stroke-linecap="round"/><g fill="' + v.biz.renk + '">' + sac + '</g></g><g data-bulut></g></svg><div data-far class="far"></div>' +
        '<div class="kutu3"><svg viewBox="0 0 120 260"><path d="M46 8h28v20H46z" fill="#e9e6da" stroke="#14120f" stroke-width="4"/><path d="M34 28h52l12 26H22z" fill="#b9bfc2" stroke="#14120f" stroke-width="4"/><path d="M18 54h84v190q0 10-10 10H28q-10 0-10-10z" fill="#e9e6da" stroke="#14120f" stroke-width="4"/><rect data-dol x="24" width="72" fill="' + v.biz.renk + '"/><path d="M18 96h84M18 214h84" stroke="#14120f" stroke-width="4"/></svg></div><p class="kontur boyanot">' + e(B.not) + '</p><p class="kontur boyasay">' + e(v.bolge) + ' duvarları<b>' + (v.bizim + (B.bitti ? 1 : 0)) + ' / ' + v.toplam + '</b></p></div>';
    },
    ciz2() { B.nok = 0; akis(0, performance.now()); },
    tuslar: () => B.bitti ? [{ k: ['Enter'], e: 'Kutuyu çöpe at, yürü' }] : [{ k: ['e'], e: 'Boya sık' }, { k: ['r'], e: 'Kutuyu çalkala' }, { k: ['Backspace'], e: 'Bırak, uzaklaş' }],
    tus(k) {
      if (B.bitti) { if (k === 'Enter' || k === 'Backspace') { A.kapat(); return true; } return false; }
      if (k === 'e') { B.sik = true; return true; }
      if (k === 'r') { B.b = Math.min(1, B.b + .34); B.sal = performance.now(); if (B.b > .5) B.not = 'Basınç yerinde.'; return true; }
      return false;
    },
    birak(k) { if (k === 'e') B.sik = false; }
  });
  function akis(d, t) {
    const g = document.querySelector('.boya'); if (!g) return; const P = B.sik && !B.bitti, not = B.not;
    if (P && d) { const h = B.b < .1 ? .05 : .35 + B.b * .65; B.p = Math.min(1, B.p + d * .13 * h); B.b = Math.max(0, B.b - d * .24); if (B.b < .18) B.not = 'Basınç düştü, çalkala.'; }
    /* devriye: yarı yolda bir kez geçer */
    if (!B.dev && B.p > .42) { B.dev = t; B.not = B.v.gozcu + ': Devriye geliyor, dur!'; }
    const f = B.dev ? (t - B.dev) / 1000 : 0, tehlike = B.dev && f > 1.3 && f < 3.7;
    if (B.dev && f >= 3.7 && f < 9 && /Devriye/.test(B.not)) B.not = B.v.gozcu + ': Geçti, devam et.';
    const far = g.querySelector('[data-far]'); far.style.opacity = tehlike ? 1 : 0; if (tehlike) far.style.transform = 'translateX(' + ((f - 1.3) / 2.4 * 190 - 50) + 'rem)';
    if (tehlike && P) { A.gonder('boya', 'goruldu', { oran: B.p }); A.kapat(); return; }
    const m = g.querySelector('[data-dab]'), n = Math.floor(B.p * 150); while (B.nok <= n && B.p > 0) { const [x, y] = yol(B.nok / 150), c = document.createElementNS('http://www.w3.org/2000/svg', 'circle'); c.setAttribute('cx', x.toFixed(0)); c.setAttribute('cy', y.toFixed(0)); c.setAttribute('r', 62 + (B.nok * 37 % 17)); m.append(c); B.nok++; }
    const [x, y] = yol(B.p), s = P ? 1 : 0; g.querySelector('[data-bulut]').innerHTML = B.bitti ? '' : '<circle cx="' + x + '" cy="' + y + '" r="' + (58 + Math.sin(t / 40) * 5) + '" fill="' + B.v.biz.renk + '" opacity="' + s * (.16 + B.b * .2) + '"/><circle cx="' + x + '" cy="' + y + '" r="66" fill="none" stroke="#fff" stroke-width="4" stroke-dasharray="14 12" opacity=".9"/>';
    const dol = g.querySelector('[data-dol]'); dol.setAttribute('y', 100 + (1 - B.b) * 110); dol.setAttribute('height', B.b * 110);
    g.querySelector('.kutu3').classList.toggle('sallan', t - B.sal < 260);
    if (B.p >= 1 && !B.bitti) { B.bitti = true; B.not = 'Duvar bizim. Sabaha kadar silinmezse sayılır.'; A.gonder('boya', 'bitti', { bolge: B.v.bolge }); A.tazele(); return; }
    if (not !== B.not) g.querySelector('.boyanot').textContent = B.not;
  }
})();
