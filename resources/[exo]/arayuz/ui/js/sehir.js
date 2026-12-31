/* F11: bütün eyalet. Harita küçük haritayla aynı çizimden gelir; yakınlaşınca 500 metrelik keskin döşemeler yüklenir.
   ac('sehir', { ben: {x, y, yon}, gruplar: [{ad, satirlar: [{id, ad, resim, renk, gizli, yerler: [[x, y, semt], …]}]}], alanlar: [[x, y, en, boy, '#renk', yanip]], rota: [[x, y], …], hedef: {x, y}, secim: 'Gidilecek yeri seç' })
   olaylar: yol {x, y, ad}, yolsil {x, y}, goster {id, gizli}, sec {x, y} (yalnız secim varken) */
(function () {
  'use strict';
  const A = Arayuz, e = A.e, P = A.parca;
  const BOLGE = [['Los Santos', 1750, -1500], ['San Fierro', -2260, 420], ['Las Venturas', 2010, 1700], ['Red County', 700, -250], ['Flint County', -700, -1300], ['Whetstone', -1900, -1950], ['Bone County', 0, 1500], ['Tierra Robada', -1750, 1750]];
  const SEMT = 'Mount Chiliad|-2505|-1593|109;Easter Bay Airport|-1357|-170|86;Back o Beyond|-744|-2248|81;Shady Creeks|-1579|-2174|78;Los Santos International|1770|-2469|74;San Fierro Bay|-2306|1838|65;Las Venturas Airport|1519|1533|64;The Panopticon|-633|12|63;Ocean Docks|2515|-2372|63;Foster Valley|-1992|-776|60;Mulholland|1540|-610|60;Verdant Bluffs|1267|-2113|58;Richman|426|-1033|57;Downtown|-1788|661|56;Missionary Hill|-2586|-620|56;Santa Maria Beach|360|-1928|53;Easter Basin|-1560|311|52;Ocean Flats|-2821|11|51;Redsands West|1527|2133|51;Prickle Pine|1640|2686|50;North Rock|2528|-518|49;Restricted Area|165|1889|49;Esplanade North|-1930|1432|48;Doherty|-1994|-40|48;Palisades|-2868|898|47;Blueberry Acres|-108|36|47;Verona Beach|922|-1854|47;Whitewood Estates|1027|2086|47;Bayside|-2547|2448|46;East Beach|2812|-1521|46;Market|1132|-1357|46;Rodeo|390|-1495|46;Fern Ridge|907|-10|45;Fort Carson|-126|1023|44;Willowfield|2292|-1990|44;El Castillo del Diablo|-194|2341|44;Las Colinas|2465|-1035|43;Los Santos Inlet|-138|-1974|43;Calton Heights|-2128|1051|42;Hunter Quarry|598|870|41;East Los Santos|2430|-1399|41;Julius Thruway North|2001|2537|41;The Farm|-1058|-1052|40;Palomino Creek|2368|40|40;Commerce|1512|-1782|40;Idlewood|2013|-1655|40;Flint Range|-390|-1462|39;Blueberry|210|-145|39;Julius Thruway East|2697|1874|38;Esplanade East|-1442|968|37;Angel Pine|-2144|-2398|37;Octane Springs|501|1442|37;Verdant Meadows|236|2507|37;Montgomery|1302|312|37;Downtown Los Santos|1575|-1254|37;Mulholland Intersection|1638|-959|37;Come-A-Lot|2355|1073|37;LVA Freight Depot|1545|1030|36;Creek|2835|2303|35;Blackfield|1080|1464|35;Roca Escalante|2420|2363|35;Garcia|-2293|20|34;Rockshore West|2258|705|34;King\'s|-2170|413|33;Fallen Tree|-622|-539|33;The Sherman Dam|-724|2042|33;Arco del Oeste|-746|2396|33;Queens|-2466|333|33;Juniper Hollow|-2404|1163|32;Juniper Hill|-2404|773|32;Glen Park|1922|-1213|32;Vinewood|806|-1188|32;The Camel\'s Toe|2364|1293|32;Old Venturas Strip|2424|2107|32;Redsands East|1942|2214|32;Avispa Country Club|-2550|-312|32;Paradiso|-2637|1030|31;Rockshore East|2720|810|31;Pilgrim|2561|1583|31;Starfish Casino|2461|1917|31;Garver Bridge|-1293|928|31;Leafy Hollow|-990|-1729|30;El Corona|1830|-2013|30;Marina|767|-1595|30;Ganton|2427|-1740|30;Temple|1173|-1024|30;The Strip|2080|1554|30;Gant Bridge|-2678|1832|29;El Quebrados|-1508|2638|28;Dillimore|720|-539|28;Jefferson|2157|-1313|28;The Visage|1944|1869|28;Caligula\'s Palace|2270|1659|28;\'The Big Ear\'|-274|1542|28;Financial|-1786|960|27;Blackfield Intersection|1283|942|27;Pilson Intersection|1238|2375|27;Spinybed|2310|2762|27;Kincaid Bridge|-1171|807|27;Santa Flora|-2637|626|26;The Emerald Isle|2124|2355|26;Sobell Rail Yards|2836|1742|26;Linden Station|2836|1366|26;Lil\' Probe Inn|32|1420|26;Flint Intersection|-85|-1436|26;Playa del Seville|2831|-1989|26;Greenglass College|1075|1071|25;Randolph Industrial Estate|1690|710|25;Flint Water|-210|-608|25;Hankypanky Point|2668|224|24;Royal Casino|2262|1463|24;K.A.C.C. Military Fuels|2624|2744|24;Harry Gold Parkway|1797|1602|24;Bayside Tunnel|-2120|2636|24;Yellow Bell Golf Course|1326|2793|24;Las Payasadas|-244|2698|23;Julius Thruway South|2091|843|23;Blackfield Chapel|1444|707|23;San Andreas Sound|2604|474|23;Fisher\'s Lagoon|2024|-110|23;Sherman Reservoir|-694|1794|23;Valle Ocultado|-826|2729|23;City Hall|-2730|368|22;Hashbury|-2502|-84|22;Las Barrancas|-822|1516|22;Hilltop Farm|1072|-334|22;Pirates in Men\'s Pants|1922|1586|22;Julius Thruway West|1223|1765|22;Battery Point|-2637|1379|21;Los Flores|2660|-1275|21;The Four Dragons Casino|1922|973|21;Linden Side|2836|1070|21;Robada Intersection|-990|1264|21;Bayside Marina|-2253|2375|20;The Pink Swan|1922|1183|20;The High Roller|1922|1376|20;Last Dime Motel|1910|710|20;Green Palms|257|1412|19;Easter Bay Chemicals|-1044|-682|19;Chinatown|-2176|661|18;Fallow Bridge|518|460|18;Conference Center|1188|-1781|18;Montgomery Intersection|1642|291|18;The Clown\'s Pocket|2300|1833|17;Easter Tunnel|-1578|-782|16;Regular Tom|-340|1802|15;Little Mexico|1767|-1733|15;The Mako Span|1724|484|14;Martin Bridge|-172|384|14;Pershing Square|1512|-1650|14;Hampton Barns|682|315|13;Las Brujas|-286|2170|12;Cranberry Station|-1964|140|12;Aldea Malvada|-1324|2556|11;Yellow Bell Station|1434|2644|10;Market Station|826|-1360|9;Beacon Hill|-359|-1026|9;Frederick Bridge|2766|445|7;Unity Station|1752|-1952|7;Shady Cabin|-1616|-2247|3'.split(';').map(s => { s = s.split('|'); return [s[0], +s[1], +s[2], s[3] * 10]; });
  const DENIZ = new Set('11_7'.split(' ')); /* dosyası olmayan döşemeler */
  const K = { v: null, i: 0, x: 0, y: 0, z: 0, uzak: 0, surukle: null, fare: null, ust: null };
  const tuval = document.createElement('canvas'), c = tuval.getContext('2d'); let W = 0, H = 0, r = 10, bekle = false;
  const yol = d => (A.haritaKlasoru || '../harita/') + d, resimler = {};
  function resim(u) { let g = resimler[u]; if (!g) { g = resimler[u] = new Image(); g.onload = ciz; g.onerror = () => { g.yok = 1; }; g.src = u; } g.son = performance.now(); return g.naturalWidth ? g : null; }
  /* Beyaz simgeyi oyundaki gibi renklendirir: siyah kenarı siyah kalır */
  const boyali = {};
  function boya(u, renk) {
    const a = u + renk; if (boyali[a]) return boyali[a];
    const g = resim(u); if (!g) return null;
    const t = document.createElement('canvas'), k = t.getContext('2d'); t.width = g.naturalWidth; t.height = g.naturalHeight;
    k.drawImage(g, 0, 0); k.globalCompositeOperation = 'multiply'; k.fillStyle = renk || '#fff'; k.fillRect(0, 0, t.width, t.height); k.globalCompositeOperation = 'destination-in'; k.drawImage(g, 0, 0);
    return boyali[a] = t;
  }
  const satirlar = () => K.v.gruplar.flatMap(g => g.satirlar), secili = () => satirlar()[K.i];
  const uzaklik = q => Math.hypot(q[0] - K.v.ben.x, q[1] - K.v.ben.y), metre = m => m < 950 ? Math.round(m / 10) * 10 + ' m' : (m / 1000).toFixed(1).replace('.', ',') + ' km';
  const ust = () => K.v.hedef && K.v.mesafe ? 'Hedefe ' + metre(K.v.mesafe) : 'Gitmek istediğin yere tıkla';
  const enYakin = s => s.yerler.reduce((a, b) => !a || uzaklik(b) < uzaklik(a) ? b : a, null);
  const sol = () => K.v.secim ? 0 : 48 * r; /* liste haritanın solunu kapatır */
  const ex = x => (W + sol()) / 2 + (x - K.x) * K.z, ey = y => H / 2 - (y - K.y) * K.z, dx = x => (x - (W + sol()) / 2) / K.z + K.x, dy = y => K.y - (y - H / 2) / K.z;
  const enAz = () => H / 6000;
  function sinirla() {
    K.z = A.sinir(K.z, enAz(), 1.9 * r / 10);
    const px = Math.max(0, 3000 - (W - sol()) / 2 / K.z), py = Math.max(0, 3000 - H / 2 / K.z);
    K.x = A.sinir(K.x, -px, px); K.y = A.sinir(K.y, -py, py);
  }
  function yaklas(kat, sx, sy) { const x = dx(sx), y = dy(sy); K.z *= kat; sinirla(); K.x += x - dx(sx); K.y += y - dy(sy); sinirla(); ciz(); }

  function yazi(m, x, y, boy, renk, kalin) { c.font = (kalin || 600) + ' ' + boy + 'px Barlow, sans-serif'; c.lineWidth = boy * .24; c.strokeStyle = 'rgba(12,16,19,.85)'; c.strokeText(m, x, y); c.fillStyle = renk; c.fillText(m, x, y); }
  function ciz() { if (!bekle) { bekle = true; requestAnimationFrame(cizim); } }
  function cizim() {
    bekle = false; if (A.acik !== 'sehir' || !K.v) return;
    const v = K.v, s = secili();
    c.setTransform(1, 0, 0, 1, 0, 0); c.fillStyle = '#182e3c'; c.fillRect(0, 0, W, H); c.imageSmoothingQuality = 'high';
    const g = resim(yol('genel.png')), b = 6000 * K.z; if (g) c.drawImage(g, ex(-3000), ey(3000), b, b);
    if (K.z > .42) {
      const KARE = 500, PAY = 6, n = (KARE + 2 * PAY) * K.z, l = [];
      for (let i = Math.max(0, Math.floor((3000 - dy(0)) / KARE)); i <= Math.min(11, Math.floor((3000 - dy(H)) / KARE)); i++) for (let j = Math.max(0, Math.floor((dx(0) + 3000) / KARE)); j <= Math.min(11, Math.floor((dx(W) + 3000) / KARE)); j++) if (!DENIZ.has(i + '_' + j)) l.push([i, j]);
      l.forEach(([i, j]) => { const u = yol(i + '_' + j + '.png'), t = resim(u); if (t) c.drawImage(t, ex(-3000 + j * KARE - PAY), ey(3000 - i * KARE + PAY), n, n); });
      const eski = Object.keys(resimler).filter(u => /\d+_\d+\.png$/.test(u)); if (eski.length > 48) eski.sort((p, q) => resimler[p].son - resimler[q].son).slice(0, eski.length - 48).forEach(u => delete resimler[u]);
    }
    c.textAlign = 'center'; c.textBaseline = 'middle'; c.lineJoin = c.lineCap = 'round';
    (v.alanlar || []).forEach(a => { c.globalAlpha = .45; c.fillStyle = a[5] ? '#f0523f' : a[4]; c.fillRect(ex(a[0]), ey(a[1]), a[2] * K.z, a[3] * K.z); c.globalAlpha = 1; c.strokeStyle = a[5] ? '#f0523f' : a[4]; c.lineWidth = .2 * r; c.strokeRect(ex(a[0]), ey(a[1]), a[2] * K.z, a[3] * K.z); });
    /* Yer adları: uzaktan yalnız ilçeler, yaklaştıkça semtler. Üst üste binen yazılmaz. */
    const dolu = [], sigar = (x, y, w, h) => { if (x + w < sol() || x - w > W || y + h < 0 || y - h > H) return false; if (dolu.some(d => Math.abs(d[0] - x) < d[2] + w && Math.abs(d[1] - y) < d[3] + h)) return false; dolu.push([x, y, w, h]); return true; };
    const uzaktan = K.z < .3 * r / 10; c.font = '600 20px Barlow';
    if (uzaktan) BOLGE.forEach(q => { if (sigar(ex(q[1]), ey(q[2]), q[0].length * .8 * r, 1.6 * r)) yazi(q[0], ex(q[1]), ey(q[2]), 2.6 * r, '#fff'); });
    else SEMT.forEach(q => { if (q[3] * K.z > q[0].length * .85 * r && sigar(ex(q[1]), ey(q[2]), q[0].length * .56 * r, 1.4 * r)) yazi(q[0], ex(q[1]), ey(q[2]), 2 * r, 'rgba(255,255,255,.82)'); });
    if (v.rota && v.rota.length > 1) [['#0b0d0f', 1.1], ['#3a8eff', .65]].forEach(k => { c.beginPath(); v.rota.forEach((p, i) => c[i ? 'lineTo' : 'moveTo'](ex(p[0]), ey(p[1]))); c.strokeStyle = k[0]; c.lineWidth = k[1] * r; c.stroke(); });
    const n = A.sinir(1.9 + K.z * 10 / r * 1.9, 2.3, 3.6) * r; let ust = null;
    const simge = (x, q, buyuk) => { const X = ex(q[0]), Y = ey(q[1]); if (X < sol() - n || X > W + n || Y < -n || Y > H + n) return; const t = boya(x.resim, x.renk), m = n * (buyuk ? 1.5 : 1); if (t) c.drawImage(t, X - m / 2, Y - m / 2, m, m); if (K.fare && !K.surukle) { const u = Math.hypot(K.fare[0] - X, K.fare[1] - Y); if (u < n * .6 && (!ust || u <= ust.u)) ust = { u, x, q, X, Y }; } };
    satirlar().forEach(x => { if (!x.gizli && x !== s) x.yerler.forEach(q => simge(x, q)); });
    if (s && !v.secim) s.yerler.forEach(q => simge(s, q, true));
    if (v.hedef) { const h = resim(yol('simge/hedef.png')); if (h) c.drawImage(h, ex(v.hedef.x) - 1.5 * r, ey(v.hedef.y) - 1.5 * r, 3 * r, 3 * r); }
    const o = resim(yol('simge/ben.png')); if (o) { c.save(); c.translate(ex(v.ben.x), ey(v.ben.y)); c.rotate(-(v.ben.yon || 0) * Math.PI / 180); c.drawImage(o, -1.9 * r, -1.9 * r, 3.8 * r, 3.8 * r); c.restore(); }
    K.ust = ust;
    if (ust) {
      const m = ust.x.ad, a = [ust.q[2], metre(uzaklik(ust.q))].filter(Boolean).join(', '); c.font = '600 ' + 2 * r + 'px Barlow'; let w = c.measureText(m).width; c.font = '500 ' + 1.7 * r + 'px Barlow'; w = Math.max(w, c.measureText(a).width) + 2.4 * r;
      const X = A.sinir(ust.X, sol() + w / 2 + r, W - w / 2 - r), Y = ust.Y - n * .7 - 5.8 * r < r ? ust.Y + n * .8 : ust.Y - n * .7 - 5.8 * r;
      c.fillStyle = '#16191c'; c.beginPath(); c.roundRect ? c.roundRect(X - w / 2, Y, w, 5.8 * r, .6 * r) : c.rect(X - w / 2, Y, w, 5.8 * r); c.fill();
      c.fillStyle = '#f3f3f0'; c.font = '600 ' + 2 * r + 'px Barlow'; c.fillText(m, X, Y + 1.9 * r); c.fillStyle = '#a4aab0'; c.font = '500 ' + 1.7 * r + 'px Barlow'; c.fillText(a, X, Y + 4.2 * r);
    }
    tuval.style.cursor = K.surukle && K.surukle.oynadi ? 'grabbing' : 'crosshair';
  }

  function boyut() { const k = tuval.parentNode; if (!k) return; r = parseFloat(getComputedStyle(document.documentElement).fontSize) || 10; if (W !== k.clientWidth || H !== k.clientHeight) { tuval.width = W = k.clientWidth; tuval.height = H = k.clientHeight; } }
  const yeri = ev => { const q = tuval.getBoundingClientRect(); return [(ev.clientX - q.left) * W / q.width, (ev.clientY - q.top) * H / q.height]; };
  tuval.addEventListener('contextmenu', ev => ev.preventDefault());
  tuval.addEventListener('mousedown', ev => {
    const p = yeri(ev);
    if (ev.button === 2) { if (!K.v.secim) A.gonder('sehir', 'yolsil', { x: dx(p[0]), y: dy(p[1]) }); return; }
    if (ev.button === 0) K.surukle = { p, x: K.x, y: K.y, oynadi: false };
  });
  addEventListener('mousemove', ev => {
    if (A.acik !== 'sehir') return;
    const s = K.surukle; K.fare = ev.target === tuval || s ? yeri(ev) : null;
    if (s) { const a = K.fare[0] - s.p[0], b = K.fare[1] - s.p[1]; if (!s.oynadi && Math.hypot(a, b) > .6 * r) s.oynadi = true; if (s.oynadi) { K.x = s.x - a / K.z; K.y = s.y + b / K.z; sinirla(); } }
    ciz();
  });
  addEventListener('mouseup', ev => {
    const s = K.surukle; if (!s || ev.button !== 0) return; K.surukle = null;
    if (A.acik !== 'sehir' || s.oynadi) return ciz();
    const u = K.ust, x = u ? u.q[0] : dx(s.p[0]), y = u ? u.q[1] : dy(s.p[1]);
    if (K.v.secim) A.gonder('sehir', 'sec', { x, y }); else git(x, y, u && u.x.ad);
  });
  tuval.addEventListener('wheel', ev => { ev.preventDefault(); const p = yeri(ev); yaklas(ev.deltaY < 0 ? 1.22 : 1 / 1.22, p[0], p[1]); }, { passive: false });
  const git = (x, y, ad) => A.gonder('sehir', 'yol', { x, y, ad: ad || '' });

  const GOZ = g => '<svg class="im" viewBox="0 0 24 24"><path d="M2 12c4-7 16-7 20 0-4 7-16 7-20 0z"/>' + (g ? '<path d="M4 20L20 4"/>' : '<circle cx="12" cy="12" r="2.500"/>') + '</svg>';
  A.ekran('sehir', {
    yer: 'tam',
    ac(v, ayni) { K.v = v; v.gruplar = v.gruplar || []; if (!ayni) { K.i = -1; K.x = v.ben.x; K.y = v.ben.y; K.z = 0; } K.surukle = K.fare = null; },
    guncelle(v) { const liste = v.gruplar, h = !!K.v.hedef; Object.assign(K.v, v); if (liste) K.i = Math.min(K.i, satirlar().length - 1); const p = document.querySelector('.shr-l .bs p'); if (p) p.textContent = ust(); ciz(); return !!liste || h !== !!K.v.hedef; },
    ciz() {
      const v = K.v; let n = -1;
      return '<div class="shr"><canvas></canvas>' + (v.secim ? '<div class="shr-u kontur">' + e(v.secim) + '</div>' : '<div class="shr-l"><div class="bs"><div><h2>Harita</h2><p>' + ust() + '</p></div></div><div class="lst" data-kay="l">' +
        (v.gruplar.map(g => '<div class="grup">' + e(g.ad) + '</div>' + g.satirlar.map(x => { const m = ++n, y = enYakin(x), s = m === K.i; return '<div class="st shr-s' + (s ? ' sec' : '') + (x.gizli ? ' kpl' : '') + ' tekk" data-e="git:' + m + '"' + (s ? ' data-gor' : '') + '><i style="background:url(' + e(x.resim) + ') center/contain no-repeat,' + e(x.renk || '#fff') + ';-webkit-mask:url(' + e(x.resim) + ') center/contain no-repeat"></i><span class="ad">' + e(x.ad) + (x.yerler.length > 1 ? '<small>' + x.yerler.length + '</small>' : '') + '</span><span class="sg">' + metre(uzaklik(y)) + '</span><button data-e="goz:' + m + '" aria-label="' + (x.gizli ? 'Göster' : 'Gizle') + '">' + GOZ(x.gizli) + '</button></div>'; }).join('')).join('') || '<div class="bos">Haritada işaretli yer yok.</div>') + '</div></div>') + '</div>';
    },
    ciz2(s) { s.querySelector('canvas').replaceWith(tuval); boyut(); if (!K.z) { K.z = Math.max(enAz() * 1.6, .3); } sinirla(); ciz(); },
    tuslar() {
      const v = K.v, s = secili(), zoom = { k: ['+', '-'], e: 'Yakınlaştır' };
      if (v.secim) return [zoom, { k: [' '], e: 'Bulunduğun yer' }, { k: ['F11'], e: 'Vazgeç' }];
      return [{ k: ['ArrowUp', 'ArrowDown'], e: 'Yer' }, { k: ['Enter'], e: 'En yakınına yol tarifi', kapali: !s }, { k: ['h'], e: s && s.gizli ? 'Haritada göster' : 'Haritadan gizle', kapali: !s }, { k: ['x'], e: 'Tarifi sil', kapali: !v.hedef }, zoom, { k: [' '], e: 'Bulunduğun yer' }, { k: ['F11'], e: 'Kapat' }];
    },
    tus(k) {
      const l = satirlar(), s = secili(), yon = { ArrowUp: -1, ArrowDown: 1 }[k];
      if (k === 'F11') { A.kapat(); return true; }
      if (k === '+' || k === '-') { yaklas(k === '+' ? 1.35 : 1 / 1.35, K.fare ? K.fare[0] : (W + sol()) / 2, K.fare ? K.fare[1] : H / 2); return true; }
      if (k === ' ') { K.x = K.v.ben.x; K.y = K.v.ben.y; K.z = Math.max(K.z, .9 * r / 10); return true; }
      if (K.v.secim) return false;
      if (yon && l.length) { K.i = K.i < 0 ? 0 : A.dongu(K.i + yon, l.length); const q = enYakin(secili()); if (q) { K.x = q[0]; K.y = q[1]; } return true; }
      if (k === 'x' && K.v.hedef) { A.gonder('sehir', 'yolsil', {}); return true; }
      if (k === 'Enter' && s) { const q = enYakin(s); git(q[0], q[1], s.ad); return true; }
      if (k === 'h' && s) { s.gizli = !s.gizli; A.gonder('sehir', 'goster', { id: s.id, gizli: s.gizli }); return true; }
      return k === 'Enter' || k === 'h';
    },
    tikla(is, a) { const once = K.i; K.i = +a; if (is === 'goz') this.tus('h'); else if (once === K.i) this.tus('Enter'); else { const q = enYakin(secili()); K.x = q[0]; K.y = q[1]; } }
  });
})();
