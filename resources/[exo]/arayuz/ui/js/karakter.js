/* Karakter yaratma: görünüş, yürüyüş, kimlik. Solda oyundaki karakter durur, seçilen her şey üstünde denenir.
   ac('karakter', { gorunus: [{ cinsiyet, gruplar: [{ ad, skin: [no…] }] }], yuruyus: [{ id, ad, cinsiyet }], yerler: [ad…], yil: [en eski, en yeni], no })
   Olaylar: gorunus {skin}, adim {adim: 1..3, yuruyus}, yuruyus {id}, cevir {x: derece}, yarat {ad, soyad, yil, yer, cinsiyet, skin, yuruyus}; hata guncelle({hata}) ile gelir */
(function () {
  'use strict';
  const A = Arayuz, e = A.e, P = A.parca, SU = 5, YON = { ArrowUp: -1, ArrowDown: 1 };
  const K = { v: null, a: 1, c: 0, g: 1, s: 0, y: 0, i: 0, d: null, hata: '', bekle: false };
  const cins = () => K.v.gorunus[K.c], skinler = () => cins().gruplar[K.g].skin, skin = () => skinler()[K.s];
  const yuru = () => K.v.yuruyus.filter(y => y.cinsiyet === cins().cinsiyet), HARF = /^[a-zA-ZçğıöşüÇĞİÖŞÜâîûÂÎÛ]$/;
  const gonder = (is, d) => A.gonder('karakter', is, d), giydir = () => gonder('gorunus', { skin: skin() });
  const tamam = () => K.d.ad.trim().length > 1 && K.d.soyad.trim().length > 1;
  function adim(a) { K.a = a; K.i = 0; K.zaman = Date.now(); K.hata = ''; gonder('adim', { adim: a, yuruyus: yuru()[K.y].id }); }
  function cinsiyet(c) { if (c === K.c) return; K.c = c; K.g = Math.min(K.g, cins().gruplar.length - 1); K.s = 0; K.y = 0; giydir(); }
  function yaz(a, k) {
    const m = K.d[a]; K.hata = '';
    if (k === 'Backspace') { K.d[a] = m.slice(0, -1); return; }
    if (m.length >= 20 || k === ' ' && (!m || m.includes(' '))) return;
    K.d[a] += !m || m.endsWith(' ') ? k.toLocaleUpperCase('tr') : k.toLocaleLowerCase('tr');
  }
  const kisi = () => ({ tur: 'kimlik', no: K.v.no, yuz: skin(), ad: K.d.ad.trim() || 'Ad', soyad: K.d.soyad.trim() || 'Soyad', dogum: K.d.yil, memleket: K.v.yerler[K.d.yer] });
  const SAYFA = {
    1: () => '<div class="krc">' + K.v.gorunus.map((g, i) => '<button class="' + (i === K.c ? 'sec' : '') + '" data-e="cins:' + i + '">' + e(g.cinsiyet) + '</button>').join('') + '</div>' + P.sekme(cins().gruplar.map(g => g.ad), K.g, 'grup') +
      '<div class="krg" data-kay="k">' + skinler().map((n, i) => '<button class="' + (i === K.s ? 'sec" data-gor' : '"') + ' data-e="skin:' + i + '">' + A.yuzResmi(n) + '</button>').join('') + '</div>',
    2: () => '<div class="lst">' + yuru().map((y, i) => P.satir({ ad: y.ad }, i === K.y, 'yuru:' + i)).join('') + '</div>',
    3: () => '<div class="krk">' + A.kart(kisi()) + '</div><div class="lst" style="padding-top:0">' + [['Ad', e(K.d.ad)], ['Soyad', e(K.d.soyad)], ['Doğum yılı', K.d.yil], ['Doğum yeri', e(K.v.yerler[K.d.yer])]].map((s, i) => A.alan(s[0], s[1] + (i < 2 && i === K.i ? '<i class="imlec"></i>' : ''), i === K.i, 'alan:' + i, i > 1)).join('') + (K.hata ? '<p class="kotu" style="padding:1.4rem 1.8rem 0">' + e(K.hata) + '</p>' : '') + '</div>'
  };
  A.ekran('karakter', {
    yer: 'sag', haritasiz: 1, yaziyor: () => K.a === 3 && K.i < 2,
    ac(v, ayni) {
      K.v = v; K.bekle = false; if (ayni && K.d) return;
      Object.assign(K, { a: 1, c: Math.random() < .5 ? 0 : 1, g: 1, y: 0, i: 0, hata: '', d: { ad: '', soyad: '', yil: v.yil[1] - 6, yer: 0 } });
      K.s = Math.floor(Math.random() * skinler().length); giydir(); gonder('adim', { adim: 1 });
    },
    guncelle(v) { K.bekle = false; K.hata = v.hata || ''; },
    ciz: () => '<div class="krdon" data-don></div><div class="pn krp">' + P.bas('Karakterini yarat', ['Görünüşünü seç', 'Nasıl yürüdüğünü seç', 'Kimliğini doldur'][K.a - 1], ['Adım', K.a + ' / 3']) + SAYFA[K.a]() + '</div>',
    ciz2(s) {
      s.querySelector('[data-don]').addEventListener('pointerdown', b => {
        let x = b.clientX, t = 0, kare = 0; const tasi = q => { t += (q.clientX - x) * .4; x = q.clientX; if (!kare) kare = requestAnimationFrame(() => { kare = 0; gonder('cevir', { x: Math.round(t * 10) / 10 }); t = 0; }); };
        const birak = () => { removeEventListener('pointermove', tasi); removeEventListener('pointerup', birak); }; addEventListener('pointermove', tasi); addEventListener('pointerup', birak);
      });
    },
    tuslar: () => K.a === 1 ? [{ k: ['Tab'], e: 'Erkek, kadın' }, { k: ['q', 'e'], e: 'Tarz' }, { k: ['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight'], e: 'Seç' }, { k: ['Enter'], e: 'Devam' }]
      : K.a === 2 ? [{ k: ['ArrowUp', 'ArrowDown'], e: 'Seç' }, { k: ['Enter'], e: 'Devam' }, { k: ['Backspace'], e: 'Geri' }]
        : [{ k: ['ArrowUp', 'ArrowDown'], e: 'Satır' }, { k: ['ArrowLeft', 'ArrowRight'], e: 'Değiştir', kapali: K.i < 2 }, { k: ['Enter'], e: tamam() ? 'Bu benim' : 'Ad ve soyad yaz', tut: 1000, kapali: !tamam() || K.bekle, is() { K.bekle = true; gonder('yarat', { ad: K.d.ad.trim(), soyad: K.d.soyad.trim(), yil: K.d.yil, yer: K.v.yerler[K.d.yer], cinsiyet: cins().cinsiyet, skin: skin(), yuruyus: yuru()[K.y].id }); } }, { k: ['Escape'], e: 'Geri' }],
    tus(k) {
      if (K.a === 1) {
        const n = skinler().length, d = { ArrowLeft: -1, ArrowRight: 1, ArrowUp: -SU, ArrowDown: SU }[k];
        if (d) { const y = K.s + d; K.s = Math.abs(d) === 1 ? A.dongu(y, n) : y < 0 ? K.s : Math.min(y, n - 1); giydir(); }
        else if (k === 'Tab') cinsiyet(1 - K.c); else if (k === 'q' || k === 'e') { K.g = A.dongu(K.g + (k === 'q' ? -1 : 1), cins().gruplar.length); K.s = 0; giydir(); } else if (k === 'Enter') adim(2);
        return true;
      }
      if (K.a === 2) { if (YON[k]) { K.y = A.dongu(K.y + YON[k], yuru().length); gonder('yuruyus', { id: yuru()[K.y].id }); } else if (k === 'Enter') adim(3); else if (k === 'Backspace' || k === 'Escape') adim(1); return true; }
      if (YON[k]) K.i = A.dongu(K.i + YON[k], 4); else if (k === 'Tab') K.i = A.dongu(K.i + 1, 4); else if (k === 'Escape') adim(2);
      else if (K.i < 2) { if (k === 'Enter') { if (Date.now() - K.zaman > 350) K.i++; } /* sayfayı açan Enter basılı kalırsa Ad satırını atlamasın */ else if (k === 'Backspace' || k === ' ' || HARF.test(k)) yaz(K.i ? 'soyad' : 'ad', k); }
      else if (k === 'ArrowLeft' || k === 'ArrowRight') { const d = k === 'ArrowLeft' ? -1 : 1; if (K.i === 2) K.d.yil = A.sinir(K.d.yil + d, K.v.yil[0], K.v.yil[1]); else K.d.yer = A.dongu(K.d.yer + d, K.v.yerler.length); }
      else if (k === 'Backspace') adim(2);
      return true;
    },
    tikla(is, a) {
      a = +a; if (is === 'cins') cinsiyet(a); if (is === 'grup') { K.g = a; K.s = 0; giydir(); } if (is === 'skin') { K.s = a; giydir(); }
      if (is === 'yuru') { K.y = a; gonder('yuruyus', { id: yuru()[a].id }); } if (is === 'alan') { if (K.i === a && a > 1) this.tus('ArrowRight'); else K.i = a; }
    }
  });
})();
