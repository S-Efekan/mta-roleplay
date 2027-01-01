/* F1 ana menü. Sayfaları oyun modu verir (vrp: AnaMenu.sayfaEkle), burada yalnız çizilir.
   secenekler: [{ ad, is, deger }] açma kapama satırı, tur: 'dugme' ise Enter ile açılan satır
   ac('menu', { ad, yuz, unvan, nakit, banka, kara, sayfa, sayfalar: [{ ad, baslik, tur }] })
   Sayfa açılınca gonder('menu', 'sayfa', { sayfa }), cevabı guncelle('menu', { sayfa, veri }) */
(function () {
  'use strict';
  const A = Arayuz, e = A.e, P = A.parca, M = { v: null, i: 0, veri: {}, L: null, a: 0 };
  const s = () => M.v.sayfalar[M.i], v = () => M.veri[s().ad];
  const BIZIM = [{ ad: 'ayarlar', baslik: 'Ayarlar', tur: 'ayarlar' }, { ad: 'tuslar', baslik: 'Tuşlar', tur: 'tuslar' }];
  function sec(i) { M.i = A.dongu(i, M.v.sayfalar.length); M.a = 0; M.L = null; const x = s(); if (v()) kur(); if (!x.tur || x.tur === 'genel' || x.tur === 'tuslar' && !v()) A.gonder('menu', 'sayfa', { sayfa: x.ad }); }
  function kur() { const x = s(); if (!x.tur) M.L = A.Liste(v(), (is, d) => A.gonder('menu', 'eylem', Object.assign({ sayfa: x.ad, is }, d))); }

  /* Ayarlar: hazır görünüş ayarları + oyun modunun eklediği açma kapama satırları (v.secenekler) */
  const AY = [
    { k: 'genel', ad: 'Arayüz büyüklüğü', d: [70, 130, 5] }, { k: 'olcek', ad: 'Gösterge ve küçük harita', d: [70, 150, 10] }, { k: 'sohbet', ad: 'Sohbet yazısı', d: [70, 150, 10] }, { k: 'sayi', ad: 'Can ve zırhı sayıyla göster' }, { k: 'levha', ad: 'Semt adını büyük göster' }, { k: 'hareket', ad: 'Arayüz hareketleri' }, { k: 'desen', ad: 'Renk körlüğü desenleri' }];
  const ilkHal = Object.assign({}, A.ayarlar), ayarlar = () => AY.concat(M.v.secenekler || [], { sifirla: 1, tur: 'dugme', ad: 'Büyüklükleri ilk hâline getir', yazi: 'Sıfırla' });
  const surgu = (a, i) => { const v = A.ayarlar[a.k], [x, y] = a.d; return '<div class="al srg' + (i === M.a ? ' sec' : '') + '" data-e="satir:' + i + '"><span>' + a.ad + '</span><span><button data-e="ayar:' + i + ':-1" aria-label="Küçült"' + (v <= x ? ' class="son"' : '') + '>−</button><i style="--v:' + (v - x) / (y - x) + '"></i><button data-e="ayar:' + i + ':1" aria-label="Büyüt"' + (v >= y ? ' class="son"' : '') + '>+</button><b>%' + v + '</b></span></div>'; };
  function degistir(d) { const a = ayarlar()[M.a]; if (!a) return; if (a.sifirla) { if (d < 0) return; A.ayarla({ genel: ilkHal.genel, olcek: ilkHal.olcek, sohbet: ilkHal.sohbet }); A.gonder('menu', 'ayar', A.ayarlar); return; } if (a.is) { if (a.tur !== 'dugme') a.deger = !a.deger; else if (d < 0) return; A.gonder('menu', 'eylem', { sayfa: 'ayarlar', is: a.is, deger: !!a.deger }); return; } A.ayarla({ [a.k]: a.d ? A.sinir(A.ayarlar[a.k] + d * a.d[2], a.d[0], a.d[1]) : !A.ayarlar[a.k] }); A.gonder('menu', 'ayar', A.ayarlar); }

  const TUS = [['Her yerde', [['F1', 'Ana menü'], ['Tab', 'Envanter'], ['F2', 'Cüzdan'], ['U', 'Telefon'], ['M', 'Harita'], ['T', 'Sohbet'], ['Y', 'Sesli konuşma']]], ['Araçta', [['X', 'Motor'], ['L', 'Far'], ['J', 'Kemer'], ['G', 'El freni']]]];
  const isaret = (m, it) => '<i class="mis" style="left:' + ((m.x + 3000) / 60) + '%;top:' + ((3000 - m.y) / 60) + '%;--r:' + ({ ev: 'var(--yesil)', arac: 'var(--mavi)', ben: '#fff' }[m.tur] || 'var(--sari)') + '">' + (m.ad ? '<span style="margin-top:' + it * .73 + 'rem">' + e(m.ad) + '</span>' : '') + '</i>';
  /* Yakın duran adlar birbirinin üstüne binmesin diye aşağı itilir */
  function isaretler(l) { const k = []; return l.slice().sort((a, b) => b.y - a.y).map(m => { const x = (m.x + 3000) / 60, y = (3000 - m.y) / 60; let z = y; k.forEach(q => { if (Math.abs(q[0] - x) < 26 && z < q[1] + 3.6) z = q[1] + 3.6; }); k.push([x, z]); return isaret(m, z - y); }).join(''); }
  function icerik() {
    const x = s(), d = v();
    if (x.tur === 'ayarlar') return '<div class="mic dar"><div class="lst" data-kay="ay">' + ayarlar().map((a, i) => { if (a.d) return surgu(a, i); const y = a.is ? a.deger : A.ayarlar[a.k]; return A.alan(a.ad, a.tur === 'dugme' ? a.yazi || 'Aç' : y ? 'Açık' : 'Kapalı', i === M.a, 'ayar:' + i, a.tur !== 'dugme'); }).join('') + '</div></div>';
    if (x.tur === 'tuslar') return '<div class="mic tsl">' + (d && d.tuslar || TUS).map(g => '<div><h3>' + e(g[0]) + '</h3>' + g[1].map(t => '<p><kbd>' + e(t[0]) + '</kbd><span>' + e(t[1]) + '</span></p>').join('') + '</div>').join('') + '</div>';
    if (!d) return '<div class="mic"><div class="bos">Yükleniyor…</div></div>';
    if (x.tur === 'genel') return '<div class="mic gnl"><div>' + (d.xp ? '<div class="kt">' + P.cubuk(d.xp.ad, d.xp.oran, d.xp.yazi) + '</div>' : '') + '<div>' + P.degerler(d.degerler || []) + '</div>' + (d.hatirlat && d.hatirlat.length ? '<div><h3>Yapılacaklar</h3>' + P.degerler(d.hatirlat) + '</div>' : '') + '</div><div class="mhrt"><img src="' + (A.haritaYolu || '../harita/genel.png') + '" alt="">' + isaretler(d.isaretler || []) + '</div></div>';
    if (!M.L.genis()) return '<div class="mic dar">' + M.L.ciz() + '</div>'; // ayrıntısı olmayan liste tek sütun
    return '<div class="mic ikili" style="--s:78rem;--d:1fr">' + M.L.ciz() + '<div class="yn">' + M.L.yan() + '</div></div>';
  }
  A.ekran('menu', {
    yer: 'tam',
    ac(d) { M.v = Object.assign({}, d); M.v.sayfalar = (d.sayfalar || []).concat(BIZIM.filter(b => !(d.sayfalar || []).some(q => q.ad === b.ad))); M.veri = Object.assign({}, d.veri); sec(Math.max(0, M.v.sayfalar.findIndex(x => x.ad === d.sayfa))); },
    guncelle(d) { if (!d.sayfa) { Object.assign(M.v, d); return; } M.veri[d.sayfa] = d.veri || {}; if (s().ad === d.sayfa) { if (M.L) M.L.guncelle(d.veri); else kur(); } },
    ciz() {
      const d = M.v, L = M.L;
      return '<div class="mnu"><header>' + A.yuz(d.yuz, 10) + '<div><h1>' + e(d.ad) + '</h1><p>' + e(d.unvan) + '</p></div><dl>' + [['Üstünde', d.nakit], ['Bankada', d.banka]].concat(d.kara > 0 ? [['Kirli para', d.kara]] : []).map(q => '<div><dt>' + q[0] + '</dt><dd>' + A.para(q[1] || 0) + '</dd></div>').join('') + '</dl></header>' + P.sekme(d.sayfalar.map(q => q.baslik), M.i, 'sayfa') + (L && L.v.sekmeler && L.v.sekmeler.length > 1 ? '<div class="alts">' + P.sekme(L.v.sekmeler, L.sekme) + '</div>' : '') + icerik() + '</div>';
    },
    ciz2(el) { const x = s().tur === 'ayarlar' && el.querySelector('.mic .sec'); if (x) x.scrollIntoView({ block: 'nearest' }); },
    tuslar() { const x = s(); return [{ k: ['Tab'], e: 'Sayfa' }].concat(x.tur === 'ayarlar' ? [{ k: ['ArrowUp', 'ArrowDown'], e: 'Seç' }, { k: ['ArrowLeft', 'ArrowRight'], e: 'Değiştir' }] : M.L ? M.L.tuslar() : [], { k: ['F1'], e: 'Kapat' }); },
    tus(k) {
      if (k === 'F1') { A.kapat(); return true; } if (k === 'Tab') { sec(M.i + 1); return true; }
      if (!M.L && (k === 'q' || k === 'e')) { sec(M.i + (k === 'q' ? -1 : 1)); return true; }
      if (s().tur === 'ayarlar') { if (k === 'ArrowUp' || k === 'ArrowDown') { M.a = A.dongu(M.a + (k === 'ArrowUp' ? -1 : 1), ayarlar().length); return true; } if (k === 'ArrowLeft' || k === 'ArrowRight' || k === 'Enter') { degistir(k === 'ArrowLeft' ? -1 : 1); return true; } return false; }
      if (M.L) { if (M.L.tus(k)) return true; if (k === 'ArrowLeft' || k === 'ArrowRight') { sec(M.i + (k === 'ArrowLeft' ? -1 : 1)); return true; } return false; }
      if (k === 'ArrowLeft' || k === 'ArrowRight') { sec(M.i + (k === 'ArrowLeft' ? -1 : 1)); return true; } return false;
    },
    tikla(is, q) { const [a, b] = String(q).split(':'); if (is === 'sayfa') sec(+a); else if (is === 'satir') M.a = +a; else if (is === 'ayar') { M.a = +a; degistir(+b || 1); } else if (M.L) M.L.tikla(is, q); }
  });
})();
