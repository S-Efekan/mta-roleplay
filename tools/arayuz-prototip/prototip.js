/* Prototip sayfası: arka planı koyar, sahne seçtirir. Senaryoların kendisi arayuz/ui/js/senaryo.js içinde. */
(function () {
  'use strict';
  const A = Arayuz, sahneler = Sahneler, $ = s => document.querySelector(s);
  A.kur($('#arayuz')); A.klavye();

  /* Radar taslağı: gerçek haritayı oyunda MTA çizer */
  function radar(yon, renk) {
    const d = document.createElement('div'); d.style.cssText = 'width:100%;height:100%';
    d.innerHTML = '<svg viewBox="0 0 408 240" width="100%" height="100%"><rect width="408" height="240" fill="' + (renk || '#7f8a63') + '"/><g stroke="#4b4d4c" stroke-width="30" fill="none"><path d="M190-10V250M-10 176H420M330-10V176"/></g><g stroke="#d9a62e" stroke-width="1.500" stroke-dasharray="9 9"><path d="M190-10V160M190 192V250M-10 176H174M206 176H420M330 0V160"/></g><g fill="#a9a08c">' +
      [20, 62, 104, 146].map(y => '<rect x="128" y="' + (y - 14) + '" width="34" height="26"/>').join('') + [30, 78].map(y => '<rect x="252" y="' + (y - 14) + '" width="40" height="28"/>').join('') + '<rect x="222" y="100" width="46" height="46" fill="#a04a3a"/>' + [30, 80, 130, 250, 300, 360].map(x => '<rect x="' + x + '" y="206" width="32" height="26"/>').join('') + '</g>' +
      (yon ? '<path d="M190 132V176H330V-10" stroke="#2f7be0" stroke-width="7" fill="none" stroke-linejoin="round"/>' : '') + '<circle cx="245" cy="123" r="11" fill="#fff" stroke="#14171a" stroke-width="2.500"/><path d="M239.500 116v4.500q0 2.500 2.500 2.500V131M244.500 116v4.500q0 2.500-2.500 2.500M250 131v-15q-3 3-2.500 9H250" stroke="#14171a" stroke-width="1.700" fill="none"/><path d="M190 118l10 24-10-6-10 6z" fill="#fff" stroke="#14171a" stroke-width="2.500" stroke-linejoin="round"/><text x="384" y="34" fill="#fff" font-family="Overpass" font-weight="800" font-size="20" text-anchor="middle" stroke="#14171a" stroke-width="4" paint-order="stroke">K</text></svg>';
    return d;
  }

  /* Sahne seçici */
  const ray = $('#ray');
  function rayCiz() {
    const g = {}; Object.entries(sahneler).forEach(([k, s]) => (g[s.g] = g[s.g] || []).push([k, s]));
    ray.innerHTML = Object.entries(g).map(([ad, l]) => '<div><h2>' + ad + '</h2>' + l.map(([k, s]) => '<button data-s="' + k + '">' + s.a + '</button>').join('') + '</div>').join('') + '<p>Kişiler ve rakamlar örnektir.</p>';
  }
  ray.addEventListener('click', ev => { const b = ev.target.closest('button'); if (b) { git(b.dataset.s); b.blur(); } });
  let S = null; const git = A.senaryo.git;
  A.ortam = {
    sahne(ad, s) { $('#arka').src = 'sahne/' + s.arka + '.jpg'; A.radar(radar(false, s.zemin)); },
    arka(ad) { $('#arka').src = 'sahne/' + ad + '.jpg'; },
    radar(yon, zemin) { A.radar(radar(yon, zemin)); },
    kuruldu(ad, s) {
      S = s; boyut();
      ray.querySelectorAll('button').forEach(b => { const o = b.dataset.s === ad; b.setAttribute('aria-current', o); if (o) ray.scrollTo({ left: b.offsetLeft - ray.clientWidth / 2 + b.offsetWidth / 2, behavior: 'auto' }); });
      if (location.hash.slice(1) !== ad) history.replaceState(null, '', '#' + ad);
    }
  };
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
  const basla = () => { rayCiz(); const h = location.hash.slice(1); git(sahneler[h] ? h : 'sokak'); };
  addEventListener('hashchange', () => { const h = location.hash.slice(1); if (sahneler[h] && (!S || S.ad !== h)) git(h); });
  document.addEventListener('DOMContentLoaded', basla);
})();
