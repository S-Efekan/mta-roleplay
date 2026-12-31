/* Oyundaki tarayıcı: Lua buradan konuşur. istemci/kopru.lua her çağrıyı Kopru('ad', [değerler]) olarak yollar. */
(function () {
  'use strict';
  const A = Arayuz, IZIN = ['ac', 'kapat', 'guncelle', 'gosterge', 'gostergeGizle', 'sohbet', 'fis', 'tus', 'hedefYer'];
  A.kur(document.getElementById('arayuz')); A.klavye();
  const boyut = () => A.olcek(innerWidth, innerHeight); addEventListener('resize', boyut); boyut();
  A.gosterge({ ipucu: [] }); A.gostergeGizle(true);
  window.Kopru = function (ad, veri) {
    if (ad === 'deneme') return deneme(veri[0]);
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
      /* Radar çerçevesinin ekrandaki yeri: haritayı oyun çizer (css/gosterge.css .g-radar) */
      const g = document.getElementById('gosterge'), r = parseFloat(document.documentElement.style.fontSize) * (parseFloat(getComputedStyle(g).getPropertyValue('--og')) || 1), d = A.durum;
      A.gonder('senaryo', 'kuruldu', { ad, can: d.can, zirh: d.zirh, saat: d.saat, radar: { x: 2.4 * r, y: innerHeight - 26.4 * r, w: 40.8 * r, h: 24 * r, r: 1.2 * r } });
    }
  };
  A.insaCiz = null; /* sarı parçayı oyun kendi eşyasıyla gösterir */
  const SAHNE = [A.sahne, A.genelTus]; A.sahne = A.genelTus = null; /* gerçek oyunda senaryo cevap vermez, deneme turu başlayınca açılır */
  window.addEventListener('error', ev => A.gonder('arayuz', 'hata', { m: ev.message + ' ' + String(ev.filename).split('/').pop() + ':' + ev.lineno }));
  /* /arayuz <ekran>: sunucu bağlanmadan ekranı örnek veriyle açar */
  const VERI = { nufus: () => ({ ...Ornek.ben }), yardim: Ornek.tuslar, defter: Ornek.hal };
  function deneme(ad) {
    if (ad === 'gurultu') return A.gosterge({ gurultu: { v: .6 } });
    if (ad === 'savas') return A.gosterge({ savas: Ornek.savas() });
    const v = VERI[ad] || Ornek[ad];
    if (!A.ekranlar[ad] || !v) return A.gonder('arayuz', 'yok', { ekranlar: Object.keys(A.ekranlar) });
    A.ac(ad, v());
  }
  document.fonts.ready.then(() => A.gonder('arayuz', 'hazir', {}));
})();
