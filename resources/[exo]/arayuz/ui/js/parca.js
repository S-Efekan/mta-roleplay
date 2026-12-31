/* Ortak parçalar ve Lua'dan veriyle açılan genel ekranlar: liste, form, onay.
   Yeni ekran çizerken önce buradakiler kullanılır; görünüş kuralları TASARIM.md içinde. */
(function () {
  'use strict';
  const A = Arayuz, e = A.e, ik = A.ikon;
  const P = A.parca = {
    /* Pencere başlığı: sağ, [küçük yazı, büyük değer] ya da düz yazı */
    bas: (b, alt, sag) => '<header class="bs"><div><h2>' + e(b) + '</h2>' + (alt ? '<p>' + e(alt) + '</p>' : '') + '</div>' + (sag ? '<div class="sg">' + (Array.isArray(sag) ? e(sag[0]) + '<b>' + e(sag[1]) + '</b>' : e(sag)) + '</div>' : '') + '</header>',
    sekme: (l, i, is) => !l || l.length < 2 ? '' : '<nav class="sek">' + l.map((s, n) => '<button class="' + (n === i ? 'ac' : '') + '" data-e="' + (is || 'sekme') + ':' + n + '">' + e(s) + '</button>').join('') + '</nav>',
    satir: (x, sec, ey) => '<button class="st' + (sec ? ' sec' : '') + (x.kapali || x.soluk ? ' kpl' : '') + (x.alt || x.kapali ? '' : ' tekk') + '" data-e="' + ey + '"' + (sec ? ' data-gor' : '') + '>' + (x.yuz != null ? '<span class="fto">' + A.yuzResmi(x.yuz) + '</span>' : x.ik ? ik(x.ik) : '<span></span>') +
      '<span><b>' + e(x.ad) + '</b>' + (x.kapali || x.alt ? '<small>' + e(x.kapali || x.alt) + '</small>' : '') + '</span><em class="' + (x.renk ? 'r-' + e(x.renk) : '') + '">' + e(x.sag || '') + (x.sagAlt ? '<small>' + e(x.sagAlt) + '</small>' : '') + '</em></button>',
    degerler: l => '<dl class="dl">' + l.map(x => '<dt>' + e(x[0]) + '</dt><dd class="' + (x[2] ? 'r-' + e(x[2]) : '') + '">' + e(x[1]) + '</dd>').join('') + '</dl>',
    cubuk: (ad, v, yazi, renk) => '<div class="cbk"><div><span>' + e(ad) + '</span><span>' + e(yazi || '') + '</span></div>' + P.ince(v, renk) + '</div>',
    ince: (v, renk) => '<div class="cb" style="--v:' + A.sinir(+v || 0, 0, 1) + (renk ? ';--r:' + ({ yesil: 'var(--yesil)', kirmizi: 'var(--kirmizi)', mavi: 'var(--mavi)', sari: 'var(--sari)' }[renk] || renk) : '') + '"><i></i></div>',
    ayrinti: x => { const d = x && x.ayrinti; if (!d) return ''; return (d.yuz != null ? A.yuz(d.yuz, 15) : '') + (d.resim ? '<img src="' + e(d.resim) + '" alt="" style="width:100%;border-radius:.6rem">' : '') + (d.baslik !== false ? '<h2 style="font-family:BarlowC;font-weight:600;font-size:3.2rem;line-height:1.1">' + e(d.baslik || x.ad) + '</h2>' : '') + (d.metin ? '<p>' + e(d.metin) + '</p>' : '') + (d.degerler ? P.degerler(d.degerler) : '') + (d.cubuklar || []).map(c => P.cubuk(c[0], c[1], c[2], c[3])).join('') + (d.sartlar ? P.sartlar(d.sartlar) : '') + (x.kapali ? '<p class="uy">' + e(x.kapali) + '</p>' : ''); },
    /* [[metin, tamam, açıklama]] */
    sartlar: l => '<ul class="sartl">' + l.map(s => '<li class="' + (s[1] ? '' : 'yok') + '">' + A.im(s[1]) + '<span>' + e(s[0]) + (s[2] ? '<small>' + e(s[2]) + '</small>' : '') + '</span></li>').join('') + '</ul>',
    miktar: (n, azE, cokE) => '<div class="msr"><button data-e="' + (azE || 'az') + '" aria-label="Azalt">−</button><span>' + A.sayi(n) + '</span><button data-e="' + (cokE || 'cok') + '" aria-label="Artır">+</button></div>'
  };
  A.yuzResmi = i => '<img src="' + (A.yuzYolu || 'yuz/') + (+i || 0) + '.webp" alt="">';
  A.yuz = (i, en) => '<div class="yuz" style="width:' + (en || 15) + 'rem;height:' + (en || 15) * 1.2 + 'rem">' + A.yuzResmi(i) + '</div>';

  /* ---- Liste durumu: ekranlar ve F1 menüsü aynı motoru kullanır ----
     v: { satirlar, sekmeler, sekme, bos, tuslar, miktar:[en az, en çok], ayrinti } */
  A.Liste = function (v, bildir) {
    const L = { v, i: 0, sekme: v.sekme ? v.sekme - 1 : 0, adet: v.miktar ? v.miktar[0] : 1 };
    const ham = () => { let s = L.v.satirlar || []; if (s.length && Array.isArray(s[0])) s = s[L.sekme] || []; return s; };
    const secilir = () => ham().filter(x => !x.grup);
    L.simdi = () => secilir()[L.i];
    const veri = x => ({ id: x && x.id, sira: L.i + 1, sekme: L.sekme + 1, miktar: L.adet });
    const adi = k => k.length > 1 ? k[0].toUpperCase() + k.slice(1) : k;
    const tuslar = () => { const x = L.simdi(); return (x && (x.eylemler || x.ayrinti && x.ayrinti.eylemler) || []).concat(L.v.tuslar || []).map(t => ({ ...t, k: adi(t.k || 'Enter') })); };
    L.genis = () => secilir().some(x => x.ayrinti);
    L.ciz = () => {
      const s = ham(); let n = -1;
      return '<div class="lst" data-kay="l">' + (s.map(x => x.grup ? '<div class="grup">' + e(x.grup) + '</div>' : P.satir(x, ++n === L.i, 'satir:' + n)).join('') || '<div class="bos">' + e(L.v.bos || 'Burada bir şey yok.') + '</div>') + '</div>';
    };
    L.yan = () => { const x = L.simdi(), m = L.v.miktar; return P.ayrinti(x) + (m && x && !x.kapali ? '<div style="margin-top:auto;display:flex;justify-content:space-between;align-items:center">' + P.miktar(L.adet) + '<span class="buyuk" style="font-size:3.4rem">' + (x.fiyat ? A.para(x.fiyat * L.adet) : '') + '</span></div>' : ''); };
    L.tuslar = () => {
      const x = L.simdi();
      return [secilir().length > 1 ? { k: ['ArrowUp', 'ArrowDown'], e: 'Seç' } : null, L.v.sekmeler && L.v.sekmeler.length > 1 ? { k: ['q', 'e'], e: 'Sekme' } : null, L.v.miktar && x ? { k: ['ArrowLeft', 'ArrowRight'], e: 'Miktar' } : null]
        .concat(tuslar().filter(t => x || t.bos).map(t => ({ k: [t.k], e: t.e, tut: t.tut, kapali: t.kapali || x && x.kapali && !t.bos, is: () => bildir(t.is, veri(x)) })));
    };
    L.tus = k => {
      const n = secilir().length, x = L.simdi();
      if ((k === 'ArrowUp' || k === 'ArrowDown') && n) { L.i = A.dongu(L.i + (k === 'ArrowUp' ? -1 : 1), n); bildir('secildi', veri(L.simdi())); return true; }
      if ((k === 'q' || k === 'e') && L.v.sekmeler && L.v.sekmeler.length > 1) { L.sekmeAc(A.dongu(L.sekme + (k === 'q' ? -1 : 1), L.v.sekmeler.length)); return true; }
      if ((k === 'ArrowLeft' || k === 'ArrowRight') && L.v.miktar) { L.adet = A.sinir(L.adet + (k === 'ArrowLeft' ? -1 : 1) * (L.v.miktar[2] || 1), L.v.miktar[0], L.v.miktar[1]); return true; }
      const t = tuslar().find(q => q.k === k && !q.kapali);
      if (t && !t.tut && (x || t.bos) && !(x && x.kapali && !t.bos)) { bildir(t.is, veri(x)); return true; }
      return false;
    };
    L.sekmeAc = i => { L.sekme = i; L.i = 0; bildir('sekme', { sekme: i + 1 }); };
    L.tikla = (is, a) => { if (is === 'satir') { if (L.i === +a) L.tus('Enter'); else L.i = +a; } if (is === 'sekme') L.sekmeAc(+a); if (is === 'az') L.tus('ArrowLeft'); if (is === 'cok') L.tus('ArrowRight'); };
    L.guncelle = (y, eski) => { const id = eski != null ? eski : L.simdi() && L.simdi().id; L.v = Object.assign(L.v, y); const j = secilir().findIndex(x => x.id === id); L.i = j >= 0 ? j : A.sinir(L.i, 0, Math.max(0, secilir().length - 1)); if (L.v.miktar) L.adet = A.sinir(L.adet, L.v.miktar[0], L.v.miktar[1]); };
    return L;
  };

  /* Süreli ekran: v.sure saniye. Süreyi sunucu da tutar, burada yalnız gösterilir */
  let bitis = 0;
  const sureKur = v => { if (v.sure) bitis = performance.now() + v.sure * 1000; };
  const kalan = v => v.sure ? '<div class="sg sy">Kalan<b>' + A.sure((bitis - performance.now()) / 1000) + '</b></div>' : '';
  setInterval(() => { const x = document.querySelector('.ekran .sy b'); if (x) { const s = (bitis - performance.now()) / 1000; x.textContent = A.sure(s); x.parentNode.classList.toggle('kotu', s < 10); } }, 250);
  const basi = v => P.bas(v.baslik, v.alt, v.sag).replace('</header>', kalan(v) + '</header>');

  let G = null;
  A.ekran('liste', {
    yer: () => G.v.yer === 'orta' ? 'masa' : 'sag', kimlik: () => G && G.v.ad,
    /* Aynı liste yenileniyorsa (sekme değişti, bir şey alındı) seçili satır korunur */
    ac(v, ayni) { const o = ayni && G && (v.sekme || 1) === G.sekme + 1 ? G : null; sureKur(v); G = A.Liste(v, (is, d) => A.gonder(G.v.ad || 'liste', is, d)); if (o) { G.i = o.i; G.adet = o.adet; const x = o.simdi(); G.guncelle({}, x && x.id); } },
    guncelle(v) { sureKur(v); G.guncelle(v); },
    ciz() {
      const v = G.v, gen = G.genis(), orta = v.yer === 'orta';
      return '<div class="pn" style="' + (orta ? 'width:' + (gen ? 112 : v.en || 70) + 'rem;max-height:84rem' : '') + '">' + basi(v) + P.sekme(v.sekmeler, G.sekme) +
        (gen && orta ? '<div class="ikili" style="--s:64rem;--d:48rem">' + G.ciz() + '<div class="yn">' + G.yan() + '</div></div>' : G.ciz() + (gen || v.miktar ? '<div class="yn" style="padding:2rem 2.8rem 2.4rem;border-top:.1rem solid var(--cizgi);display:flex;flex-direction:column;gap:1.4rem">' + G.yan() + '</div>' : '')) + '</div>';
    },
    tuslar: () => { const l = G.tuslar(), var_ = l.some(t => t && t.k.includes('Backspace')); return l.concat({ k: [var_ ? 'Escape' : 'Backspace'], e: G.v.geri || 'Kapat' }); },
    tus: k => G.tus(k), tikla: (is, a) => G.tikla(is, a)
  });

  /* ==== FORM ==== alanlar: { id, ad, tur: yazi | sayi | secim, deger, en_az, en_cok, adim, secenekler }
     secenekler: ['Satılık', ...] ya da [['id', 'Satılık'], ...]; cevapta yazı ya da id gelir */
  const F = { v: null, i: 0 }, sid = s => Array.isArray(s) ? s[0] : s, sad = s => Array.isArray(s) ? s[1] : s;
  A.alan = (ad, deger, sec, ey, ok) => '<button class="al' + (sec ? ' sec' : '') + '" data-e="' + ey + '"><span>' + e(ad) + '</span><span>' + (ok ? A.ok('ArrowLeft', 'ok') : '') + '<span>' + deger + '</span>' + (ok ? A.ok('ArrowRight', 'ok') : '') + '</span></button>';
  const yazan = () => { const a = F.v.alanlar[F.i]; return !!a && (a.tur || 'yazi') === 'yazi'; };
  const eksik = () => F.v.alanlar.some(a => (a.tur || 'yazi') === 'yazi' && String(a.deger || '').trim().length < (a.en_az || 0));
  A.ekran('form', {
    kimlik: () => F.v && F.v.ad, ac(v) { sureKur(v); F.v = v; F.i = 0; v.alanlar.forEach(a => { if (a.tur === 'secim') { a.secenekler = a.secenekler || a.secenek || []; a.deger = Math.max(0, a.secenekler.findIndex(s => sid(s) === a.deger)); } else if (a.tur === 'sayi') a.deger = +a.deger || a.en_az || 0; else a.deger = a.deger || ''; }); },
    guncelle(v) { Object.assign(F.v, v); }, yaziyor: yazan,
    ciz: () => '<div class="pn" style="width:' + (F.v.en || 72) + 'rem">' + basi(F.v) + '<div class="gv">' + (F.v.metin ? '<p style="padding:0 1.8rem 1.8rem">' + e(F.v.metin) + '</p>' : '') + F.v.alanlar.map((a, i) => { const s = i === F.i; return A.alan(a.ad, a.tur === 'secim' ? e(sad(a.secenekler[a.deger])) : a.tur === 'sayi' ? (a.para ? A.para(a.deger) : A.sayi(a.deger)) : e(a.gizli ? '•'.repeat(a.deger.length) : a.deger) + (s ? '<i class="imlec"></i>' : ''), s, 'alan:' + i, a.tur === 'secim' || a.tur === 'sayi'); }).join('') + (F.v.not ? '<p class="nt" style="padding:1.6rem 1.8rem 0">' + e(F.v.not) + '</p>' : '') + (F.v.hata ? '<p class="kotu" style="padding:1.6rem 1.8rem 0">' + e(F.v.hata) + '</p>' : '') + '</div></div>',
    tuslar: () => [{ k: ['ArrowUp', 'ArrowDown'], e: 'Satır', kapali: F.v.alanlar.length < 2 }, { k: ['ArrowLeft', 'ArrowRight'], e: 'Değiştir', kapali: yazan() }, { k: ['Enter'], e: F.v.gonder || 'Tamam', tut: F.v.tut, kapali: eksik(), is: yolla }, { k: ['Escape'], e: 'Vazgeç' }],
    tus(k) {
      const a = F.v.alanlar[F.i], n = F.v.alanlar.length;
      if (k === 'ArrowUp' || k === 'ArrowDown') { F.i = A.dongu(F.i + (k === 'ArrowUp' ? -1 : 1), n); return true; } if (k === 'Tab') { F.i = A.dongu(F.i + 1, n); return true; }
      if (k === 'Enter') { if (!eksik() && !F.v.tut) yolla(); return true; } if (k === 'Escape') return false;
      if (a.tur === 'secim' && (k === 'ArrowLeft' || k === 'ArrowRight')) { a.deger = A.dongu(a.deger + (k === 'ArrowLeft' ? -1 : 1), a.secenekler.length); return true; }
      if (a.tur === 'sayi') { const s = v => { a.deger = A.sinir(v, 0, a.en_cok == null ? 1e9 : a.en_cok); }; if (k === 'ArrowLeft' || k === 'ArrowRight') { a.deger = A.sinir(a.deger + (k === 'ArrowLeft' ? -1 : 1) * (a.adim || 1), a.en_az || 0, a.en_cok == null ? 1e9 : a.en_cok); return true; } if (/^\d$/.test(k)) { s(a.deger * 10 + +k); return true; } if (k === 'Backspace') { s(Math.floor(a.deger / 10)); return true; } return true; }
      if (yazan()) { if (k === 'Backspace') a.deger = a.deger.slice(0, -1); else if (k.length === 1 && a.deger.length < (a.en_cok || 40)) a.deger += k; F.v.hata = ''; return true; }
      return k === 'Backspace';
    },
    tikla(is, a) { if (F.i === +a) this.tus('ArrowRight'); F.i = +a; }
  });
  function yolla() { const d = {}; F.v.alanlar.forEach(a => { d[a.id] = a.tur === 'secim' ? sid(a.secenekler[a.deger]) : a.tur === 'sayi' ? Math.max(a.en_az || 0, a.deger) : a.deger.trim(); }); A.gonder(F.v.ad || 'form', 'gonder', d); if (!F.v.kalsin && A.acik === 'form') A.kapat(true, 'cevap'); }

  /* ==== ONAY ==== */
  let O = null;
  const cevap = c => { const ad = O.ad || 'onay', id = O.id; A.gonder(ad, c, { id }); A.kapat(true, 'cevap'); };
  A.ekran('onay', {
    kimlik: () => O && O.ad, ac(v) { sureKur(v); O = v; },
    ciz: () => '<div class="pn" style="width:' + (O.en || 60) + 'rem">' + basi(O) + '<div class="gv"><p>' + e(O.metin || '') + '</p>' + (O.degerler ? '<div style="margin-top:2rem">' + P.degerler(O.degerler) + '</div>' : '') + '</div></div>',
    tuslar: () => [{ k: ['Enter'], e: O.evet || 'Evet', tut: O.tut, is: () => cevap('evet') }, { k: ['Backspace'], e: O.hayir || 'Vazgeç' }],
    tus(k) { if (k === 'Enter') { cevap('evet'); return true; } if (k === 'Backspace' || k === 'Escape') { cevap('hayir'); return true; } return false; }
  });
})();
