/* Minigameler. Lua: exports.arayuz:ac("oyun", {ad = "balik1", tur = "balik", zorluk = 1..5, baslik =, metin =, sure =})
   Cevap: onArayuz(ad, "bitti", {puan = 0..1, basari = puan > 0}). Escape ya da süre bitince puan 0 gelir.
   Tür listesi istemci/kopru.lua içindeki OYUNLAR tablosuyla aynı olmalı. Puan yalnız bir istektir, sunucu süreyi ve yeri ayrıca denetler. */
(function () {
  'use strict';
  const A = Arayuz, e = A.e, P = A.parca, TUR = A.oyunlar = {}, r = (a, b) => a + Math.random() * (b - a), $ = s => document.querySelector('.e-oyun ' + s), $$ = s => [...document.querySelectorAll('.e-oyun ' + s)];
  const G = { v: null, o: null, k: 0, t: 0, sure: 0, raf: 0, son: 0, bitti: null, id: 0 };
  const karis = l => { l = l.slice(); for (let i = l.length - 1; i > 0; i--) { const j = Math.floor(Math.random() * (i + 1)); [l[i], l[j]] = [l[j], l[i]]; } return l; };
  const gidip = p => { p = ((p % 2) + 2) % 2; return p < 1 ? p : 2 - p; }; /* 0→1→0 */
  const yakin = (p, a, b) => A.sinir(1 - Math.abs(p - (a + b) / 2) / ((b - a) / 2), 0, 1); /* aralığın ortası 1, kenarı 0 */
  const nokta = (n, i, sonuc) => '<div class="nk">' + Array.from({ length: n }, (_, j) => '<i class="' + (sonuc[j] == null ? j === i ? 'sim' : '' : sonuc[j] > 0 ? 'iyi' : 'kot') + '"></i>').join('') + '</div>';
  const parla = c => { const p = $('.oya'); if (!p) return; p.classList.remove('dogru', 'yanlis'); void p.offsetWidth; p.classList.add(c); };

  function bitir(puan) {
    if (G.bitti != null) return; puan = Math.round(A.sinir(puan || 0, 0, 1) * 100) / 100; G.bitti = puan; const id = G.id, ad = G.v.ad || 'oyun';
    A.gonder(ad, 'bitti', { puan, basari: puan > 0 }); if (A.acik !== 'oyun' || G.id !== id) return; A.tazele();
    setTimeout(() => { if (A.acik === 'oyun' && G.id === id) A.kapat(true, 'cevap'); }, 900);
  }
  const hata = () => { parla('yanlis'); A.gonder(G.v.ad || 'oyun', 'hata', {}); };
  function dongu(t) {
    const d = Math.min(.05, (t - G.son) / 1000); G.son = t; if (A.acik !== 'oyun') return;
    if (G.bitti == null) { G.t += d; const s = $('.bs b'); if (s && G.sure) s.textContent = Math.max(0, Math.ceil(G.sure - G.t)) + ' sn'; if (G.sure && G.t >= G.sure) bitir(G.o.bitince ? G.o.bitince() : 0); else G.o.kare(d); }
    G.raf = requestAnimationFrame(dongu);
  }
  A.ekran('oyun', {
    yer: 'oyna', elle: 1, kimlik: () => G.v && G.v.ad || 'oyun', uygun: v => !!TUR[v.tur],
    ac(v) { cancelAnimationFrame(G.raf); const k = A.sinir(((+v.zorluk || 1) - 1) / 4, 0, 1); Object.assign(G, { v, k, t: 0, bitti: null, son: performance.now(), id: G.id + 1 }); G.o = TUR[v.tur](k, v); G.sure = v.tur === 'balik' ? 0 : +v.sure || G.o.sure || 0; G.raf = requestAnimationFrame(dongu); },
    kapan() { cancelAnimationFrame(G.raf); if (G.bitti == null) { G.bitti = 0; A.gonder(G.v.ad || 'oyun', 'bitti', { puan: 0, basari: false }); } },
    ciz: () => '<div class="pn oy" style="width:' + (G.o.en || 74) + 'rem">' + P.bas(G.v.baslik || G.o.ad, G.v.metin || G.o.metin, G.sure ? ['Süre', Math.ceil(G.sure - G.t) + ' sn'] : '') + '<div class="oya">' + G.o.ciz() + (G.bitti != null ? '<div class="oson ' + (G.bitti > 0 ? 'iyi' : 'kot') + '"><b>' + (G.bitti > 0 ? '%' + Math.round(G.bitti * 100) : 'Olmadı') + '</b></div>' : '') + '</div></div>',
    ciz2(s) { if (G.o.bagla) G.o.bagla(s.querySelector('.oya')); G.o.kare(0); },
    tuslar: () => G.bitti != null ? [] : G.o.tuslar().concat({ k: ['Escape'], e: 'Bırak' }),
    tus(k) { if (G.bitti != null) return true; if (k === 'Escape' || k === 'Backspace') return false; if (G.o.tus) G.o.tus(k); return true; },
    birak(k) { if (G.o && G.o.birak && G.bitti == null) G.o.birak(k); }
  });
  const BAS = e2 => [{ k: [' '], e: e2 }];
  /* Oyun alanına tıklamak da boşluk tuşu sayılır */
  const tikla = o => { o.bagla = el => el.addEventListener('pointerdown', ev => { ev.preventDefault(); o.tus(' '); const u = () => { removeEventListener('pointerup', u); if (o.birak) o.birak(' '); }; addEventListener('pointerup', u); }); return o; };
  const cizgi = (a, b, x) => '<div class="ray"><i class="ys" style="left:' + a * 100 + '%;width:' + (b - a) * 100 + '%"></i><i class="im2" style="left:' + (x || 0) * 100 + '%"></i></div>';

  /* ---- Balık: vuruşu yakala, sonra balığı yeşil alanda tut ----
     v.sure: kusursuz çekişin saniyesi (büyük balık uzun sürer), v.agirlik 1-5: ağır balık alanı daha sert terk eder */
  TUR.balik = (k, v) => {
    const boy = .34 - k * .14, hiz = v.sure > 0 ? .65 / v.sure : .2, kac = Math.max(.07, hiz * (.85 + k * .3)), ag = 1 + (A.sinir(+v.agirlik || 1, 1, 5) - 1) * .12, o = { ad: 'Balık tut', en: 60, faz: 0, bek: r(1.2, 3), y: .1, h: 0, b: .3, hed: .5, dg: 0, dol: .35, ic: 0, top: 0, bas: false,
      tus(x) { if (x !== ' ') return; if (o.faz === 0) { hata(); o.bek += .8; return; } if (o.faz === 1) { o.faz = 2; A.tazele(); return; } o.bas = true; }, birak() { o.bas = false; },
      ciz: () => o.faz < 2 ? '<p class="bym">' + (o.faz ? 'Şimdi bas!' : 'Bekle, vurunca bas…') + '</p>' : '<div class="blk"><div class="dik"><i class="ys"></i>' + A.ikon('balik') + '</div><div class="blg2"><p>Balığı yeşil alanda tut. Basılı tutunca alan yükselir.</p>' + P.cubuk('Yakalama', o.dol, '', 'yesil') + '</div></div>',
      tuslar: () => BAS(o.faz < 2 ? 'Çek' : 'Yükselt'),
      kare(d) {
        if (o.faz < 2) { o.bek -= d; if (o.faz === 0 && o.bek <= 0) { o.faz = 1; o.bek = 1.1 - k * .4; A.tazele(); parla('dogru'); } else if (o.faz === 1 && o.bek <= 0) bitir(0); return; }
        o.h += (o.bas ? 2.1 : -1.9) * d; o.y += o.h * d; if (o.y < 0) { o.y = 0; o.h = Math.max(0, -o.h * .3); } if (o.y > 1 - boy) { o.y = 1 - boy; o.h = 0; }
        o.dg -= d; if (o.dg <= 0) { o.hed = r(.04, .96); o.dg = r(.5, 1.5 - k * .6); } o.b += A.sinir(o.hed - o.b, -1, 1) * d * (1.5 + k * 2) * ag;
        const ic = o.b >= o.y && o.b <= o.y + boy; if (d) { o.top += d; if (ic) o.ic += d; o.dol = A.sinir(o.dol + (ic ? hiz : -kac) * d, 0, 1); }
        const s = $('.dik .ys'); if (s) { s.style.cssText = 'bottom:' + o.y * 100 + '%;height:' + boy * 100 + '%'; s.classList.toggle('dis', !ic); $('.dik .ik').style.bottom = 'calc(' + o.b * 100 + '% - 1.6rem)'; $('.cb').style.setProperty('--v', o.dol); }
        if (o.dol >= 1) bitir(.4 + .6 * o.ic / o.top); else if (o.dol <= 0) bitir(0);
      } }; return tikla(o); };

  /* Çizgi gidip gelir, yeşilde basılır: odun, mühür */
  const vurus = (ad, metin, n, bas, hizF, enF, ek) => k => {
    const o = { ad, metin, en: 74, i: 0, s: [], p: 0, a: 0, b: 0, sure: 0,
      yeni() { const w = enF(k, o.i); o.a = r(.12, .88 - w); o.b = o.a + w; o.p = Math.random() < .5 ? 0 : 1; }, x: () => gidip(o.p),
      tus(t) { if (t !== ' ') return; const y = yakin(o.x(), o.a, o.b), ok = o.x() >= o.a && o.x() <= o.b; o.s.push(ok ? .55 + .45 * y : 0); if (ok) parla('dogru'); else hata(); if (o.s.length >= n) { const p = o.s.reduce((q, w) => q + w, 0) / n; bitir(o.s.filter(Boolean).length * 2 < n ? 0 : p); return; } o.i++; o.yeni(); A.tazele(); parla(ok ? 'dogru' : 'yanlis'); },
      ciz: () => (ek ? ek(o, n) : '') + cizgi(o.a, o.b, o.x()) + nokta(n, o.i, o.s), tuslar: () => BAS(bas),
      kare(d) { o.p += d * hizF(k, o.i); $$('.im2').forEach(m => { m.style.left = o.x() * 100 + '%'; }); } }; o.yeni(); return tikla(o); };
  TUR.odun = vurus('Ağaç kes', 'Çizgi yeşildeyken vur', 6, 'Vur', (k, i) => .8 + k * .7 + i * .1, k => .2 - k * .1);
  TUR.muhur = vurus('Mühür bas', 'Mührü çizginin üstünde durdur', 3, 'Bas', (k, i) => .55 + k * .55 + i * .12, k => .2 - k * .08, o => '<div class="mhr"><span class="im2" style="left:' + o.x() * 100 + '%">Los Santos</span><i style="left:' + (o.a + o.b) * 50 + '%"></i></div>');

  /* ---- Maden: halka daireye oturunca tıkla ---- */
  TUR.maden = k => {
    const n = 7, sr = 1.5 - k * .6, o = { ad: 'Cevher kır', metin: 'Halka daireye oturunca tıkla', en: 80, i: 0, s: [], t: 0, x: 50, y: 50,
      yeni() { o.x = r(12, 88); o.y = r(20, 80); o.t = 0; }, son(p) { o.s.push(p); if (p) parla('dogru'); else hata(); if (o.s.length >= n) { bitir(o.s.filter(Boolean).length < 3 ? 0 : o.s.reduce((a, b) => a + b, 0) / n); return; } o.i++; o.yeni(); A.tazele(); parla(p ? 'dogru' : 'yanlis'); },
      ciz: () => '<div class="mdn"><button class="hdf" style="left:' + o.x + '%;top:' + o.y + '%"><i></i></button></div>' + nokta(n, o.i, o.s), tuslar: () => [],
      bagla(el) { const h = el.querySelector('.hdf'); h.addEventListener('pointerdown', ev => { ev.preventDefault(); ev.stopPropagation(); if (G.bitti != null) return; const f = Math.abs(o.t / sr - 1); o.son(f < .28 ? 1 - f * 1.8 : 0); }); },
      kare(d) { o.t += d; const h = $('.hdf i'); if (h) h.style.transform = 'scale(' + Math.max(.4, 1 + (1 - o.t / sr) * 2) + ')'; if (o.t > sr * 1.35) o.son(0); } }; o.yeni(); return o; };

  /* ---- Av: hedef kaçarken nişan al, üç mermi ---- */
  TUR.av = k => {
    const o = { ad: 'Nişan al', metin: 'Nefesini tut, ortasından vur', en: 80, sure: 14, s: [], t: 0, mx: 50, my: 50, f: r(0, 9), nefes: 1, tut: false,
      hx: () => 50 + Math.sin(o.t * (.7 + k * .6) + o.f) * 38, hy: () => 52 + Math.sin(o.t * 1.7 + o.f * 2) * 14,
      nx: () => o.mx + Math.sin(o.t * 2.3) * (o.tut ? .3 : 2 + k * 2), ny: () => o.my + Math.cos(o.t * 3.1) * (o.tut ? .5 : 3 + k * 3),
      ates() { const dx = (o.nx() - o.hx()) * 1.9, dy = o.ny() - o.hy(), u = Math.hypot(dx, dy), p = u < 4.5 ? 1 : u < 14 ? .6 : 0; o.s.push(p); if (p === 1 || o.s.length >= 3) { const en = Math.max(...o.s); bitir(en ? en - (o.s.length - 1) * .15 : 0); return; } if (p) parla('dogru'); else hata(); A.tazele(); parla(p ? 'dogru' : 'yanlis'); },
      ciz: () => '<div class="avl"><div class="hyv"><i></i></div><svg class="nsn" viewBox="0 0 100 100"><circle cx="50" cy="50" r="38"/><path d="M50 2v34M50 64v34M2 50h34M64 50h34"/></svg></div>' + nokta(3, o.s.length, o.s), tuslar: () => [{ k: [' '], e: 'Nefesini tut' }],
      tus(x) { if (x === ' ') o.tut = true; }, birak() { o.tut = false; },
      bagla(el) { const a = el.querySelector('.avl'), m = ev => { const b = a.getBoundingClientRect(); o.mx = A.sinir((ev.clientX - b.left) / b.width * 100, 0, 100); o.my = A.sinir((ev.clientY - b.top) / b.height * 100, 0, 100); }; a.addEventListener('pointermove', m); a.addEventListener('pointerdown', ev => { ev.preventDefault(); m(ev); if (G.bitti == null) o.ates(); }); },
      kare(d) { o.t += d; if (o.tut) { o.nefes -= d / 2.5; if (o.nefes <= 0) o.tut = false; } else o.nefes = Math.min(1, o.nefes + d / 3); const h = $('.hyv'), s = $('.nsn'); if (h) { h.style.left = o.hx() + '%'; h.style.top = o.hy() + '%'; s.style.left = o.nx() + '%'; s.style.top = o.ny() + '%'; } } }; return o; };

  /* ---- Tarla: okları sırayla bas ---- */
  TUR.tarla = k => {
    const n = 10 + Math.round(k * 6), YN = ['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight'], l = Array.from({ length: n }, () => YN[Math.floor(Math.random() * 4)]), o = { ad: 'Ürünü topla', metin: 'Okları sırayla bas', en: 74, sure: 12 - k * 3, i: 0, h: 0,
      tus(x) { if (!YN.includes(x)) return; if (x === l[o.i]) { o.i++; if (o.i >= n) { bitir(Math.max(.2, 1 - o.h * .08 - Math.max(0, G.t / G.sure - .55) * .6)); return; } A.tazele(); } else { o.h++; hata(); } },
      ciz: () => '<div class="oklar">' + l.slice(0).map((x, i) => '<span class="' + (i < o.i ? 'gec' : i === o.i ? 'sim' : '') + '">' + A.ok(x) + '</span>').join('') + '</div>', tuslar: () => [{ k: YN, e: 'Topla' }], bitince: () => o.i / n < .5 ? 0 : o.i / n * .5, kare() { } }; return o; };

  /* ---- Fırın: üç pizza, her birini yeşilde çıkar ---- */
  TUR.firin = k => {
    const f = [0, 1, 2].map(i => { const w = .17 - k * .07, a = r(.5, .74); return { a, b: a + w, p: -i * r(.12, .3), h: r(.13, .2) + k * .08, s: null }; }), o = { ad: 'Fırın', metin: 'Yeşildeyken çıkar: erken çiğ, geç yanık', en: 74,
      al(i) { const q = f[i]; if (!q || q.s != null || q.p <= 0) return; const ok = q.p >= q.a && q.p <= q.b; q.s = ok ? .6 + .4 * yakin(q.p, q.a, q.b) : 0; if (ok) parla('dogru'); else hata(); if (f.every(x => x.s != null)) { const p = f.reduce((a, x) => a + x.s, 0) / 3; bitir(p); return; } A.tazele(); parla(ok ? 'dogru' : 'yanlis'); },
      tus(x) { if (/^[1-3]$/.test(x)) o.al(x - 1); }, ciz: () => f.map((q, i) => '<button class="frn' + (q.s == null ? '' : q.s ? ' iyi' : ' kot') + '" data-f="' + i + '"><kbd>' + (i + 1) + '</kbd>' + cizgi(q.a, q.b, Math.max(0, q.p)) + '<span>' + (q.s == null ? '' : q.s ? 'Pişti' : q.p < q.a ? 'Çiğ' : 'Yandı') + '</span></button>').join(''), tuslar: () => [{ k: ['1', '2', '3'], e: 'Çıkar' }],
      bagla(el) { el.querySelectorAll('[data-f]').forEach(b => b.addEventListener('pointerdown', ev => { ev.preventDefault(); if (G.bitti == null) o.al(+b.dataset.f); })); },
      kare(d) { $$('.frn .im2').forEach((m, i) => { const q = f[i]; if (q.s == null) { q.p += q.h * d; if (q.p >= 1) { q.p = 1; o.al(i); return; } m.style.left = Math.max(0, q.p) * 100 + '%'; } }); } }; return o; };

  /* ---- Yük: kolileri kasaya diz, ağırlık ortada kalsın ---- */
  TUR.yuk = k => {
    const n = 5 + (k > .5 ? 1 : 0), ag = karis([8, 12, 15, 20, 25, 30, 35].slice(k > .5 ? 0 : 1)).slice(0, n), yr = Array(n).fill(null), o = { ad: 'Yükü yerleştir', metin: 'Ağırlık ortada kalsın', en: 80, sure: 20 - k * 6, i: 0, s: 0,
      denge() { let a = 0, t = 0; yr.forEach((q, i) => { if (q) { a += q * (i - (n - 1) / 2); t += q; } }); return t ? a / t / ((n - 1) / 2) : 0; },
      koy(s) { if (yr[s] != null || s < 0 || s >= n) return; yr[s] = ag[o.i++]; if (o.i >= n) { const d = Math.abs(o.denge()); A.tazele(); bitir(d > .4 ? 0 : 1 - d * 1.6); return; } while (yr[o.s] != null) o.s = (o.s + 1) % n; A.tazele(); },
      tus(x) { if (x === 'ArrowLeft' || x === 'ArrowRight') { do o.s = A.dongu(o.s + (x === 'ArrowLeft' ? -1 : 1), n); while (yr[o.s] != null); A.tazele(); } else if (x === 'Enter' || x === ' ') o.koy(o.s); else if (/^[1-6]$/.test(x)) o.koy(x - 1); },
      ciz: () => '<div class="msat" style="margin-bottom:2rem"><span class="nt">Sıradaki koli</span><span class="buyuk">' + (ag[o.i] ? ag[o.i] + ' kg' : '') + '</span></div><div class="ksa" style="--n:' + n + '">' + yr.map((q, i) => '<button data-y="' + i + '" class="' + (q ? 'dolu' : i === o.s ? 'sim' : '') + '">' + (q ? '<i style="height:' + (26 + q * 1.9) + '%">' + q + '</i>' : i + 1) + '</button>').join('') + '</div><div class="dng"><i style="left:' + (50 + o.denge() * 50) + '%"></i></div>',
      bagla(el) { el.querySelectorAll('[data-y]').forEach(b => b.addEventListener('pointerdown', ev => { ev.preventDefault(); if (G.bitti == null) o.koy(+b.dataset.y); })); },
      tuslar: () => [{ k: ['ArrowLeft', 'ArrowRight'], e: 'Yer' }, { k: ['Enter'], e: 'Koy' }], kare() { } }; return o; };

  /* ---- Sipariş: sırayı aklında tut ---- */
  TUR.siparis = k => {
    const M = ['Ekmek', 'Et', 'Peynir', 'Marul', 'Domates', 'Soğan', 'Turşu', 'Sos'], n = 4 + Math.round(k * 3), l = Array.from({ length: n }, () => Math.floor(Math.random() * 8)), gor = 1.4 + n * .45 - k * .8, o = { ad: 'Siparişi hazırla', en: 78, sure: gor + 12, i: 0, h: 0, faz: 0,
      sec(x) { if (o.faz === 0) return; if (l[o.i] === x) { o.i++; parla('dogru'); if (o.i >= n) { bitir(Math.max(.2, 1 - o.h * .3)); return; } } else { o.h++; if (o.h >= 3) { hata(); bitir(0); return; } hata(); } A.tazele(); parla(l[o.i - 1] === x ? 'dogru' : 'yanlis'); },
      tus(x) { if (/^[1-8]$/.test(x)) o.sec(x - 1); }, tuslar: () => o.faz ? [{ k: ['1'], y: '1–8', e: 'Ekle' }] : [],
      ciz: () => '<ol class="spr">' + l.map((x, i) => '<li class="' + (o.faz && i < o.i ? 'iyi' : o.faz && i === o.i ? 'sim' : '') + '">' + (o.faz && i >= o.i ? '?' : M[x]) + '</li>').join('') + '</ol>' + (o.faz ? '<div class="mlz">' + M.map((m, i) => '<button data-m="' + i + '"><kbd>' + (i + 1) + '</kbd>' + m + '</button>').join('') + '</div>' : '<p class="bym" style="padding:3rem 0 1rem">Sırayı aklında tut</p>'),
      bagla(el) { el.querySelectorAll('[data-m]').forEach(b => b.addEventListener('pointerdown', ev => { ev.preventDefault(); if (G.bitti == null) o.sec(+b.dataset.m); })); },
      kare() { if (!o.faz && G.t > gor) { o.faz = 1; A.tazele(); } } }; return o; };

  /* ---- Kilit: beş pim, sırayla ---- */
  TUR.kilit = k => {
    const w = .24 - k * .13, pim = Array.from({ length: 5 }, () => { const a = r(.2, .92 - w); return [a, a + w]; }), o = { ad: 'Kilidi aç', metin: 'Çizgi yeşildeyken bas', en: 60, i: 0, h: 0, p: 0, top: 0,
      tus(x) { if (x !== ' ') return; const y = gidip(o.p), [a, b] = pim[o.i]; if (y >= a && y <= b) { o.top += .6 + .4 * yakin(y, a, b); o.i++; o.p = 0; if (o.i >= 5) { bitir(o.top / 5 - o.h * .1); return; } A.tazele(); parla('dogru'); } else { o.h++; o.p = 0; hata(); if (o.h >= 3) { bitir(0); return; } A.tazele(); parla('yanlis'); } },
      ciz: () => '<div class="pml">' + pim.map((q, i) => '<div class="dik' + (i < o.i ? ' iyi' : i === o.i ? ' sim' : '') + '"><i class="ys" style="bottom:' + q[0] * 100 + '%;height:' + w * 100 + '%"></i><i class="im3"></i></div>').join('') + '</div>' + nokta(3, 3 - o.h - 1, [0, 1, 2].map(i => i >= 3 - o.h ? 0 : null)), tuslar: () => BAS('Pimi oturt'),
      kare(d) { o.p += d * (.9 + k * .9); const m = $('.dik.sim .im3'); if (m) m.style.bottom = gidip(o.p) * 100 + '%'; } }; return tikla(o); };

  /* ---- Kablo: aynı renkleri bağla ---- */
  TUR.kablo = k => {
    const R = ['#f0523f', '#ffb834', '#4a97ff', '#6cc56f', '#c77dff'].slice(0, k > .6 ? 5 : 4), n = R.length, sag = karis(R.map((_, i) => i)), bag = Array(n).fill(null), Y = i => 40 + i * 62, o = { ad: 'Kabloları bağla', metin: 'Aynı renkleri birleştir', en: 76, sure: 15 - k * 5, h: 0, cek: null, fx: 0, fy: 0,
      yol: (i, x, y) => 'M30 ' + Y(i) + 'C260 ' + Y(i) + ' ' + (x - 230) + ' ' + y + ' ' + x + ' ' + y,
      dene(i, j) { if (bag[i] != null || bag.includes(j)) return; if (sag[j] === i) { bag[i] = j; if (bag.every(x => x != null)) { bitir(1 - o.h * .2); return; } A.tazele(); parla('dogru'); } else { o.h++; hata(); if (o.h >= 3) { bitir(0); return; } A.tazele(); parla('yanlis'); } },
      ciz: () => '<svg class="kbl" viewBox="0 0 660 ' + (Y(n - 1) + 40) + '">' + R.map((c, i) => (bag[i] != null ? '<path d="' + o.yol(i, 630, Y(bag[i])) + '" stroke="' + c + '"/>' : '') + '<circle data-sol="' + i + '" cx="30" cy="' + Y(i) + '" r="20" fill="' + c + '"/><circle cx="630" cy="' + Y(i) + '" r="20" fill="' + R[sag[i]] + '"/>').join('') + '<path class="cek" d=""/></svg>', tuslar: () => [],
      bagla(el) {
        const s = el.querySelector('svg'), yr = ev => { const b = s.getBoundingClientRect(), z = 660 / b.width; return [(ev.clientX - b.left) * z, (ev.clientY - b.top) * z]; }, c = s.querySelector('.cek');
        s.addEventListener('pointerdown', ev => { ev.preventDefault(); if (G.bitti != null) return; const [x, y] = yr(ev), i = R.findIndex((_, q) => Math.hypot(x - 30, y - Y(q)) < 34); if (i < 0 || bag[i] != null) return; c.setAttribute('stroke', R[i]);
          const m = q => { const [a, b] = yr(q); c.setAttribute('d', o.yol(i, a, b)); }, u = q => { removeEventListener('pointermove', m); removeEventListener('pointerup', u); c.setAttribute('d', ''); const [a, b] = yr(q), j = R.findIndex((_, z) => Math.hypot(a - 630, b - Y(z)) < 40); if (j >= 0 && G.bitti == null) o.dene(i, j); }; addEventListener('pointermove', m); addEventListener('pointerup', u); });
      }, kare() { } }; return o; };

  /* ---- Isı: göstergeyi kayan aralıkta tut ---- */
  TUR.isi = k => {
    const w = .28 - k * .14, o = { ad: 'Isıyı ayarla', metin: 'Basılı tutunca ısınır, bırakınca soğur', en: 74, sure: 10 + k * 3, p: .1, h: 0, a: .4, hd: .4, dg: 0, ic: 0, top: 0, bas: false,
      tus(x) { if (x === ' ') o.bas = true; }, birak() { o.bas = false; }, ciz: () => cizgi(o.a, o.a + w, o.p) + '<div style="margin-top:2.4rem">' + P.cubuk('Aralıkta kalma', o.top ? o.ic / o.top : 0, '', 'yesil') + '</div>', tuslar: () => BAS('Isıt'), bitince: () => { const p = o.ic / Math.max(.1, o.top); return p < .4 ? 0 : p; },
      kare(d) { o.dg -= d; if (o.dg <= 0) { o.hd = r(.12, .92 - w); o.dg = r(1.4, 2.6 - k); } o.a += A.sinir(o.hd - o.a, -1, 1) * d * (.5 + k * .6); o.h += ((o.bas ? .95 : -.8) - o.h * 1.4) * d * 1.6; o.p = A.sinir(o.p + o.h * d, 0, 1); if (o.p === 0 || o.p === 1) o.h = 0; const ic = o.p >= o.a && o.p <= o.a + w; if (d && G.t > 1.2) { o.top += d; if (ic) o.ic += d; } const m = $('.im2'); if (m) { m.style.left = o.p * 100 + '%'; $('.ys').style.left = o.a * 100 + '%'; $('.cb').style.setProperty('--v', o.top ? o.ic / o.top : 0); } } }; return tikla(o); };

  /* ---- Çizgi: fareyi basılı tutup yolu izle ---- */
  TUR.cizgi = k => {
    const n = 90, pt = []; const f1 = r(0, 6), f2 = r(0, 6), g1 = 5.2 + k * 3, g2 = 9 + k * 5; for (let i = 0; i <= n; i++) { const t = i / n; pt.push([50 + t * 700, 170 + Math.sin(t * g1 + f1) * 78 + Math.sin(t * g2 + f2) * 36]); }
    const yr = 34 - k * 12, d = l => l.length ? 'M' + l.map(p => p[0].toFixed(0) + ' ' + p[1].toFixed(0)).join('L') : '', o = { ad: 'Duvarı boya', metin: 'Basılı tut, çizginin üstünden git', en: 80, sure: 15 - k * 4, i: 0, bas: false, ic: 0, dis: 0, x: 0, y: 0,
      ciz: () => '<svg class="czg" viewBox="0 0 800 340"><path class="yl" d="' + d(pt) + '" stroke-width="' + yr * 2 + '"/><path class="orta" d="' + d(pt) + '"/><path class="boyali" stroke="' + e(G.v.renk || '#f0523f') + '" stroke-width="' + yr * 1.5 + '" d="' + d(pt.slice(0, o.i + 1)) + '"/><circle cx="' + pt[0][0] + '" cy="' + pt[0][1] + '" r="' + (yr * .7) + '" fill="#6cc56f"/><circle cx="' + pt[n][0] + '" cy="' + pt[n][1] + '" r="' + (yr * .7) + '" fill="#f3f3f0"/></svg>', tuslar: () => [], bitince: () => 0,
      bagla(el) { const s = el.querySelector('svg'), m = ev => { const b = s.getBoundingClientRect(), z = 800 / b.width; o.x = (ev.clientX - b.left) * z; o.y = (ev.clientY - b.top) * z; }; s.addEventListener('pointerdown', ev => { ev.preventDefault(); m(ev); o.bas = true; }); s.addEventListener('pointermove', m); addEventListener('pointerup', () => { o.bas = false; }, { once: false }); },
      kare(dt) { if (!o.bas || !dt) return; const h = pt[o.i + 1], u = Math.min(...pt.slice(Math.max(0, o.i - 4), o.i + 8).map(p => Math.hypot(p[0] - o.x, p[1] - o.y))); if (u <= yr) o.ic += dt; else if (o.i > 0) o.dis += dt; let g = 0; while (o.i < n && g < 6 && u <= yr * 1.6 && o.x >= pt[o.i + 1][0] - yr) { o.i++; g++; } if (g) $('.boyali').setAttribute('d', d(pt.slice(0, o.i + 1))); if (o.i >= n) bitir(Math.max(.05, o.ic / (o.ic + o.dis))); } }; return o; };
  A.oyunTurleri = Object.keys(TUR);
})();
