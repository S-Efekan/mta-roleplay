/* Oyundaki tarayıcı: Lua buradan konuşur. istemci/kopru.lua her çağrıyı Kopru('ad', [değerler]) olarak yollar. */
(function () {
  'use strict';
  const A = Arayuz, IZIN = ['ac', 'kapat', 'guncelle', 'gosterge', 'gostergeGizle', 'sohbet', 'fis', 'tus'];
  A.kur(document.getElementById('arayuz')); A.klavye();
  const boyut = () => A.olcek(innerWidth, innerHeight); addEventListener('resize', boyut); boyut();
  A.gosterge({ ipucu: [] }); A.gostergeGizle(true);
  window.Kopru = function (ad, veri) {
    if (ad === 'deneme') return deneme(veri[0]);
    if (IZIN.includes(ad)) A[ad].apply(A, veri);
  };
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
