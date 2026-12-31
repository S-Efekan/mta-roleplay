/* Prototip sahnesi: oyunun yerine geçer. Arka planı koyar, örnek veriyi verir, arayüzün sorduğuna cevap yazar. */
(function () {
  'use strict';
  const A = Arayuz, O = Ornek, $ = s => document.querySelector(s);
  A.kur($('#arayuz')); A.klavye();

  /* Radar taslağı: gerçek haritayı oyunda MTA çizer */
  function radar(yon, renk) {
    const d = document.createElement('div'); d.style.cssText = 'width:100%;height:100%';
    d.innerHTML = '<svg viewBox="0 0 408 240" width="100%" height="100%"><rect width="408" height="240" fill="' + (renk || '#7f8a63') + '"/><g stroke="#4b4d4c" stroke-width="30" fill="none"><path d="M190-10V250M-10 176H420M330-10V176"/></g><g stroke="#d9a62e" stroke-width="1.500" stroke-dasharray="9 9"><path d="M190-10V160M190 192V250M-10 176H174M206 176H420M330 0V160"/></g><g fill="#a9a08c">' +
      [20, 62, 104, 146].map(y => '<rect x="128" y="' + (y - 14) + '" width="34" height="26"/>').join('') + [30, 78].map(y => '<rect x="252" y="' + (y - 14) + '" width="40" height="28"/>').join('') + '<rect x="222" y="100" width="46" height="46" fill="#a04a3a"/>' + [30, 80, 130, 250, 300, 360].map(x => '<rect x="' + x + '" y="206" width="32" height="26"/>').join('') + '</g>' +
      (yon ? '<path d="M190 132V176H330V-10" stroke="#2f7be0" stroke-width="7" fill="none" stroke-linejoin="round"/>' : '') + '<circle cx="245" cy="123" r="11" fill="#fff" stroke="#14171a" stroke-width="2.500"/><path d="M239.500 116v4.500q0 2.500 2.500 2.500V131M244.500 116v4.500q0 2.500-2.500 2.500M250 131v-15q-3 3-2.500 9H250" stroke="#14171a" stroke-width="1.700" fill="none"/><path d="M190 118l10 24-10-6-10 6z" fill="#fff" stroke="#14171a" stroke-width="2.500" stroke-linejoin="round"/><text x="384" y="34" fill="#fff" font-family="Overpass" font-weight="800" font-size="20" text-anchor="middle" stroke="#14171a" stroke-width="4" paint-order="stroke">K</text></svg>';
    return d;
  }

  const SOHBET = [{ m: 'Nermin Duru: Usta, akşama kuru fasulye yetişir mi?' }, { m: '* Kemal Aksoy kasadaki deftere göz atar.', t: 'me' }, { m: 'Kemal Aksoy: Yetişir de un bitiyor. Hale çıkmam lazım.' }, { m: 'Sokakta köfte kokusu var. ((Nermin Duru))', t: 'do' }];
  const SAAT = { sokak: '18:24', yol: '18:31', taksi: '22:10', polis: '19:36', gece: '02:14', hal: '07:40', lokanta: '12:50', yeralti: '21:10', daire: '10:15', kaza: '18:52', ic: '16:05' };
  const temel = () => ({ can: 86, zirh: 0, nakit: 12480, saat: SAAT[S.arka], gun: S.arka === 'gece' ? 'Cuma' : 'Perşembe', aranma: 0, konusan: null, sohbet: SOHBET, gorev: null, arac: null, taksi: null, hedef: null, ipucu: null, yer: { ad: 'Idlewood', sehir: 'Los Santos', levha: false } });
  const NERMIN = { x: 71.5, y: 47, kim: 'nermin', ad: 'Nermin Duru', alt: 'Garson, Aksoy Lokantası', secenek: [{ e: 'Kimliğini göster', is: 'kimlik' }, { e: 'Para ver', is: 'para' }, { e: 'Eşya ver', is: 'esya' }, { e: 'Numaranı ver', is: 'numara' }, { e: 'Üstünü ara', is: 'ara', kapali: 'polis yetkisi' }] };
  let S = null, sayac = [];
  const her = (ms, f) => sayac.push(setInterval(f, ms)), sonra = (ms, f) => sayac.push(setTimeout(f, ms));

  const sahneler = window.Sahneler = {
    nufus: { g: 'Herkes', a: 'Kimlik çıkar', arka: 'daire', odak: [.1, .9], kur() { A.gosterge({ ...temel(), nakit: 0, sohbet: [], yer: null }); A.ac('nufus', { ...O.ben }); } },
    sokak: { g: 'Herkes', a: 'Sokakta', arka: 'sokak', odak: [.5, 1], kur() {
      A.gosterge({ ...temel(), yer: { ad: 'Idlewood', sehir: 'Los Santos', nufus: 34, rakim: 13 }, gorev: { baslik: 'Pazar listesi', satirlar: [{ m: 'Un, 40 birim', d: '18 $ altı' }, { m: 'Sebze, 30 birim', tamam: true }, { m: 'Et, 20 birim', d: '' }] }, hedef: NERMIN, ipucu: SOKAK }); } },
    telefon: { g: 'Herkes', a: 'Telefon', arka: 'sokak', odak: [.7, 1], kur() { A.gosterge({ ...temel() }); A.ac('telefon', O.telefon()); } },
    cuzdan: { g: 'Herkes', a: 'Cüzdan', arka: 'sokak', odak: [.58, 1], kur() { A.gosterge(temel()); A.ac('cuzdan', O.cuzdan()); } },
    envanter: { g: 'Herkes', a: 'Envanter ve bagaj', arka: 'sokak', odak: [.08, .92], kur() { A.gosterge(temel()); A.ac('envanter', O.envanter()); } },
    atm: { g: 'Herkes', a: 'Bankamatik', arka: 'sokak', odak: [.24, .76], kur() { A.gosterge(temel()); A.ac('atm', O.atm()); } },
    arac: { g: 'Herkes', a: 'Araçta', arka: 'yol', odak: [0, .62], kur() {
      const a = { hiz: 72, yakit: 61, km: 82417.3, vites: 4, kemer: true, far: true, elfreni: false, ariza: false, sinyal: '' };
      A.gosterge({ ...temel(), can: 86, zirh: 40, arac: a, sohbet: [], yer: { ad: 'Glen Park', sehir: 'Los Santos', nufus: 18, rakim: 25 }, ipucu: [{ k: ['m'], e: 'Kemer' }, { k: ['l'], e: 'Far' }, { k: ['g'], e: 'El freni' }] });
      let t = 0; her(120, () => { t += .12; a.hiz = 74 + Math.sin(t * .7) * 13 + Math.sin(t * 2.1) * 2; a.vites = a.hiz > 70 ? 4 : 3; a.km += a.hiz / 30000; A.gosterge({ arac: a }); }); S.arac = a; } },
    yarali: { g: 'Herkes', a: 'Yaralı', arka: 'kaza', odak: [.22, .78], kur() { A.gosterge({ ...temel(), can: 6, sohbet: [{ m: '* Kemal Aksoy yerde, sol bacağından kan geliyor.', t: 'me' }] }); A.ac('yarali', O.yarali()); } },
    yardim: { g: 'Herkes', a: 'Tuşlar ve ayarlar', arka: 'sokak', odak: [.08, .92], kur() { A.gosterge(temel()); A.ac('yardim', O.tuslar()); } }
  };
  const SOKAK = [{ k: ['e'], e: 'Etkileşim' }, { k: ['u'], e: 'Telefon' }, { k: ['i'], e: 'Envanter' }, { k: ['F2'], e: 'Cüzdan' }];
  A.prototip = { temel, O, her, sonra, sahneler, radar, git, SOKAK, durum: () => S };

  /* Ekran açık değilken çalışan genel tuşlar */
  A.genelTus = k => {
    if (S.tus && S.tus(k)) return true;
    if (S.arac) { const a = S.arac; if (k === 'm') a.kemer = !a.kemer; else if (k === 'l') a.far = !a.far; else if (k === 'g') a.elfreni = !a.elfreni; else if (k === ',') a.sinyal = a.sinyal === 'sol' ? '' : 'sol'; else if (k === '.') a.sinyal = a.sinyal === 'sag' ? '' : 'sag'; else if (k !== 'u' && k !== 'F1') return false; if (!/u|F1/.test(k)) return true; }
    if (k === 'e' && S.ad === 'sokak') { A.gosterge({ hedef: A.durum.hedef ? null : NERMIN }); return true; }
    const ek = { u: ['telefon', O.telefon], i: ['envanter', O.envanter], F2: ['cuzdan', () => ({ ...O.cuzdan(), nakit: A.durum.nakit })], F1: ['yardim', O.tuslar] }[k];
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
    if (is === 'cuzdan.goster') A.sohbet('* ' + BEN + ' ' + { kimlik: 'kimliğini', ehliyet: 'ehliyetini', ruhsat: 'ruhsatını', banka: 'banka kartını' }[v.kart] + ' uzatır.', 'me');
    if (is === 'atm.cek') { A.gosterge({ nakit: A.durum.nakit + v.tutar }); } if (is === 'atm.yatir') A.gosterge({ nakit: A.durum.nakit - v.tutar });
    if (is === 'envanter.kullan') A.sohbet('* ' + BEN + ' ' + { Hamburger: 'hamburgerinden ısırır.', Su: 'şişeyi başına diker.', 'Sargı bezi': 'yarasını sarar.' }[v.ad], 'me');
    if (is === 'telefon.yol') A.radar(radar(true));
    if (is === 'nufus.basla') git('sokak');
    if (is === 'yarali.pes') { git('sokak'); para(-500, 'Hastane masrafı'); }
    if (is === 'yarali.bagir') A.sohbet(BEN + ' (bağırır): Yardım edin!');
    if (eylem === 'kapandi' && !v.sessiz) A.gosterge({ ipucu: S.ipucu || SOKAK });
  };

  /* Sahne seçici */
  const ray = $('#ray');
  function rayCiz() {
    const g = {}; Object.entries(sahneler).forEach(([k, s]) => (g[s.g] = g[s.g] || []).push([k, s]));
    ray.innerHTML = Object.entries(g).map(([ad, l]) => '<div><h2>' + ad + '</h2>' + l.map(([k, s]) => '<button data-s="' + k + '">' + s.a + '</button>').join('') + '</div>').join('') + '<p>Kişiler ve rakamlar örnektir.</p>';
  }
  ray.addEventListener('click', ev => { const b = ev.target.closest('button'); if (b) { git(b.dataset.s); b.blur(); } });
  function git(ad) {
    const s = sahneler[ad]; if (!s) return;
    sayac.forEach(x => { clearInterval(x); clearTimeout(x); }); sayac = [];
    A.kapat(true); A.gosterge({ gurultu: null, savas: null }); S = { ad, ...s };
    $('#arka').src = 'sahne/' + s.arka + '.jpg'; A.radar(radar(false, s.zemin)); $('#gosterge').querySelector('.g-fisler').innerHTML = '';
    S.kur(); boyut();
    ray.querySelectorAll('button').forEach(b => { const o = b.dataset.s === ad; b.setAttribute('aria-current', o); if (o) ray.scrollTo({ left: b.offsetLeft - ray.clientWidth / 2 + b.offsetWidth / 2, behavior: 'auto' }); });
    if (location.hash.slice(1) !== ad) history.replaceState(null, '', '#' + ad);
  }
  /* 16:9 oyun penceresi. Dar ekranda etkin nesneye yaklaşır, sığmayan kısım yana kaydırılır. */
  function boyut() {
    const P = $('#pencere'), W = P.clientWidth, H = P.clientHeight, o = $('#oyun'); let g = Math.min(W, H * 16 / 9), sol = (W - g) / 2, kay = 0;
    if (g < 900 && S) { const [a, b] = S.odak || [0, 1], y = Math.min(H * 16 / 9, W / (b - a) * (W < 600 && b - a > .5 ? 2.1 : 1)); if (y > g) { g = y; sol = Math.max(0, (W - g) / 2); kay = (b - a) * g > W + 2 ? a * g - 8 : g * (a + b) / 2 - W / 2; } }
    const h = g * 9 / 16; o.style.cssText = 'width:' + g + 'px;height:' + h + 'px;left:' + sol + 'px;top:' + Math.max(0, (H - h) / 2) + 'px'; A.olcek(g, h); P.scrollLeft = kay;
  }
  /* Dar ekranda tuş şeridi parmakla basılacak boyda sayfanın altında tekrarlanır */
  const dokun = $('#dokun'), serit = $('#serit');
  new MutationObserver(() => { dokun.innerHTML = serit.innerHTML; }).observe(serit, { childList: true });
  dokun.addEventListener('pointerdown', ev => {
    const b = ev.target.closest('[data-tus]'); if (!b) return; ev.preventDefault(); const k = b.dataset.tus; A.tus(k, true);
    const birak = () => { A.tus(k, false); removeEventListener('pointerup', birak); removeEventListener('pointercancel', birak); }; addEventListener('pointerup', birak); addEventListener('pointercancel', birak);
  });
  dokun.addEventListener('contextmenu', ev => ev.preventDefault());
  addEventListener('resize', boyut);
  const ro = new ResizeObserver(boyut); ro.observe($('#pencere'));
  A.prototip.basla = () => { rayCiz(); const h = location.hash.slice(1); git(sahneler[h] ? h : 'sokak'); };
  addEventListener('hashchange', () => { const h = location.hash.slice(1); if (sahneler[h] && (!S || S.ad !== h)) git(h); });
  document.addEventListener('DOMContentLoaded', A.prototip.basla);
})();
