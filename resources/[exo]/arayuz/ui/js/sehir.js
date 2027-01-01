/* M: bütün eyalet. Haritanın kendisini istemci/sehirharita.lua çizer; burada yalnız yer listesi ve tuşlar var.
   ac('sehir', { ben: {x, y, yon}, gruplar: [{ad, satirlar: [{id, ad, resim, renk, gizli, yerler: [[x, y, semt], …]}]}], alanlar: [[x, y, en, boy, '#renk', yanip]], hedef: {x, y}, mesafe, secim: 'Gidilecek yeri seç' })
   olaylar: yol {x, y, ad}, yolsil {x, y}, goster {id, gizli}, sec {x, y} (yalnız secim varken) */
(function () {
  'use strict';
  const A = Arayuz, e = A.e;
  const K = { v: null, i: 0 }, harita = v => A.gonder('arayuz', 'sehir', v);
  const satirlar = () => K.v.gruplar.flatMap(g => g.satirlar), secili = () => satirlar()[K.i];
  const uzaklik = q => Math.hypot(q[0] - K.v.ben.x, q[1] - K.v.ben.y), metre = m => m < 950 ? Math.round(m / 10) * 10 + ' m' : (m / 1000).toFixed(1).replace('.', ',') + ' km';
  const ust = () => K.v.hedef && K.v.mesafe ? 'Hedefe ' + metre(K.v.mesafe) : 'Gitmek istediğin yere tıkla';
  const enYakin = s => s.yerler.reduce((a, b) => !a || uzaklik(b) < uzaklik(a) ? b : a, null);
  const secBildir = git => { const s = secili(), q = s && git && enYakin(s); harita(q ? { sec: s.id, x: q[0], y: q[1] } : { sec: s ? s.id : false }); };
  /* Listenin dışındaki boş alan haritadır: fareyi sayfa yakalar, yerini oyun bilir */
  const alan = ev => ev.target.closest && ev.target.closest('.shr-h');
  addEventListener('mousedown', ev => { if (A.acik === 'sehir' && alan(ev)) { if (ev.button === 0) harita({ bas: true }); else if (ev.button === 2) harita({ sag: true }); } });
  addEventListener('contextmenu', ev => { if (A.acik === 'sehir') ev.preventDefault(); });
  addEventListener('wheel', ev => { if (A.acik === 'sehir' && alan(ev)) { ev.preventDefault(); harita({ kat: ev.deltaY < 0 ? 1.22 : 1 / 1.22 }); } }, { passive: false });
  const tus = () => /^[a-z0-9]$/.test(K.v.tus) ? K.v.tus : 'm';
  const git = (x, y, ad) => A.gonder('sehir', 'yol', { x, y, ad: ad || '' });

  const GOZ = g => '<svg class="im" viewBox="0 0 24 24"><path d="M2 12c4-7 16-7 20 0-4 7-16 7-20 0z"/>' + (g ? '<path d="M4 20L20 4"/>' : '<circle cx="12" cy="12" r="2.500"/>') + '</svg>';
  A.ekran('sehir', {
    yer: 'tam',
    ac(v, ayni) { K.v = v; v.gruplar = v.gruplar || []; if (!ayni) K.i = -1; },
    guncelle(v) { const liste = v.gruplar, h = !!K.v.hedef; Object.assign(K.v, v); if (liste) K.i = Math.min(K.i, satirlar().length - 1); const p = document.querySelector('.shr-l .bs p'); if (p) p.textContent = ust(); return !!liste || h !== !!K.v.hedef; },
    ciz() {
      const v = K.v; let n = -1;
      return '<div class="shr"><div class="shr-h"></div>' + (v.secim ? '<div class="shr-u kontur">' + e(v.secim) + '</div>' : '<div class="shr-l"><div class="bs"><div><h2>Harita</h2><p>' + ust() + '</p></div></div><div class="lst" data-kay="l">' +
        (v.gruplar.map(g => '<div class="grup">' + e(g.ad) + '</div>' + g.satirlar.map(x => { const m = ++n, y = enYakin(x), s = m === K.i; return '<div class="st shr-s' + (s ? ' sec' : '') + (x.gizli ? ' kpl' : '') + ' tekk" data-e="git:' + m + '"' + (s ? ' data-gor' : '') + '><i style="background:url(' + e(x.resim) + ') center/contain no-repeat,' + e(x.renk || '#fff') + ';-webkit-mask:url(' + e(x.resim) + ') center/contain no-repeat"></i><span class="ad">' + e(x.ad) + (x.yerler.length > 1 ? '<small>' + x.yerler.length + '</small>' : '') + '</span><span class="sg">' + metre(uzaklik(y)) + '</span><button data-e="goz:' + m + '" aria-label="' + (x.gizli ? 'Göster' : 'Gizle') + '">' + GOZ(x.gizli) + '</button></div>'; }).join('')).join('') || '<div class="bos">Haritada işaretli yer yok.</div>') + '</div></div>') + '</div>';
    },
    tuslar() {
      const v = K.v, s = secili(), zoom = { k: ['+', '-'], e: 'Yakınlaştır' };
      if (v.secim) return [zoom, { k: [' '], e: 'Bulunduğun yer' }, { k: [tus()], e: 'Vazgeç' }];
      return [{ k: ['ArrowUp', 'ArrowDown'], e: 'Yer' }, { k: ['Enter'], e: 'En yakınına yol tarifi', kapali: !s }, { k: ['h'], e: s && s.gizli ? 'Haritada göster' : 'Haritadan gizle', kapali: !s }, { k: ['x'], e: 'Tarifi sil', kapali: !v.hedef }, zoom, { k: [' '], e: 'Bulunduğun yer' }, { k: [tus()], e: 'Kapat' }];
    },
    tus(k) {
      const l = satirlar(), s = secili(), yon = { ArrowUp: -1, ArrowDown: 1 }[k];
      if (k === 'F11' || k === tus()) { A.kapat(); return true; }
      if (k === '+' || k === '-') { harita({ kat: k === '+' ? 1.35 : 1 / 1.35 }); return true; }
      if (k === ' ') { harita({ ben: true }); return true; }
      if (K.v.secim) return false;
      if (yon && l.length) { K.i = K.i < 0 ? 0 : A.dongu(K.i + yon, l.length); secBildir(true); return true; }
      if (k === 'x' && K.v.hedef) { A.gonder('sehir', 'yolsil', {}); return true; }
      if (k === 'Enter' && s) { const q = enYakin(s); git(q[0], q[1], s.ad); return true; }
      if (k === 'h' && s) { s.gizli = !s.gizli; harita({ gizle: s.id, gizli: s.gizli }); A.gonder('sehir', 'goster', { id: s.id, gizli: s.gizli }); return true; }
      return k === 'Enter' || k === 'h';
    },
    tikla(is, a) { const once = K.i; K.i = +a; if (is === 'goz') { secBildir(false); this.tus('h'); } else if (once === K.i) this.tus('Enter'); else secBildir(true); }
  });
})();
