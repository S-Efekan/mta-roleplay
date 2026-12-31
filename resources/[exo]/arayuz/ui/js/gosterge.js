/* Sürekli görünen katman: can, para, yer, araç, iş, sohbet, etkileşim */
(function () {
  'use strict';
  const A = Arayuz, e = A.e;
  const D = A.durum = { can: 100, zirh: 0, nefes: 100, nakit: 0, saat: '', gun: '', yer: null, aranma: 0, sohbet: [], gorev: null, arac: null, taksi: null, hedef: null, ipucu: null, konusan: null };
  let k, yerZaman;
  const q = s => k.querySelector(s);

  A.gostergeKur = function (el) {
    k = el;
    k.innerHTML = '<div class="g-radar"></div><div class="g-govde"></div><div class="g-yer kontur"></div><div class="g-yuva"></div>' +
      '<div class="g-sohbet kontur ince"></div><div class="g-aracyuva"></div>' +
      '<div class="g-sag"><div class="g-nakit kontur"></div><div class="g-saat kontur"></div><div class="g-ara"></div><div class="g-fisler"></div><div class="g-is"></div></div>' +
      '<div class="g-ozel"></div><div class="g-hedefyuva"></div>';
    k.addEventListener('click', ev => { const b = ev.target.closest('[data-sec]'); if (b) sec(+b.dataset.sec); });
  };

  const ciz = {
    can: govde, zirh: govde, nefes: govde,
    nakit() { q('.g-nakit').textContent = A.para(D.nakit); },
    saat, gun: saat,
    aranma() { q('.g-ara').innerHTML = D.aranma > 0 ? '<div class="g-aranma"><b>Aranıyor ' + '•'.repeat(D.aranma) + '</b></div>' : ''; },
    sohbet() {
      q('.g-sohbet').innerHTML = D.sohbet.slice(-7).map(s => '<p class="s-' + e(s.t || 'ic') + '">' + e(s.m) + '</p>').join('') +
        (D.konusan ? '<div class="g-konusan">' + A.ikon('mikrofon') + e(D.konusan) + '</div>' : '');
    },
    konusan() { ciz.sohbet(); },
    yer() {
      const y = D.yer; clearTimeout(yerZaman);
      if (!y) { q('.g-yuva').innerHTML = ''; q('.g-yer').textContent = ''; return; }
      const kisa = e(y.ad) + (y.sehir ? ', ' + e(y.sehir) : '');
      if (y.levha === false) { q('.g-yuva').innerHTML = ''; q('.g-yer').innerHTML = kisa; return; }
      q('.g-yer').innerHTML = '';
      q('.g-yuva').innerHTML = '<div class="g-levha' + (y.otoyol ? ' yesil' : '') + '"><strong>' + e(y.ad) + '</strong><span>Nüfus: ' + A.sayi(y.nufus || 0) + '</span><span>Rakım: ' + A.sayi(y.rakim || 0) + '</span></div>';
      yerZaman = setTimeout(() => { q('.g-yuva').innerHTML = ''; q('.g-yer').innerHTML = kisa; }, y.sureMs || 7000);
    },
    gorev() {
      const g = D.gorev;
      q('.g-is').innerHTML = !g ? '' : '<div class="g-gorev"><h3><span>' + e(g.baslik) + '</span>' + (g.sure != null ? '<em class="' + (g.sure < 30 ? 'az' : '') + '">' + A.sure(g.sure) + '</em>' : '') + '</h3><ul>' +
        g.satirlar.map(s => '<li class="' + (s.tamam ? 'tamam' : '') + '"><span>' + e(s.m) + '</span><span>' + e(s.d || '') + '</span></li>').join('') + '</ul></div>';
    },
    arac, taksi: arac, hedef, ipucu
  };
  function saat() { q('.g-saat').textContent = [D.gun, D.saat].filter(Boolean).join(' '); }
  function govde() {
    const c = (ad, v, r) => '<div class="g-cubuk' + (v < 25 && ad === 'can' ? ' az' : '') + '" data-v="' + Math.round(v) + '" style="--v:' + A.sinir(v / 100, 0, 1) + ';--r:' + r + '">' + A.ikon(ad) + '<b></b></div>';
    q('.g-govde').innerHTML = c('can', D.can, '#e23a2b') + (D.zirh > 0 ? c('zirh', D.zirh, '#cfd6da') : '');
  }

  const OLCEK = (() => {
    let s = '';
    for (let i = 0; i <= 40; i++) { const x = 14 + i * 9.3, b = i % 4 === 0; s += '<path d="M' + x + ' 0v' + (b ? 20 : i % 2 ? 9 : 13) + '" stroke="#f2f0e6" stroke-width="' + (b ? 2.2 : 1.2) + '"/>'; if (b && i < 40 && i) s += '<text x="' + x + '" y="41" text-anchor="middle" fill="#f2f0e6" font-family="Overpass" font-weight="700" font-size="17">' + i * 5 + '</text>'; }
    return '<svg viewBox="0 0 400 76" preserveAspectRatio="none">' + s + '<text x="14" y="41" text-anchor="middle" fill="#f2f0e6" font-family="Overpass" font-weight="700" font-size="17">0</text><path d="M14 66h372" stroke="#77756a" stroke-width="1.5"/></svg>';
  })();
  function arac() {
    const a = D.arac, y = q('.g-aracyuva');
    document.documentElement.classList.toggle('aracta', !!a);
    if (!a) { y.innerHTML = ''; return; }
    if (!y.firstChild) y.innerHTML = '<div class="g-arac"><div class="hiz"></div><div class="kad">' + OLCEK + '<div class="igne"></div></div><div class="alt1"></div><div class="alt2"><div class="lamba"></div><div class="yak"></div><div class="km"></div></div></div><div class="g-tyuva"></div>';
    const L = (ad, on, c) => '<span class="' + (on ? 'yan' : '') + '" style="--c:' + c + '">' + A.ikon(ad, on ? 'yan' : '') + '</span>';
    y.querySelector('.hiz').textContent = Math.round(a.hiz);
    y.querySelector('.igne').style.setProperty('--h', A.sinir(a.hiz / 200, 0, 1));
    y.querySelector('.alt1').innerHTML = '<span>km/s</span><span>vites <b>' + e(a.vites) + '</b></span>';
    y.querySelector('.lamba').innerHTML = L('sol', a.sinyal === 'sol', '#4fd06a') + L('sag', a.sinyal === 'sag', '#4fd06a') + L('far', a.far, '#5aa7ff') + L('kemer', !a.kemer, '#ff4a2a') + L('elfreni', a.elfreni, '#ff4a2a') + L('motor', a.ariza, '#f4b30f');
    y.querySelector('.yak').innerHTML = '<span>' + A.ikon('yakit') + '</span><i style="--y:' + A.sinir(a.yakit / 100, 0, 1) + '"></i>';
    y.querySelector('.yak .ik').style.cssText = 'width:2.2rem;height:2.2rem;color:' + (a.yakit < 15 ? '#f4b30f' : '#c9c6b8');
    const km = String(Math.floor((a.km || 0) * 10)).padStart(6, '0'); y.querySelector('.km').innerHTML = [...km].map(c => '<span>' + c + '</span>').join('');
    const t = D.taksi;
    y.querySelector('.g-tyuva').innerHTML = !t ? '' : '<div class="g-taksi ' + (t.dolu ? 'dolu' : '') + '"><div class="dama"></div><div class="cam"><span>' + (t.dolu ? t.tutar.toFixed(2) : '0.00') + '</span></div><div class="alt"><span class="durum">' + (t.dolu ? 'Dolu' : 'Boş') + '</span><span class="tarife">' + e(t.not || '') + '</span></div></div>';
  }

  function hedef() {
    const h = D.hedef, y = q('.g-hedefyuva');
    if (!h) { y.innerHTML = ''; ipucu(); return; }
    const uc = '<svg viewBox="0 0 32 52" preserveAspectRatio="none"><path d="M32 0C28 0 27 .6 25 3L3 23c-2 2-2 4 0 6l22 20c2 2.400 3 3 7 3z" fill="var(--levha)"/><path d="M32 4.750C29 4.750 28.500 5.500 27.500 6.500L7 25q-1 1 0 2l20.500 18.500c1 1 1.500 1.750 4.500 1.750" fill="none" stroke="#fff" stroke-width="2.500"/></svg>';
    y.innerHTML = '<div class="g-hedef" style="left:' + h.x + '%;top:' + h.y + '%"><div class="kim kontur">' + e(h.ad) + (h.alt ? '<small>' + e(h.alt) + '</small>' : '') + '</div>' +
      h.secenek.map((s, i) => '<button class="yon' + (s.kapali ? ' kapali' : '') + '" data-sec="' + i + '" style="animation-delay:' + i * 25 + 'ms">' + uc + '<span><b>' + (i + 1) + '</b>' + e(s.e) + (s.kapali ? '<small>' + e(s.kapali) + '</small>' : '') + '</span></button>').join('') + '</div>';
    ipucu();
  }
  function sec(i) {
    const h = D.hedef; if (!h) return false; const s = h.secenek[i]; if (!s) return false;
    if (s.kapali) return true;
    A.gonder('hedef', s.is, { kim: h.kim, ad: h.ad });
    return true;
  }
  function ipucu() { if (!A.acik) A.gostergeSerit(); }
  A.gostergeSerit = function () {
    const i = D.hedef ? [{ k: ['Backspace'], e: 'Vazgeç' }] : D.ipucu || [];
    A.seritCiz(i, D.hedef ? D.hedef.secenek.map((_, n) => String(n + 1)) : []);
  };
  A.gostergeTus = function (tus) {
    if (D.hedef) {
      if (/^[1-9]$/.test(tus)) return sec(+tus - 1);
      if (tus === 'Backspace' || tus === 'Escape') { A.gosterge({ hedef: null }); A.gonder('hedef', 'vazgec'); return true; }
    }
    return A.genelTus ? A.genelTus(tus) : false;
  };

  A.gosterge = function (yeni) {
    const is = new Set();
    for (const a in yeni) { D[a] = yeni[a]; if (ciz[a]) is.add(ciz[a]); }
    is.forEach(f => f());
  };
  /* Başka dosyaların göstergeye eklediği katmanlar (gürültü, savaş): ad -> html */
  A.gostergeEk = function (ad, f) { D[ad] = null; ciz[ad] = () => { let y = q('[data-ek="' + ad + '"]'); if (!y) { y = document.createElement('div'); y.dataset.ek = ad; q('.g-ozel').append(y); } y.innerHTML = f(D[ad]); }; };
  A.sohbet = function (m, t) { D.sohbet = D.sohbet.concat({ m, t }).slice(-7); ciz.sohbet(); };
  /* Para her değiştiğinde kısa bir fiş basılır: ne için, ne kadar */
  A.fis = function (satirlar, toplam) {
    const d = document.createElement('div'); d.className = 'fis';
    d.innerHTML = satirlar.map(s => '<div><span>' + e(s[0]) + '</span><span class="para">' + e(A.para(s[1], true)) + '</span></div>').join('') +
      (satirlar.length > 1 || toplam != null ? '<div class="top"><span>Toplam</span><span class="para">' + e(A.para(toplam != null ? toplam : satirlar.reduce((a, s) => a + s[1], 0), true)) + '</span></div>' : '');
    const y = q('.g-fisler'); y.prepend(d); while (y.children.length > 2) y.lastChild.remove();
    setTimeout(() => d.remove(), 6500);
  };
  /* Etkileşim levhası, oyunda konuşulan kişinin başını izler */
  A.hedefYer = (x, y) => { const h = q('.g-hedef'); if (D.hedef) { D.hedef.x = x; D.hedef.y = y; } if (h) { h.style.left = x + '%'; h.style.top = y + '%'; } };
  A.radar = el => { const r = q('.g-radar'); r.innerHTML = ''; if (el) r.append(el); };
  A.gostergeGizle = g => k.classList.toggle('gizli', !!g);
})();
