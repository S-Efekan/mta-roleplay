/* Suçun öteki yüzü: sahte kimlik, hapis, ifade, ortak kaçış */
(function () {
  'use strict';
  const A = Arayuz, e = A.e, P = A.parca, YON = { ArrowUp: -1, ArrowDown: 1 };

  /* ==== SAHTE KİMLİK ==== yalnız nakit. v: { kim, ad, yil, yer, yuz, yuzler: [skin…], is, isler: [{ad, fiyat, sokak, terminal, gun}], nakit, no } */
  const S = { v: null, i: 0 }, YER = ['Los Santos', 'San Fierro', 'Las Venturas', 'Blueberry', 'Angel Pine'], kalite = () => S.v.isler[S.v.is];
  A.ekran('sahteci', {
    ac(v) { S.v = v; S.i = 0; }, yaziyor: () => S.i === 0,
    ciz() {
      const v = S.v, q = kalite(), ad = v.ad.trim().split(' '), son = ad.length > 1 ? ad.pop() : '';
      const sat = [['Ad soyad', e(v.ad) + (S.i === 0 ? '<i class="imlec"></i>' : '')], ['Doğum yılı', v.yil], ['Doğum yeri', YER[v.yer]], ['Fotoğraf', v.yuzler.indexOf(v.yuz) + 1 + ' / ' + v.yuzler.length], ['İşçilik', e(q.ad)]];
      return '<div class="pn" style="width:122rem">' + P.bas('Sahte kimlik', v.kim, ['Üstünde', A.para(v.nakit)]) + '<div class="ikili" style="--s:60rem;--d:62rem"><div style="padding:0 3rem 3rem 2.8rem">' + A.kart({ tur: 'kimlik', no: v.no, ad: ad.join(' '), soyad: son, dogum: v.yil, memleket: YER[v.yer], yuz: v.yuz }) + '<div style="margin-top:2.4rem">' + P.degerler([['Sokak kontrolünde', q.sokak], ['Polis kaydında', q.terminal], ['Geçerlilik', q.gun + ' gün']]) + '</div></div><div class="lst">' + sat.map((s, i) => A.alan(s[0], s[1], i === S.i, 'sat:' + i, i > 0)).join('') + '<p class="buyuk" style="padding:2.4rem 1.8rem 1rem;text-align:right">' + A.para(q.fiyat) + '</p></div></div></div>';
    },
    tuslar() { const q = kalite(), az = q.fiyat > S.v.nakit; return [{ k: ['ArrowUp', 'ArrowDown'], e: 'Satır' }, { k: ['ArrowLeft', 'ArrowRight'], e: 'Değiştir', kapali: S.i === 0 }, { k: ['Enter'], e: az ? 'Paran yetmiyor' : 'Nakit öde, ' + A.para(q.fiyat), tut: 1100, kapali: az || !/\S+ \S+/.test(S.v.ad), is() { A.gonder('sahteci', 'ode', { ad: S.v.ad.trim(), yil: S.v.yil, yer: YER[S.v.yer], yuz: S.v.yuz, is: q.ad, sira: S.v.is + 1, tutar: q.fiyat }); A.kapat(); } }, { k: ['Escape'], e: 'Vazgeç' }]; },
    tus(k) {
      const v = S.v; if (YON[k]) { S.i = A.dongu(S.i + YON[k], 5); return true; }
      if (k === 'ArrowLeft' || k === 'ArrowRight') { const d = k === 'ArrowLeft' ? -1 : 1; if (S.i === 1) v.yil = A.sinir(+v.yil + d, 1945, 2008); if (S.i === 2) v.yer = A.dongu(v.yer + d, 5); if (S.i === 3) v.yuz = v.yuzler[A.dongu(v.yuzler.indexOf(v.yuz) + d, v.yuzler.length)]; if (S.i === 4) v.is = A.dongu(v.is + d, v.isler.length); return true; }
      if (S.i === 0 && k === 'Backspace') { v.ad = v.ad.slice(0, -1); return true; }
      if (S.i === 0 && /^[a-zA-ZçğıöşüÇĞİÖŞÜâî ]$/.test(k) && v.ad.length < 20) { v.ad += !v.ad || v.ad.endsWith(' ') ? k.toLocaleUpperCase('tr').trim() : k.toLocaleLowerCase('tr'); return true; }
      return k === 'Enter';
    },
    tikla(is, a) { if (+a === S.i && S.i) this.tus('ArrowRight'); else S.i = +a; }
  });

  /* ==== HAPİS ==== kalan süre ve cezayı kısaltan işler */
  const H = { v: null, i: 0, sayac: 0 };
  const dus = dk => { H.v.kalan = Math.max(0, H.v.kalan - dk * 60); };
  function tik() { const v = H.v; v.kalan = Math.max(0, v.kalan - 1); const s = document.querySelector('.e-hapis .buyuk'); if (s) s.textContent = A.sure(v.kalan); if (v.kalan <= 0) { clearInterval(H.sayac); A.gonder('hapis', 'tahliye', {}); } }
  A.ekran('hapis', {
    ac(v) { H.v = v; H.i = v.sec || 0; if (v.dus) dus(v.dus); clearInterval(H.sayac); H.sayac = setInterval(tik, 1000); }, guncelle(v) { Object.assign(H.v, v); }, kapan() { clearInterval(H.sayac); },
    ciz() { const v = H.v; return '<div class="pn" style="width:84rem">' + P.bas('Cezaevi', v.yer || 'Los Santos') + '<div class="gv" style="flex:none;display:flex;justify-content:space-between;align-items:flex-end"><div><p class="nt">Kalan ceza</p><div class="buyuk">' + A.sure(v.kalan) + '</div></div><p class="nt" style="text-align:right">' + e(v.suc) + '</p></div><div class="grup" style="padding-left:2.8rem">Cezanı kısalt</div><div class="lst" style="padding-top:0">' + v.yollar.map((y, i) => P.satir({ ik: y.ik, ad: y.ad, alt: y.bitti ? '' : y.ne, kapali: y.bitti ? y.sonra || 'Bugün bitti' : y.kapali, sag: y.kaz }, i === H.i, 'sec:' + i)).join('') + '</div></div>'; },
    tuslar() { const y = H.v.yollar[H.i]; return [{ k: ['ArrowUp', 'ArrowDown'], e: 'Seç' }, !y || y.bitti || y.kapali ? null : y.ac ? { k: ['Enter'], e: y.e } : { k: ['Enter'], e: y.e, tut: y.tut || 1200, is() { if (!H.v.sunucu) { y.bitti = 1; dus(y.oran ? Math.round(H.v.kalan / 60 * y.oran / 100) : y.dk); if (y.son) A.bildirim(y.son, 'iyi'); } A.gonder('hapis', 'is', { id: y.id, ad: y.ad, tutar: y.tutar || 0 }); } }, { k: ['Backspace'], e: 'Kapat' }]; },
    tus(k) { if (YON[k]) { H.i = A.dongu(H.i + YON[k], H.v.yollar.length); return true; } if (k === 'Enter') { const y = H.v.yollar[H.i]; if (y && y.ac && !y.bitti && !y.kapali) A.gonder('hapis', 'ac', { ekran: y.ac, id: y.id, kalan: H.v.kalan }); return true; } return false; },
    tikla(is, a) { H.i = +a; }
  });

  /* ==== İFADE ==== çok anlatan az yatar, ama adı daha kolay sızar */
  const I = { v: null, sec: new Set(), i: 0 }, topla = a => [...I.sec].reduce((t, n) => t + I.v.bilgiler[n][a], 0);
  A.ekran('ifade', {
    ac(v) { I.v = v; I.sec = new Set(); I.i = 0; },
    ciz() { const v = I.v, dk = topla('dk'), risk = Math.min(90, topla('risk')); return '<div class="pn" style="width:118rem">' + P.bas('İfade ver', v.dosya) + '<div class="ikili" style="--s:70rem;--d:48rem"><div class="lst">' + v.bilgiler.map((b, i) => '<button class="st tekk isr' + (i === I.i ? ' sec' : '') + (I.sec.has(i) ? ' var' : '') + '" data-e="b:' + i + '"><i>' + (I.sec.has(i) ? A.im(1) : '') + '</i><span><b style="white-space:normal">' + e(b.m) + '</b></span><em>−' + b.dk + ' dk</em></button>').join('') + '</div><div class="yn"><div><p class="nt">Yeni cezan</p><div class="buyuk">' + Math.max(1, v.kalan - dk) + ' dk</div></div>' + P.cubuk('Adının sızma ihtimali', risk / 100, '%' + risk, risk > 50 ? 'kirmizi' : 'sari') + '<p class="nt">' + (risk ? 'Sızarsa ' + e(v.cete || 'çeten') + ' öğrenir ve atılırsın. Bilgi yalansa cezan ikiye katlanır.' : 'Kimseyi söylemezsen kimse de seni bilmez.') + '</p></div></div></div>'; },
    tuslar: () => [{ k: ['ArrowUp', 'ArrowDown'], e: 'Bilgi' }, { k: [' '], e: 'İşaretle' }, { k: ['Enter'], e: 'İfadeyi ver', tut: 1500, kapali: !I.sec.size, is() { A.gonder('ifade', 'imzala', { bilgi: [...I.sec].sort(), dk: topla('dk') }); A.gonder('ifade', 'don', { dk: topla('dk') }); } }, { k: ['Backspace'], e: 'Konuşma' }],
    tus(k) { const n = I.v.bilgiler.length, cev = i => I.sec.has(i) ? I.sec.delete(i) : I.sec.add(i); if (YON[k]) { I.i = A.dongu(I.i + YON[k], n); return true; } if (k === ' ') { cev(I.i); return true; } if (/^[1-9]$/.test(k) && k <= n) { I.i = k - 1; cev(I.i); return true; } if (k === 'Backspace') { if (I.v.sunucu) return false; A.gonder('ifade', 'don', { dk: 0 }); return true; } return k === 'Enter'; },
    tikla(is, a) { I.i = +a; this.tus(' '); }
  });

  /* ==== ORTAK KAÇIŞ ==== her rol ayrı bir oyuncu ister. v.sunucu: katılanlar guncelle('kacis', {roller}) ile gelir */
  const K = { v: null, ben: -1, sayac: 0 }, dolu = () => K.v.roller.filter((r, i) => r.kim || i === K.ben).length;
  A.ekran('kacis', {
    ac(v) { K.v = v; K.ben = -1; clearInterval(K.sayac); if (v.sunucu) return; let t = 0; K.sayac = setInterval(() => { t++; const g = v.gelen.find(x => x.t <= t && !x.oldu); if (!g) return; const i = v.roller.findIndex((r, n) => !r.kim && n !== K.ben && (g.dis ? r.dis : !r.dis)); if (K.ben < 0 && !g.dis && v.roller.filter(r => !r.kim && !r.dis).length < 2) return; g.oldu = 1; if (i >= 0) { v.roller[i].kim = g.kim; if (A.acik === 'kacis') A.tazele(); } }, 1000); },
    guncelle(v) { Object.assign(K.v, v); }, kapan() { clearInterval(K.sayac); },
    ciz() { const v = K.v, ek = v.roller.length - dolu(); return '<div class="pn" style="width:84rem">' + P.bas('Ortak kaçış', 'Tek başına olmaz, dört kişi ister', ek ? [ek + ' kişi', 'Eksik'] : ['Herkes', 'Hazır']) + '<div class="lst">' + v.roller.map((r, i) => { const kim = i === K.ben ? v.ben : r.kim; return '<button class="st numr' + (i === K.ben ? ' sec' : '') + '" data-e="rol:' + i + '"><kbd>' + (i + 1) + '</kbd><span><b>' + e(r.ad) + '</b><small style="white-space:normal">' + e(r.ne) + '</small></span><em class="' + (kim ? 'r-yesil' : 'r-soluk') + '">' + e(kim || 'Aranıyor') + '</em></button>'; }).join('') + '</div><p class="ipc">' + (ek ? 'Yakalanırsanız herkese 20 dakika ek ceza.' : 'Tuşa dördünüz birden basın, biri bırakırsa plan bozulur.') + '</p></div>'; },
    tuslar: () => [{ k: ['1'], y: '1–4', e: K.ben < 0 ? 'Rol seç' : 'Rol değiştir' }, { k: ['Enter'], e: 'Birlikte başlayın', tut: 2600, kapali: K.ben < 0 || dolu() < K.v.roller.length, is() { A.gonder('kacis', 'basla', { kisi: K.v.roller.map((r, i) => i === K.ben ? K.v.ben : r.kim) }); A.kapat(); } }, { k: ['Backspace'], e: 'Geri' }],
    tus(k) { if (/^[1-4]$/.test(k)) { const i = k - 1, r = K.v.roller[i]; if (r && !r.kim && !r.dis) { K.ben = K.ben === i ? -1 : i; A.gonder('kacis', 'rol', { rol: r.ad, sira: i + 1 }); } return true; } if (k === 'Backspace') { if (K.v.sunucu) return false; A.gonder('kacis', 'don', {}); return true; } return k === 'Enter'; },
    tikla(is, a) { this.tus(String(+a + 1)); }
  });
})();
