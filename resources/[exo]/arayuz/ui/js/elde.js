/* Herkesin kullandığı ekranlar: telefon, cüzdan, envanter, bankamatik, yaralı */
(function () {
  'use strict';
  const A = Arayuz, e = A.e, ik = A.ikon, P = A.parca, YON = { ArrowUp: -1, ArrowDown: 1 };

  /* ---- Kartlar: cüzdan, polis ve karakter ekranı aynı çizimi kullanır ---- */
  A.kart = function (k) {
    const al = (a, d) => '<div><dt>' + e(a) + '</dt><dd>' + (d === '' || d == null ? '&nbsp;' : e(d)) + '</dd></div>', ad = (k.ad || '') + ' ' + (k.soyad || '');
    const ust = (b, no) => '<header><b>' + e(b) + '</b><span>' + e(no || '') + '</span></header>';
    if (k.tur === 'kimlik') return '<div class="kart">' + ust('San Andreas Kimlik Kartı', k.no) + '<div class="ic">' + A.yuz(k.yuz, 15) + '<dl>' + al('Soyadı', k.soyad) + al('Adı', k.ad) + al('Doğum', k.dogum) + al('Doğum yeri', k.memleket) + '</dl></div></div>';
    if (k.tur === 'ehliyet') return '<div class="kart ehl">' + ust('Sürücü Belgesi', k.no) + '<div class="ic">' + A.yuz(k.yuz, 15) + '<dl>' + al('Adı soyadı', ad) + (k.verilis ? al('Veriliş', k.verilis) : '') + al('Ceza puanı', (k.puan || 0) + ' / ' + (k.enPuan || 100)) + '<div><dt>Sınıflar</dt><dd>' + e((k.siniflar || []).join(', ') || 'yok') + '</dd></div></dl></div></div>';
    if (k.tur === 'ruhsat') return '<div class="kart ruh">' + ust(k.baslik, k.no) + '<div class="ic"><dl>' + al('Sahibi', ad) + al('Kurum', k.kurum) + (k.verilis ? al('Veriliş', k.verilis) : '') + al('Geçerli yerler', k.yerler) + '</dl></div></div>';
    return '<div class="kart bnk">' + ust('Banka Kartı', '') + '<div class="no">' + e(k.no) + '</div><footer>' + e(ad) + '</footer></div>';
  };

  /* ==== TELEFON ==== ana ekranda uygulamalar; rakam yazınca numara çevrilir */
  const UYG = [['kisi', 'Rehber', 'rehber'], ['zarf', 'Mesajlar', 'mesaj'], ['deste', 'Banka', 'banka'], ['taksi', 'Taksi', 'taksi'], ['ilan', 'İlanlar', 'ilan'], ['cuval', 'Haller', 'hal'], ['pin', 'Konum', 'konum'], ['haber', 'Haberler', 'haber'], ['arti', '112', 'acil'], ['ayar', 'Ayarlar', 'ayar']];
  const T = { v: null, s: 'bos', sec: 0, no: '', yigin: [], acikMesaj: 0, bilgi: null };
  const git = (s, sc) => { T.yigin.push([T.s, T.sec]); T.s = s; T.sec = sc || 0; };
  const don = () => { const y = T.yigin.pop(); if (!y) return false; [T.s, T.sec] = y; return true; };
  const bilgi = (b, m, dugme) => { T.bilgi = { b, m, dugme }; git('bilgi'); };
  const L = a => a || [];
  const liste = {
    rehber: () => L(T.v.rehber).map(r => ({ ad: r.ad, sag: r.no, is: () => { bilgi(r.ad, 'Aranıyor…', 'Bitir'); A.gonder('telefon', 'ara', { no: r.no }); } })),
    mesaj: () => L(T.v.mesajlar).map((m, i) => ({ ad: m.kim, alt: m.y[m.y.length - 1][1], sag: m.saat, renk: m.yeni ? 'sari' : 'soluk', is: () => { m.yeni = false; T.acikMesaj = i; git('yazisma'); } })),
    banka: () => L(T.v.hareketler).map(h => ({ ad: h[0], sag: A.para(h[1], true), renk: h[1] > 0 ? 'yesil' : '', is() { } })),
    taksi: () => L(T.v.taksiler).map(t => ({ ad: t.ad, alt: t.not, sag: t.sure, is: () => { bilgi('Taksi yolda', t.ad + ', ' + t.sure + ' içinde gelir.'); A.gonder('telefon', 'taksi', t); } })),
    ilan: () => L(T.v.ilanlar).map(t => ({ ad: t.b, alt: t.m.join(', '), is: () => { bilgi(t.b, t.m.join('\n') + '\n' + t.no); } })).concat({ ad: 'İlan ver', alt: '7 gün yayında kalır', ik: 'ilan', is: () => A.gonder('telefon', 'ilanver', {}) }),
    hal: () => L(T.v.haller).map(h => ({ ad: h.ad, alt: h.fiyat.slice(0, -1).join(', '), sag: h.ne, is: () => bilgi(h.ad, h.fiyat.join('\n')) })),
    konum: () => L(T.v.yerler).map(y => ({ ad: y.ad, sag: y.m, is: () => { A.gonder('telefon', 'yol', y); A.bildirim('Yol haritada: ' + y.ad, 'bilgi'); A.kapat(); } })),
    haber: () => L(T.v.haberler).map(h => ({ ad: h.b, alt: h.m.join(' '), is: () => bilgi(h.b, h.m.join(' ')) })),
    ayar: () => [['Ses', 'ses'], ['Titreşim', 'titresim'], ['Numaramı gizle', 'gizli']].map(([a, k]) => ({ ad: a, sag: T.v.ayar[k] ? 'Açık' : 'Kapalı', is: () => { T.v.ayar[k] = !T.v.ayar[k]; A.gonder('telefon', 'ayar', { ad: k, deger: T.v.ayar[k] }); } })),
    acil: () => [['Polis', 'polis', 'Soygun, kavga, kaza'], ['Ambulans', 'ambulans', 'Yaralı var'], ['Çekici', 'cekici', 'Aracın yürümüyor']].map(([a, k, m]) => ({ ad: a, alt: m, is: () => { A.gonder('telefon', 'acil', { birim: k }); bilgi(a + ' çağrıldı', 'Konumun iletildi: ' + (T.v.konum || '')); } }))
  };
  const AD = { rehber: 'Rehber', mesaj: 'Mesajlar', banka: 'Banka', taksi: 'Taksi çağır', ilan: 'İlanlar', hal: 'Hal fiyatları', konum: 'Nereye?', haber: 'San News', ayar: 'Ayarlar', acil: '112 Acil' }, HAZIR = ['Tamam.', 'Geliyorum.', 'Şimdi olmaz.', 'Konum at.'];
  function icerik() {
    const v = T.v;
    if (T.s === 'bos') return T.no ? '<div class="tara"><b>' + e(T.no) + '</b><span>' + (T.no === '112' ? 'Acil çağrı' : 'Aramak için Enter') + '</span></div>' :
      '<div class="tsaat"><b>' + e(A.durum.saat || v.saat) + '</b><span>' + e(v.tarih) + '</span></div><div class="uyg">' + UYG.map((m, i) => '<button data-e="ac:' + i + '" class="' + (i === T.sec ? 'sec' : '') + '">' + ik(m[0]) + '<span>' + m[1] + '</span>' + (m[2] === 'mesaj' && L(v.mesajlar).some(x => x.yeni) ? '<em>' + v.mesajlar.filter(x => x.yeni).length + '</em>' : '') + '</button>').join('') + '</div>';
    if (T.s === 'yazisma') { const m = v.mesajlar[T.acikMesaj]; return '<h2>' + e(m.kim) + '</h2><div class="bal">' + m.y.slice(-6).map(y => '<p class="' + (y[0] ? 'ben' : '') + '">' + e(y[1]) + '</p>').join('') + '</div>'; }
    if (T.s === 'cevap') return '<h2>Cevapla</h2><div class="lst">' + HAZIR.map((h, i) => P.satir({ ad: h }, i === T.sec, 'cevap:' + i)).join('') + '</div>';
    if (T.s === 'bilgi') return '<h2>' + e(T.bilgi.b) + '</h2><p class="tbil">' + e(T.bilgi.m) + '</p>';
    return '<h2>' + AD[T.s] + (T.s === 'banka' ? '<span>' + A.para(v.banka) + '</span>' : '') + '</h2><div class="lst" data-kay="t">' + (liste[T.s]().map((x, i) => P.satir(x, i === T.sec, 'satir:' + i)).join('') || '<div class="bos">Kayıt yok.</div>') + '</div>';
  }
  function cevapla(i) { const m = T.v.mesajlar[T.acikMesaj]; m.y.push([1, HAZIR[i]]); m.saat = A.durum.saat; A.gonder('telefon', 'mesaj', { kim: m.kim, metin: HAZIR[i] }); don(); }
  function giris() {
    if (T.s === 'bos') { if (!T.no) git(UYG[T.sec][2]); else if (T.no === '112') { T.no = ''; git('acil'); } else { bilgi(T.no, 'Aranıyor…', 'Bitir'); A.gonder('telefon', 'ara', { no: T.no }); T.no = ''; } }
    else if (T.s === 'yazisma') git('cevap'); else if (T.s === 'cevap') cevapla(T.sec); else if (T.s === 'bilgi') don(); else { const x = liste[T.s]()[T.sec]; if (x) x.is(); }
  }
  A.ekran('telefon', {
    yer: 'el',
    ac(v) { T.v = Object.assign({ ayar: {} }, v); T.s = 'bos'; T.sec = 0; T.no = ''; T.yigin = []; if (v.sayfa) { T.yigin = [['bos', 0]]; T.s = v.sayfa; } },
    guncelle(v) { Object.assign(T.v, v); },
    ciz: () => '<div class="tel"><div class="tust"><span>' + e(A.durum.saat || T.v.saat) + '</span><span>SA-Cell</span></div><div class="tic">' + icerik() + '</div></div>',
    tuslar: () => [{ k: ['ArrowUp', 'ArrowDown'], e: 'Seç', kapali: T.s === 'bilgi' || T.s === 'yazisma' || !!T.no }, { k: ['Enter'], e: T.no ? 'Ara' : T.s === 'yazisma' ? 'Cevapla' : T.s === 'bilgi' ? T.bilgi.dugme || 'Tamam' : 'Aç' }, { k: ['Backspace'], e: T.no ? 'Sil' : T.s === 'bos' ? 'Kapat' : 'Geri' }],
    tus(k) {
      if (/^[0-9*#]$/.test(k)) { if (T.s === 'bos') T.no = (T.no + k).slice(0, 9); return true; }
      if (k === 'Enter') { giris(); return true; }
      if (k === 'Backspace' || k === 'Escape') { if (T.no) { T.no = T.no.slice(0, -1); return true; } return don(); }
      if (/^Arrow/.test(k)) { const n = T.s === 'bos' ? UYG.length : T.s === 'cevap' ? 4 : liste[T.s] ? liste[T.s]().length : 0; if (n && !T.no) T.sec = A.dongu(T.sec + (T.s === 'bos' ? { ArrowUp: -3, ArrowDown: 3, ArrowLeft: -1, ArrowRight: 1 }[k] : YON[k] || 0), n); return true; }
      return false;
    },
    tikla(is, a) { T.sec = +a; giris(); }
  });

  /* ==== CÜZDAN ==== */
  const C = { v: null, i: 0, g: false }, KA = { kimlik: 'Kimlik kartı', ehliyet: 'Sürücü belgesi', banka: 'Banka kartı' };
  const gosterilir = () => !!C.v.yakin && C.v.kartlar[C.i].tur !== 'banka';
  A.ekran('cuzdan', {
    yer: 'el',
    ac(v) { C.v = v; C.i = v.sec || 0; C.g = false; },
    guncelle(v) { Object.assign(C.v, v); C.i = A.sinir(C.i, 0, C.v.kartlar.length - 1); },
    ciz() {
      const l = C.v.kartlar;
      return '<div class="pn czd">' + P.bas('Cüzdan', '', ['Üstünde', A.para(C.v.nakit)]) + '<div class="gv"><div class="' + (C.g ? 'veriliyor' : '') + '">' + (l[C.i] ? A.kart(l[C.i]) : '') + '</div></div><div class="lst">' + l.map((k, i) => P.satir({ ad: k.kisa || KA[k.tur] || k.baslik }, i === C.i, 'kart:' + i)).join('') + '</div></div>';
    },
    tuslar: () => [{ k: ['ArrowUp', 'ArrowDown'], e: 'Kart' }, { k: ['e'], e: 'Göster: ' + C.v.yakin, kapali: !gosterilir() }, { k: ['Backspace'], e: 'Kapat' }],
    tus(k) {
      if (k === 'F2') { A.kapat(); return true; } if (k === 'ArrowLeft' || k === 'ArrowUp') C.i = A.dongu(C.i - 1, C.v.kartlar.length); else if (k === 'ArrowRight' || k === 'ArrowDown') C.i = A.dongu(C.i + 1, C.v.kartlar.length);
      else if (k === 'e' || k === 'Enter') { if (gosterilir() && !C.g) { C.g = true; A.gonder('cuzdan', 'goster', { kart: C.v.kartlar[C.i].tur, sira: C.i + 1, kime: C.v.yakin }); setTimeout(() => { C.g = false; if (A.acik === 'cuzdan') A.tazele(); }, 900); } }
      else return false; return true;
    },
    tikla(is, a) { C.i = +a; }
  });
  /* Başkasının gösterdiği belge */
  let B = null;
  A.ekran('belge', { yer: 'el', ac(v) { B = v; }, ciz: () => '<div class="pn czd">' + P.bas(B.kim, 'belgesini gösteriyor') + '<div class="gv">' + A.kart(B.kart) + '</div></div>', tuslar: () => [{ k: ['Backspace'], e: 'Kapat' }], tus: () => false });

  /* ==== ENVANTER ==== Tab açar, Tab kapatır. İkinci göz bagaj, kasa ya da yerdeki eşya olabilir.
     doluluk: [[ad, dolu, sınır]], yakin: yanındaki kişi; eşyada saglam 0..1, ikinci: R tuşunun işi, verilir: G ile verilebilir. sunucu: true iken sayıları sunucu değiştirir */
  const N = { v: null, g: 0, i: 0, uyari: '' }, SU = 5;
  const agir = l => l.reduce((a, x) => a + (x.kg || 0) * x.adet, 0), kg = n => n.toFixed(1).replace('.', ',') + ' kg';
  const goz = () => N.v.goz[N.g], esya = () => goz().esya[N.i];
  function tasi(tek) {
    if (N.v.goz.length < 2) return;
    const s = goz().esya, h = N.v.goz[1 - N.g], x = s[N.i]; if (!x) return;
    const n = tek ? 1 : x.adet; if (h.sinir && agir(h.esya) + n * (x.kg || 0) > h.sinir) { N.uyari = h.ad + ' bu yükü almaz.'; return; }
    N.uyari = ''; A.gonder('envanter', 'tasi', { id: x.id, ad: x.ad, adet: n, kimden: N.g }); if (N.v.sunucu) return;
    const y = h.esya.find(q => q.ad === x.ad); if (y) y.adet += n; else h.esya.push({ ...x, adet: n }); x.adet -= n; if (!x.adet) s.splice(N.i, 1);
    N.i = A.sinir(N.i, 0, Math.max(0, s.length - 1));
  }
  const azalt = n => { if (N.v.sunucu) return; const l = goz().esya, x = l[N.i]; x.adet -= n; if (x.adet <= 0) l.splice(N.i, 1); N.i = A.sinir(N.i, 0, Math.max(0, l.length - 1)); };
  function birak() { const x = esya(); if (x && !N.g && !x.birakilmaz) { A.gonder('envanter', 'birak', { id: x.id, ad: x.ad, adet: x.adet }); azalt(x.adet); } }
  A.ekran('envanter', {
    ac(v) { N.v = v; N.g = 0; N.i = 0; N.uyari = ''; },
    /* Seçili eşya bittiyse seçim yerinde kalır, bitmediyse eşyayı izler */
    guncelle(v) { const x = esya(), id = x && x.id; Object.assign(N.v, v); N.g = Math.min(N.g, N.v.goz.length - 1); const l = goz().esya, j = id == null ? -1 : l.findIndex(q => q.id === id); N.i = j >= 0 ? j : A.sinir(N.i, 0, Math.max(0, l.length - 1)); },
    ciz() {
      const x = esya();
      return '<div class="env">' + N.v.goz.map((g, gi) => { const a = agir(g.esya); return '<div class="pn" data-goz="' + gi + '">' + P.bas(g.ad, '', g.sinir ? kg(a) + ' / ' + g.sinir + ' kg' : '') + (g.sinir ? '<div style="padding:0 2.8rem 1.4rem">' + P.ince(a / g.sinir, a / g.sinir > .85 ? 'kirmizi' : '') + '</div>' : '') + (gi === 0 && N.v.doluluk ? '<p class="dol">' + N.v.doluluk.filter(d => d[1]).map(d => '<span class="' + (d[1] >= d[2] ? 'r-kirmizi' : '') + '">' + e(d[0]) + ' ' + d[1] + '/' + d[2] + '</span>').join('') + '</p>' : '') + '<div class="izg" data-kay="g' + gi + '">' +
        g.esya.map((s, i) => '<button class="esy' + (gi === N.g && i === N.i ? ' sec" data-gor' : '"') + ' data-e="esya:' + gi + '-' + i + '" data-surukle="' + gi + '-' + i + '">' + (s.resim ? '<img src="' + e(s.resim) + '" alt="">' : ik(s.ik)) + '<span>' + e(s.ad) + '</span>' + (s.adet > 1 ? '<em>' + A.sayi(s.adet) + '</em>' : '') + (s.calinti ? '<i></i>' : '') + (s.saglam != null ? P.ince(s.saglam, s.saglam < .25 ? 'kirmizi' : 'yesil') : '') + '</button>').join('') + Array(Math.max(0, (N.v.kare || 20) - g.esya.length)).fill('<div class="esy"></div>').join('') + '</div></div>'; }).join('') +
        '<div class="pn blg">' + (x ? '<div><b>' + e(x.ad) + '</b><span>' + e([x.not, x.calinti ? 'Çalıntı, ' + x.calinti + ' saat daha aranır.' : ''].filter(Boolean).join(' ')) + '</span></div><span>' + (x.kg ? kg(x.kg * x.adet) : x.silah ? '' : A.sayi(x.adet) + ' adet') + '</span>' : '<div><span>Boş.</span></div>') + (N.uyari ? '<span class="uy">' + e(N.uyari) + '</span>' : '') + '</div></div>';
    },
    ciz2(s) {
      s.querySelectorAll('[data-surukle]').forEach(b => b.addEventListener('pointerdown', ev => {
        if (ev.button) return; const [g, i] = b.dataset.surukle.split('-').map(Number); let h; const x0 = ev.clientX, y0 = ev.clientY;
        const m = q => { if (!h && Math.hypot(q.clientX - x0, q.clientY - y0) > 8) { h = b.cloneNode(true); h.className = 'esy hayalet'; document.getElementById('arayuz').append(h); } if (h) { h.style.left = q.clientX + 'px'; h.style.top = q.clientY + 'px'; } };
        const u = q => { removeEventListener('pointermove', m); removeEventListener('pointerup', u); if (!h) return; h.remove(); const d = document.elementFromPoint(q.clientX, q.clientY), z = d && d.closest('[data-goz]'); if (z && +z.dataset.goz !== g) { N.g = g; N.i = i; tasi(); A.tazele(); } };
        addEventListener('pointermove', m); addEventListener('pointerup', u);
      }));
    },
    tuslar: () => { const x = esya(), iki = N.v.goz.length > 1; return [{ k: ['e'], e: x && x.kullan || 'Kullan', kapali: !x || !x.kullan || N.g > 0 }, iki ? { k: ['Enter'], e: N.g ? 'Al' : 'Koy', kapali: !x } : null, iki ? { k: ['t'], e: 'Bir tane', kapali: !x || x.adet < 2 } : null, { k: ['r'], e: x && x.ikinci, kapali: !x || !x.ikinci }, { k: ['g'], e: 'Ver: ' + N.v.yakin, kapali: !x || !x.verilir || !N.v.yakin }, { k: ['b'], e: N.v.atilir || 'Yere bırak', tut: N.v.atilir ? 700 : 0, kapali: !x || N.g > 0 || x.birakilmaz, is: birak }, { k: ['Tab'], e: 'Kapat' }]; },
    tus(k) {
      const l = goz().esya, x = l[N.i], d = { ArrowLeft: -1, ArrowRight: 1, ArrowUp: -SU, ArrowDown: SU }[k], iki = N.v.goz.length > 1;
      if (d) { const y = N.i + d; N.uyari = ''; if (iki && k === 'ArrowRight' && !N.g && (N.i % SU === SU - 1 || y >= l.length)) { N.g = 1; N.i = A.sinir(N.i - N.i % SU, 0, Math.max(0, goz().esya.length - 1)); } else if (iki && k === 'ArrowLeft' && N.g && N.i % SU === 0) { N.g = 0; N.i = A.sinir(N.i + SU - 1, 0, Math.max(0, goz().esya.length - 1)); } else if (y >= 0 && y < l.length) N.i = y; return true; }
      if (k === 'Tab') { A.kapat(); return true; }
      if (k === 'Enter') { if (iki) tasi(); else if (x && x.kullan) this.tus('e'); return true; } if (k === 't') { tasi(true); return true; }
      if (k === 'e') { if (x && x.kullan && !N.g) { A.gonder('envanter', 'kullan', { id: x.id, ad: x.ad }); if (x.tuketilir) azalt(1); } return true; }
      if (k === 'r' || k === 'g') { if (x && (k === 'r' ? x.ikinci : x.verilir && N.v.yakin)) A.gonder('envanter', k === 'r' ? 'ikinci' : 'ver', { id: x.id, ad: x.ad }); return true; }
      if (k === 'b') { if (!N.v.atilir) birak(); return true; }
      return false;
    },
    tikla(is, a) { const [g, i] = a.split('-').map(Number); if (N.g === g && N.i === i && Date.now() - (N.tik || 0) < 400) { N.tik = 0; this.tus(N.v.goz.length > 1 ? 'Enter' : 'e'); return; } N.tik = Date.now(); N.g = g; N.i = i; N.uyari = ''; }
  });

  /* ==== BANKAMATİK ==== */
  const M = { v: null, s: 'ana', i: 0 };
  const CEK = [100, 250, 500, 1000, 2500, 5000, 10000];
  const mGit = s => { M.s = s; M.i = 0; };
  const islem = (is, d, m) => { A.gonder('atm', is, d); A.bildirim(m, 'iyi'); mGit('ana'); };
  const secenek = () => ({
    ana: () => [{ ad: 'Para çek', is: () => mGit('cek') }, { ad: 'Para yatır', is: () => mGit('yatir') }, { ad: 'Havale', is: () => mGit('havale') }, { ad: 'Son hareketler', is: () => mGit('har') }, { ad: 'Borç ve vergi', is: () => mGit('vergi') }],
    cek: () => CEK.map(t => ({ ad: A.para(t), kapali: t > M.v.banka ? 'Hesabında bu kadar yok' : '', is: () => { M.v.banka -= t; islem('cek', { tutar: t }, A.para(t) + ' çektin.'); } })),
    yatir: () => [.25, .5, 1].map(o => { const t = Math.floor(A.durum.nakit * o / 10) * 10; return { ad: A.para(t), alt: o === 1 ? 'Hepsi' : o === .5 ? 'Yarısı' : 'Dörtte biri', kapali: t ? '' : 'Üstünde para yok', is: () => { M.v.banka += t; islem('yatir', { tutar: t }, A.para(t) + ' yatırdın.'); } }; }),
    havale: () => (M.v.alicilar || []).map(a => ({ ad: a, is: () => { A.gonder('atm', 'havale', { kime: a }); } })),
    har: () => M.v.hareketler.map(h => ({ ad: h[0], sag: A.para(h[1], true), renk: h[1] > 0 ? 'yesil' : '', is() { } })),
    vergi: () => M.v.vergi.map(h => ({ ad: h[0], sag: h[1], is() { } }))
  })[M.s]();
  A.ekran('atm', {
    ac(v) { M.v = v; mGit('ana'); }, guncelle(v) { Object.assign(M.v, v); },
    ciz: () => '<div class="pn" style="width:72rem">' + P.bas({ ana: 'Bankamatik', cek: 'Para çek', yatir: 'Para yatır', havale: 'Kime?', har: 'Son hareketler', vergi: 'Borç ve vergi' }[M.s], M.v.ad, ['Hesabında', A.para(M.v.banka)]) + '<div class="lst">' + (secenek().map((x, i) => P.satir(x, i === M.i, 'sec:' + i)).join('') || '<div class="bos">Kayıt yok.</div>') + '</div></div>',
    tuslar: () => [{ k: ['ArrowUp', 'ArrowDown'], e: 'Seç' }, { k: ['Enter'], e: 'Tamam', kapali: M.s === 'har' || M.s === 'vergi' }, { k: ['Backspace'], e: M.s === 'ana' ? 'Kapat' : 'Geri' }],
    tus(k) { const l = secenek(); if (YON[k]) { M.i = A.dongu(M.i + YON[k], Math.max(1, l.length)); return true; } if (k === 'Enter' || /^[1-9]$/.test(k)) { const x = l[k === 'Enter' ? M.i : k - 1]; if (x && !x.kapali) x.is(); return true; } if ((k === 'Backspace' || k === 'Escape') && M.s !== 'ana') { mGit('ana'); return true; } return false; },
    tikla(is, a) { if (M.i === +a) this.tus('Enter'); else M.i = +a; }
  });

  /* ==== YARALI ==== */
  const Y = { v: null, z: 0 };
  A.ekran('yarali', {
    yer: 'tam', ustunde: 1, faresiz: 1,
    ac(v) { Y.v = { ...v, top: v.dayan }; clearInterval(Y.z); Y.z = setInterval(() => { Y.v.dayan--; if (Y.v.ekip > 0) Y.v.ekip--; if (A.acik === 'yarali') A.tazele(); if (Y.v.dayan <= 0) { clearInterval(Y.z); A.gonder('yarali', 'bitti'); } }, 1000); },
    guncelle(v) { Object.assign(Y.v, v); }, kapan() { clearInterval(Y.z); },
    ciz: () => '<div class="yrl kontur"><h2>Ağır yaralısın</h2><p>' + e(Y.v.kim ? (Y.v.ekip > 0 ? Y.v.kim + ' yolda, ' + (Y.v.uzak || '') : Y.v.kim + ' yanında.') : 'Henüz kimse çağrılmadı.') + '</p>' + P.ince(Y.v.dayan / Y.v.top, 'kirmizi') + '<p>' + A.sure(Y.v.dayan) + ' dayanabilirsin</p></div>',
    tuslar: () => [{ k: ['g'], e: 'Yardım çağır' }, { k: ['e'], e: 'Pes et, hastanede uyan', tut: 2000, is() { A.gonder('yarali', 'pes'); A.kapat(); } }],
    tus(k) { if (k === 'g') { A.gonder('yarali', 'bagir'); return true; } return /Backspace|Escape/.test(k); }
  });
})();
