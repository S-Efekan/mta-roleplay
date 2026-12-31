/* Herkesin kullandığı ekranlar: telefon, cüzdan, envanter, bankamatik, kimlik çıkarma, yaralı, yardım */
(function () {
  'use strict';
  const A = Arayuz, e = A.e, ik = A.ikon, YON = { ArrowUp: -1, ArrowDown: 1 };

  A.yuz = (i, en) => '<div class="yuz" style="' + (en ? 'width:' + en + 'rem;height:' + en * 1.267 + 'rem;' : '') + 'background-position:' + (i / 7 * 100).toFixed(3) + '% 0"></div>';
  const gil = (r1, r2) => { let s = ''; for (let i = 0; i < 26; i++) { let d = ''; for (let x = 0; x <= 600; x += 12) d += (x ? 'L' : 'M') + x + ' ' + (190 + Math.sin(x / 46 + i * .24) * (150 - i * 4) + Math.cos(x / 21 + i * .5) * 16).toFixed(1); s += '<path d="' + d + '" stroke="' + (i % 2 ? r1 : r2) + '"/>'; } return '<svg class="gil" viewBox="0 0 600 378" preserveAspectRatio="none" fill="none" stroke-width=".8" opacity=".55" aria-hidden="true">' + s + '</svg>'; };
  const G1 = gil('#8fb0bf', '#c9a7b8'), G2 = gil('#c98a99', '#dba2ae'), G3 = gil('#b59c3f', '#c7b25c'), G4 = gil('#2f7f6e', '#27705f');

  /* ---- Kartlar: cüzdan, polis ve nüfus ekranı aynı çizimi kullanır ---- */
  A.kart = function (k) {
    const al = (a, d, g) => '<div' + (g ? ' class="gen"' : '') + '><dt>' + e(a) + '</dt><dd>' + (d === '' || d == null ? '&nbsp;' : e(d)) + '</dd></div>';
    if (k.tur === 'kimlik') return '<div class="kart">' + G1 + '<div class="icerik"><header><div>San Andreas Eyaleti<small>Kimlik kartı</small></div><div>' + e(k.no) + '</div></header><div class="iki">' + A.yuz(k.yuz) +
      '<dl>' + al('Soyadı', k.soyad, 1) + al('Adı', k.ad, 1) + al('Doğum', k.dogum) + al('Memleket', k.memleket) + '</dl></div><footer><span>Nüfus Müdürlüğü, Los Santos</span><span class="imza">' + e(k.ad ? k.ad[0] + '. ' + k.soyad : '') + '</span></footer></div></div>';
    if (k.tur === 'ehliyet') return '<div class="kart ehliyet">' + G2 + '<div class="icerik"><header><div>San Andreas Eyaleti<small>Sürücü belgesi</small></div><div>' + e(k.no) + '</div></header><div class="iki">' + A.yuz(k.yuz) +
      '<dl>' + al('Soyadı, adı', k.soyad + ', ' + k.ad, 1) + al('Veriliş', k.verilis) + al('Ceza puanı', k.puan + ' / 100') + '<div class="gen"><dt>Sınıflar</dt><dd class="sinif">' + ['A', 'B', 'C', 'Taksi'].map(s => '<b class="' + (k.siniflar.includes(s) ? 'var' : '') + '">' + s + '</b>').join('') + '</dd></div></dl></div><footer><span>100 puanda belge askıya alınır</span></footer></div></div>';
    if (k.tur === 'ruhsat') return '<div class="kart ruhsat">' + G3 + '<div class="icerik"><header><div>' + e(k.baslik) + '<small>' + e(k.kurum) + '</small></div><div>' + e(k.no) + '</div></header><dl>' + al('Sahibi', k.ad + ' ' + k.soyad, 1) + al('Veriliş', k.verilis) + al('Bedeli', k.bedel) + al('Geçerli yerler', k.yerler, 1) + '</dl><footer><span>Başkasına devredilemez</span></footer><div class="muhur" style="right:3rem;bottom:3rem">San Andreas<br>Ticaret Odası</div></div></div>';
    return '<div class="kart banka">' + G4 + '<div class="icerik"><header><div>Kooperatif Bankası<small>Vadesiz hesap</small></div><div class="cip"></div></header><div class="no">' + e(k.no) + '</div><footer><span>' + e(k.ad + ' ' + k.soyad) + '</span><span>Bankamatiklerde geçer</span></footer></div></div>';
  };

  /* ==== TELEFON ==== */
  const MENU = [['kisi', 'Rehber', 'rehber'], ['zarf', 'Mesaj', 'mesaj'], ['deste', 'Banka', 'banka'], ['taksi', 'Taksi', 'taksi'], ['ilan', 'İlan', 'ilan'], ['sebze', 'Haller', 'hal'], ['pin', 'Konum', 'konum'], ['haber', 'Haber', 'haber'], ['ayar', 'Ayar', 'ayar']];
  const T = { v: null, s: 'bos', sec: 0, no: '', yigin: [], acikMesaj: 0, bilgi: null };
  const git = (s, sc) => { T.yigin.push([T.s, T.sec]); T.s = s; T.sec = sc || 0; };
  const don = () => { const y = T.yigin.pop(); if (!y) return false; [T.s, T.sec] = y; return true; };
  const liste = {
    rehber: () => T.v.rehber.map(r => ({ a: r.ad, is: () => { T.no = r.no; T.bilgi = { b: 'Aranıyor', m: [r.ad, r.no], alt: 'arama' }; A.gonder('telefon', 'ara', { no: r.no }); git('bilgi'); } })),
    mesaj: () => T.v.mesajlar.map((m, i) => ({ a: (m.yeni ? '● ' : '') + m.kim, s: m.saat, is: () => { m.yeni = false; T.acikMesaj = i; git('yazisma'); } })),
    banka: () => [{ a: 'Havale yap', is: () => { T.bilgi = { b: 'Havale', m: ['Alıcıyı rehberden', 'seç, tutarı yaz.', 'Kesinti: % 0'] }; git('bilgi'); } }, { a: 'Son hareketler', is: () => git('hareket') }],
    taksi: () => T.v.taksiler.map(t => ({ a: t.ad, s: t.sure, is: () => { T.bilgi = { b: 'Taksi yolda', m: [t.ad, 'Tahmini ' + t.sure, t.not] }; A.gonder('telefon', 'taksi', t); git('bilgi'); } })),
    ilan: () => T.v.ilanlar.map(t => ({ a: t.b, is: () => { T.bilgi = { b: 'İlan', m: [t.b, ...t.m], alt: 'Ara ' + t.no }; git('bilgi'); } })),
    hal: () => T.v.haller.map(h => ({ a: h.ad, s: h.ne, is: () => { T.bilgi = { b: h.ad, m: h.fiyat }; git('bilgi'); } })),
    konum: () => T.v.yerler.map(y => ({ a: y.ad, s: y.m, is: () => { A.gonder('telefon', 'yol', y); T.bilgi = { b: 'Yol çizildi', m: [y.ad, 'Radarda mavi çizgiyi', 'izle.'] }; git('bilgi'); } })),
    haber: () => T.v.haberler.map(h => ({ a: h.b, is: () => { T.bilgi = { b: 'Haber', m: [h.b, ...h.m] }; git('bilgi'); } })),
    ayar: () => [['Ses', 'ses'], ['Titreşim', 'titresim'], ['Numaramı gizle', 'gizli']].map(([a, k]) => ({ a, s: T.v.ayar[k] ? 'açık' : 'kapalı', is: () => { T.v.ayar[k] = !T.v.ayar[k]; } })),
    acil: () => [['Polis', 'polis'], ['Ambulans', 'ambulans'], ['İtfaiye', 'itfaiye']].map(([a, k], i) => ({ a: (i + 1) + ' ' + a, is: () => { A.gonder('telefon', 'acil', { birim: k }); T.bilgi = { b: '112', m: [a + ' çağrıldı.', 'Konumun iletildi:', T.v.konum, '', 'Hatta kal.'] }; git('bilgi'); } })),
    hareket: () => T.v.hareketler.map(h => ({ a: h[0], s: (h[1] > 0 ? '+' : '−') + A.sayi(h[1]), is: () => { } }))
  };
  const HAZIR = ['Tamam', 'Geliyorum', 'Şimdi olmaz', 'Konum at'];
  function lcdIc() {
    const v = T.v;
    if (T.s === 'bos') return '<div class="bosluk">' + (T.no ? '<div class="no">' + e(T.no) + '</div><p>' + (T.no === '112' ? 'Acil çağrı' : 'Ara?') + '</p>' : '<div class="sa">' + e(A.durum.saat || v.saat) + '</div><p>' + e(v.tarih) + '</p>' + (v.mesajlar.some(m => m.yeni) ? '<span class="yeni">' + A.piksel('zarf', 16) + v.mesajlar.filter(m => m.yeni).length + ' yeni mesaj</span>' : '')) + '</div>';
    if (T.s === 'menu') return '<div class="menu">' + MENU.map((m, i) => '<button data-e="menu:' + i + '" class="' + (i === T.sec ? 'sec' : '') + '">' + A.piksel(m[0], 20) + m[1] + '</button>').join('') + '</div>';
    if (T.s === 'yazisma') { const m = v.mesajlar[T.acikMesaj]; return '<div class="bas"><span>' + e(m.kim) + '</span></div>' + m.y.slice(-3).map(y => '<div class="bal ' + (y[0] ? 'ben' : '') + '">' + e(y[1]) + '</div>').join(''); }
    if (T.s === 'cevap') return '<div class="bas"><span>Cevap</span></div>' + HAZIR.map((h, i) => '<button class="sat ' + (i === T.sec ? 'sec' : '') + '" data-e="cevap:' + i + '"><span>' + (i + 1) + ' ' + h + '</span></button>').join('');
    if (T.s === 'bilgi') return '<div class="bas"><span>' + e(T.bilgi.b) + '</span></div><div class="met">' + T.bilgi.m.map(e).join('<br>') + '</div>';
    const l = liste[T.s](), bs = { rehber: 'Rehber', mesaj: 'Mesajlar', banka: 'Banka', taksi: 'Taksi çağır', ilan: 'İlanlar', hal: 'Fiyat defterim', konum: 'Nereye?', haber: 'San News', ayar: 'Ayarlar', acil: '112 Acil', hareket: 'Hareketler' }[T.s];
    const ilk = Math.max(0, Math.min(T.sec - 2, l.length - 5));
    return '<div class="bas"><span>' + bs + '</span><span>' + (l.length > 5 ? (T.sec + 1) + '/' + l.length : '') + '</span></div>' + (T.s === 'banka' ? '<div class="buyuk">' + A.para(v.banka) + '</div>' : '') +
      l.slice(ilk, ilk + 5).map((x, i) => '<button class="sat ' + (i + ilk === T.sec ? 'sec' : '') + '" data-e="satir:' + (i + ilk) + '"><span>' + e(x.a) + '</span>' + (x.s ? '<span>' + e(x.s) + '</span>' : '') + '</button>').join('');
  }
  const altlar = () => T.s === 'bos' ? (T.no ? ['Ara', 'Sil'] : ['Menü', 'Kapat']) : T.s === 'yazisma' ? ['Cevapla', 'Geri'] : T.s === 'bilgi' ? [T.bilgi.alt === 'arama' ? 'Bitir' : 'Tamam', 'Geri'] : ['Seç', 'Geri'];
  function telTus(k) {
    if (/^[0-9*#]$/.test(k)) {
      if (T.s === 'bos') { T.no = (T.no + k).slice(0, 9); return true; }
      if (T.s === 'menu' && +k) { T.sec = +k - 1; git(MENU[+k - 1][2]); return true; }
      if (T.s === 'cevap' && HAZIR[+k - 1]) { cevapla(+k - 1); return true; }
      if (T.s === 'acil' && +k >= 1 && +k <= 3) { liste.acil()[+k - 1].is(); return true; }
      return true;
    }
    if (k === 'Enter') {
      if (T.s === 'bos') { if (!T.no) git('menu', T.menuSec || 0); else if (T.no === '112') { T.no = ''; git('acil'); } else { T.bilgi = { b: 'Aranıyor', m: [T.no], alt: 'arama' }; A.gonder('telefon', 'ara', { no: T.no }); T.no = ''; git('bilgi'); } }
      else if (T.s === 'menu') { T.menuSec = T.sec; git(MENU[T.sec][2]); }
      else if (T.s === 'yazisma') git('cevap');
      else if (T.s === 'cevap') cevapla(T.sec);
      else if (T.s === 'bilgi') don();
      else liste[T.s]()[T.sec].is();
      return true;
    }
    if (k === 'Backspace' || k === 'Escape') { if (T.s === 'bos' && T.no) { T.no = T.no.slice(0, -1); return true; } return don(); }
    if (/^Arrow/.test(k)) {
      const n = T.s === 'menu' ? 9 : T.s === 'cevap' ? 4 : liste[T.s] ? liste[T.s]().length : 0; if (!n) return true;
      const d = T.s === 'menu' ? { ArrowUp: -3, ArrowDown: 3, ArrowLeft: -1, ArrowRight: 1 }[k] : YON[k] || 0;
      T.sec = A.dongu(T.sec + d, n); return true;
    }
    return false;
  }
  function cevapla(i) { const m = T.v.mesajlar[T.acikMesaj]; m.y.push([1, HAZIR[i]]); m.saat = A.durum.saat; A.gonder('telefon', 'mesaj', { kim: m.kim, metin: HAZIR[i] }); don(); }
  A.ekran('telefon', {
    yer: 'el',
    ac(v) { T.v = v; T.s = 'bos'; T.sec = 0; T.no = ''; T.yigin = []; if (v.sayfa) { T.yigin = [['bos', 0], ['menu', 0]]; T.s = v.sayfa; } },
    guncelle(v) { Object.assign(T.v, v); },
    ciz() {
      const a = altlar(), H = ['', 'abcç', 'def', 'gğhıi', 'jkl', 'mnoö', 'pqrsş', 'tuüv', 'wxyz'];
      return '<div class="tel"><div class="hoparlor"></div><div class="cerceve"><div class="lcd"><div class="ust"><span class="cek">' + [5, 8, 11, 14, 17].map((h, i) => '<i style="height:' + h / 10 + 'rem;opacity:' + (i < 4 ? 1 : .25) + '"></i>').join('') + '</span><span>SA-CELL</span><span class="pil"><i></i><i></i><i></i><i style="opacity:.2"></i></span></div><div class="ic">' + lcdIc() + '</div><div class="altt"><span>' + a[0] + '</span><span>' + a[1] + '</span></div></div><div class="marka">TELSAN</div></div>' +
        '<div class="yonp" style="margin-top:1.3rem"><button class="ara" data-tus="Enter" aria-label="' + a[0] + '"><svg viewBox="0 0 32 32"><path fill="currentColor" d="M6 4l6-1 3 7-4 3c1.500 4 4 6.500 8 8l3-4 7 3-1 6c-.3 1.500-1.500 2.500-3 2.500C13 28.500 3.500 19 3.500 7 3.500 5.500 4.500 4.300 6 4z"/></svg></button><div style="display:grid;grid-template-columns:1fr 1fr;gap:.6rem"><button class="orta" data-tus="ArrowUp" aria-label="Yukarı">▲</button><button class="orta" data-tus="ArrowDown" aria-label="Aşağı">▼</button></div><button class="kpt" data-tus="Backspace" aria-label="' + a[1] + '"><svg viewBox="0 0 32 32"><path fill="currentColor" d="M16 11c6 0 12 2.500 13.500 7 .5 1.500 0 3-1 4l-6.500-1.500V16c-4-1.500-8-1.500-12 0v4.500L3.500 22c-1-1-1.500-2.500-1-4C4 13.500 10 11 16 11z"/></svg></button></div>' +
        '<div class="tuslar">' + ['1', '2', '3', '4', '5', '6', '7', '8', '9', '*', '0', '#'].map((k, i) => '<button data-tus="' + k + '">' + k + (H[i] ? '<small>' + H[i] + '</small>' : '') + '</button>').join('') + '</div></div>';
    },
    tuslar: () => [{ k: ['ArrowUp', 'ArrowDown'], e: 'Gez', kapali: T.s === 'bos' || T.s === 'bilgi' || T.s === 'yazisma' }, { k: ['Enter'], e: altlar()[0] }, { k: ['Backspace'], e: altlar()[1] }],
    tus: telTus,
    tikla(is, a) { if (is === 'menu') { T.sec = +a; T.menuSec = +a; git(MENU[+a][2]); } else if (is === 'satir') { T.sec = +a; liste[T.s]()[+a].is(); } else if (is === 'cevap') cevapla(+a); }
  });

  /* ==== CÜZDAN ==== */
  const C = { v: null, i: 0, g: false };
  const KR = { kimlik: '#cfdedb', ehliyet: '#e8b9c1', ruhsat: '#dcc873', banka: '#0e5a4c' }, KA = { kimlik: 'Kimlik kartı', ehliyet: 'Sürücü belgesi', banka: 'Banka kartı' };
  A.ekran('cuzdan', {
    yer: 'el',
    ac(v) { C.v = v; C.i = v.sec || 0; C.g = false; },
    ciz() {
      const l = C.v.kartlar, d = l.map((k, i) => i).filter(i => i !== C.i), n = C.v.nakit, B = [[1000, 'b'], [500, 'b'], [100, 'b']].filter(b => n >= b[0]);
      return '<div class="czd"><div class="banknot">' + B.map((b, i) => '<i data-d="' + A.sayi(b[0]) + '" style="bottom:' + i * 2.6 + 'rem;transform:rotate(' + [-1.2, .8, -.3][i] + 'deg);filter:brightness(' + (1 - i * .05) + ')"></i>').reverse().join('') + '</div>' +
        '<div class="deri"></div><div class="goz">' + d.map((i, s) => '<button data-e="kart:' + i + '" style="top:' + (.4 + s * 6.6) + 'rem;background:' + KR[l[i].tur] + (l[i].tur === 'banka' ? ';color:#f3f1e4' : '') + '"><span>' + e(l[i].kisa || KA[l[i].tur] || l[i].baslik) + '</span></button><div class="cep" style="top:' + (5.4 + s * 6.6) + 'rem"></div>').join('') + '</div>' +
        '<div class="cikan' + (C.g ? ' gosteriliyor' : '') + '">' + A.kart(l[C.i]) + '</div>' +
        '<div class="kontur" style="position:absolute;left:4.6rem;bottom:12.6rem;font-weight:800;font-size:2.8rem">Üstünde ' + A.para(n) + '</div></div>';
    },
    tuslar: () => [{ k: ['ArrowLeft', 'ArrowRight'], e: 'Kart' }, { k: ['e'], e: C.v.yakin ? 'Göster: ' + C.v.yakin : 'Göster (yakında kimse yok)' }, { k: ['Backspace'], e: 'Kapat' }],
    tus(k) {
      if (k === 'ArrowLeft' || k === 'ArrowUp') C.i = A.dongu(C.i - 1, C.v.kartlar.length); else if (k === 'ArrowRight' || k === 'ArrowDown') C.i = A.dongu(C.i + 1, C.v.kartlar.length);
      else if (k === 'e' || k === 'Enter') { if (C.v.yakin && !C.g) { C.g = true; A.gonder('cuzdan', 'goster', { kart: C.v.kartlar[C.i].tur, kime: C.v.yakin }); setTimeout(() => { C.g = false; }, 950); } }
      else return false; return true;
    },
    tikla(is, a) { if (is === 'kart') C.i = +a; }
  });

  /* ==== ENVANTER ==== */
  const N = { v: null, g: 0, i: 0 };
  const agir = l => l.reduce((a, x) => a + x.kg * x.adet, 0), kg = n => n.toFixed(1).replace('.', ',') + ' kg';
  function tasi(tek) {
    const s = N.v.goz[N.g].esya, h = N.v.goz[1 - N.g], x = s[N.i]; if (!x) return;
    const n = tek ? 1 : x.adet; if (agir(h.esya) + n * x.kg > h.sinir) { N.uyari = h.ad + ' bu yükü almaz'; return; }
    N.uyari = ''; const y = h.esya.find(q => q.ad === x.ad); if (y) y.adet += n; else h.esya.push({ ...x, adet: n }); x.adet -= n; if (!x.adet) s.splice(N.i, 1);
    N.i = A.sinir(N.i, 0, Math.max(0, s.length - 1)); A.gonder('envanter', 'tasi', { ad: x.ad, adet: n, kimden: N.g });
  }
  A.ekran('envanter', {
    ac(v) { N.v = v; N.g = 0; N.i = 0; N.uyari = ''; },
    ciz() {
      const x = N.v.goz[N.g].esya[N.i];
      return '<div class="env">' + N.v.goz.map((g, gi) => { const a = agir(g.esya); return '<div class="goz ' + g.tur + '" data-goz="' + gi + '"><header>' + e(g.ad) + '<span>' + kg(a) + ' / ' + g.sinir + ' kg</span></header><div class="kg"><i class="' + (a / g.sinir > .85 ? 'dolu' : '') + '" style="width:' + a / g.sinir * 100 + '%"></i></div><div class="izgara">' +
        g.esya.map((s, i) => '<button class="esya' + (gi === N.g && i === N.i ? ' sec' : '') + '" data-e="esya:' + gi + '-' + i + '" data-surukle="' + gi + '-' + i + '">' + ik(s.ik) + '<span class="ad">' + e(s.ad) + '</span>' + (s.adet > 1 ? '<em>' + s.adet + '</em>' : '') + (s.calinti ? '<span class="calinti">Çalıntı, ' + s.calinti + ' sa</span>' : '') + '</button>').join('') + Array(Math.max(0, 15 - g.esya.length)).fill('<div class="bos"></div>').join('') + '</div></div>'; }).join('') +
        '<div class="bilgi">' + (N.uyari ? '<b style="color:var(--dur)">' + e(N.uyari) + '</b>' : x ? '<b>' + e(x.ad) + '</b><span>' + e(x.not || '') + '</span><span>' + kg(x.kg * x.adet) + '</span>' : '<span>Bu göz boş.</span>') + '</div></div>';
    },
    ciz2(s) {
      s.querySelectorAll('[data-surukle]').forEach(b => b.addEventListener('pointerdown', ev => {
        if (ev.button) return; const [g, i] = b.dataset.surukle.split('-').map(Number); let h; const x0 = ev.clientX, y0 = ev.clientY;
        const m = q => { if (!h && Math.hypot(q.clientX - x0, q.clientY - y0) > 8) { h = document.createElement('div'); h.className = 'hayalet'; h.innerHTML = ik(N.v.goz[g].esya[i].ik); document.getElementById('arayuz').append(h); } if (h) { h.style.left = q.clientX + 'px'; h.style.top = q.clientY + 'px'; } };
        const u = q => { removeEventListener('pointermove', m); removeEventListener('pointerup', u); if (!h) return; h.remove(); const d = document.elementFromPoint(q.clientX, q.clientY), z = d && d.closest('[data-goz]'); if (z && +z.dataset.goz !== g) { N.g = g; N.i = i; tasi(); A.tazele(); } };
        addEventListener('pointermove', m); addEventListener('pointerup', u);
      }));
    },
    tuslar: () => { const x = N.v.goz[N.g].esya[N.i]; return [{ k: ['Tab'], e: 'Göz değiştir' }, { k: ['Enter'], e: N.g ? 'Üstüne al' : 'Bagaja koy' }, { k: ['t'], e: 'Tek tane', kapali: !x || x.adet < 2 }, { k: ['k'], e: x && x.kullan || 'Kullan', kapali: !x || !x.kullan }, { k: ['b'], e: 'Yere bırak' }, { k: ['Backspace'], e: 'Kapat' }]; },
    tus(k) {
      const l = N.v.goz[N.g].esya, d = { ArrowLeft: -1, ArrowRight: 1, ArrowUp: -5, ArrowDown: 5 }[k];
      if (d) { const y = N.i + d; if (k === 'ArrowRight' && !N.g && (N.i % 5 === 4 || y >= l.length)) { N.g = 1; N.i = A.sinir(N.i - N.i % 5, 0, N.v.goz[1].esya.length - 1); } else if (k === 'ArrowLeft' && N.g && N.i % 5 === 0) { N.g = 0; N.i = A.sinir(N.i + 4, 0, N.v.goz[0].esya.length - 1); } else if (y >= 0 && y < l.length) N.i = y; }
      else if (k === 'Tab') { N.g = 1 - N.g; N.i = 0; } else if (k === 'Enter') tasi(); else if (k === 't') tasi(true);
      else if (k === 'k') { const x = l[N.i]; if (x && x.kullan) { A.gonder('envanter', 'kullan', { ad: x.ad }); if (x.tuketilir) { x.adet--; if (!x.adet) l.splice(N.i, 1); } N.i = A.sinir(N.i, 0, Math.max(0, l.length - 1)); } }
      else if (k === 'b') { const x = l[N.i]; if (x) { l.splice(N.i, 1); N.i = A.sinir(N.i, 0, Math.max(0, l.length - 1)); A.gonder('envanter', 'birak', { ad: x.ad, adet: x.adet }); } }
      else return false; if (k !== 'Enter' && k !== 't') N.uyari = ''; return true;
    },
    tikla(is, a) { if (is === 'esya') { const [g, i] = a.split('-').map(Number); N.g = g; N.i = i; N.uyari = ''; } }
  });

  /* ==== BANKAMATİK ==== */
  const M = { v: null, s: 'ana', cikan: 0 };
  const CEK = [100, 250, 500, 1000, 2500, 5000, 10000];
  const secenekler = () => {
    if (M.s === 'ana') return [['Para çek', () => M.s = 'cek'], ['Para yatır', () => M.s = 'yatir'], ['Son hareketler', () => M.s = 'har'], null, ['Havale', () => M.s = 'havale'], ['Borç ve vergi', () => M.s = 'vergi'], null, ['Kartı al', () => A.kapat()]];
    if (M.s === 'cek') return [...CEK.map(t => [A.para(t), () => { M.v.banka -= t; M.cikan = t; A.gonder('atm', 'cek', { tutar: t }); M.s = 'oldu'; }, t > M.v.banka]), ['Geri', () => M.s = 'ana']];
    if (M.s === 'yatir') return [...[.25, .5, 1].map(o => { const t = Math.floor(A.durum.nakit * o / 10) * 10; return [(o === 1 ? 'Hepsi, ' : '') + A.para(t), () => { M.v.banka += t; A.gonder('atm', 'yatir', { tutar: t }); M.s = 'oldu'; M.cikan = 0; }, !t]; }), null, null, null, null, ['Geri', () => M.s = 'ana']];
    if (M.s === 'havale') return [...M.v.alicilar.map(a => [a, () => { M.v.banka -= 500; A.gonder('atm', 'havale', { kime: a, tutar: 500 }); M.s = 'oldu'; M.cikan = 0; }]), null, null, null, null, null, null, null].slice(0, 7).concat([['Geri', () => M.s = 'ana']]);
    return [null, null, null, null, null, null, null, ['Geri', () => { M.s = 'ana'; M.cikan = 0; }]];
  };
  const ANOT = { ana: 'Seri numarası işaretli banknot kabul edilmez.', cek: 'Ne kadar çekeceksin?', yatir: 'Paranı hazneye koy, makine sayar.', havale: 'Örnek tutar 500 $. Alıcı kişiden seçilir.', oldu: 'İşlem tamam. Paranı ve fişini almayı unutma.', har: '', vergi: '' };
  A.ekran('atm', {
    ac(v) { M.v = v; M.s = 'ana'; M.cikan = 0; },
    ciz() {
      const o = secenekler(), b = i => '<button data-tus="' + (i + 1) + '"' + (o[i] && !o[i][2] ? '' : ' disabled') + '>' + (i + 1) + '</button>';
      const orta = M.s === 'har' ? '<div class="har">' + M.v.hareketler.map(h => '<div><span>' + e(h[0]) + '</span><span>' + A.para(h[1], true) + '</span></div>').join('') + '</div>' : M.s === 'vergi' ? '<div class="har">' + M.v.vergi.map(h => '<div><span>' + e(h[0]) + '</span><span>' + e(h[1]) + '</span></div>').join('') + '</div>' :
        '<div class="sece">' + o.map(x => '<div class="' + (x && x[2] ? 'yok' : '') + '">' + (x ? e(x[0]) : '') + '</div>').join('') + '</div>';
      return '<div class="atm"><h2>Kooperatif Bankası <span>Bankamatik 014, Idlewood</span></h2><div class="on"><div class="yan">' + [0, 1, 2, 3].map(b).join('') + '</div><div class="cam"><div class="bas"><span>Hoş geldin<b>' + e(M.v.ad) + '</b></span><span style="text-align:right">Hesabında<b>' + A.para(M.v.banka) + '</b></span></div>' + orta + '<div class="uy">' + ANOT[M.s] + '</div></div><div class="yan">' + [4, 5, 6, 7].map(b).join('') + '</div></div><div class="agiz"><div class="yarik">Kart</div><div class="yarik">Para' + (M.cikan ? '<div class="cikan">' + A.para(M.cikan) + '</div>' : '') + '</div></div></div>';
    },
    tuslar: () => [{ k: ['1'], y: '1–8', e: 'Yandaki düğmeler' }, { k: ['Backspace'], e: M.s === 'ana' ? 'Kartı al' : 'Geri' }],
    tus(k) { if (/^[1-8]$/.test(k)) { const o = secenekler()[+k - 1]; if (o && !o[2]) o[1](); return true; } if ((k === 'Backspace' || k === 'Escape') && M.s !== 'ana') { M.s = 'ana'; M.cikan = 0; return true; } return false; }
  });

  /* ==== KİMLİK ÇIKARMA (ilk giriş) ==== */
  const YER = ['Los Santos', 'San Fierro', 'Las Venturas', 'Blueberry', 'Angel Pine'];
  const U = { v: null, i: 0, oldu: false };
  A.ekran('nufus', {
    ac(v) { U.v = { ...v }; U.i = 0; U.oldu = false; },
    yaziyor: () => U.i < 2 && !U.oldu,
    ciz() {
      const v = U.v, im = i => U.i === i && !U.oldu ? '<i class="imlec"></i>' : '', A2 = [['Adı', e(v.ad) + im(0)], ['Soyadı', e(v.soyad) + im(1)], ['Doğum yılı', v.yil + ' <small>← →</small>'], ['Memleket', e(YER[v.yer]) + ' <small>← →</small>'], ['Fotoğraf', (v.yuz + 1) + ' / 8 <small>← →</small>']];
      return '<div class="nuf"><form onsubmit="return false"><h2>Kimlik başvuru formu<small>San Andreas Nüfus Müdürlüğü, banko 4</small></h2><div style="margin-top:2rem">' + A2.map((a, i) => '<button type="button" class="al' + (i === U.i && !U.oldu ? ' sec' : '') + '" data-e="alan:' + i + '"><span>' + a[0] + '</span><span>' + a[1] + '</span></button>').join('') + '</div><p class="not">Bu adla tanınacaksın, sonra değiştirmek 5.000 $ ister. Ad ve soyad gerçek hayattaki gibi olmalı. Cebinde 2.500 $ ile, legal sivil olarak başlarsın.</p>' + (U.oldu ? '<div class="muhur vur" style="right:5rem;bottom:4rem;width:15rem;height:15rem;font-size:2rem">Nüfus<br>Müdürlüğü<br>kaydedildi</div>' : '') + '</form><div>' + A.kart({ tur: 'kimlik', no: 'SA 0147', ad: v.ad, soyad: v.soyad, dogum: v.yil, memleket: YER[v.yer], yuz: v.yuz }) + '</div></div>';
    },
    tuslar: () => U.oldu ? [{ k: ['Enter'], e: 'Şehre çık' }] : [{ k: ['ArrowUp', 'ArrowDown'], e: 'Satır' }, { k: ['ArrowLeft', 'ArrowRight'], e: 'Değiştir', kapali: U.i < 2 }, { k: ['Enter'], e: 'Mühürlet', tut: 900, kapali: U.v.ad.length < 2 || U.v.soyad.length < 2, is() { U.oldu = true; A.gonder('nufus', 'kaydet', U.v); } }],
    tus(k) {
      const v = U.v; if (U.oldu) { if (k === 'Enter') { A.kapat(); A.gonder('nufus', 'basla', v); } return true; }
      if (YON[k]) U.i = A.dongu(U.i + YON[k], 5); else if (k === 'Tab') U.i = A.dongu(U.i + 1, 5);
      else if (k === 'ArrowLeft' || k === 'ArrowRight') { const d = k === 'ArrowLeft' ? -1 : 1; if (U.i === 2) v.yil = A.sinir(v.yil + d, 1945, 2008); if (U.i === 3) v.yer = A.dongu(v.yer + d, 5); if (U.i === 4) v.yuz = A.dongu(v.yuz + d, 8); }
      else if (U.i < 2) { const a = U.i ? 'soyad' : 'ad'; if (k === 'Backspace') v[a] = v[a].slice(0, -1); else if (/^[a-zA-ZçğıöşüÇĞİÖŞÜâî]$/.test(k) && v[a].length < 14) v[a] += v[a] ? k.toLocaleLowerCase('tr') : k.toLocaleUpperCase('tr'); }
      return true;
    },
    tikla(is, a) { if (is === 'alan') { if (+a === U.i && U.i > 1) this.tus('ArrowRight'); U.i = +a; } }
  });

  /* ==== YARALI ==== */
  const Y = { v: null, z: 0 };
  A.ekran('yarali', {
    yer: 'tam',
    ac(v) { Y.v = { ...v }; clearInterval(Y.z); Y.z = setInterval(() => { Y.v.dayan--; if (Y.v.ekip > 0) Y.v.ekip--; if (A.acik === 'yarali') A.tazele(); }, 1000); },
    kapan() { clearInterval(Y.z); },
    ciz() {
      const n = [...Array(9)].map((_, i) => { const x = i * 100; return (i ? 'L' : 'M') + x + ' 45 L' + (x + 38) + ' 45 L' + (x + 46) + ' 36 L' + (x + 54) + ' 52 L' + (x + 62) + ' ' + (8 + i * 2) + ' L' + (x + 70) + ' ' + (82 - i * 3) + ' L' + (x + 78) + ' 45'; }).join(' ') + ' L900 45';
      return '<div class="yrl"><div class="kut kontur"><h2>Ağır yaralısın</h2><p class="bek">' + e(Y.v.ekip > 0 ? 'Ambulans çağrıldı. ' + Y.v.kim + ' yolda, ' + Y.v.uzak + '.' : 'Ekip yanında. Kıpırdama.') + '</p><svg class="nabiz" viewBox="0 0 860 90" aria-hidden="true"><path d="' + n + '" style="filter:drop-shadow(0 0 2px #000)"/></svg><div class="sr"><div><b>' + A.sure(Y.v.ekip) + '</b>ambulans</div><div><b>' + A.sure(Y.v.dayan) + '</b>dayanma süren</div></div></div></div>';
    },
    tuslar: () => [{ k: ['g'], e: 'Yardım iste (bağır)' }, { k: ['e'], e: 'Pes et, hastanede uyan (500 $)', tut: 2000, is() { A.gonder('yarali', 'pes'); A.kapat(); } }],
    tus(k) { if (k === 'g') { A.gonder('yarali', 'bagir'); return true; } return /Backspace|Escape/.test(k); }
  });

  /* ==== YARDIM VE AYARLAR ==== */
  const H = { s: 0, i: 0 };
  const AY = A.ayarlar = { olcek: 100, sohbet: 100, sayi: false, levha: true, hareket: true, desen: false };
  const AYL = [['olcek', 'Gösterge boyu', 'Radar, can, para ve araç kadranı', v => '% ' + v], ['sohbet', 'Sohbet yazısı', 'Sol üstteki konuşmalar', v => '% ' + v], ['sayi', 'Can ve zırhı sayıyla göster', 'Çubukların üstüne yazılır', 0], ['levha', 'Yer levhası', 'Semte girince çıkan mavi levha', 0], ['hareket', 'Hareketli geçişler', 'Kapatırsan ekranlar anında açılır', 0], ['desen', 'Renk körü desteği', 'Can ve zırh çubuğuna desen ekler', 0]];
  function uygula() { const a = document.getElementById('arayuz'), g = document.getElementById('gosterge'); g.style.setProperty('--og', AY.olcek / 100); g.style.setProperty('--os', AY.sohbet / 100); a.classList.toggle('az-hareket', !AY.hareket); g.classList.toggle('sayili', AY.sayi); g.classList.toggle('desenli', AY.desen); A.gonder('ayar', 'degisti', { ...AY }); }
  const oyna = d => { const k = AYL[H.i][0]; if (typeof AY[k] === 'number') AY[k] = A.sinir(AY[k] + d * 10, 70, 150); else AY[k] = !AY[k]; uygula(); };
  A.ekran('yardim', {
    ac(v) { H.s = v.sayfa || 0; H.i = 0; H.v = v; },
    ciz() {
      return '<div class="yar"><nav><button class="' + (H.s ? '' : 'sec') + '" data-e="sayfa:0">Tuşlar</button><button class="' + (H.s ? 'sec' : '') + '" data-e="sayfa:1">Ayarlar</button></nav>' + (H.s ? '<div class="ay">' + AYL.map((a, i) => '<button class="ayr' + (i === H.i ? ' sec' : '') + '" data-e="ayar:' + i + '"><span>' + a[1] + '<small>' + a[2] + '</small></span><span class="dg">' + (a[3] ? a[3](AY[a[0]]) : AY[a[0]] ? 'Açık' : 'Kapalı') + '</span></button>').join('') + '</div>' :
        '<div class="kol">' + H.v.tuslar.map(k => '<div><h3>' + e(k[0]) + '</h3>' + k[1].map(t => '<div class="st"><b>' + e(t[0]) + '</b>' + e(t[1]) + '</div>').join('') + '</div>').join('') + '</div>') + '</div>';
    },
    tuslar: () => [{ k: ['Tab'], e: H.s ? 'Tuşlar' : 'Ayarlar' }, { k: ['ArrowUp', 'ArrowDown'], e: 'Satır', kapali: !H.s }, { k: ['ArrowLeft', 'ArrowRight'], e: 'Değiştir', kapali: !H.s }, { k: ['Backspace'], e: 'Kapat' }],
    tus(k) { if (k === 'Tab') H.s = 1 - H.s; else if (H.s && YON[k]) H.i = A.dongu(H.i + YON[k], AYL.length); else if (H.s && (k === 'ArrowLeft' || k === 'ArrowRight' || k === 'Enter')) oyna(k === 'ArrowLeft' ? -1 : 1); else return false; return true; },
    tikla(is, a) { if (is === 'sayfa') H.s = +a; else { H.i = +a; oyna(1); } }
  });
})();
