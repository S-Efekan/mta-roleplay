// Arayüz sayfasını (resources/[exo]/arayuz/ui) gerçek tarayıcıda açar, ekranları tuşlarla oynar, minigame'leri bir bota çözdürür.
// npm i playwright && node tests/arayuz/ekran_testi.js
const { chromium } = require('playwright'), yol = require('path');
const ADRES = 'file://' + yol.resolve(__dirname, '../../resources/[exo]/arayuz/ui/index.html');
(async () => {
  const b = await chromium.launch({ executablePath: process.env.CHROME || undefined, args: ['--no-sandbox', '--allow-file-access-from-files'] });
  const p = await b.newPage({ viewport: { width: 1280, height: 720 } }), hatalar = []; let kotu = 0;
  p.on('pageerror', e => hatalar.push(e.message)); p.on('console', m => { if (m.type() === 'error') hatalar.push(m.text()); });
  await p.addInitScript(() => { window.olay = []; window.mta = { triggerEvent: (_, ekran, eylem, v) => { if (ekran !== 'arayuz') olay.push([ekran, eylem, JSON.parse(v)]); } }; });
  await p.goto(ADRES); await p.waitForTimeout(300);
  const S = (f, a) => p.evaluate(f, a), bas = (k, ms) => S(([k, ms]) => new Promise(r => { Kopru('tus', [k, true]); setTimeout(() => { Kopru('tus', [k, false]); r(); }, ms || 0); }), [k, ms]);
  const dizi = async l => { for (const k of l) await bas(k); }, ac = async ad => { await S(a => { Kopru('kapat', []); olay.length = 0; Kopru('deneme', [a]); }, ad); }, yazi = s => S(q => (document.querySelector(q) || {}).textContent || '', s);
  const son = (ek, ey) => S(([a, b]) => { const x = olay.filter(q => q[0] === a && q[1] === b).pop(); return x ? x[2] : null; }, [ek, ey]), ok = (ad, x) => { if (!x) kotu++; console.log((x ? '  tamam  ' : '  HATA   ') + ad); };

  // Her ekran açılır, ekrana sığar, kapanır
  const hepsi = await S(() => { olay.length = 0; Kopru('deneme', ['?']); return Object.keys(Arayuz.ekranlar).filter(x => Ornek[x]).concat('liste', 'form', 'onay', 'defter', Arayuz.oyunTurleri); }), tasan = [];
  for (const ad of new Set(hepsi)) { await ac(ad); await S(() => document.getAnimations().forEach(a => { try { a.finish(); } catch (e) { a.cancel(); } })); const t = await S(() => !Arayuz.acik ? 'açılmadı' : [...document.querySelectorAll('.ekran .pn')].some(x => { const r = x.getBoundingClientRect(); return r.left < 0 || r.top < 0 || r.right > innerWidth + 1 || r.bottom > innerHeight + 1; }) ? 'taşıyor' : ''); if (t) tasan.push(ad + ' ' + t); await S(() => Kopru('kapat', [])); }
  ok(new Set(hepsi).size + ' ekran açıldı ve sığdı ' + tasan.join(', '), !tasan.length);
  ok('bilinmeyen oyun türü açılmıyor', await S(() => Arayuz.ac('oyun', { tur: 'yok' }) === false && !Arayuz.acik));

  await ac('liste'); await bas('ArrowRight'); await bas('Enter', 1000); { const v = await son('deneme', 'al'); ok('liste: miktarla basılı tutarak al', v && v.id === 'colt' && v.miktar === 2 && v.sekme === 1); }
  await bas('e'); ok('liste: sekme', (await son('deneme', 'sekme')).sekme === 2); await bas('Backspace'); ok('liste: kapandı adı', !!await son('deneme', 'kapandi'));
  await ac('form'); await dizi('Işık'); await dizi(['ArrowDown', 'ArrowRight', 'ArrowDown', 'ArrowLeft', 'Enter']); { const v = await son('deneme', 'gonder'); ok('form: Türkçe yazı, sayı, seçim', v && v.baslik === 'Işık' && v.fiyat === 600 && v.tur === 'İş'); }
  await S(() => Kopru('ac', ['form', { ad: 'devlet', sure: 30, metin: 'Açıklama', alanlar: [{ id: 'suc', ad: 'Suç', tur: 'secim', secenek: [['a', 'Hız'], ['b', 'Kaçış']], deger: 'a' }], kalsin: true }])); await bas('ArrowRight'); await bas('Enter');
  ok('form: kimlikli seçenek, geri sayım, açık kalma', (await son('devlet', 'gonder')).suc === 'b' && /0:(30|29)/.test(await yazi('.sy')) && await S(() => Arayuz.acik === 'form'));
  await S(() => { olay.length = 0; Kopru('ac', ['liste', { ad: 'devlet', yer: 'orta', satirlar: [], tuslar: [{ k: 'Enter', e: 'Al', is: 'al' }, { k: 'Backspace', e: 'Geri', is: 'geri', bos: true }] }]); }); await bas('Enter'); await bas('Backspace');
  ok('aynı adla açınca kapandı denmiyor; boş listede Geri çalışıyor', await S(() => olay.map(x => x[1]).join() === 'acildi,geri')); await bas('Escape'); ok('Esc kapatır', !!await son('devlet', 'kapandi'));
  await S(() => { const v = s => ({ ad: 'hal', sekmeler: ['Al', 'Sat'], sekme: s, satirlar: [{ id: 'a' + s, ad: 'A' }, { id: 'b' + s, ad: 'B', soluk: true }], tuslar: [{ e: 'Seç', is: 'sec' }] }); window.halAc = s => { Kopru('ac', ['liste', v(s)]); }; halAc(1); }); await bas('ArrowDown'); await S(() => halAc(1)); await bas('Enter'); const s1 = await son('hal', 'sec'); await bas('e'); const s2 = await son('hal', 'sekme'); await S(() => halAc(2)); await bas('Enter');
  ok('liste: yenilenince seçim kalır, sekme sahibine sorulur', s1.id === 'b1' && s2.sekme === 2 && (await son('hal', 'sec')).id === 'a2');
  await ac('onay'); await bas('Enter', 1000); ok('onay: önce cevap', !!await son('deneme', 'evet') && (await son('deneme', 'kapandi')).cevap === true);
  await ac('telefon'); await dizi(['1', '1', '2', 'Enter', 'Enter']); ok('telefon: 112 polis', (await son('telefon', 'acil')).birim === 'polis');
  await ac('telefon'); await dizi(['ArrowRight', 'Enter', 'ArrowDown', 'Enter']); await dizi('Geliyorum, ığüşöç'); await bas('Enter'); ok('telefon: yazışma', (await son('telefon', 'mesaj')).metin === 'Geliyorum, ığüşöç' && !!await son('telefon', 'okundu') && /Geliyorum/.test(await yazi('.bal')));
  await S(() => { olay.length = 0; Kopru('guncelle', ['telefon', { arama: { kim: 'Nermin Duru', yuz: 141, hal: 'geliyor' } }]); }); await bas('Enter'); await S(() => Kopru('guncelle', ['telefon', { arama: { kim: 'Nermin Duru', hal: 'gorusme' } }])); await dizi(['k', 'Backspace']); ok('telefon: gelen arama, konum, bitirme', await S(() => olay.map(x => x[1]).join() === 'cevapla,konum,bitir'));
  await S(() => Kopru('guncelle', ['telefon', { arama: false }])); await dizi(['Backspace', 'Backspace', 'Backspace']); await ac('telefon'); await dizi('550142'); await bas('Enter'); ok('telefon: numara çevirme', (await son('telefon', 'ara')).no === '550142');
  /* oyundaki yol: tuşlar ve harfler Lua'dan gelir, tarayıcı odakta değildir */
  await ac('karakter'); await S(() => { const b = k => { Kopru('tus', [k, true]); Kopru('tus', [k, false]); }; b('Enter'); b('Enter'); Kopru('yaz', ['İ']); Kopru('yaz', ['dil']); Kopru('tus', ['Backspace', true]); Kopru('tus', ['Backspace', true, true]); }); await p.locator('[data-e="alan:1"]').click(); await S(() => { Kopru('yaz', ['Şahin']); Kopru('tus', ['Enter', true]); });
  ok('karakter: oyundan gelen yazı', await p.evaluate(() => /İd/.test(document.querySelector('[data-e="alan:0"]').textContent) && /Şahin/.test(document.querySelector('[data-e="alan:1"]').textContent))); await S(() => Kopru('kapat', []));
  await ac('karakter'); await dizi(['Tab', 'e', 'ArrowRight', 'Enter', 'ArrowDown', 'Enter']); await p.waitForTimeout(400); await dizi('ışıl'); await bas('Enter'); await dizi('ÇAĞ'); await dizi(['ArrowDown', 'ArrowLeft', 'ArrowDown', 'ArrowRight']); await bas('Enter', 1200); { const v = await son('karakter', 'yarat'); ok('karakter: Türkçe ad, yıl, yer', v && v.ad === 'Işıl' && v.soyad === 'Çağ' && v.yer === 'San Fierro' && v.skin > 0 && !!v.yuruyus); } await S(() => Kopru('kapat', []));
  await ac('sehir'); await dizi(['ArrowDown', 'Enter']); { const v = await son('sehir', 'yol'); ok('harita: listeden yol tarifi', v && typeof v.x === 'number'); } await bas('x'); ok('harita: yolu sil', !!await son('sehir', 'yolsil')); await bas('Backspace'); ok('harita: kapandı', await S(() => !Arayuz.acik));
  await ac('envanter'); await dizi(['ArrowRight', 'e']); ok('envanter: kullan', (await son('envanter', 'kullan')).ad === 'Colt 45'); await bas('Tab'); ok('envanter: Tab kapatır', await S(() => !Arayuz.acik));
  await ac('menu'); await dizi(['Tab', 'ArrowDown', 'Enter']); { const v = await son('menu', 'eylem'); ok('menü: ikinci araç haritada', v && v.sayfa === 'araclar' && v.id === 2 && v.is === 'konum'); } await dizi(['Tab', 'Tab', 'Tab', 'Tab', 'ArrowRight']); { const v = await son('menu', 'ayar'), r = await S(() => parseFloat(document.documentElement.style.fontSize)); ok('menü: arayüz büyüklüğü', v && v.genel === 105 && Math.abs(r - 7) < .01); } await dizi(['ArrowLeft', 'ArrowDown', 'ArrowDown', 'ArrowDown', 'ArrowRight']); ok('menü: ayar', (await son('menu', 'ayar')).sayi === true); await bas('F1'); ok('menü: F1 kapatır', await S(() => !Arayuz.acik));
  await ac('hal'); await S(() => Kopru('gosterge', [{ nakit: 5000 }])); await bas('Enter'); ok('hal: 40 sebze 560 $', (await son('hal', 'al')).tutar === 560);
  await ac('sinav'); await dizi('bcbadcabdcabcdabdacb'); await bas('Enter', 1300); ok('sınav: cevaplar', (await son('sinav', 'teslim')).cevap === 'b,c,b,a,d,c,a,b,d,c,a,b,c,d,a,b,d,a,c,b'); await S(() => Kopru('guncelle', ['sinav', { not: 100, dogru: Ornek.sinavCevap }])); ok('sınav: sonuç', /Geçtin/.test(await yazi('.pn')));
  await ac('gbt'); await dizi(['Enter']); ok('polis: plaka', /Tayfun Bozok/.test(await yazi('.pn'))); await dizi(['Tab', 'Tab', 'Tab', 'Tab', '1', '3']); await bas('Enter', 1000); ok('polis: ceza', (await son('gbt', 'ceza')).tutar === 750);
  await ac('hasta'); await bas('2'); ok('yaralı: yanlış sıra uyarısı', /turnike/.test(await yazi('.ipc'))); await dizi('12342'); await bas('Enter', 1100); ok('yaralı: taşındı', !!await son('hasta', 'tasi'));
  await ac('harita'); await bas('ArrowUp'); ok('bölge: yukarı', (await yazi('.yn h2')) === 'East Los Santos');
  await ac('cete'); await bas('n'); for (let i = 0; i < 6; i++) await bas('Backspace'); await dizi('şimşek'); await dizi(['Enter', 'ArrowRight']); await bas('Enter', 1700); ok('çete: ad', (await son('cete', 'kur')).ad === 'Şimşek');
  await ac('sahteci'); await dizi(['ArrowDown', 'ArrowDown', 'ArrowDown', 'ArrowRight']); await bas('Enter', 1200); ok('sahte kimlik: yüz', (await son('sahteci', 'ode')).yuz === 29);

  // Minigame botu: göstergeyi ekrandan okur, doğru anda basar
  const bot = tur => S(tur => new Promise(bit => {
    olay.length = 0; Kopru('ac', ['oyun', { ad: 'mg', tur, zorluk: 1, sure: tur === 'balik' ? 6 : undefined, agirlik: 3 }]); const $ = s => document.querySelector('.e-oyun ' + s), $$ = s => [...document.querySelectorAll('.e-oyun ' + s)], r = x => x.getBoundingClientRect(), t0 = performance.now();
    const bas = k => { Kopru('tus', [k, true]); Kopru('tus', [k, false]); }, fare = (el, tip, x, y) => el.dispatchEvent(new PointerEvent(tip, { bubbles: true, clientX: x, clientY: y, button: 0 })); let once = 0, sira = null, basili = false;
    const ortada = (a, b, dik) => { const p = r(a), q = r(b); return dik ? p.top + p.height / 2 > q.top + 3 && p.top + p.height / 2 < q.bottom - 3 : p.left + p.width / 2 > q.left + 3 && p.left + p.width / 2 < q.right - 3; };
    const kare = () => {
      const s = olay.find(q => q[0] === 'mg' && q[1] === 'bitti'); if (s || performance.now() - t0 > 30000) return bit(s ? s[2] : null); const t = performance.now();
      if ((tur === 'odun' || tur === 'muhur') && t - once > 120 && ortada($('.ray .im2'), $('.ray .ys'))) { bas(' '); once = t; }
      if (tur === 'kilit' && $('.sim .im3') && t - once > 120 && ortada($('.sim .im3'), $('.dik.sim .ys'), 1)) { bas(' '); once = t; }
      if (tur === 'firin') $$('.frn').forEach((f, i) => { if (!f.classList.contains('iyi') && ortada(f.querySelector('.im2'), f.querySelector('.ys'))) bas(String(i + 1)); });
      if (tur === 'balik') { if (/Şimdi/.test($('.oya').textContent)) bas(' '); const y = $('.dik .ys'); if (y) { const ust = r($('.dik .ik')).top + r($('.dik .ik')).height / 2 < r(y).top + r(y).height / 2; if (ust !== basili) { basili = ust; Kopru('tus', [' ', ust]); } } }
      if (tur === 'isi') { const sag = r($('.im2')).left < r($('.ys')).left + r($('.ys')).width / 2; if (sag !== basili) { basili = sag; Kopru('tus', [' ', sag]); } }
      if (tur === 'tarla' && t - once > 60) { const i = $$('.oklar span').findIndex(x => x.className === 'sim'), d = $('.oklar .sim path'); if (d) { once = t; bas({ 'M12 5v14M6 11l6-6 6 6': 'ArrowUp', 'M12 5v14M6 13l6 6 6-6': 'ArrowDown', 'M5 12h14M11 6l-6 6 6 6': 'ArrowLeft', 'M5 12h14M13 6l6 6-6 6': 'ArrowRight' }[d.getAttribute('d')]); } }
      if (tur === 'siparis') { if (!$('.mlz')) sira = $$('.spr li').map(x => x.textContent); else if (sira && sira.length && t - once > 60) { once = t; const ad = sira.shift(); bas(String($$('.mlz button').findIndex(x => x.textContent.slice(1) === ad) + 1)); } }
      if (tur === 'yuk' && t - once > 60) { once = t; const n = $$('.ksa button').length, dolu = $$('.ksa button').map(x => +(x.querySelector('i') || {}).textContent || 0), w = parseFloat($('.buyuk').textContent); if (w) { let en = null; dolu.forEach((q, i) => { if (q) return; const l = dolu.slice(); l[i] = w; const a = Math.abs(l.reduce((z, y, j) => z + y * (j - (n - 1) / 2), 0)); if (!en || a < en[0]) en = [a, i]; }); bas(String(en[1] + 1)); } }
      if (tur === 'maden' && $('.hdf') && Math.abs(r($('.hdf i')).width - r($('.hdf')).width) < 5) fare($('.hdf'), 'pointerdown', 0, 0);
      if (tur === 'av') { const a = $('.avl'), h = r($('.hyv')), n = r($('.nsn')), d = [h.left + h.width / 2 - n.left - n.width / 2, h.top + h.height / 2 - n.top - n.height / 2]; sira = sira || [r(a).left + r(a).width / 2, r(a).top + r(a).height / 2]; sira = [sira[0] + d[0] * .5, sira[1] + d[1] * .5]; fare(a, Math.hypot(...d) < 5 ? 'pointerdown' : 'pointermove', sira[0], sira[1]); }
      if (tur === 'kablo') { const c = $$('.kbl circle'), i = $$('.kbl path:not(.cek)').length, bosta = $$('[data-sol]').find(x => ![...document.querySelectorAll('.kbl path:not(.cek)')].some(q => q.getAttribute('stroke') === x.getAttribute('fill'))); if (bosta) { const h = c.find(x => !x.dataset.sol && x.getAttribute('fill') === bosta.getAttribute('fill')), o = x => [r(x).left + r(x).width / 2, r(x).top + r(x).height / 2]; fare($('.kbl'), 'pointerdown', ...o(bosta)); fare(window, 'pointermove', ...o(h)); fare(window, 'pointerup', ...o(h)); } }
      if (tur === 'cizgi') { const y = $('.orta'), z = r($('.czg')).width / 800, L = y.getTotalLength(), k = Math.min(L, (t - t0) / 5000 * L), q = y.getPointAtLength(k), k2 = r($('.czg')), ne = [k2.left + q.x * z, k2.top + q.y * z]; if (!basili) { basili = true; fare($('.czg'), 'pointerdown', ...ne); } else fare($('.czg'), 'pointermove', ...ne); }
      requestAnimationFrame(kare);
    }; requestAnimationFrame(kare);
  }), tur);
  if (!process.env.OYUNSUZ) for (const tur of await S(() => Arayuz.oyunTurleri)) { let v = null; for (let i = 0; i < 2 && !(v && v.puan > .4); i++) { v = await bot(tur); await p.waitForTimeout(950); } ok('oyun ' + tur + ' ' + (v ? v.puan : 'bitmedi'), v && v.puan > .4); }
  await S(() => { olay.length = 0; Kopru('ac', ['oyun', { ad: 'mg', tur: 'odun' }]); }); await bas('Escape'); { const v = await son('mg', 'bitti'); ok('oyun: Esc 0 puan', v && v.puan === 0 && !v.basari && await S(() => !Arayuz.acik && olay.at(-1)[1] === 'kapandi')); }
  console.log('sayfa hatası:', hatalar.length ? hatalar : 'yok'); await b.close(); if (hatalar.length || kotu) process.exit(1);
})();
