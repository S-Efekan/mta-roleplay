/* Devlet tarafı: memurluk sınavı, polis terminali, hasta kartı */
(function () {
  'use strict';
  const A = Arayuz, e = A.e, ik = A.ikon, SIK = ['a', 'b', 'c', 'd'];

  /* ==== SINAV ==== doğru cevap tarayıcıya hiç gelmez: işaretler sunucuya gider, sonuç oradan döner */
  const S = { v: null, i: 0, c: [], kalan: 0, sonuc: null, sayac: 0 };
  A.ekran('sinav', {
    ac(v) { S.v = v; S.i = 0; S.c = v.sorular.map(() => null); S.kalan = v.sure; S.sonuc = null; clearInterval(S.sayac); S.sayac = setInterval(() => { if (S.sonuc) return; S.kalan--; const t = document.querySelector('.optik h2 em'); if (t) { t.textContent = A.sure(S.kalan); t.classList.toggle('az', S.kalan < 60); } if (S.kalan <= 0) { teslim(); A.tazele(); } }, 1000); },
    kapan() { clearInterval(S.sayac); },
    guncelle(v) { S.sonuc = v; clearInterval(S.sayac); },
    ciz() {
      const v = S.v, q = v.sorular[S.i], son = S.sonuc, yan = son ? son.dogru.map((d, i) => d === S.c[i] ? null : i).filter(x => x != null) : [];
      const sayfa = !son ? '<div class="so"><b>' + (S.i + 1) + '.</b><span>' + e(q.s) + '</span></div>' + q.c.map((c, i) => '<button class="sik' + (S.c[S.i] === i ? ' isaret' : '') + '" data-e="isaret:' + S.i + '-' + i + '"><b>' + SIK[i].toUpperCase() + ')</b><span>' + e(c) + '</span></button>').join('') :
        '<div class="bitti"><strong>' + (son.not >= v.gecme ? 'Geçtin' : 'Kaldın') + '</strong>' + (son.not >= v.gecme ? 'Uygulama randevun telefonuna geldi.<ol>' + v.sonra.map((x, i) => '<li><b>' + (i + 1) + '.</b><span>' + e(x) + '</span></li>').join('') + '</ol>' : 'Geçme notu ' + v.gecme + '. 24 saat sonra yeniden girebilirsin.') + (yan.length ? '<p class="yan-bas">Yanlışların doğrusu</p><ol>' + yan.slice(0, son.not >= v.gecme ? 2 : 6).map(i => '<li><b>' + (i + 1) + '.</b><span>' + e(v.sorular[i].c[son.dogru[i]]) + '</span></li>').join('') + (yan.length > 6 ? '<li><b></b><span>ve ' + (yan.length - 6) + ' yanlış daha</span></li>' : '') + '</ol>' : '') + '</div>';
      return '<div class="sinav"><div class="kitap"><header>' + e(v.ad) + '<span>' + e(v.kurum) + '</span></header>' + sayfa + '<footer><span>Kitapçık türü A</span><span>' + (son ? '' : 'Soru ' + (S.i + 1) + ' / ' + v.sorular.length) + '</span><span>Geçme notu ' + v.gecme + '</span></footer></div>' +
        '<div class="optik"><h2>Cevap kâğıdı' + (son ? '' : '<em class="' + (S.kalan < 60 ? 'az' : '') + '">' + A.sure(S.kalan) + '</em>') + '</h2><div class="ad">Adı soyadı<b>' + e(v.ben) + '</b></div><div>' + v.sorular.map((_, i) => '<div class="sat' + (i === S.i && !son ? ' simdi' : '') + (yan.includes(i) ? ' yanlis' : '') + '"><span>' + (i + 1) + '</span>' + SIK.map((h, j) => '<button class="bal' + (S.c[i] === j ? ' dolu' : '') + (son && yan.includes(i) && son.dogru[i] === j ? ' dogru' : '') + '" data-e="isaret:' + i + '-' + j + '">' + h.toUpperCase() + '</button>').join('') + '</div>').join('') + '</div>' + (son ? '<div class="sonuc-not">' + son.not + '</div>' : '') + '</div></div>';
    },
    tuslar() { if (S.sonuc) return [{ k: ['Enter'], e: 'Salondan çık' }]; const bos = S.c.filter(x => x == null).length; return [{ k: SIK, e: 'İşaretle' }, { k: ['ArrowUp', 'ArrowDown'], e: 'Soru' }, { k: ['Enter'], e: bos ? 'Teslim et, ' + bos + ' boş' : 'Kâğıdı teslim et', tut: 1200, is: teslim }]; },
    tus(k) {
      if (S.sonuc) { if (k === 'Enter' || k === 'Backspace') { A.kapat(); return true; } return false; }
      const j = SIK.indexOf(k), n = S.v.sorular.length;
      if (j >= 0) { S.c[S.i] = S.c[S.i] === j ? null : j; if (S.c[S.i] != null && S.i < n - 1) S.i++; return true; }
      if (k === 'ArrowUp' || k === 'ArrowLeft') { S.i = Math.max(0, S.i - 1); return true; } if (k === 'ArrowDown' || k === 'ArrowRight') { S.i = Math.min(n - 1, S.i + 1); return true; }
      return k === 'Backspace';
    },
    tikla(is, a) { if (S.sonuc) return; const [i, j] = a.split('-').map(Number); S.c[i] = S.c[i] === j ? null : j; S.i = i; }
  });
  function teslim() { if (!S.sonuc) A.gonder('sinav', 'teslim', { cevap: S.c.map(x => x == null ? '' : SIK[x]).join(',') }); }

  /* ==== POLİS TERMİNALİ ==== ekip aracındaki metin ekranı. Yazıp Enter; fare gerekmez. */
  const T = { v: null, s: 'plaka', yazi: '', sonuc: null, i: 0, ceza: new Set(), kime: null, makbuz: null };
  const SEK = [['kisi', 'Kişi', 'F2'], ['plaka', 'Plaka', 'F3'], ['aranan', 'Arananlar', 'F5'], ['ihbar', '112 ihbar', 'F6'], ['ceza', 'Ceza', 'F7']];
  const sade = s => s.toLocaleLowerCase('tr').replace(/\s+/g, '');
  function sorgu() {
    const a = sade(T.yazi); T.sonuc = null; if (!a) return;
    A.gonder('gbt', 'sorgu', { tur: T.s, metin: T.yazi });
    T.sonuc = T.s === 'plaka' ? T.v.araclar.find(x => sade(x.plaka) === a) || 'yok' : T.v.kisiler.find(x => sade(x.ad).includes(a)) || 'yok';
    const k = T.s === 'plaka' ? T.sonuc !== 'yok' && T.v.kisiler.find(x => x.ad === T.sonuc.sahip) : T.sonuc !== 'yok' && T.sonuc; if (k) T.kime = k;
  }
  const kutu = (b, ic, c) => '<div class="kutu ' + (c || '') + '"><h3>' + b + '</h3>' + ic + '</div>', dl = l => '<dl>' + l.map(x => '<dt>' + e(x[0]) + '</dt><dd class="' + (x[2] || '') + '">' + e(x[1]) + '</dd>').join('') + '</dl>';
  function tSayfa() {
    const v = T.v, r = T.sonuc;
    if (T.s === 'plaka' || T.s === 'kisi') {
      const g = kutu(T.s === 'plaka' ? 'Plaka sorgu' : 'Kişi sorgu', '<div class="gir"><span>' + (T.s === 'plaka' ? 'Plaka' : 'Ad soyad') + '</span><div class="alan">' + e(T.yazi) + '</div></div>', 'gen');
      if (!r) return g + kutu('Son sorgular', '<div>' + v.son.map(x => '<div class="st" style="grid-template-columns:8rem 1fr">' + '<span>' + e(x[0]) + '</span><span>' + e(x[1]) + '</span></div>').join('') + '</div>', 'gen');
      if (r === 'yok') return g + kutu('Sonuç', '<span class="kir">Kayıt bulunamadı. Yazımı kontrol et.</span>', 'gen');
      if (T.s === 'plaka') { const k = v.kisiler.find(x => x.ad === r.sahip) || {}; return g + kutu('Araç', dl([['Plaka', r.plaka], ['Araç', r.model], ['Renk', r.renk], ['Muayene', r.muayene, r.muayeneKotu ? 'kir' : 'yes'], ['Çalıntı', r.calinti ? 'evet, ' + r.calinti : 'kayıt yok', r.calinti ? 'kir' : 'yes']])) + kutu('Ruhsat sahibi', dl([['Ad', r.sahip], ['Ehliyet', k.ehliyet || '', k.ehliyetKotu ? 'kir' : ''], ['Aranma', k.aranma || 'yok', k.aranma ? 'kir' : 'yes'], ['Borç', k.borc ? A.para(k.borc) + ' ödenmemiş ceza' : 'yok', k.borc ? 'sari' : '']])) + (r.not ? kutu('Not', '<span class="sari">' + e(r.not) + '</span>', 'gen') : ''); }
      return g + kutu('Kimlik', '<div class="kfoto"><div class="f">' + A.yuz(r.yuz, 17) + '</div>' + dl([['Ad', r.ad], ['Kimlik no', r.no], ['Doğum', r.dogum], ['Adres', r.adres], ['Ehliyet', r.ehliyet, r.ehliyetKotu ? 'kir' : '']]) + '</div>') + kutu('Durum', dl([['Aranma', r.aranma || 'yok', r.aranma ? 'kir' : 'yes'], ['Borç', r.borc ? A.para(r.borc) : 'yok', r.borc ? 'sari' : ''], ['Silah ruhsatı', r.silah || 'yok']])) + kutu('Sabıka', r.sabika.length ? r.sabika.map(x => '<div class="st" style="grid-template-columns:8rem 1fr auto"><span>' + e(x[0]) + '</span><span>' + e(x[1]) + '</span><span class="sari">' + e(x[2]) + '</span></div>').join('') : '<span class="yes">Temiz</span>', 'gen');
    }
    if (T.s === 'aranan') return kutu('Aranan kişiler', v.arananlar.map((x, i) => '<button class="st' + (i === T.i ? ' sec' : '') + '" data-e="sec:' + i + '" style="grid-template-columns:26rem 1fr 16rem 20rem"><span>' + e(x.ad) + '</span><span>' + e(x.suc) + '</span><span class="kir">' + '*'.repeat(x.derece) + '</span><span>' + e(x.yer) + '</span></button>').join(''), 'gen') + kutu('Son görülme', dl([['Kişi', v.arananlar[T.i].ad], ['Eşkâl', v.arananlar[T.i].eskal], ['Araç', v.arananlar[T.i].arac]]), 'gen');
    if (T.s === 'ihbar') return kutu('112 hattı', v.ihbarlar.map((x, i) => '<button class="st' + (i === T.i ? ' sec' : '') + '" data-e="sec:' + i + '" style="grid-template-columns:8rem 1fr 28rem 12rem 22rem"><span>' + e(x.saat) + '</span><span>' + e(x.ne) + '</span><span>' + e(x.yer) + '</span><span>' + e(x.uzak) + '</span><span class="' + (x.ekip ? 'yes' : 'kir') + '">' + e(x.ekip || 'bekliyor') + '</span></button>').join(''), 'gen') + kutu('Arayan', '<span>' + e(v.ihbarlar[T.i].metin) + '</span>', 'gen');
    const top = [...T.ceza].reduce((a, i) => a + v.cezalar[i][1], 0);
    return kutu('Ceza yaz: ' + e(T.kime ? T.kime.ad : 'önce kişi ya da plaka sorgula'), v.cezalar.map((x, i) => '<button class="st" data-e="ceza:' + i + '" style="grid-template-columns:11rem 1fr 16rem 14rem"><span>[' + (T.ceza.has(i) ? '<span class="sari">x</span>' : ' &nbsp;') + '] ' + (i + 1) + '</span><span>' + e(x[0]) + '</span><span>' + A.para(x[1]) + '</span><span>' + (x[2] ? x[2] + ' puan' : '') + '</span></button>').join(''), 'gen') + kutu('Toplam', dl([['Tutar', A.para(top), top ? 'sari' : ''], ['Ceza puanı', [...T.ceza].reduce((a, i) => a + (v.cezalar[i][2] || 0), 0) + '']]), 'gen');
  }
  A.ekran('gbt', {
    ac(v) { T.v = v; T.s = 'plaka'; T.yazi = v.plaka || ''; T.sonuc = null; T.i = 0; T.ceza = new Set(); T.kime = null; T.makbuz = null; },
    yaziyor: () => T.s === 'plaka' || T.s === 'kisi',
    ciz() {
      const m = T.makbuz;
      return '<div class="term"><div class="cam"><div class="ust">' + SEK.map(s => '<button class="' + (s[0] === T.s ? 'ac' : '') + '" data-e="sekme:' + s[0] + '"><u>' + s[2] + '</u> ' + s[1] + '</button>').join('') + '<span>' + e(T.v.birim) + '&nbsp;&nbsp;' + e(A.durum.saat) + '</span></div><div class="is">' + tSayfa() + '</div></div><div class="plaka"><span>Los Santos Emniyeti, araç terminali</span><b>' + e(T.v.memur) + '</b></div>' +
        (m ? '<div class="makbuz"><h3>Trafik ceza makbuzu</h3><div><span>Sürücü</span><span>' + e(m.kime) + '</span></div><div><span>Plaka</span><span>' + e(m.plaka) + '</span></div>' + m.satir.map(x => '<div><span>' + e(x[0]) + '</span><span>' + A.para(x[1]) + '</span></div>').join('') + '<div class="bu"><span>Toplam</span><span>' + A.para(m.top) + '</span></div><div class="im"><svg viewBox="0 0 340 100"><path d="M8 60C20 20 52 6 48 24S14 58 26 74s44-20 58-40c-8 22-10 40 4 34s22-30 34-30c-12 4-14 24-2 22s18-24 28-22c-4 10-4 20 6 16s14-20 26-18-2 24 14 18 60-26 96-22" fill="none" stroke="#1c3a92" stroke-width="5" stroke-linecap="round"/></svg></div><div><span>' + e(T.v.memur) + '</span></div><div><span>Son ödeme</span><span>7 gün</span></div></div>' : '') + '</div>';
    },
    tuslar() {
      const s = T.s;
      if (T.makbuz) return [{ k: ['Enter'], e: 'Makbuzu sürücüye ver' }];
      return [{ k: ['Tab'], e: 'Sonraki sekme' }, s === 'ceza' ? { k: ['Enter'], e: 'Makbuzu kes', tut: 900, kapali: !T.kime || !T.ceza.size, is: kes } : s === 'ihbar' ? { k: ['Enter'], e: 'Üstlen' } : s === 'aranan' ? { k: ['Enter'], e: 'Kaydını aç' } : { k: ['Enter'], e: 'Sorgula' }, { k: ['F4'], e: 'Terminali kapat' }];
    },
    tus(k) {
      if (T.makbuz) { if (k === 'Enter') { A.gonder('gbt', 'ver', { kime: T.makbuz.kime, tutar: T.makbuz.top }); T.makbuz = null; T.ceza = new Set(); } return true; }
      if (k === 'F4') { A.kapat(); return true; } if (k === 'Tab') { gec(SEK[(SEK.findIndex(x => x[0] === T.s) + 1) % SEK.length][0]); return true; }
      const f = SEK.find(x => x[2] === k); if (f) { gec(f[0]); return true; }
      if (T.s === 'plaka' || T.s === 'kisi') {
        if (k === 'Enter') { sorgu(); return true; } if (k === 'Backspace') { T.yazi = T.yazi.slice(0, -1); T.sonuc = null; return true; }
        if (k.length === 1 && T.yazi.length < 28) { T.yazi += T.s === 'plaka' ? k.toLocaleUpperCase('tr') : k; T.sonuc = null; return true; } return false;
      }
      const l = T.s === 'aranan' ? T.v.arananlar : T.s === 'ihbar' ? T.v.ihbarlar : T.v.cezalar;
      if (T.s !== 'ceza' && (k === 'ArrowUp' || k === 'ArrowDown')) { T.i = A.dongu(T.i + (k === 'ArrowUp' ? -1 : 1), l.length); return true; }
      if (T.s === 'ceza' && /^[1-9]$/.test(k) && l[k - 1]) { T.ceza.has(k - 1) ? T.ceza.delete(k - 1) : T.ceza.add(k - 1); return true; }
      if (k === 'Enter' && T.s === 'ihbar') { const x = l[T.i]; if (!x.ekip) { x.ekip = T.v.birim; A.gonder('gbt', 'ustlen', { ne: x.ne, yer: x.yer, uzak: x.uzak }); } return true; }
      if (k === 'Enter' && T.s === 'aranan') { const ad = l[T.i].ad; gec('kisi'); T.yazi = ad; sorgu(); return true; }
      return k === 'Backspace';
    },
    tikla(is, a) { if (T.makbuz) return; if (is === 'sekme') gec(a); if (is === 'sec') T.i = +a; if (is === 'ceza') { T.ceza.has(+a) ? T.ceza.delete(+a) : T.ceza.add(+a); } }
  });
  function gec(s) { T.s = s; T.i = 0; T.yazi = ''; T.sonuc = null; }
  function kes() { T.makbuz = { kime: T.kime.ad, plaka: (T.v.araclar.find(x => x.sahip === T.kime.ad) || {}).plaka || '', satir: [...T.ceza].sort().map(i => T.v.cezalar[i]), top: [...T.ceza].reduce((a, i) => a + T.v.cezalar[i][1], 0) }; A.gonder('gbt', 'ceza', { kime: T.kime.ad, maddeler: [...T.ceza].map(i => T.v.cezalar[i][0]) }); }

  /* ==== KİMLİK KONTROLÜ ==== kart polisin elinde: ışığa tut, fotoğrafı yokla, merkeze sor, sonra karar ver */
  const N = { v: null, i: 0, bak: {}, bekle: 0, son: '' };
  const kisi = () => N.v.kisiler[N.i], BAK = [['isik', 'Işığa tut'], ['foto', 'Fotoğrafı yokla'], ['merkez', 'Merkeze sor']];
  function bak(k) {
    if (N.bak[k]) return; const x = kisi();
    if (k !== 'merkez') { N.bak[k] = x[k]; return; }
    N.bak.merkez = { m: 'Merkez bakıyor…' }; A.gonder('kontrol', 'sor', { no: x.kart.no }); clearTimeout(N.bekle);
    N.bekle = setTimeout(() => { N.bak.merkez = x.merkez; if (A.acik === 'kontrol') A.tazele(); }, 1600);
  }
  function karar(al) { const x = kisi(), dogru = al === !!x.sahte; clearTimeout(N.bekle); A.gonder('kontrol', al ? 'gozalti' : 'ver', { kim: x.kart.ad + ' ' + x.kart.soyad, dogru }); N.son = al ? (dogru ? x.kart.ad + ' ' + x.kart.soyad + ' diye biri yok. Sahte belge, 15 dk.' : 'Kart gerçekti. Şikâyet dosyana işlendi.') : dogru ? 'Sorun yoktu, yoluna gitti.' : 'Kart sahteydi, elinden kaçtı.'; if (N.i < N.v.kisiler.length - 1) { N.i++; N.bak = {}; } else A.kapat(); }
  A.ekran('kontrol', {
    ac(v) { N.v = v; N.i = 0; N.bak = {}; N.son = ''; },
    kapan() { clearTimeout(N.bekle); },
    ciz() {
      const x = kisi(), b = N.bak;
      return '<div class="kontrol"><div class="elkart ' + (b.isik ? 'isikta ' : '') + (b.foto && b.foto.kotu ? 'kalkik' : '') + '" data-kisi="' + N.i + '">' + A.kart({ tur: 'kimlik', ...x.kart }) + (b.isik ? '<svg class="filigran" viewBox="0 0 600 378" aria-hidden="true">' + (b.isik.kotu ? '' : '<g fill="none" stroke="#fffbd0" stroke-width="5"><circle cx="438" cy="196" r="92"/><circle cx="438" cy="196" r="78"/></g><path fill="#fffbd0" d="M438 132l15 43 45 1-36 28 13 44-37-26-37 26 13-44-36-28 45-1z"/>') + '</svg>' : '') + '</div>' +
        '<div class="notdef"><h2>' + e(N.v.yer) + '</h2><p class="esk">' + e(x.eskal) + '</p><ol>' + BAK.map((q, i) => '<li><button data-e="bak:' + q[0] + '"><kbd>' + (i + 1) + '</kbd><span><b>' + q[1] + '</b>' + (b[q[0]] ? '<em class="' + (b[q[0]].kotu ? 'kotu' : '') + '">' + e(b[q[0]].m) + '</em>' : '') + '</span></button></li>').join('') + '</ol><p class="son">' + e(N.son) + '</p></div></div>';
    },
    tuslar: () => [{ k: ['1'], y: '1–3', e: 'Kontrol et' }, { k: ['Enter'], e: 'Geri ver' }, { k: ['k'], e: 'Sahte belgeden gözaltı', tut: 1000, is: () => karar(true) }, { k: ['Backspace'], e: 'Bırak' }],
    tus(k) { if (/^[1-3]$/.test(k)) { bak(BAK[k - 1][0]); return true; } if (k === 'Enter') { karar(false); return true; } return false; },
    tikla(is, a) { bak(a); }
  });

  /* ==== HASTA KARTI ==== afet etiketi: yara yara gez, çantadan doğru malzemeyi sırayla kullan */
  const K = { v: null, i: 0, uyar: '', bant: null, sayac: 0 };
  const YER = { bas: [100, 32], gogus: [112, 104], karin: [98, 158], solkol: [168, 128], sagkol: [32, 128], solbacak: [124, 262], sagbacak: [76, 262] };
  const beden = () => '<svg viewBox="0 0 200 380"><g fill="#fbfaf2" stroke="#1f2428" stroke-width="2.600" stroke-linejoin="round" stroke-linecap="round"><path d="M88 58v14c-14 5-34 5-42 16-8 12-10 36-14 56l-12 44c-2 8 8 12 12 4l18-44 10-36v44c-3 20-6 34-6 52l4 82-8 34c-1 8 22 8 24 0l6-34 10-78h20l10 78 6 34c2 8 25 8 24 0l-8-34 4-82c0-18-3-32-6-52v-44l10 36 18 44c4 8 14 4 12-4l-12-44c-4-20-6-44-14-56-8-11-28-11-42-16V58"/><path d="M100 8c-16 0-22 12-21 26 1 16 9 28 21 28s20-12 21-28c1-14-5-26-21-26z"/></g><path d="M100 78v84M72 100q28 14 56 0M70 172q30 12 60 0" stroke="#9a9b8c" stroke-width="1.600" fill="none"/>' +
    K.v.yaralar.map((y, i) => { const p = YER[y.yer], t = y.adim >= y.ister.length; return '<g transform="translate(' + p + ')"><path d="M-9-9L9 9M9-9L-9 9" stroke="' + (t ? '#1c3a92' : '#cf2a22') + '" stroke-width="5" stroke-linecap="round"/>' + (i === K.i ? '<circle r="17" fill="none" stroke="' + (t ? '#1c3a92' : '#cf2a22') + '" stroke-width="3.500"/>' : '') + '<text x="' + (p[0] > 100 ? 40 : -34) + '" y="' + (y.yer === 'bas' ? 6 : -10) + '" text-anchor="middle" font-family="Kalam" font-weight="700" font-size="21" fill="' + (t ? '#1c3a92' : '#cf2a22') + '">' + (i + 1) + '</text></g>'; }).join('') + '</svg>';
  const kanar = () => K.v.yaralar.filter(y => y.kanama && y.adim === 0).length;
  const bitti = () => K.v.yaralar.every(y => y.adim >= y.ister.length);
  A.ekran('hasta', {
    ac(v) { K.v = v; K.i = 0; K.uyar = ''; K.bant = null; clearInterval(K.sayac); K.sayac = setInterval(() => { const k = kanar(); v.kan = A.sinir(v.kan - (k ? .9 : -.35), 5, 92); v.nabiz = Math.round(A.sinir(v.nabiz + (k ? .8 : -.9), 82, 150)); olcu(); }, 1000); },
    kapan() { clearInterval(K.sayac); },
    ciz() {
      const v = K.v, b = K.bant;
      return '<div class="hasta"><div class="triyaj"><h2>' + e(v.ad) + '<span>Bulundu ' + e(v.saat) + '</span></h2><div class="ic"><div class="beden">' + beden() + '</div><div class="yaralar">' + v.yaralar.map((y, i) => { const t = y.adim >= y.ister.length; return '<button class="yara' + (i === K.i ? ' sec' : '') + (t ? ' tamam' : '') + '" data-e="yara:' + i + '"><b>' + (i + 1) + '. ' + e(y.ad) + '</b>' + (y.adim ? '<span class="ya">' + y.ister.slice(0, y.adim).map(x => e(v.canta.find(c => c.id === x).ad.toLocaleLowerCase('tr'))).join(', ') + '</span>' : '<span>' + e(y.not) + '</span>') + (t ? A.im(1) : '') + '</button>'; }).join('') + '<div class="olcu"></div></div></div>' +
        '<div class="bant"><button class="r' + (b && b !== 'r' ? '' : '') + '" data-e="bant:r">Acil, hemen taşı</button><button class="s' + (b === 'r' ? ' yirtik' : '') + '" data-e="bant:s">Bekleyebilir</button><button class="y' + (b && b !== 'y' ? ' yirtik' : '') + '" data-e="bant:y">Hafif, ayakta</button></div></div>' +
        '<div class="canta"><h2>' + ik('arti') + 'İlk yardım çantası</h2><div class="goz-l">' + v.canta.map((c, i) => '<button class="mlz' + (c.adet ? '' : ' bitti') + '" data-tus="' + (i + 1) + '"><kbd>' + (i + 1) + '</kbd>' + ik(c.ik) + '<span><b>' + e(c.ad) + '</b><small>' + e(c.ne) + '</small></span><em>' + c.adet + '</em></button>').join('') + '</div><div class="uyar">' + e(K.uyar || (bitti() ? 'Yaralar kapandı. Etiketi kopar, ambulansa al.' : v.yaralar[K.i].soru)) + '</div></div></div>';
    },
    ciz2: olcu,
    tuslar() { return [{ k: ['ArrowUp', 'ArrowDown'], e: 'Yara' }, { k: ['1'], y: '1\u20135', e: 'Malzeme kullan' }, bitti() ? { k: ['Enter'], e: 'Ambulansa al', tut: 1000, is() { K.bant = 'r'; A.gonder('hasta', 'tasi', { kim: K.v.ad }); A.kapat(); } } : null, { k: ['Backspace'], e: 'Bırak' }]; },
    tus(k) {
      const n = K.v.yaralar.length;
      if (k === 'ArrowUp' || k === 'ArrowDown') { K.i = A.dongu(K.i + (k === 'ArrowUp' ? -1 : 1), n); K.uyar = ''; return true; }
      const c = /^[1-9]$/.test(k) && K.v.canta[k - 1]; if (!c) return false;
      const y = K.v.yaralar[K.i], ge = y.ister[y.adim];
      if (c.id === 'serum' && c.adet) { c.adet--; K.v.kan = Math.min(92, K.v.kan + 14); K.uyar = 'Serum takıldı, nabzı düşüyor.'; A.gonder('hasta', 'uygula', { malzeme: c.ad }); return true; }
      if (!ge) { K.uyar = 'Bu yara tamam.'; return true; } if (!c.adet) { K.uyar = c.ad + ' kalmadı.'; return true; }
      if (c.id !== ge) { K.uyar = y.ters && y.ters[c.id] || c.ad + ' burada işe yaramaz.'; return true; }
      c.adet--; y.adim++; K.uyar = ''; A.gonder('hasta', 'uygula', { yara: y.ad, malzeme: c.ad });
      if (y.adim >= y.ister.length) { const s = K.v.yaralar.findIndex(q => q.adim < q.ister.length); if (s >= 0) K.i = s; }
      return true;
    },
    tikla(is, a) { if (is === 'yara') { K.i = +a; K.uyar = ''; } if (is === 'bant') { K.bant = K.bant === a ? null : a; A.gonder('hasta', 'oncelik', { renk: a }); } }
  });
  function olcu() {
    const o = document.querySelector('.triyaj .olcu'); if (!o) return; const v = K.v, k = kanar();
    o.innerHTML = '<div class="' + (v.nabiz > 115 ? 'kotu' : '') + '">Nabız<b>' + v.nabiz + '</b></div><div class="' + (v.kan < 50 ? 'kotu' : '') + '">Kan<b>%' + Math.round(v.kan) + '</b></div><div class="' + (k ? 'kotu' : '') + '">Kanama<b>' + (k ? 'var' : 'durdu') + '</b></div>';
  }
})();
