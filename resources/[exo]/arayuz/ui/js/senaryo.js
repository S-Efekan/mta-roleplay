/* Senaryolar: sunucu bağlı değilken ekranları örnek veriyle oynatır.
   Tarayıcıdaki prototip ve oyundaki arayuz-deneme aynı dosyayı kullanır. Dünyayı kuran taraf A.ortam'dır:
   { oyunda, sahne(ad, tanim), arka(ad), radar(yon, zemin) } */
(function () {
  'use strict';
  const A = Arayuz, O = Ornek, $ = s => document.querySelector(s);
  const SOHBET = [{ m: 'Ferit Solmaz: Araba hazır, bekliyorum.' }, { m: '* Kemal Aksoy anahtarı cebinden çıkarır.', t: 'me' }, { m: 'Kemal Aksoy: Bagajı boşalt, geliyorum.' }, { m: 'Uzaktan siren sesi geliyor. ((Idlewood))', t: 'do' }];
  const SAAT = { sokak: '18:24', yol: '18:31', taksi: '22:10', polis: '19:36', gece: '02:14', hal: '07:40', lokanta: '12:50', yeralti: '21:10', daire: '10:15', kaza: '18:52', ic: '16:05' };
  const temel = () => ({ can: 86, zirh: 0, nakit: 12480, saat: SAAT[S.arka], gun: S.arka === 'gece' ? 'Cuma' : 'Perşembe', aranma: 0, konusan: null, sohbet: SOHBET, gorev: null, arac: null, taksi: null, hedef: null, ipucu: null, yer: { ad: 'Idlewood', sehir: 'Los Santos', levha: false } });
  const NERMIN = { x: 71.5, y: 47, kim: 'nermin', ad: 'Nermin Duru', alt: 'Oto alım satım', secenek: [{ e: 'Kimliğini göster', is: 'kimlik' }, { e: 'Para ver', is: 'para' }, { e: 'Eşya ver', is: 'esya' }, { e: 'Numaranı ver', is: 'numara' }, { e: 'Üstünü ara', is: 'ara', kapali: 'polis yetkisi' }] };
  let S = null, sayac = [];
  const her = (ms, f) => sayac.push(setInterval(f, ms)), sonra = (ms, f) => sayac.push(setTimeout(f, ms));

  const sahneler = window.Sahneler = {
    sokak: { g: 'Herkes', a: 'Sokakta', arka: 'sokak', odak: [.5, 1], kur() {
      A.gosterge({ ...temel(), yer: { ad: 'Idlewood', sehir: 'Los Santos', nufus: 34, rakim: 13 }, hedef: NERMIN, ipucu: SOKAK }); } },
    telefon: { g: 'Herkes', a: 'Telefon', arka: 'sokak', odak: [.7, 1], kur() { A.gosterge({ ...temel() }); A.ac('telefon', O.telefon()); } },
    cuzdan: { g: 'Herkes', a: 'Cüzdan', arka: 'sokak', odak: [.58, 1], kur() { A.gosterge(temel()); A.ac('cuzdan', O.cuzdan()); } },
    envanter: { g: 'Herkes', a: 'Envanter ve bagaj', arka: 'sokak', odak: [.08, .92], kur() { A.gosterge(temel()); A.ac('envanter', O.envanter()); } },
    atm: { g: 'Herkes', a: 'Bankamatik', arka: 'sokak', odak: [.24, .76], kur() { A.gosterge(temel()); A.ac('atm', O.atm()); } },
    arac: { g: 'Herkes', a: 'Araçta', arka: 'yol', odak: [0, .62], kur() {
      const a = { hiz: 72, yakit: 61, km: 82417.3, vites: 4, kemer: true, far: true, elfreni: false, ariza: false, sinyal: '' };
      A.gosterge({ ...temel(), can: 86, zirh: 40, arac: A.ortam.oyunda ? A.durum.arac : a, sohbet: [], yer: { ad: 'Glen Park', sehir: 'Los Santos', nufus: 18, rakim: 25 }, ipucu: [{ k: ['m'], e: 'Kemer' }, { k: ['l'], e: 'Far' }, { k: ['g'], e: 'El freni' }] });
      if (A.ortam.oyunda) return;
      let t = 0; her(120, () => { t += .12; a.hiz = 74 + Math.sin(t * .7) * 13 + Math.sin(t * 2.1) * 2; a.vites = a.hiz > 70 ? 4 : 3; a.km += a.hiz / 30000; A.gosterge({ arac: a }); }); S.arac = a; } },
    yarali: { g: 'Herkes', a: 'Yaralı', arka: 'kaza', odak: [.22, .78], kur() { A.gosterge({ ...temel(), can: 6, sohbet: [{ m: '* Kemal Aksoy yerde, sol bacağından kan geliyor.', t: 'me' }] }); A.ac('yarali', O.yarali()); } }
  };
  const SOKAK = [{ k: ['e'], e: 'Etkileşim' }, { k: ['u'], e: 'Telefon' }, { k: ['Tab'], e: 'Envanter' }, { k: ['F1'], e: 'Ana menü' }];
  A.senaryo = { temel, O, her, sonra, sahneler, git, SOKAK, durum: () => S };

  /* Ekran açık değilken çalışan genel tuşlar */
  A.genelTus = k => {
    if (S.tus && S.tus(k)) return true;
    if (A.ortam.oyunda && A.durum.arac && /^[mlg,.]$/.test(k)) { A.gonder('senaryo', 'tus', { tus: k }); return true; }
    if (S.arac) { const a = S.arac; if (k === 'm') a.kemer = !a.kemer; else if (k === 'l') a.far = !a.far; else if (k === 'g') a.elfreni = !a.elfreni; else if (k === ',') a.sinyal = a.sinyal === 'sol' ? '' : 'sol'; else if (k === '.') a.sinyal = a.sinyal === 'sag' ? '' : 'sag'; else if (!/^(u|F1|F2|Tab)$/.test(k)) return false; if (!/^(u|F1|F2|Tab)$/.test(k)) return true; }
    if (k === 'e' && S.ad === 'sokak') { A.gosterge({ hedef: A.durum.hedef ? null : NERMIN }); return true; }
    const ek = { u: ['telefon', O.telefon], Tab: ['envanter', O.envanter], F2: ['cuzdan', () => ({ ...O.cuzdan(), nakit: A.durum.nakit })], F1: ['menu', O.menu] }[k];
    if (ek) { A.gosterge({ hedef: null }); A.ac(ek[0], ek[1]()); return true; }
    return false;
  };

  const BEN = 'Kemal Aksoy';
  A.sahne = (ekran, eylem, v) => {
    const para = (n, ne) => { A.gosterge({ nakit: A.durum.nakit + n }); A.fis([[ne, n]]); };
    if (S && S.olay && S.olay(ekran, eylem, v) === true) return;
    const is = ekran + '.' + eylem;
    if (is === 'hedef.kimlik') { A.gosterge({ hedef: null }); A.ac('cuzdan', O.cuzdan()); }
    if (is === 'hedef.para') { A.gosterge({ hedef: null }); para(-200, 'Nermin Duru'); A.sohbet('* ' + BEN + ' Nermin Duru’ya biraz para uzatır.', 'me'); }
    if (is === 'hedef.esya') { A.gosterge({ hedef: null }); A.ac('envanter', O.envanter()); }
    if (is === 'hedef.numara') { A.gosterge({ hedef: null }); A.sohbet('Nermin Duru rehberine eklendi.', 'tel'); }
    if (is === 'cuzdan.goster') A.sohbet('* ' + BEN + ' ' + { kimlik: 'kimliğini', ehliyet: 'ehliyetini', ruhsat: 'silah ruhsatını', banka: 'banka kartını' }[v.kart] + ' uzatır.', 'me');
    if (is === 'atm.cek') { A.gosterge({ nakit: A.durum.nakit + v.tutar }); } if (is === 'atm.yatir') A.gosterge({ nakit: A.durum.nakit - v.tutar });
    if (is === 'envanter.kullan') A.sohbet('* ' + BEN + ' ' + { Hamburger: 'hamburgerini yer.', Su: 'su içer.', 'Sargı bezi': 'yarasını sarar.', 'Colt 45': 'belinden silahını çeker.' }[v.ad], 'me');
    if (is === 'telefon.yol') A.ortam.radar(true);
    if (is === 'yarali.pes') { git('sokak'); para(-500, 'Hastane masrafı'); }
    if (is === 'yarali.bagir') A.sohbet(BEN + ' (bağırır): Yardım edin!');
    if (S && eylem === 'kapandi' && !v.sessiz) A.gosterge({ ipucu: S.ipucu || SOKAK });
  };

  function git(ad) {
    const s = sahneler[ad]; if (!s) return false;
    sayac.forEach(x => { clearInterval(x); clearTimeout(x); }); sayac = [];
    A.kapat(true); A.gosterge({ gurultu: null, savas: null, hedef: null, gorev: null }); S = { ad, ...s };
    A.ortam.sahne(ad, s); const f = document.querySelector('.g-fisler'); if (f) f.innerHTML = '';
    S.kur(); if (A.ortam.kuruldu) A.ortam.kuruldu(ad, S);
    return true;
  }
})();

/* Legal, devlet ve yeraltı sahneleri. Oyunun yapacağı işi burada küçük bir senaryo yapar. */
(function () {
  'use strict';
  const A = Arayuz, { temel, O, her, sonra, sahneler, git, SOKAK, durum } = A.senaryo;
  const BEN = 'Kemal Aksoy';
  const nakit = (n, ne) => { A.gosterge({ nakit: A.durum.nakit + n }); A.fis([[ne, n]]); };

  /* ---- Legal ---- */
  sahneler.isler = { g: 'Legal', a: 'İş ilanları', arka: 'sokak', odak: [.08, .92],
    kur() { A.gosterge({ ...temel(), sohbet: [] }); A.ac('isler', O.isler()); },
    olay(ek, ey, v) {
      if (ek === 'isler' && ey === 'basla') { A.ortam.radar(true); A.gosterge({ gorev: { baslik: v.is, satirlar: [{ m: 'İş yerine git', d: '1,1 km' }] } }); }
      if (ek === 'isler' && ey === 'sart') { A.kapat(); A.ortam.radar(true); A.gosterge({ gorev: { baslik: v.is, satirlar: [{ m: v.sart }, { m: 'Yeri haritada', d: '1,9 km' }] } }); }
    } };

  const YOLCU = 'Selma Tok';
  sahneler.taksi = { g: 'Legal', a: 'Taksi', arka: 'taksi', odak: [0, .66], ipucu: [{ k: ['h'], e: 'Taksimetreyi aç' }],
    kur() {
      const S = durum(), a = { hiz: 0, yakit: 48, km: 214063.2, vites: 1, kemer: true, far: true, elfreni: false, ariza: false, sinyal: '' }, t = S.t = { dolu: false, tutar: 0, not: 'Gece' };
      if (!A.ortam.oyunda) S.arac = a;
      A.gosterge({ ...temel(), arac: A.ortam.oyunda ? A.durum.arac : a, taksi: t, konusan: YOLCU, sohbet: [{ m: '* ' + YOLCU + ' arka koltuğa oturur.', t: 'me' }, { m: YOLCU + ': All Saints’e, acelem var.' }], gorev: { baslik: 'Yolcu', satirlar: [{ m: YOLCU, d: 'oyuncu' }, { m: 'All Saints Hastanesi', d: '1,9 km' }, { m: 'Tahminî ücret', d: '190 $' }] }, ipucu: S.ipucu });
      A.ortam.radar(true); let z = 0;
      her(120, () => {
        if (A.ortam.oyunda) { if (t.dolu) { t.tutar += (A.durum.arac ? A.durum.arac.hiz : 0) / 160; A.gosterge({ taksi: t }); } return; }
        z += .12; const h = t.dolu ? 58 + Math.sin(z) * 9 : 0; a.hiz += (h - a.hiz) * .12; a.vites = a.hiz > 50 ? 3 : a.hiz > 20 ? 2 : 1; a.km += a.hiz / 30000;
        if (t.dolu) t.tutar += a.hiz / 160; A.gosterge({ arac: a });
      });
    },
    tus(k) {
      const S = durum(), t = S.t; if (k !== 'h') return false;
      if (!t.dolu) { t.dolu = true; t.tutar = 12; S.ipucu = [{ k: ['h'], e: 'Kapat, ücreti al' }]; A.gosterge({ ipucu: S.ipucu }); A.sohbet('* ' + BEN + ' taksimetreyi açar.', 'me'); }
      else { t.dolu = false; const u = Math.round(t.tutar), b = Math.round(u * .1); A.gosterge({ nakit: A.durum.nakit + u + b }); A.fis([['Yolcu', u], ['Bahşiş', b]]); S.ipucu = [{ k: ['h'], e: 'Taksimetreyi aç' }]; A.gosterge({ ipucu: S.ipucu }); A.sohbet(YOLCU + ': Üstü kalsın.'); }
      return true;
    } };

  sahneler.balik = { g: 'Legal', a: 'Balıkçılık', arka: 'hal', odak: [.1, .9],
    kur() { A.gosterge({ ...temel(), sohbet: [], yer: { ad: 'Santa Maria Beach', levha: false } }); A.ac('oyun', { ad: 'balik', tur: 'balik', baslik: 'Oltaya balık geldi', zorluk: 2 }); },
    ipucu: [{ k: ['e'], e: 'Oltayı at' }], tus(k) { if (k === 'e') { A.ac('oyun', { ad: 'balik', tur: 'balik', baslik: 'Oltaya balık geldi', zorluk: 2 }); return true; } return false; },
    olay(ek, ey, v) { if (ek === 'balik' && ey === 'bitti') A.bildirim(v.puan > .3 ? 'Levrek yakaladın, ' + (1 + v.puan * 3).toFixed(1).replace('.', ',') + ' kg.' : 'Balık kaçtı.', v.puan > .3 ? 'iyi' : 'kotu'); } };
  sahneler.odun = { g: 'Legal', a: 'Odunculuk', arka: 'hal', odak: [.1, .9],
    kur() { A.gosterge({ ...temel(), sohbet: [], yer: { ad: 'Angel Pine', levha: false } }); A.ac('oyun', { ad: 'odun', tur: 'odun', baslik: 'Ağacı kes', zorluk: 2 }); },
    ipucu: [{ k: ['e'], e: 'Ağacı kes' }], tus(k) { if (k === 'e') { A.ac('oyun', { ad: 'odun', tur: 'odun', baslik: 'Ağacı kes', zorluk: 2 }); return true; } return false; } };
  sahneler.meslek = { g: 'Legal', a: 'Meslek seviyesi', arka: 'taksi', odak: [0, .66], kur() { A.gosterge({ ...temel(), sohbet: [] }); A.ac('meslek', O.meslek()); }, olay(ek, ey, v) { if (ek === 'meslek' && ey === 'buyuk' && v.is === 'durak') git('durak'); } };
  sahneler.durak = { g: 'Legal', a: 'Taksi durağı', arka: 'taksi', odak: [0, .66], kur() { A.gosterge({ ...temel(), sohbet: [] }); A.ac('durak', O.durak()); } };
  sahneler.hal = { g: 'Legal', a: 'Hal', arka: 'hal', odak: [.06, .94], zemin: '#8b8a5c',
    kur() { A.gosterge({ ...temel(), sohbet: [], yer: { ad: 'Blueberry', levha: false } }); A.ac('hal', O.hal()); },
    ipucu: [{ k: ['y'], e: 'Fiyat defteri' }, { k: ['Tab'], e: 'Envanter' }],
    tus(k) { if (k === 'y') { A.ac('defter', O.hal()); return true; } return false; },
    olay(ek, ey, v) { if (ek === 'hal' && ey === 'al') nakit(-v.tutar, v.mal + ', ' + v.adet + ' birim'); if (ek === 'hal' && ey === 'sat') nakit(v.tutar, v.mal + ', ' + v.adet + ' birim'); if (ek === 'hal' && ey === 'yaz') A.sohbet('* ' + BEN + ' fiyatları not alır.', 'me'); } };

  sahneler.lokanta = { g: 'Legal', a: 'Burgerci işletme', arka: 'lokanta', odak: [.07, .93],
    kur() { A.gosterge({ ...temel(), sohbet: [] }); A.ac('lokanta', O.lokanta()); },
    olay(ek, ey, v) { if (ek === 'lokanta' && ey === 'kasa') nakit(v.tutar, 'Burgerci kasası'); } };

  sahneler.emlak = { g: 'Legal', a: 'Emlakçı', arka: 'daire', odak: [.12, .88],
    kur() { A.gosterge({ ...temel(), sohbet: [] }); A.ac('emlak', O.emlak()); },
    olay(ek, ey, v) {
      if (ek === 'emlak' && ey === 'satinal') { A.fis([['Banka, ' + v.yer, -v.tutar]]); }
      if (ek === 'emlak' && ey === 'gez') { A.ortam.radar(true); A.sohbet('Emlak, Cemal Bey: Kapıda bekliyorum.', 'tel'); A.gosterge({ gorev: { baslik: 'Ev gezme', satirlar: [{ m: v.yer, d: '0,8 km' }] } }); }
    } };

  /* İnşa hayaleti: oyunda parçayı oyunun kendisi çizer, burada sahnenin kamerasıyla aynı izdüşüm kullanılır */
  const kam = { p: [.9, 2.2, 4.3], h: [-.4, .85, -2.6], f: 1 / Math.tan(26 * Math.PI / 180) };
  const cik = (a, b) => a.map((x, i) => x - b[i]), boy = a => Math.hypot(...a), bir = a => a.map(x => x / boy(a)), carp = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]], nok = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
  const ileri = bir(cik(kam.h, kam.p)), sag = bir(carp(ileri, [0, 1, 0])), ust = carp(sag, ileri);
  const izd = (x, z) => p => { const d = cik([p[0] + x, p[1], p[2] + z], kam.p), w = Math.max(.05, nok(d, ileri)); return [800 + nok(d, sag) / w * kam.f * 450, 450 - nok(d, ust) / w * kam.f * 450]; };
  const RENK = { koltuk: ['#58714a', '#6d8a5b'], masa: ['#8a5a36', '#a9744a'], dolap: ['#c9b48a', '#dcc9a0'], raf: ['#7a4f30', '#96653f'], kapi: ['#6b4a34', '#815a40'], duvar: ['#d9cbb0', '#e4d8c0'] };
  const kondu = [];
  const parca = (c, x, z, aci, stil) => A.kutuCiz(A.CISIM[c], aci, izd(x, z), m => [kam.p[0] - m[0] - x, kam.p[1] - m[1], kam.p[2] - m[2] - z], stil);
  A.insaCiz = (yer, I) => {
    const m = I.v.parcalar[I.i], ii = izd(I.x, I.z), c = Math.cos(I.aci), s = Math.sin(I.aci), w = m.en / 2, d = m.derin / 2;
    const kose = [[-w, -d], [w, -d], [w, d], [-w, d]].map(([a, b]) => ii([a * c + b * s, .01, -a * s + b * c])).map(q => q.map(n => n.toFixed(1)).join(' ')).join('L');
    const y0 = ii([-w * c + (d + .25) * s, .01, w * s + (d + .25) * c]), y1 = ii([w * c + (d + .25) * s, .01, -w * s + (d + .25) * c]);
    let iz = ''; const gx = Math.round(I.x * 2) / 2, gz = Math.round(I.z * 2) / 2, q = izd(0, 0);
    for (let i = -4; i <= 4; i++) { const f = 1 - Math.abs(i) / 5; const a = q([gx + i * .5, .01, gz - 2]), b = q([gx + i * .5, .01, gz + 2]), g = q([gx - 2, .01, gz + i * .5]), h = q([gx + 2, .01, gz + i * .5]); iz += '<path d="M' + a + 'L' + b + 'M' + g + 'L' + h + '" stroke="#fff" stroke-opacity="' + (f * .55).toFixed(2) + '" stroke-width="1.500"/>'; }
    const eski = kondu.concat({ c: m.cisim, x: I.x, z: I.z, aci: I.aci, h: 1 }).sort((a, b) => Math.hypot(b.x - kam.p[0], b.z - kam.p[2]) - Math.hypot(a.x - kam.p[0], a.z - kam.p[2]));
    yer.innerHTML = '<svg viewBox="0 0 1600 900">' + iz + '<path d="M' + kose + 'Z" fill="none" stroke="#ffb834" stroke-width="4"/>' +
      eski.map(k => parca(k.c, k.x, k.z, k.aci, k.h ? f => 'fill="#ffb834" fill-opacity="' + (f.ust ? .5 : f.yan > .5 ? .28 : .38) + '" stroke="#fff" stroke-width="2.500" stroke-linejoin="round"' : f => 'fill="' + RENK[k.c][f.ust ? 1 : 0] + '" stroke="#2a1c12" stroke-opacity=".35" stroke-width="1"' + (f.yan > .5 ? ' style="filter:brightness(.72)"' : ''))).join('') +
      '<path d="M' + y0 + 'L' + y1 + '" stroke="#fff" stroke-width="3"/><circle cx="' + y0[0] + '" cy="' + y0[1] + '" r="5" fill="#fff"/><circle cx="' + y1[0] + '" cy="' + y1[1] + '" r="5" fill="#fff"/><text x="' + (y0[0] + y1[0]) / 2 + '" y="' + ((y0[1] + y1[1]) / 2 + 34) + '" text-anchor="middle" fill="#fff" stroke="#0b0d0f" stroke-width="5" paint-order="stroke" font-family="Barlow" font-weight="700" font-size="25">' + String(m.en).replace('.', ',') + ' m</text></svg>';
  };
  sahneler.insa = { g: 'Legal', a: 'Evini döşe', arka: 'ic', odak: [.02, .98],
    kur() { kondu.length = 0; A.gosterge({ ...temel(), sohbet: [], yer: { ad: 'Ganton, 4 numara', levha: false } }); A.ac('insa', O.insa()); },
    ipucu: [{ k: ['b'], e: 'İnşaya devam et' }], tus(k) { if (k === 'b') { A.ac('insa', O.insa()); return true; } return false; },
    olay(ek, ey, v) { if (ek === 'insa' && ey === 'koy') { kondu.push({ c: v.cisim, x: v.x, z: v.z, aci: v.aci }); A.insa.x = v.x > 1.5 ? .5 : v.x + 1.6; A.insa.z = Math.max(-3, v.z - 1); if (A.ortam.oyunda) A.gonder('insa', 'tasi', { x: A.insa.x, z: A.insa.z }); nakit(-v.tutar, v.ad); } } };

  /* ---- Devlet ---- */
  sahneler.sinav = { g: 'Devlet', a: 'Polis sınavı', arka: 'daire', odak: [.09, .91],
    kur() { A.gosterge({ ...temel(), sohbet: [] }); A.ac('sinav', O.sinav()); },
    ipucu: [{ k: ['Enter'], e: 'Sınava yeniden gir' }], tus(k) { if (k === 'Enter') { A.ac('sinav', O.sinav()); return true; } return false; },
    olay(ek, ey, v) { if (ek === 'sinav' && ey === 'teslim') { const c = v.cevap.split(','); A.guncelle('sinav', { not: c.filter((x, i) => x && 'abcd'.indexOf(x) === O.sinavCevap[i]).length * 5, dogru: O.sinavCevap }); } } };
  sahneler.gbt = { g: 'Devlet', a: 'Polis terminali', arka: 'polis', odak: [.13, .87],
    kur() { A.gosterge({ ...temel(), nakit: 3120, zirh: 100, can: 100, sohbet: [], yer: null }); A.ac('gbt', O.gbt()); },
    ipucu: [{ k: ['F4'], e: 'Terminal' }, { k: ['z'], e: 'Tepe lambası' }], tus(k) { if (k === 'F4') { A.ac('gbt', O.gbt()); return true; } return k === 'z'; },
    olay(ek, ey, v) {
      if (ek === 'gbt' && ey === 'ceza') A.sohbet('* Sevgi Karaca ceza makbuzunu ' + v.kime + ' adlı sürücüye uzatır.', 'me');
      if (ek === 'gbt' && ey === 'ustlen') { A.ortam.radar(true); A.gosterge({ gorev: { baslik: '112 ihbarı', satirlar: [{ m: v.ne }, { m: v.yer, d: v.uzak }] } }); A.sohbet('[Telsiz] Ekip 34: İhbarı aldım, gidiyorum.', 'tel'); }
    } };
  sahneler.kontrol = { g: 'Devlet', a: 'Kimlik kontrolü', arka: 'polis', odak: [.13, .87],
    kur() { A.gosterge({ ...temel(), nakit: 3120, zirh: 100, can: 100, sohbet: [], yer: null }); A.ac('kontrol', O.kontrol()); },
    ipucu: [{ k: ['e'], e: 'Yeniden bak' }], tus(k) { if (k === 'e') { A.ac('kontrol', O.kontrol()); return true; } return false; } };
  sahneler.hasta = { g: 'Devlet', a: 'Yaralıya müdahale', arka: 'kaza', odak: [.12, .88],
    kur() { A.gosterge({ ...temel(), can: 100, nakit: 5240, sohbet: [] }); A.ac('hasta', O.hasta()); },
    olay(ek, ey, v) { if (ek === 'hasta' && ey === 'tasi') { A.ortam.radar(true); A.sohbet('* Selin Arda sedyeyi ambulansa kaldırır.', 'me'); A.gosterge({ gorev: { baslik: 'Hasta araçta', sure: 240, satirlar: [{ m: v.kim }, { m: 'All Saints Hastanesi', d: '2,3 km' }] } }); } } };

  /* ---- Yeraltı ---- */
  const arka = ad => A.ortam.arka(ad);
  const EV = [{ e: 'Televizyonu sök', is: 'tv', g: .36, m: 'Televizyon, 14 kg', d: 'ağır, araca' }, { e: 'Çekmeceleri ara', is: 'cekmece', g: .12, m: 'Kolye, 2 saat' }, { e: 'Kasayı zorla', is: 'kasa', g: .46, m: 'Nakit', d: '1.900 $' }, { e: 'Sessizce bekle', is: 'bekle', g: -.22 }];
  sahneler.soygun = { g: 'Yeraltı', a: 'Ev soygunu', arka: 'gece', odak: [.22, .78], zemin: '#3a4034',
    kur() {
      const S = durum(); S.g = 0; S.al = []; S.ihbar = false; S.ice = false;
      A.gosterge({ ...temel(), nakit: 340, sohbet: [], yer: { ad: 'Ganton', sehir: 'Los Santos', levha: false }, gurultu: { v: 0 } }); A.ac('oyun', O.kilit());
    },
    tus(k) { const S = durum(); if (!S.ice) { if (k === 'e') { A.ac('oyun', O.kilit()); return true; } return false; } if (k === 'e' && !S.ihbar) { ev(); return true; } if (k === 'x') { evdenCik(); return true; } return false; },
    ipucu: [{ k: ['e'], e: 'Kilidi zorla' }],
    olay(ek, ey, v) {
      const S = durum();
      if (ek === 'kilit' && ey === 'hata') gur(.14);
      if (ek === 'kilit' && ey === 'bitti' && !v.puan) { gur(.1); A.sohbet('* ' + BEN + ' maymuncuğu kırar.', 'me'); }
      if (ek === 'kilit' && ey === 'bitti' && v.puan) { S.ice = true; arka('ic'); S.ipucu = [{ k: ['e'], e: 'Etrafına bak' }, { k: ['x'], e: 'Evden çık' }]; sonra(60, () => { liste(); ev(); her(500, () => { if (!S.ihbar && S.g > 0) { S.g = Math.max(0, S.g - .006); A.gosterge({ gurultu: { v: S.g } }); } }); }); }
      if (ek === 'hedef' && S.ice && ey !== 'vazgec') { const x = EV.find(q => q.is === ey); if (x.m) { S.al.push(x.is); A.sohbet('* ' + BEN + ' ' + { tv: 'televizyonun kablolarını söker.', cekmece: 'çekmeceleri tek tek açar.', kasa: 'kasanın menteşesine yüklenir.' }[x.is], 'me'); } gur(x.g); liste(); if (!S.ihbar) ev(); return true; }
    } };
  function gur(g) { const S = durum(); S.g = A.sinir(S.g + g, 0, 1); if (S.g >= 1 && !S.ihbar) { S.ihbar = true; A.gosterge({ aranma: 2, hedef: null }); A.sohbet('Uzaktan siren sesi geliyor. ((Ganton))', 'do'); S.ipucu = [{ k: ['x'], e: 'Kaç' }]; A.gosterge({ ipucu: S.ipucu }); } A.gosterge({ gurultu: { v: S.g, ihbar: S.ihbar } }); }
  function liste() { const S = durum(); A.gosterge({ gorev: { baslik: 'Ganton, 2 numara', sure: S.ihbar ? 130 : null, satirlar: S.al.length ? S.al.map(a => { const x = EV.find(q => q.is === a); return { m: x.m, d: x.d || 'cepte' }; }) : [{ m: 'Henüz bir şey almadın' }] } }); }
  function ev() { const S = durum(); A.gosterge({ hedef: { x: 57, y: 41, kim: 'ev', ad: 'Salon', alt: 'Ev sahibi 40 dakikadır yok', secenek: EV.filter(x => !S.al.includes(x.is)) } }); }
  function evdenCik() { const S = durum(), b = S.al.includes('kasa') ? 1900 : 0; arka('gece'); S.ice = false; A.gosterge({ hedef: null, gurultu: null }); if (b) { A.gosterge({ nakit: A.durum.nakit + b }); A.fis([['Kasadan', b]]); } S.ipucu = SOKAK; A.gosterge({ ipucu: SOKAK }); if (S.al.length) A.gosterge({ gorev: { baslik: 'Malı elden çıkar', satirlar: [{ m: 'Rehinci, Willowfield', d: '1,2 km' }, { m: 'Çalıntı işareti', d: '24 saat' }] } }); }

  sahneler.sahteci = { g: 'Yeraltı', a: 'Sahte kimlik', arka: 'yeralti', odak: [.1, .9], kur() { A.gosterge({ ...temel(), sohbet: [], yer: null }); A.ac('sahteci', O.sahteci()); }, olay(ek, ey, v) { if (ek === 'sahteci' && ey === 'ode') nakit(-v.tutar, 'Sahte kimlik'); } };
  sahneler.hapis = { g: 'Yeraltı', a: 'Cezaevi', arka: 'yeralti', odak: [.1, .9], kur() { A.gosterge({ ...temel(), nakit: 0, sohbet: [], yer: null }); A.ac('hapis', O.hapis()); },
    olay(ek, ey, v) { if (ek === 'hapis' && ey === 'ac') { durum().kalan = v.kalan; A.ac(v.ekran, O[v.ekran]()); } if ((ek === 'ifade' || ek === 'kacis') && ey === 'don') A.ac('hapis', { ...O.hapis(), kalan: durum().kalan, dus: v.dk || 0 }); } };
  sahneler.harita = { g: 'Yeraltı', a: 'Bölge haritası', arka: 'yeralti', odak: [.09, .91], zemin: '#3b3d38',
    kur() { A.gosterge({ ...temel(), nakit: 6150, sohbet: [], yer: { ad: 'Yeraltı', levha: false } }); A.ac('harita', O.harita()); }, ipucu: [{ k: ['j'], e: 'Bölge haritası' }],
    tus(k) { if (k === 'j') { A.ac('harita', O.harita()); return true; } return false; },
    olay(ek, ey, v) { if (ek === 'harita' && ey === 'ilan') { A.fis([['Çete kasası', -5000]]); A.sohbet('Rıhtım: ' + v.bolge + ', saat ' + v.saat + '. Hazır olun.', 'tel'); } } };

  sahneler.savas = { g: 'Yeraltı', a: 'Bölge savaşı', arka: 'yeralti', odak: [.2, .8], zemin: '#3b3d38', ipucu: [{ k: ['j'], e: 'Bölge haritası' }, { k: ['F5'], e: 'Telsiz' }],
    kur() {
      const S = durum(), s = O.savas(); let t = 0;
      A.gosterge({ ...temel(), can: 64, zirh: 35, nakit: 6150, saat: '22:16', konusan: 'Ferit Solmaz', sohbet: [{ m: 'Ferit Solmaz: Köprünün altındalar, iki kişi.' }], yer: { ad: 'Yeraltı, Ganton', levha: false }, savas: s, ipucu: S.ipucu });
      const olum = [[3, 'onlar', 4, 'Doksanlar’dan biri düştü.'], [7, 'biz', 2, 'Tayfun Bozok düştü.'], [12, 'onlar', 1, 'Doksanlar’dan biri düştü.'], [18, 'onlar', 5, 'Doksanlar’dan biri düştü.'], [24, 'biz', 5, 'Cenk Yalman düştü.'], [31, 'onlar', 0, 'Doksanlar’dan biri düştü.']];
      her(250, () => { t += .25; if (s.tutulan < s.gereken) s.tutulan = Math.min(s.gereken, s.tutulan + 2.6); const o = olum.find(x => x[0] === t); if (o) { s[o[1]].kisi[o[2]] = 0; A.sohbet(o[3], 'tel'); } if (s.tutulan >= s.gereken) s.durum = 'mahalle bizim'; A.gosterge({ savas: s }); });
    }, tus(k) { if (k === 'j') { A.ac('harita', O.harita()); return true; } return false; } };

  sahneler.aklama = { g: 'Yeraltı', a: 'Para aklama', arka: 'yeralti', odak: [.09, .91], zemin: '#3b3d38',
    kur() { A.gosterge({ ...temel(), nakit: 6150, saat: '23:40', sohbet: [], yer: { ad: 'Yeraltı', levha: false } }); A.ac('aklama', O.aklama()); }, ipucu: [{ k: ['e'], e: 'Yeniden bak' }],
    tus(k) { if (k === 'e') { A.ac('aklama', O.aklama()); return true; } return false; },
    olay(ek, ey, v) {
      if (ek !== 'aklama' || !v.yol) return;
      if (ey === 'ver' || ey === 'paravan') { A.gosterge({ nakit: A.durum.nakit + v.kalan }); A.fis([['Kirli para', v.tutar], ['Kesilen', v.kalan - v.tutar]]); }
      if (ey === 'mal') A.gosterge({ gorev: { baslik: 'Faturasız mal', satirlar: [{ m: 'Antika', d: A.para(v.tutar) }, { m: 'Las Venturas hali', d: '21 dk' }, { m: 'Yol kontrolüne dikkat' }] } });
      if (ey === 'gece') A.gosterge({ gorev: { baslik: 'Aklama gecesi', sure: 2700, satirlar: [{ m: 'Terzi, Jefferson' }, { m: 'Oto yıkama, Willowfield' }, { m: 'Kumarhane, arka kapı' }] } });
    } };

  sahneler.cete = { g: 'Yeraltı', a: 'Çete kurma', arka: 'yeralti', odak: [.1, .9], zemin: '#3b3d38',
    kur() { A.gosterge({ ...temel(), nakit: 41300, sohbet: [], yer: { ad: 'Yeraltı', levha: false } }); A.ac('cete', O.cete()); }, ipucu: [{ k: ['j'], e: 'Bölge haritası' }],
    tus(k) { if (k === 'j') { A.ac('harita', O.harita()); return true; } return false; },
    olay(ek, ey, v) { if (ek === 'cete' && ey === 'kur') { nakit(-v.tutar, v.ad + ' kasası'); } } };
})();

/* Oyundaki sahne listesi */
(function () {
  'use strict';
  const A = Arayuz, Z = { i: 0, l: [] };
  A.ekran('secme', {
    ac(v) { Z.l = Object.entries(Sahneler).map(([ad, s]) => ({ ad, g: s.g, a: s.a })); const d = A.senaryo.durum(); Z.i = Math.max(0, Z.l.findIndex(x => x.ad === (v.ad || d && d.ad))); },
    ciz() {
      const c = [...new Set(Z.l.map(x => x.g))];
      return '<div class="pn" style="width:128rem">' + A.parca.bas('Yer listesi', 'Seçtiğin yere götürür') + '<div class="scm">' + c.map(g => '<div class="lst"><div class="grup">' + A.e(g) + '</div>' + Z.l.map((x, i) => x.g === g ? A.parca.satir({ ad: x.a }, i === Z.i, 'git:' + i) : '').join('') + '</div>').join('') + '</div></div>';
    },
    tuslar: () => [{ k: ['ArrowLeft', 'ArrowUp', 'ArrowDown', 'ArrowRight'], e: 'Seç' }, { k: ['Enter'], e: 'Oraya git' }, { k: ['Backspace'], e: 'Kapat' }],
    tus(k) {
      const n = Z.l.length, x = Z.l[Z.i], gr = [...new Set(Z.l.map(q => q.g))];
      if (k === 'ArrowUp' || k === 'ArrowDown') { Z.i = A.dongu(Z.i + (k === 'ArrowUp' ? -1 : 1), n); return true; }
      if (k === 'ArrowLeft' || k === 'ArrowRight') { const g = gr[A.dongu(gr.indexOf(x.g) + (k === 'ArrowLeft' ? -1 : 1), gr.length)], s = Z.l.filter(q => q.g === x.g).indexOf(x), l = Z.l.filter(q => q.g === g); Z.i = Z.l.indexOf(l[Math.min(s, l.length - 1)]); return true; }
      if (k === 'Enter') { A.senaryo.git(x.ad); return true; }
      return false;
    },
    tikla(is, a) { A.senaryo.git(Z.l[+a].ad); }
  });
  A.gostergeEk('sahneadi', s => s ? '<p class="sahneadi kontur">' + A.e(s) + '<span>F3 yer listesi, Page Down sonraki yer</span></p>' : '');
  A.senaryo.yan = d => { const l = Object.keys(Sahneler), s = A.senaryo.durum(); A.senaryo.git(l[A.dongu((s ? l.indexOf(s.ad) : -1) + d, l.length)]); };
})();
