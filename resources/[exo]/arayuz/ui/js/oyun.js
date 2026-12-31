/* Oyundaki tarayıcı: Lua buradan konuşur. istemci/kopru.lua her çağrıyı Kopru('ad', [değerler]) olarak yollar. */
(function () {
  'use strict';
  const A = Arayuz, IZIN = ['ac', 'kapat', 'guncelle', 'gosterge', 'gostergeGizle', 'sohbet', 'fis', 'tus', 'hedefYer', 'bildirim', 'ayarla'];
  A.kur(document.getElementById('arayuz')); A.klavye();
  /* Küçük haritanın ekrandaki yeri: çerçeve sayfada (css .g-radar), içini istemci/harita.lua çizer */
  A.radarBildir = () => { const g = document.getElementById('gosterge'), r = parseFloat(document.documentElement.style.fontSize) * (parseFloat(getComputedStyle(g).getPropertyValue('--og')) || 1); A.gonder('arayuz', 'radar', { x: 2.4 * r, y: innerHeight - 27.4 * r, w: 44 * r, h: 25 * r, r: r }); };
  const boyut = () => { A.olcek(innerWidth, innerHeight); A.radarBildir(); }; addEventListener('resize', boyut); boyut();
  A.gosterge({ ipucu: [] }); A.gostergeGizle(true);
  window.Kopru = function (ad, veri) {
    if (ad === 'deneme') return deneme(veri[0]);
    if (ad === 'yukle') return veri[0].forEach(y => { const c = /\.css$/.test(y), d = document.createElement(c ? 'link' : 'script'); if (c) { d.rel = 'stylesheet'; d.href = y; } else { d.src = y; d.async = false; } document.head.append(d); });
    if (ad === 'senaryo') { [A.sahne, A.genelTus] = SAHNE; const s = veri[0]; return s === 'liste' ? A.ac('secme', {}) : s === 'sonraki' ? A.senaryo.yan(1) : s === 'onceki' ? A.senaryo.yan(-1) : A.senaryo.git(s); }
    if (IZIN.includes(ad)) A[ad].apply(A, veri);
  };
  /* arayuz-deneme: senaryolar burada oynar, dünyayı Lua kurar */
  A.ortam = {
    oyunda: true,
    sahne(ad, s) { A.gonder('senaryo', 'sahne', { ad, baslik: s.a }); A.gosterge({ sahneadi: s.a }); },
    arka(ad) { A.gonder('senaryo', 'arka', { ad }); },
    radar(yon) { A.gonder('senaryo', 'yol', { yon: !!yon }); },
    kuruldu(ad) {
      const d = A.durum; A.gonder('senaryo', 'kuruldu', { ad, can: d.can, zirh: d.zirh, saat: d.saat });
    }
  };
  A.insaCiz = null; /* sarı parçayı oyun kendi eşyasıyla gösterir */
  const SAHNE = [A.sahne, A.genelTus]; A.sahne = A.genelTus = null; /* gerçek oyunda senaryo cevap vermez, deneme turu başlayınca açılır */
  window.addEventListener('error', ev => A.gonder('arayuz', 'hata', { m: ev.message + ' ' + String(ev.filename).split('/').pop() + ':' + ev.lineno }));
  /* /arayuz <ekran>: sunucu bağlanmadan ekranı örnek veriyle açar */
  const VERI = { defter: Ornek.hal, form: () => ({ ad: 'deneme', baslik: 'İlan ver', alanlar: [{ id: 'baslik', ad: 'Başlık', en_az: 3 }, { id: 'fiyat', ad: 'Fiyat', tur: 'sayi', para: 1, adim: 100, deger: 500 }, { id: 'tur', ad: 'Tür', tur: 'secim', secenekler: ['Satılık', 'Kiralık', 'İş'] }], gonder: 'Yayınla' }), onay: () => ({ ad: 'deneme', baslik: 'Emin misin?', metin: 'Aracını 14.500 $ karşılığında satacaksın.', evet: 'Sat', tut: 900 }), liste: () => ({ ad: 'deneme', baslik: 'Silahçı', alt: 'Ocean Docks', sekmeler: ['Al', 'Sat'], satirlar: [{ id: 'colt', ik: 'tabanca', ad: 'Colt 45', sag: '1.200 $', ayrinti: { metin: 'Kısa mesafe için.', degerler: [['Şarjör', '17']] } }, { id: 'mermi', ik: 'mermi', ad: '9 mm mermi', sag: '4 $' }, { id: 'ak', ik: 'tabanca', ad: 'AK-47', sag: '9.000 $', kapali: 'Çete seviyesi 3 ister' }], tuslar: [{ k: 'Enter', e: 'Satın al', is: 'al', tut: 900 }], miktar: [1, 20] }) };
  function deneme(ad) {
    if (ad === 'gurultu') return A.gosterge({ gurultu: { v: .6 } });
    if (ad === 'arama') return A.ac('telefon', Ornek.arama());
    if (ad === 'savas') return A.gosterge({ savas: Ornek.savas() });
    if (A.oyunlar[ad]) return A.ac('oyun', { ad, tur: ad, zorluk: 2 });
    const v = VERI[ad] || Ornek[ad];
    if (!A.ekranlar[ad] || !v) return A.gonder('arayuz', 'yok', { ekranlar: Object.keys(A.ekranlar).filter(x => VERI[x] || Ornek[x]).concat(A.oyunTurleri) });
    A.ac(ad, v());
  }
  document.fonts.ready.then(() => { A.radarBildir(); A.gonder('arayuz', 'hazir', {}); });
})();
