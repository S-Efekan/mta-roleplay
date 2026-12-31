/* Sürekli görünen katman: harita çerçevesi, can, para, semt, araç, görev, sohbet, etkileşim */
(function () {
  'use strict';
  const A = Arayuz, e = A.e;
  const D = A.durum = { can: 100, zirh: 0, nefes: 100, nakit: 0, kara: 0, saat: '', gun: '', yer: null, aranma: 0, silah: null, sohbet: [], gorev: null, arac: null, taksi: null, hedef: null, ipucu: null, konusan: null };
  let k, yerZaman;
  const q = s => k.querySelector(s);

  const CUBUK = [['can', '#f0523f'], ['zirh', '#a9bccb'], ['nefes', '#4a97ff']], onceki = {}, sayiZaman = {};
  A.gostergeKur = function (el) {
    k = el;
    k.innerHTML = '<div class="g-radar"></div><div class="g-govde">' + CUBUK.map(c => '<div class="g-cubuk" data-ad="' + c[0] + '" style="--v:1;--r:' + c[1] + '"><span class="no kontur"></span><div class="yv"><div class="iz"></div><div class="do"></div></div>' + A.ikon(c[0] === 'nefes' ? 'su' : c[0]) + '</div>').join('') + '</div><div class="g-yer kontur"></div>' +
      '<div class="g-sohbet kontur"></div><div class="g-aracyuva"></div>' +
      '<div class="g-sag kontur"><div class="g-nakit"></div><div class="g-kara"></div><div class="g-saat"></div><div class="g-silahyuva"></div><div class="g-ara"></div><div class="g-fisler"></div><div class="g-is"></div></div>' +
      '<div class="g-ozel"></div><div class="g-hedefyuva"></div>';
    k.addEventListener('click', ev => { const b = ev.target.closest('[data-sec]'); if (b) sec(+b.dataset.sec); });
    CUBUK.forEach(c => cubuk(c[0]));
  };

  function cubuk(ad) {
    const b = q('.g-cubuk[data-ad=' + ad + ']'), v = Math.round(A.sinir(+D[ad] || 0, 0, 100)), o = onceki[ad];
    b.classList.toggle('yok', ad === 'zirh' && v <= 0 || ad === 'nefes' && v >= 100);
    if (o === v) return;
    b.classList.toggle('artti', o != null && v > o); b.style.setProperty('--v', v / 100); b.querySelector('.no').textContent = v;
    if (ad === 'can') { b.classList.toggle('az', v > 0 && v < 25); q('.g-radar').classList.toggle('az', v > 0 && v < 25); if (o != null && o - v >= 3) { const r = q('.g-radar'); r.style.setProperty('--hasar', A.sinir((o - v) / 22, .35, .9)); setTimeout(() => r.style.setProperty('--hasar', 0), 140); } }
    if (o != null) { b.classList.add('deg'); clearTimeout(sayiZaman[ad]); sayiZaman[ad] = setTimeout(() => b.classList.remove('deg'), 3500); }
    onceki[ad] = v;
  }

  const ciz = {
    can: () => cubuk('can'), zirh: () => cubuk('zirh'), nefes: () => cubuk('nefes'),
    nakit() { q('.g-nakit').textContent = A.para(D.nakit); },
    kara() { q('.g-kara').textContent = D.kara > 0 ? 'Kirli ' + A.para(D.kara) : ''; },
    saat, gun: saat,
    silah() { const s = D.silah; q('.g-silahyuva').innerHTML = !s ? '' : '<div class="g-silah"><span>' + e(s.ad) + '</span>' + (s.sarjor != null ? '<span><b>' + s.sarjor + '</b> / ' + (s.toplam || 0) + '</span>' : '') + (s.resim ? '<img src="' + e(s.resim) + '" alt="">' : '') + '</div>'; },
    aranma() { q('.g-ara').innerHTML = D.aranma > 0 ? '<div class="g-aranma">' + Array.from({ length: Math.max(5, D.enCokAranma || 0) }, (_, i) => A.ikon('yildiz', i < D.aranma ? 'yan' : '')).join('') + '</div>' : ''; },
    sohbet() {
      q('.g-sohbet').innerHTML = D.sohbet.slice(-7).map(s => '<p class="s-' + e(s.t || 'ic') + '">' + e(s.m) + '</p>').join('') +
        (D.konusan ? '<div class="g-konusan">' + A.ikon('mikrofon') + e(D.konusan) + '</div>' : '');
    },
    konusan() { ciz.sohbet(); },
    yer() {
      const y = D.yer, b = q('.g-yer'); clearTimeout(yerZaman);
      b.textContent = y ? y.ad : ''; b.classList.toggle('yeni', !!y && y.levha !== false && A.ayarlar.levha !== false);
      if (y) yerZaman = setTimeout(() => b.classList.remove('yeni'), y.sureMs || 5000);
    },
    gorev() {
      const g = D.gorev;
      q('.g-is').innerHTML = !g ? '' : '<div class="g-gorev"><h3>' + e(g.baslik) + (g.sure != null ? '<em class="' + (g.sure < 30 ? 'az' : '') + '">' + A.sure(g.sure) + '</em>' : '') + '</h3><ul>' +
        (g.satirlar || []).map(s => '<li class="' + (s.tamam ? 'tamam' : '') + '"><span>' + e(s.m) + '</span><span>' + e(s.d || '') + '</span></li>').join('') + '</ul></div>';
    },
    arac, taksi: arac, hedef, ipucu
  };
  function saat() { q('.g-saat').textContent = [D.gun, D.saat].filter(Boolean).join(' '); }

  function arac() {
    const a = D.arac, y = q('.g-aracyuva');
    document.documentElement.classList.toggle('aracta', !!a);
    if (!a) { y.innerHTML = ''; return; }
    if (!y.firstChild) y.innerHTML = '<div class="g-arac kontur"><div class="g-tyuva"></div><div class="hiz"><span></span><small>km/s</small></div><div class="yak">' + A.ikon('yakit') + '<i></i></div><div class="alt"><div class="lamba"></div><span class="km"></span></div></div>';
    const L = (ad, on, c) => A.ikon(ad, on ? 'yan' : '').replace('<svg ', '<svg style="--c:' + c + '" ');
    y.querySelector('.hiz span').textContent = Math.round(a.hiz);
    y.querySelector('.lamba').innerHTML = L('sol', a.sinyal === 'sol' || a.sinyal === 'warn', '#6cc56f') + L('sag', a.sinyal === 'sag' || a.sinyal === 'warn', '#6cc56f') + L('far', a.far, '#4a97ff') + L('kemer', !a.kemer, '#f0523f') + L('elfreni', a.elfreni, '#f0523f') + L('motor', a.ariza, '#ffb834');
    const yk = y.querySelector('.yak'); yk.classList.toggle('az', a.yakit < 15); yk.lastChild.style.setProperty('--y', A.sinir(a.yakit / 100, 0, 1));
    y.querySelector('.km').textContent = A.sayi(a.km || 0) + ' km';
    const t = D.taksi;
    y.querySelector('.g-tyuva').innerHTML = !t ? '' : '<div class="g-taksi ' + (t.dolu ? 'dolu' : '') + '"><span>Taksimetre<small>' + (t.dolu ? 'Dolu' : 'Boş') + (t.not ? ', ' + e(t.not) : '') + '</small></span><b>' + A.para(t.dolu ? t.tutar : 0) + '</b></div>';
  }

  function hedef() {
    const h = D.hedef, y = q('.g-hedefyuva');
    if (!h) { y.innerHTML = ''; ipucu(); return; }
    y.innerHTML = '<div class="g-hedef" style="left:' + h.x + '%;top:' + h.y + '%"><div class="kim kontur">' + e(h.ad) + (h.alt ? '<small>' + e(h.alt) + '</small>' : '') + '</div>' +
      h.secenek.map((s, i) => '<button class="yon' + (s.kapali ? ' kapali' : '') + '" data-sec="' + i + '"><b>' + (i + 1) + '</b>' + e(s.e) + (s.kapali ? '<small>' + e(s.kapali) + '</small>' : '') + '</button>').join('') + '</div>';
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
  /* Para değişince paranın altında sebebi yazar: [["Kasadan", 1900]] */
  A.fis = function (satirlar) {
    const y = q('.g-fisler');
    satirlar.forEach(s => { const d = document.createElement('div'); d.className = 'fis ' + (s[1] < 0 ? 'eksi' : 'arti'); d.innerHTML = '<b>' + e(A.para(s[1], true)) + '</b> ' + e(s[0]); y.append(d); setTimeout(() => d.remove(), 5500); });
    while (y.children.length > 4) y.firstChild.remove();
  };
  A.hedefYer = (x, y) => { const h = q('.g-hedef'); if (D.hedef) { D.hedef.x = x; D.hedef.y = y; } if (h) { h.style.left = x + '%'; h.style.top = y + '%'; } };
  A.radar = el => { const r = q('.g-radar'); r.innerHTML = ''; if (el) r.append(el); };
  A.gostergeGizle = g => k.classList.toggle('gizli', !!g);
})();
