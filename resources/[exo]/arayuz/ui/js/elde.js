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

  /* ==== TELEFON ==== ana ekranda uygulamalar; rakam yazınca numara çevrilir, yazışmada klavye doğrudan mesaja yazar.
     arama: { kim, yuz, hal: 'araniyor' | 'geliyor' | 'gorusme' | 'bitti', not } — Lua yollar, null bitirir */
  const UYG = [['kisi', 'Rehber', 'rehber'], ['zarf', 'Mesajlar', 'mesaj'], ['deste', 'Banka', 'banka'], ['taksi', 'Taksi', 'taksi'], ['ilan', 'İlanlar', 'ilan'], ['cuval', 'Haller', 'hal'], ['haber', 'Haberler', 'haber'], ['arti', '112', 'acil'], ['ayar', 'Ayarlar', 'ayar']];
  const T = { v: null, s: 'bos', sec: 0, no: '', yigin: [], acikMesaj: null, yazi: '', bilgi: null, kisi: null, bas: 0 };
  const git = (s, sc) => { T.yigin.push([T.s, T.sec]); T.s = s; T.sec = sc || 0; };
  const don = () => { const y = T.yigin.pop(); if (!y) return false; [T.s, T.sec] = y; return true; };
  const bilgi = (b, m, dugme) => { T.bilgi = { b, m, dugme }; git('bilgi'); };
  const L = a => a || [], numara = n => String(n).replace(/(\d{3})(?=\d)/g, '$1 ');
  const isim = no => { const r = L(T.v.rehber).concat(L(T.v.kurumlar)).find(x => String(x.no) === String(no)); return r ? r.ad : numara(no); };
  const konusma = no => L(T.v.mesajlar).find(m => String(m.no) === String(no));
  function yaz(no) { T.acikMesaj = String(no); T.yazi = ''; const m = konusma(no); if (m && m.yeni) { m.yeni = false; A.gonder('telefon', 'okundu', { no: m.no }); } git('yazisma'); }
  const ara = no => A.gonder('telefon', 'ara', { no });
  const liste = {
    rehber: () => L(T.v.rehber).map(r => ({ ad: r.ad, sag: numara(r.no), is: () => { T.kisi = r; git('kisi'); } })).concat(L(T.v.kurumlar).map(r => ({ ad: r.ad, alt: 'Kurum', sag: String(r.no), is: () => ara(r.no) })), { ad: 'Kişi ekle', ik: 'kisi', is: () => A.gonder('telefon', 'kisiekle', {}) }),
    kisi: () => [{ ad: 'Ara', is: () => ara(T.kisi.no) }, { ad: 'Mesaj yaz', is: () => yaz(T.kisi.no) }, { ad: 'Para gönder', is: () => A.gonder('telefon', 'para', { no: T.kisi.no, ad: T.kisi.ad }) }, { ad: 'Rehberden sil', renk: 'kirmizi', is: () => { A.gonder('telefon', 'kisisil', { no: T.kisi.no }); don(); } }],
    davet: () => [{ ad: 'Kabul et', is: () => { A.gonder('telefon', 'davet', { id: T.davet.id, kabul: true }); don(); } }, { ad: 'Reddet', renk: 'kirmizi', is: () => { A.gonder('telefon', 'davet', { id: T.davet.id }); don(); } }],
    mesaj: () => L(T.v.davetler).map(d => ({ ad: d.ad, alt: d.metin, sag: 'Davet', renk: 'sari', is: () => { T.davet = d; git('davet'); } })).concat(L(T.v.mesajlar).map(m => ({ ad: m.kim || isim(m.no), alt: m.y[m.y.length - 1][1], sag: m.saat, renk: m.yeni ? 'sari' : 'soluk', is: () => yaz(m.no) })), { ad: 'Yeni mesaj', ik: 'zarf', is: () => git('kime') }),
    kime: () => L(T.v.rehber).map(r => ({ ad: r.ad, sag: numara(r.no), is: () => { don(); yaz(r.no); } })),
    banka: () => [{ ad: 'Para gönder', ik: 'deste', is: () => A.gonder('telefon', 'para', {}) }].concat(L(T.v.hareketler).map(h => ({ ad: h[0], sag: A.para(h[1], true), renk: h[1] > 0 ? 'yesil' : '', is() { } }))),
    taksi: () => L(T.v.taksiler).map(t => ({ ad: t.ad, alt: 'Taksici', sag: t.sure, is: () => { bilgi('Çağrıldı', t.ad + ' çağrını aldı. Kabul ederse ' + t.sure + ' içinde gelir.'); A.gonder('telefon', 'taksi', { id: t.id, ad: t.ad }); } })).concat({ ad: 'Durak taksisi', alt: 'Gideceğin yeri haritada seç', kapali: L(T.v.taksiler).length ? 'Boş taksi yokken gelir' : '', is: () => A.gonder('telefon', 'taksi', { durak: true }) }),
    ilan: () => [{ ad: 'İlan ver', alt: '250\u00a0$, 7 gün yayında kalır', ik: 'ilan', is: () => A.gonder('telefon', 'ilanver', {}) }].concat(L(T.v.ilanlar).map(t => ({ ad: t.b, alt: t.m.join(', '), sag: t.benim ? 'Senin' : '', is: () => { T.ilan = t; git('ilanac'); } }))),
    ilanac: () => T.ilan.benim ? [{ ad: 'İlanı kaldır', renk: 'kirmizi', is: () => { A.gonder('telefon', 'ilansil', { id: T.ilan.id }); don(); } }] : [{ ad: 'Ara', sag: numara(T.ilan.no), is: () => ara(T.ilan.no) }, { ad: 'Mesaj yaz', is: () => yaz(T.ilan.no) }],
    hal: () => L(T.v.haller).map(h => ({ ad: h.ad, alt: h.fiyat.map(f => f[0] + ' ' + String(f[1]).replace('.', ',')).join(', '), sag: h.ne, is: () => bilgi(h.ad, h.fiyat.map(f => f[0] + ': ' + String(f[1]).replace('.', ',') + ' $').join('\n') + '\n\n' + h.ne + ' önceki fiyatlar') })),
    haber: () => L(T.v.haberler).map(h => ({ ad: h.m, sag: h.ne, is: () => bilgi('Haber', h.m) })),
    ayar: () => [{ ad: 'Numaran', sag: T.v.no ? numara(T.v.no) : '', is() { } }].concat([['Telefon açık', 'acik'], ['Zil sesi', 'zil']].map(([a, k]) => ({ ad: a, sag: T.v.ayar[k] ? 'Açık' : 'Kapalı', is: () => { T.v.ayar[k] = !T.v.ayar[k]; A.gonder('telefon', 'ayar', { ad: k, deger: T.v.ayar[k] }); } }))),
    acil: () => [['Polis', 'polis', 'Soygun, kavga, kaza'], ['Ambulans', 'saglik', 'Yaralı var'], ['İkisi birden', 'hepsi', 'Yaralı ve olay var']].map(([a, k, m]) => ({ ad: a, alt: m, is: () => A.gonder('telefon', 'acil', { birim: k }) }))
  };
  const AD = { rehber: 'Rehber', mesaj: 'Mesajlar', kime: 'Kime?', banka: 'Banka', taksi: 'Taksi', ilan: 'İlanlar', hal: 'Hal fiyatları', haber: 'Haberler', ayar: 'Ayarlar', acil: '112 Acil' };
  const BOS = { hal: 'Gittiğin hallerin fiyatları burada birikir.', haber: 'Yeni haber yok.', kime: 'Rehberin boş. Numara yazıp da mesaj atabilirsin.' };
  const HAL = { araniyor: 'Aranıyor…', geliyor: 'Seni arıyor', gorusme: 'Görüşme', bitti: 'Görüşme bitti' };
  function icerik() {
    const v = T.v, a = v.arama, yeni = L(v.mesajlar).filter(x => x.yeni).length + L(v.davetler).length;
    if (a) return '<div class="tara cagri"><span class="yz">' + (a.yuz != null ? A.yuzResmi(a.yuz) : ik('kisi')) + '</span><b>' + e(a.kim) + '</b><span data-sure>' + (a.hal === 'gorusme' ? A.sure((Date.now() - T.bas) / 1000) : e(a.not || HAL[a.hal])) + '</span>' + (a.hal === 'gorusme' ? '<small>Sohbete yazdıkların ona gider' + (a.sesli ? ', Z ile konuş' : '') + '</small>' : '') + '</div>';
    if (T.s === 'bos') return T.no ? '<div class="tara"><b>' + e(numara(T.no)) + '</b><span>' + (T.no === '112' ? 'Acil çağrı' : isim(T.no) !== numara(T.no) ? e(isim(T.no)) : 'Aramak için Enter') + '</span></div>' :
      '<div class="tsaat"><b>' + e(A.durum.saat || v.saat) + '</b><span>' + e(v.tarih) + '</span></div><div class="uyg">' + UYG.map((m, i) => '<button data-e="ac:' + i + '" class="' + (i === T.sec ? 'sec' : '') + '">' + ik(m[0]) + '<span>' + m[1] + '</span>' + (m[2] === 'mesaj' && yeni ? '<em>' + yeni + '</em>' : '') + '</button>').join('') + '</div>';
    if (T.s === 'yazisma') { const m = konusma(T.acikMesaj); return '<h2>' + e(m && m.kim || isim(T.acikMesaj)) + '</h2><div class="bal">' + (m ? m.y.slice(-8).map(y => '<p class="' + (y[0] ? 'ben' : '') + '">' + e(y[1]) + '</p>').join('') : '') + '</div><div class="tyaz' + (T.yazi ? '' : ' bosy') + '">' + e(T.yazi) + '<i class="imlec"></i>' + (T.yazi ? '' : '<span>Mesaj yaz</span>') + '</div>'; }
    if (T.s === 'bilgi') return '<h2>' + e(T.bilgi.b) + '</h2><p class="tbil">' + e(T.bilgi.m) + '</p>';
    if (!v.ayar.acik && v.ayar.acik != null && T.s !== 'ayar') return '<div class="tara"><span>Telefon kapalı. Ayarlardan aç.</span></div>';
    return '<h2>' + e(T.s === 'kisi' ? T.kisi.ad : T.s === 'ilanac' ? T.ilan.b : T.s === 'davet' ? T.davet.ad : AD[T.s]) + (T.s === 'banka' ? '<span>' + A.para(v.banka) + '</span>' : '') + '</h2>' + (T.s === 'ilanac' ? '<p class="tbil">' + e(T.ilan.m.join('\n')) + '</p>' : '') + (T.s === 'kisi' ? '<p class="tbil">' + e(numara(T.kisi.no)) + '</p>' : T.s === 'davet' ? '<p class="tbil">' + e(T.davet.metin) + '</p>' : '') +
      '<div class="lst" data-kay="t">' + (liste[T.s]().map((x, i) => P.satir(x, i === T.sec, 'satir:' + i)).join('') || '<div class="bos">' + (BOS[T.s] || 'Kayıt yok.') + '</div>') + '</div>';
  }
  function mesajGonder() {
    const m = T.yazi.trim(); if (!m) return; T.yazi = '';
    let k = konusma(T.acikMesaj); if (!k) { k = { no: T.acikMesaj, y: [] }; T.v.mesajlar = [k].concat(L(T.v.mesajlar)); }
    k.y.push([1, m]); k.saat = A.durum.saat; A.gonder('telefon', 'mesaj', { no: k.no, metin: m });
  }
  function giris() {
    const a = T.v.arama; if (a) { if (a.hal === 'geliyor') A.gonder('telefon', 'cevapla', {}); else A.gonder('telefon', 'bitir', {}); return; }
    if (T.s === 'bos') { if (!T.no) git(UYG[T.sec][2]); else if (T.no === '112') { T.no = ''; git('acil'); } else { ara(T.no); T.no = ''; } }
    else if (T.s === 'yazisma') mesajGonder(); else if (T.s === 'bilgi') don(); else { const x = liste[T.s]()[T.sec]; if (x && !x.kapali) x.is(); }
  }
  let sayac = 0;
  A.ekran('telefon', {
    yer: 'el', yaziyor: () => T.s === 'yazisma' && !T.v.arama,
    ac(v, ayni) {
      const eski = T.v; T.v = Object.assign({ ayar: {} }, v); if (ayni && eski) return; T.s = 'bos'; T.sec = 0; T.no = ''; T.yazi = ''; T.yigin = []; T.bas = Date.now();
      if (v.sayfa === 'yazisma') { T.yigin = [['bos', 0]]; T.s = 'mesaj'; yaz(v.kisi); } else if (v.sayfa) { T.yigin = [['bos', 0]]; T.s = v.sayfa; }
      clearInterval(sayac); sayac = setInterval(() => { const d = document.querySelector('.cagri [data-sure]'); if (d && T.v.arama && T.v.arama.hal === 'gorusme') d.textContent = A.sure((Date.now() - T.bas) / 1000); }, 1000);
    },
    guncelle(v) { const h = T.v.arama && T.v.arama.hal; Object.assign(T.v, v); if (v.arama && v.arama.hal === 'gorusme' && h !== 'gorusme') T.bas = Date.now(); const n = liste[T.s] ? liste[T.s]().length : 0; if (n) T.sec = A.sinir(T.sec, 0, n - 1); if (T.s === 'yazisma') { const m = konusma(T.acikMesaj); if (m && m.yeni) { m.yeni = false; A.gonder('telefon', 'okundu', { no: m.no }); } } },
    kapan() { clearInterval(sayac); },
    ciz: () => '<div class="tel"><div class="tust"><span>' + e(A.durum.saat || T.v.saat) + '</span><span>SA-Cell</span></div><div class="tic">' + icerik() + '</div></div>',
    tuslar() {
      const a = T.v.arama, y = T.s === 'yazisma';
      if (a) return a.hal === 'geliyor' ? [{ k: ['Enter'], e: 'Aç' }, { k: ['Backspace'], e: 'Reddet' }] : [{ k: ['k'], e: 'Konumunu gönder', kapali: a.hal !== 'gorusme' }, { k: ['Backspace'], e: a.hal === 'bitti' ? 'Kapat' : 'Bitir' }];
      return [{ k: ['ArrowUp', 'ArrowDown'], e: 'Seç', kapali: T.s === 'bilgi' || y || !!T.no }, { k: ['Enter'], e: T.no ? 'Ara' : y ? 'Gönder' : T.s === 'bilgi' ? T.bilgi.dugme || 'Tamam' : 'Aç' }, { k: ['m'], e: 'Mesaj yaz', kapali: !T.no || T.no === '112' }, { k: ['Backspace'], e: T.no || y && T.yazi ? 'Sil' : T.s === 'bos' ? 'Kapat' : 'Geri' }];
    },
    ekTus: () => T.v.arama || T.s !== 'bos' ? [] : [...'0123456789', 'ArrowLeft', 'ArrowRight'],
    tus(k) {
      const a = T.v.arama;
      if (a) { if (k === 'Enter') giris(); else if (k === 'k' && a.hal === 'gorusme') A.gonder('telefon', 'konum', {}); else if (k === 'Backspace' || k === 'Escape') A.gonder('telefon', a.hal === 'geliyor' ? 'reddet' : 'bitir', {}); else return false; return true; }
      if (T.s === 'yazisma') { if (k === 'Enter') mesajGonder(); else if (k === 'Backspace') { if (T.yazi) T.yazi = [...T.yazi].slice(0, -1).join(''); else return don(); } else if (k === 'Escape') return don(); else if ([...k].length === 1 && T.yazi.length < 160) T.yazi += k; return true; }
      if (/^[0-9*#]$/.test(k)) { if (T.s === 'bos') T.no = (T.no + k).slice(0, 9); return true; }
      if (k === 'Enter') { giris(); return true; }
      if (k === 'm' && T.no) { const n = T.no; T.no = ''; yaz(n); return true; }
      if (k === 'Backspace' || k === 'Escape') { if (T.no) { T.no = T.no.slice(0, -1); return true; } return don(); }
      if (/^Arrow/.test(k)) { const n = T.s === 'bos' ? UYG.length : liste[T.s] ? liste[T.s]().length : 0; if (n && !T.no) T.sec = A.dongu(T.sec + (T.s === 'bos' ? { ArrowUp: -3, ArrowDown: 3, ArrowLeft: -1, ArrowRight: 1 }[k] : YON[k] || 0), n); return true; }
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
