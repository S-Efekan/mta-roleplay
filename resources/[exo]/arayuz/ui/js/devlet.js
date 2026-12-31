/* Devlet tarafı: yazılı sınav, polis terminali, kimlik kontrolü, yaralıya müdahale */
(function () {
  'use strict';
  const A = Arayuz, e = A.e, P = A.parca, SIK = ['a', 'b', 'c', 'd'], YON = { ArrowUp: -1, ArrowDown: 1 };

  /* ==== SINAV ==== doğru cevap tarayıcıya hiç gelmez: işaretler sunucuya gider, sonuç oradan döner */
  const S = { v: null, i: 0, c: [], kalan: 0, sonuc: null, sayac: 0 };
  A.ekran('sinav', {
    ac(v) { S.v = v; S.i = 0; S.c = v.sorular.map(() => null); S.kalan = v.sure; S.sonuc = null; clearInterval(S.sayac); S.sayac = setInterval(() => { if (S.sonuc) return; S.kalan--; const t = document.querySelector('.e-sinav .bs b'); if (t) { t.textContent = A.sure(S.kalan); t.classList.toggle('kotu', S.kalan < 60); } if (S.kalan <= 0) { teslim(); A.tazele(); } }, 1000); },
    kapan() { clearInterval(S.sayac); }, guncelle(v) { S.sonuc = v; clearInterval(S.sayac); },
    ciz() {
      const v = S.v, q = v.sorular[S.i], son = S.sonuc, gecti = son && son.not >= v.gecme, yan = son ? (son.dogru || []).map((d, i) => d === S.c[i] ? null : i).filter(x => x != null) : [];
      const no = '<div class="nolar">' + v.sorular.map((_, i) => '<button data-e="git:' + i + '" class="' + (i === S.i && !son ? 'sec ' : '') + (son ? (yan.includes(i) ? 'yan' : 'dog') : S.c[i] != null ? 'var' : '') + '">' + (i + 1) + '</button>').join('') + '</div>';
      return '<div class="pn" style="width:104rem">' + P.bas(v.ad, v.kurum, son ? ['Geçme notu', v.gecme] : ['Kalan süre', A.sure(S.kalan)]) + (son ?
        '<div class="gv"><div class="sncb"><span class="buyuk ' + (gecti ? 'r-yesil' : 'r-kirmizi') + '">' + son.not + '</span><div><h2 class="b2">' + (gecti ? 'Geçtin' : 'Kaldın') + '</h2><p class="nt">' + (gecti ? 'Sırada: ' + e(v.sonra.join(', ')) + '.' : 'Yeniden girmek için 24 saat bekle.') + '</p></div></div>' + (yan.length ? '<h3 style="margin-top:2.6rem">Yanlışların doğrusu</h3>' + P.degerler(yan.slice(0, 5).map(i => [(i + 1) + '. soru', v.sorular[i].c[son.dogru[i]]])) : '') + '</div>' :
        '<div class="gv"><p class="soru">' + e(q.s) + '</p></div><div class="lst" style="padding-top:0;overflow:visible">' + q.c.map((c, i) => '<button class="st numr' + (S.c[S.i] === i ? ' sec' : '') + '" data-e="isaret:' + i + '"><kbd>' + SIK[i].toUpperCase() + '</kbd><span><b style="white-space:normal">' + e(c) + '</b></span></button>').join('') + '</div>') + no + '</div>';
    },
    tuslar() { if (S.sonuc) return [{ k: ['Enter'], e: 'Kapat' }]; const bos = S.c.filter(x => x == null).length; return [{ k: SIK, e: 'Cevapla' }, { k: ['ArrowLeft', 'ArrowRight'], e: 'Soru' }, { k: ['Enter'], e: bos ? 'Bitir, ' + bos + ' boş' : 'Sınavı bitir', tut: 1200, is: teslim }]; },
    tus(k) {
      if (S.sonuc) { if (k === 'Enter' || k === 'Backspace') { A.kapat(); return true; } return false; }
      const j = SIK.indexOf(k), n = S.v.sorular.length;
      if (j >= 0) { S.c[S.i] = S.c[S.i] === j ? null : j; if (S.c[S.i] != null && S.i < n - 1) S.i++; return true; }
      if (k === 'ArrowUp' || k === 'ArrowLeft') { S.i = Math.max(0, S.i - 1); return true; } if (k === 'ArrowDown' || k === 'ArrowRight') { S.i = Math.min(n - 1, S.i + 1); return true; }
      return k === 'Backspace';
    },
    tikla(is, a) { if (S.sonuc) return; if (is === 'git') S.i = +a; else this.tus(SIK[+a]); }
  });
  function teslim() { if (!S.sonuc) A.gonder('sinav', 'teslim', { cevap: S.c.map(x => x == null ? '' : SIK[x]).join(',') }); }

  /* ==== POLİS TERMİNALİ ==== v.sunucu: sorguyu sunucu yapar, sonuç guncelle('gbt', {sonuc: …}) ile gelir */
  const T = { v: null, s: 'plaka', yazi: '', sonuc: null, i: 0, ceza: new Set(), kime: null };
  const SEK = [['plaka', 'Plaka'], ['kisi', 'Kişi'], ['aranan', 'Arananlar'], ['ihbar', '112'], ['ceza', 'Ceza yaz']];
  const sade = s => s.toLocaleLowerCase('tr').replace(/\s+/g, ''), yazan = () => T.s === 'plaka' || T.s === 'kisi';
  function sonuc(r) { T.sonuc = r || 'yok'; const k = T.sonuc === 'yok' ? null : T.s === 'plaka' ? r.kisi || (T.v.kisiler || []).find(x => x.ad === r.sahip) : r; if (k) T.kime = k; }
  function sorgu() {
    const a = sade(T.yazi); T.sonuc = null; if (!a) return; A.gonder('gbt', 'sorgu', { tur: T.s, metin: T.yazi }); if (T.v.sunucu) { T.sonuc = 'bekle'; return; }
    sonuc(T.s === 'plaka' ? T.v.araclar.find(x => sade(x.plaka) === a) : T.v.kisiler.find(x => sade(x.ad).includes(a)));
  }
  const toplam = j => [...T.ceza].reduce((a, i) => a + (T.v.cezalar[i][j] || 0), 0);
  function tSayfa() {
    const v = T.v, r = T.sonuc, ik2 = (a, b) => '<div class="ikili" style="--s:1fr;--d:1fr">' + a + b + '</div>', yn = ic => '<div class="yn">' + ic + '</div>', bs = (b, ic) => '<div><h3>' + b + '</h3>' + ic + '</div>';
    if (yazan()) {
      const g = '<div class="ara2"><span>' + (T.s === 'plaka' ? 'Plaka' : 'Ad soyad') + '</span><b>' + e(T.yazi) + '<i class="imlec"></i></b></div>';
      if (!r) return g + '<div class="gv"><h3 style="margin-top:2rem">Son sorgular</h3>' + P.degerler(v.son.map(x => [x[0], x[1]])) + '</div>';
      if (r === 'bekle' || r === 'yok') return g + '<div class="bos">' + (r === 'yok' ? 'Kayıt bulunamadı. Yazımı kontrol et.' : 'Aranıyor…') + '</div>';
      if (T.s === 'plaka') { const k = r.kisi || (v.kisiler || []).find(x => x.ad === r.sahip) || {}; return g + ik2(yn('<h2 class="b2">' + e(r.model) + '</h2>' + P.degerler([['Plaka', r.plaka], ['Renk', r.renk], ['Muayene', r.muayene, r.muayeneKotu ? 'kirmizi' : ''], ['Çalıntı', r.calinti ? 'Evet, ' + r.calinti : 'Kayıt yok', r.calinti ? 'kirmizi' : '']]) + (r.not ? '<p class="uy">' + e(r.not) + '</p>' : '')), yn('<div class="kisib">' + A.yuz(k.yuz, 9) + '<h2 class="b2">' + e(r.sahip) + '</h2></div>' + P.degerler([['Ehliyet', k.ehliyet || 'Yok', k.ehliyetKotu ? 'kirmizi' : ''], ['Aranma', k.aranma || 'Yok', k.aranma ? 'kirmizi' : ''], ['Ödenmemiş ceza', k.borc ? A.para(k.borc) : 'Yok', k.borc ? 'sari' : '']]))); }
      return g + ik2(yn('<div class="kisib">' + A.yuz(r.yuz, 13) + '<div><h2 class="b2">' + e(r.ad) + '</h2><p class="nt">' + e(r.no) + '</p></div></div>' + P.degerler([['Doğum', r.dogum], ['Adres', r.adres], ['Ehliyet', r.ehliyet, r.ehliyetKotu ? 'kirmizi' : ''], ['Silah ruhsatı', r.silah || 'Yok'], ['Aranma', r.aranma || 'Yok', r.aranma ? 'kirmizi' : ''], ['Ödenmemiş ceza', r.borc ? A.para(r.borc) : 'Yok', r.borc ? 'sari' : '']])), yn(bs('Sabıka', r.sabika.length ? r.sabika.map(x => '<div class="sab"><b>' + e(x[1]) + '</b><small>' + e(x[0]) + ', ' + e(x[2]) + '</small></div>').join('') : '<p>Temiz</p>')));
    }
    if (T.s === 'aranan') { const x = v.arananlar[T.i]; return x ? ik2('<div class="lst" data-kay="l">' + v.arananlar.map((q, i) => P.satir({ yuz: q.yuz, ad: q.ad, alt: q.suc, sag: q.derece + ' yıldız', renk: 'sari' }, i === T.i, 'sec:' + i)).join('') + '</div>', yn('<h2 class="b2">' + e(x.ad) + '</h2>' + P.degerler([['Suç', x.suc], ['Son görüldüğü yer', x.yer], ['Eşkâl', x.eskal], ['Araç', x.arac]]))) : '<div class="bos">Aranan kimse yok.</div>'; }
    if (T.s === 'ihbar') { const x = v.ihbarlar[T.i]; return x ? ik2('<div class="lst" data-kay="l">' + v.ihbarlar.map((q, i) => P.satir({ ad: q.ne, alt: q.yer + ', ' + q.uzak, sag: q.ekip || 'Bekliyor', renk: q.ekip ? 'yesil' : 'kirmizi' }, i === T.i, 'sec:' + i)).join('') + '</div>', yn('<h2 class="b2">' + e(x.ne) + '</h2><p>' + e(x.metin) + '</p>' + P.degerler([['Saat', x.saat], ['Yer', x.yer], ['Uzaklık', x.uzak]]))) : '<div class="bos">Bekleyen çağrı yok.</div>'; }
    return ik2('<div class="lst" data-kay="l">' + v.cezalar.map((x, i) => '<button class="st numr' + (T.ceza.has(i) ? ' sec' : '') + '" data-e="ceza:' + i + '"><kbd>' + (i + 1) + '</kbd><span><b>' + e(x[0]) + '</b>' + (x[2] ? '<small>' + x[2] + ' ceza puanı</small>' : '') + '</span><em>' + A.para(x[1]) + '</em></button>').join('') + '</div>', yn((T.kime ? '<div class="kisib">' + A.yuz(T.kime.yuz, 9) + '<div><h2 class="b2">' + e(T.kime.ad) + '</h2><p class="nt">' + e(T.kime.no || '') + '</p></div></div>' : '<p class="uy">Önce plaka ya da kişi sorgula.</p>') + '<div style="margin-top:auto"><div class="buyuk">' + A.para(toplam(1)) + '</div><p class="nt">' + toplam(2) + ' ceza puanı</p></div>'));
  }
  A.ekran('gbt', {
    ac(v) { T.v = v; T.s = 'plaka'; T.yazi = v.plaka || ''; T.sonuc = null; T.i = 0; T.ceza = new Set(); T.kime = null; },
    guncelle(v) { if ('sonuc' in v) { sonuc(v.sonuc); delete v.sonuc; } Object.assign(T.v, v); }, yaziyor: yazan,
    ciz: () => '<div class="pn" style="width:124rem;height:74rem">' + P.bas('Emniyet kayıtları', T.v.birim, T.v.memur) + P.sekme(SEK.map(s => s[1]), SEK.findIndex(s => s[0] === T.s)) + tSayfa() + '</div>',
    tuslar() { const s = T.s; return [{ k: ['Tab'], e: 'Sekme' }, s === 'ceza' ? { k: ['1'], y: '1–' + T.v.cezalar.length, e: 'Madde' } : yazan() ? null : { k: ['ArrowUp', 'ArrowDown'], e: 'Seç' }, s === 'ceza' ? { k: ['Enter'], e: 'Cezayı kes', tut: 900, kapali: !T.kime || !T.ceza.size, is: kes } : s === 'ihbar' ? { k: ['Enter'], e: 'Üstlen', kapali: !T.v.ihbarlar[T.i] || !!T.v.ihbarlar[T.i].ekip } : s === 'aranan' ? { k: ['Enter'], e: 'Kaydını aç' } : { k: ['Enter'], e: 'Sorgula' }, { k: yazan() ? ['Escape'] : ['Backspace'], e: 'Kapat' }]; },
    tus(k) {
      if (k === 'F4') { A.kapat(); return true; } if (k === 'Tab') { gec(SEK[(SEK.findIndex(x => x[0] === T.s) + 1) % SEK.length][0]); return true; }
      if (yazan()) {
        if (k === 'Enter') { sorgu(); return true; } if (k === 'Backspace') { T.yazi = T.yazi.slice(0, -1); T.sonuc = null; return true; }
        if (k.length === 1 && T.yazi.length < 28) { T.yazi += T.s === 'plaka' ? k.toLocaleUpperCase('tr') : k; T.sonuc = null; return true; } return false;
      }
      const l = T.s === 'aranan' ? T.v.arananlar : T.s === 'ihbar' ? T.v.ihbarlar : T.v.cezalar;
      if (T.s !== 'ceza' && YON[k] && l.length) { T.i = A.dongu(T.i + YON[k], l.length); return true; }
      if (T.s === 'ceza' && /^[1-9]$/.test(k) && l[k - 1]) { T.ceza.has(k - 1) ? T.ceza.delete(k - 1) : T.ceza.add(k - 1); return true; }
      if (k === 'Enter' && T.s === 'ihbar') { const x = l[T.i]; if (x && !x.ekip) { x.ekip = T.v.birim; A.gonder('gbt', 'ustlen', { id: x.id, ne: x.ne, yer: x.yer, uzak: x.uzak }); } return true; }
      if (k === 'Enter' && T.s === 'aranan') { const ad = l[T.i] && l[T.i].ad; if (ad) { gec('kisi'); T.yazi = ad; sorgu(); } return true; }
      return false;
    },
    tikla(is, a) { if (is === 'sekme') gec(SEK[+a][0]); if (is === 'sec') T.i = +a; if (is === 'ceza') this.tus(String(+a + 1)); }
  });
  function gec(s) { T.s = s; T.i = 0; T.yazi = ''; T.sonuc = null; }
  function kes() { const t = toplam(1); A.gonder('gbt', 'ceza', { kime: T.kime.ad, id: T.kime.id, maddeler: [...T.ceza].map(i => T.v.cezalar[i][0]), siralar: [...T.ceza].map(i => i + 1), tutar: t }); A.bildirim(T.kime.ad + ' için ' + A.para(t) + ' ceza yazıldı.', 'iyi'); T.ceza = new Set(); }

  /* ==== KİMLİK KONTROLÜ ==== üç kontrol, sonra karar */
  const N = { v: null, i: 0, bak: {}, bekle: 0, son: '' }, BAK = [['isik', 'Filigrana bak'], ['foto', 'Fotoğrafa bak'], ['merkez', 'Merkeze sor']], kisi = () => N.v.kisiler[N.i];
  function bak(k) {
    if (N.bak[k]) return; const x = kisi(); if (k !== 'merkez') { N.bak[k] = x[k]; return; }
    N.bak.merkez = { m: 'Merkez bakıyor…' }; A.gonder('kontrol', 'sor', { no: x.kart.no }); clearTimeout(N.bekle);
    if (!N.v.sunucu) N.bekle = setTimeout(() => { N.bak.merkez = x.merkez; if (A.acik === 'kontrol') A.tazele(); }, 1600);
  }
  function karar(al) { const x = kisi(), dogru = al === !!x.sahte, ad = x.kart.ad + ' ' + x.kart.soyad; clearTimeout(N.bekle); A.gonder('kontrol', al ? 'gozalti' : 'ver', { kim: ad, no: x.kart.no, dogru }); if (!N.v.sunucu) A.bildirim(al ? (dogru ? 'Sahte belge. ' + ad + ' gözaltında.' : 'Kimlik gerçekti, hakkında şikâyet var.') : dogru ? ad + ' yoluna gitti.' : 'Kimlik sahteydi, elinden kaçtı.', dogru ? 'iyi' : 'kotu'); if (N.i < N.v.kisiler.length - 1) { N.i++; N.bak = {}; } else A.kapat(); }
  A.ekran('kontrol', {
    ac(v) { N.v = v; N.i = 0; N.bak = {}; }, guncelle(v) { if (v.merkez) N.bak.merkez = v.merkez; }, kapan() { clearTimeout(N.bekle); },
    ciz() { const x = kisi(), b = N.bak; return '<div class="pn" style="width:116rem">' + P.bas('Kimlik kontrolü', N.v.yer) + '<div class="ikili" style="--s:58rem;--d:58rem"><div style="padding:0 3rem 3rem">' + A.kart({ tur: 'kimlik', ...x.kart }) + '<p class="nt" style="margin-top:2rem">Karşındaki: ' + e(x.eskal) + '</p></div><div class="lst">' + BAK.map((q, i) => { const c = b[q[0]]; return '<button class="st numr" data-e="bak:' + q[0] + '"><kbd>' + (i + 1) + '</kbd><span><b>' + q[1] + '</b>' + (c ? '<small style="white-space:normal" class="' + (c.kotu ? 'r-kirmizi' : c.kotu === 0 || c.iyi ? 'r-yesil' : '') + '">' + e(c.m) + '</small>' : '') + '</span></button>'; }).join('') + '</div></div></div>'; },
    tuslar: () => [{ k: ['1'], y: '1–3', e: 'Kontrol et' }, { k: ['Enter'], e: 'Kimliği geri ver' }, { k: ['k'], e: 'Gözaltına al', tut: 1000, is: () => karar(true) }, { k: ['Backspace'], e: 'Bırak' }],
    tus(k) { if (/^[1-3]$/.test(k)) { bak(BAK[k - 1][0]); return true; } if (k === 'Enter') { karar(false); return true; } return false; }, tikla(is, a) { bak(a); }
  });

  /* ==== YARALIYA MÜDAHALE ==== yarayı seç, doğru malzemeyi sırayla kullan */
  const K = { v: null, i: 0, uyar: '', sayac: 0 };
  const YER = { bas: [100, 34], gogus: [100, 104], karin: [100, 158], solkol: [158, 134], sagkol: [42, 134], solbacak: [122, 268], sagbacak: [78, 268] };
  const tamam = y => y.adim >= y.ister.length, bitti = () => K.v.yaralar.every(tamam), kanar = () => K.v.yaralar.filter(y => y.kanama && y.adim === 0).length;
  const beden = () => '<svg class="beden" viewBox="0 0 200 380"><g fill="none" stroke="#3a4148" stroke-linecap="round" stroke-linejoin="round"><circle cx="100" cy="34" r="25" fill="#3a4148" stroke="none"/><path d="M100 92v86" stroke-width="58"/><path d="M66 90L42 134l-8 54M134 90l24 44 8 54" stroke-width="20"/><path d="M84 190l-6 78-4 88M116 190l6 78 4 88" stroke-width="26"/></g>' + K.v.yaralar.map((y, i) => { const p = YER[y.yer] || YER.gogus, r = tamam(y) ? '#6cc56f' : '#f0523f'; return '<g transform="translate(' + p + ')">' + (i === K.i ? '<circle r="21" fill="none" stroke="#f3f3f0" stroke-width="3"/>' : '') + '<circle r="14" fill="' + r + '"/><text y="6" text-anchor="middle" font-weight="700" font-size="17" fill="#111">' + (i + 1) + '</text></g>'; }).join('') + '</svg>';
  A.ekran('hasta', {
    ac(v) { K.v = v; K.i = 0; K.uyar = ''; clearInterval(K.sayac); if (!v.sunucu) K.sayac = setInterval(() => { const k = kanar(); v.kan = A.sinir(v.kan - (k ? .9 : -.35), 5, 92); v.nabiz = Math.round(A.sinir(v.nabiz + (k ? .8 : -.9), 82, 150)); olcu(); }, 1000); },
    guncelle(v) { Object.assign(K.v, v); }, kapan() { clearInterval(K.sayac); },
    ciz() { const v = K.v; return '<div class="pn" style="width:128rem">' + P.bas(v.ad, 'Bulunduğu saat ' + v.saat) + '<div class="hst"><div>' + beden() + '</div><div class="lst"><div class="grup">Yaralar</div>' + v.yaralar.map((y, i) => P.satir({ ad: (i + 1) + '. ' + y.ad, alt: tamam(y) ? 'Tamam' : y.adim ? 'Yarısı bitti' : y.not }, i === K.i, 'yara:' + i)).join('') + '<div class="olcu"></div></div><div class="lst"><div class="grup">Çanta</div>' + v.canta.map((c, i) => '<button class="st numr' + (c.adet ? '' : ' kpl') + '" data-tus="' + (i + 1) + '"><kbd>' + (i + 1) + '</kbd><span><b>' + e(c.ad) + '</b><small>' + e(c.ne) + '</small></span><em>' + c.adet + '</em></button>').join('') + '</div></div><p class="ipc">' + e(K.uyar || (bitti() ? 'Yaralar kapandı, ambulansa alabilirsin.' : v.yaralar[K.i].soru)) + '</p></div>'; },
    ciz2: olcu,
    tuslar() { return [{ k: ['ArrowUp', 'ArrowDown'], e: 'Yara' }, { k: ['1'], y: '1–' + K.v.canta.length, e: 'Malzeme kullan' }, bitti() ? { k: ['Enter'], e: 'Ambulansa al', tut: 1000, is() { A.gonder('hasta', 'tasi', { kim: K.v.ad }); A.kapat(); } } : null, { k: ['Backspace'], e: 'Bırak' }]; },
    tus(k) {
      if (YON[k]) { K.i = A.dongu(K.i + YON[k], K.v.yaralar.length); K.uyar = ''; return true; }
      const c = /^[1-9]$/.test(k) && K.v.canta[k - 1]; if (!c) return false; const y = K.v.yaralar[K.i], ge = y.ister[y.adim];
      if (!c.adet) { K.uyar = c.ad + ' kalmadı.'; return true; }
      if (c.id === 'serum') { c.adet--; K.v.kan = Math.min(92, K.v.kan + 14); K.uyar = 'Serum takıldı.'; A.gonder('hasta', 'uygula', { malzeme: c.ad, id: c.id }); return true; }
      if (!ge) { K.uyar = 'Bu yara tamam.'; return true; } if (c.id !== ge) { K.uyar = y.ters && y.ters[c.id] || c.ad + ' burada işe yaramaz.'; return true; }
      c.adet--; y.adim++; K.uyar = ''; A.gonder('hasta', 'uygula', { yara: y.ad, sira: K.i + 1, malzeme: c.ad, id: c.id }); if (tamam(y)) { const s = K.v.yaralar.findIndex(q => !tamam(q)); if (s >= 0) K.i = s; } return true;
    },
    tikla(is, a) { K.i = +a; K.uyar = ''; }
  });
  function olcu() { const o = document.querySelector('.e-hasta .olcu'); if (!o) return; const v = K.v, k = kanar(); o.innerHTML = P.cubuk('Kan', v.kan / 100, '%' + Math.round(v.kan), v.kan < 50 ? 'kirmizi' : 'yesil') + P.degerler([['Nabız', v.nabiz, v.nabiz > 115 ? 'kirmizi' : ''], ['Kanama', k ? 'Var' : 'Durdu', k ? 'kirmizi' : 'yesil']]); }
})();
