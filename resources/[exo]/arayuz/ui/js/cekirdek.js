/* Çekirdek: ekran açma, tuş yönlendirme, oyunla konuşma.
   Aynı dosya hem MTA'daki tarayıcıda hem prototip sayfasında çalışır. */
(function () {
  'use strict';
  const A = window.Arayuz = { ekranlar: {}, acik: null };

  A.e = s => String(s == null ? '' : s).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  A.sayi = n => String(Math.abs(Math.round(n))).replace(/\B(?=(\d{3})+$)/g, '.');
  A.para = (n, isaret) => (n < 0 ? '−' : isaret && n > 0 ? '+' : '') + A.sayi(n) + '\u00a0$';
  A.sure = sn => { sn = Math.max(0, Math.round(sn)); return Math.floor(sn / 60) + ':' + String(sn % 60).padStart(2, '0'); };
  A.sinir = (v, a, b) => Math.max(a, Math.min(b, v));
  A.dongu = (v, n) => (v % n + n) % n;

  A.im = t => '<svg class="im" viewBox="0 0 24 24"><path d="' + (t ? 'M4 13l5 5L20 6' : 'M6 6l12 12M18 6L6 18') + '"/></svg>';
  const OK = { ArrowUp: 'M12 5v14M6 11l6-6 6 6', ArrowDown: 'M12 5v14M6 13l6 6 6-6', ArrowLeft: 'M5 12h14M11 6l-6 6 6 6', ArrowRight: 'M5 12h14M13 6l6 6-6 6' };
  A.ok = (k, c) => '<svg class="' + (c || 'im') + '" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="' + OK[k] + '"/></svg>';

  /* Oyuna haber ver. MTA'da mta.triggerEvent vardır. */
  A.gonder = function (ekran, eylem, veri) {
    if (window.mta && mta.triggerEvent) mta.triggerEvent('arayuz:eylem', ekran, eylem, JSON.stringify(veri || {}));
  };

  const AD = { ' ': 'Boşluk', Backspace: 'Geri', Escape: 'Esc' };
  const capi = k => OK[k] ? A.ok(k) : AD[k] || (k.length === 1 ? k.toLocaleUpperCase('tr') : k);
  A.capi = capi;

  let kok, govde, serit, tut = null, ilkZaman, yaz, yaziyor = false, sonTus = '';
  /* Yazı yazılan ekranlarda görünmez bir giriş kutusu odağı alır: Türkçe harfler, MTA'nın tarayıcısı ve
     telefon klavyesi bu yoldan sorunsuz gelir. İçindeki işaret, silme tuşunu yakalamak için durur. */
  const ISARET = '\u200b';
  function yaziAyar() {
    const t = A.ekranlar[A.acik], y = !!(t && t.yaziyor && t.yaziyor());
    if (y && document.activeElement !== yaz) yaz.focus({ preventScroll: true });
    if (!y && document.activeElement === yaz) yaz.blur();
    if (y !== yaziyor) { yaziyor = y; if (window.mta) A.gonder('arayuz', 'yazi', { acik: y }); }
  }
  /* Oyuna hangi tuşların şu an arayüzde işe yaradığı söylenir; oyun yalnız onları tutar */
  A.tusBildir = l => { const s = l.join(' '); if (window.mta && s !== sonTus) { sonTus = s; A.gonder('arayuz', 'tuslar', { tuslar: l }); } };
  A.kur = function (el) {
    kok = el;
    kok.innerHTML = '<div id="gosterge"></div><div id="govde"></div><div id="serit"></div><div id="bildirim"></div>';
    govde = kok.querySelector('#govde'); serit = kok.querySelector('#serit');
    if (A.gostergeKur) A.gostergeKur(kok.querySelector('#gosterge'));
    yaz = document.createElement('input'); yaz.id = 'yazi'; yaz.autocomplete = 'off'; yaz.spellcheck = false; yaz.setAttribute('aria-label', 'Yazı girişi'); yaz.value = ISARET; kok.append(yaz);
    yaz.addEventListener('input', ev => { if (ev.isComposing) return; const m = yaz.value; yaz.value = ISARET; if (!m) A.tus('Backspace', true); else for (const c of m.replace(ISARET, '')) A.tus(c, true); });

    kok.addEventListener('click', ev => {
      yaziAyar();
      const b = ev.target.closest('[data-e]');
      if (!b || !A.acik || b.closest('.tutmali')) return;
      const [eylem, ...arg] = b.dataset.e.split(':');
      const t = A.ekranlar[A.acik];
      if (t.tikla) { t.tikla(eylem, arg.join(':')); if (A.acik) A.tazele(); }
    });
    kok.addEventListener('pointerdown', ev => {
      const b = ev.target.closest('[data-tus]');
      if (!b) return;
      ev.preventDefault();
      const k = b.dataset.tus; A.tus(k, true);
      const birak = () => { A.tus(k, false); removeEventListener('pointerup', birak); removeEventListener('pointercancel', birak); };
      addEventListener('pointerup', birak); addEventListener('pointercancel', birak);
    });
  };

  A.bildirim = function (m, tur) {
    const y = document.getElementById('bildirim'), d = document.createElement('div'); d.textContent = m;
    d.style.setProperty('--r', { iyi: 'var(--yesil)', kotu: 'var(--kirmizi)', uyari: 'var(--sari)', bilgi: 'var(--mavi)' }[tur] || 'var(--soluk)');
    y.append(d); while (y.children.length > 3) y.firstChild.remove(); setTimeout(() => d.remove(), Math.max(5000, m.length * 75));
  };
  /* Kişisel ayarlar: F1 menüsünden değişir, istemci saklar */
  /* genel: bütün arayüz, olcek: yalnız gösterge ve küçük harita (genelin üstüne biner) */
  A.ayarlar = { genel: 100, olcek: 100, sohbet: 100, sayi: false, levha: true, hareket: true, desen: false };
  A.ayarla = function (v) {
    Object.assign(A.ayarlar, v); const a = A.ayarlar, k = document.documentElement;
    sig = 1; A.olcek(); sigdir();
    k.classList.toggle('az-hareket', !a.hareket); k.classList.toggle('sayili', !!a.sayi); k.classList.toggle('desenli', !!a.desen);
    if (A.radarBildir) A.radarBildir();
  };
  A.ekran = (ad, tanim) => { tanim.ad = ad; A.ekranlar[ad] = tanim; };

  A.ac = function (ad, veri) {
    const t = A.ekranlar[ad];
    if (!t || t.uygun && !t.uygun(veri || {})) return false;
    /* Aynı adla yeniden açmak içeriği yeniler: sahibine "kapandı" denmez */
    const yeni = !!A.acik && A.kimlik() === (t.kimlik && veri && veri.ad || ad), ayni = yeni && A.acik === ad;
    if (A.acik) A.kapat(true, yeni ? 'yeni' : 'devam');
    A.acik = ad;
    if (!ayni && sig !== 1) { sig = 1; A.olcek(); }
    if (t.ac) t.ac(veri || {}, ayni);
    const yer = typeof t.yer === 'function' ? t.yer() : t.yer || 'masa';
    govde.innerHTML = '<section class="ekran ' + yer + ' e-' + ad + (ayni ? '' : ' ilk') + '"></section>';
    A.tazele();
    clearTimeout(ilkZaman); ilkZaman = setTimeout(() => { const s = govde.firstChild; if (s) s.classList.remove('ilk'); }, 500);
    const k = document.documentElement.classList;
    k.toggle('masada', yer === 'masa'); k.toggle('tamda', yer === 'tam' && !t.ustunde); k.toggle('elde', yer === 'el'); k.toggle('sagda', yer === 'sag'); k.toggle('insada', ad === 'insa');
    A.gonder(A.kimlik(), 'acildi', { fare: yer !== 'el' && !t.faresiz, harita: /^(el|sag|oyna)$/.test(yer) || !!t.ustunde && !t.haritasiz });
    return true;
  };
  /* Lua'dan açılan genel ekranlar (liste, form…) olaylarda kendi adlarıyla konuşur */
  A.kimlik = () => { const t = A.ekranlar[A.acik]; return t && t.kimlik && t.kimlik() || A.acik; };
  /* neden: 'cevap' oyuncu işi bitirdi, kapanışı ayrıca haber verilmez; 'devam' yerine başka ekran açılıyor */
  A.kapat = function (sessiz, neden) {
    if (!A.acik) return;
    const ad = A.acik, t = A.ekranlar[ad], kim = A.kimlik();
    A.acik = null; tut = null; if (sig !== 1) { sig = 1; A.olcek(); }
    if (t.kapan) t.kapan();
    govde.innerHTML = ''; serit.innerHTML = '';
    document.documentElement.classList.remove('masada', 'tamda', 'elde', 'sagda', 'insada');
    if (neden !== 'yeni') A.gonder(kim, 'kapandi', { sessiz: !!sessiz, cevap: neden === 'cevap', devam: neden === 'devam' });
    if (A.gostergeSerit) A.gostergeSerit();
    yaziAyar();
  };
  A.guncelle = function (ad, veri) { if (!A.acik || ad !== A.acik && ad !== A.kimlik()) return; const t = A.ekranlar[A.acik]; if (t.guncelle && t.guncelle(veri) !== false) A.tazele(); }; /* false: ekran kendini yerinde yeniledi */

  A.tazele = function () {
    const t = A.ekranlar[A.acik]; if (!t) return;
    const s = govde.firstChild;
    const kayan = [...s.querySelectorAll('[data-kay]')].map(x => [x.dataset.kay, x.scrollTop]);
    s.innerHTML = t.ciz();
    kayan.forEach(([k, y]) => { const x = s.querySelector('[data-kay="' + k + '"]'); if (x) x.scrollTop = y; });
    const g = s.querySelector('[data-gor]'); if (g) g.scrollIntoView({ block: 'nearest' });
    A.seritCiz(t.tuslar ? t.tuslar() : [], t.ekTus && t.ekTus());
    if (t.ciz2) t.ciz2(s);
    sigdir();
    yaziAyar();
  };
  A.govde = () => govde.firstChild;

  /* tuslar: [{k:['ArrowUp','ArrowDown'], e:'Seç', tut:ms, kapali:true}] */
  A.seritCiz = function (l, ek) {
    A.tusBildir(l.filter(x => x && !x.kapali).flatMap(x => x.k).concat(ek || []));
    serit.innerHTML = l.filter(Boolean).filter(x => !x.kapali).map(x =>
      '<span class="is">' + x.k.map(k => '<button class="tus' + (x.tut ? ' tut' : '') + '" data-tus="' + A.e(k) + '"><i>' + (x.y ? A.e(x.y) : OK[k] ? capi(k) : A.e(capi(k))) + '</i></button>').join('') +
      '<span>' + A.e(x.e) + (x.tut ? ' <span class="tut-not">basılı tut</span>' : '') + '</span></span>').join('');
  };

  /* Pahalı ya da geri dönüşü olmayan işler basılı tutularak onaylanır. */
  function tutBasla(x) {
    if (tut) return;
    tut = { x, t0: performance.now() };
    const dn = () => {
      if (!tut || tut.x !== x) return;
      const p = Math.min(1, (performance.now() - tut.t0) / x.tut);
      document.querySelectorAll('.tut,[data-tutuluyor]').forEach(b => b.style.setProperty('--p', p));
      if (p >= 1) { tut = null; x.is(); if (A.acik) A.tazele(); } else requestAnimationFrame(dn);
    };
    requestAnimationFrame(dn);
  }
  function tutBirak(k) {
    if (tut && tut.x.k.includes(k)) { tut = null; document.querySelectorAll('.tut,[data-tutuluyor]').forEach(b => b.style.setProperty('--p', 0)); }
  }

  /* Tek tuş girişi: tarayıcı odaktaysa keydown'dan, değilse Lua'dan gelir. true dönerse tuş harcandı. */
  A.tus = function (k, basili, tekrar) { /* tekrar: tuş basılı tutuluyor */
    const kk = k.length === 1 ? k.toLocaleLowerCase('tr') : k;
    if (!basili) { tutBirak(kk); const t0 = A.ekranlar[A.acik]; if (t0 && t0.birak) t0.birak(kk); return false; }
    const t = A.ekranlar[A.acik];
    if (!t) return A.gostergeTus ? A.gostergeTus(kk) : false;
    if (tekrar && (t.elle || k === 'Backspace' && !(t.yaziyor && t.yaziyor()))) return true;
    const x = t.tuslar && t.tuslar().find(y => y && y.tut && !y.kapali && y.k.includes(kk));
    if (x) { tutBasla(x); return true; }
    const ham = t.yaziyor && t.yaziyor() ? k : kk;
    if (t.tus(ham)) { if (A.acik && !t.elle) A.tazele(); return true; }
    if (kk === 'Backspace' || kk === 'Escape') { A.kapat(); return true; }
    return false;
  };

  /* Oyunda yazılan harfler ve yapıştırılan metin */
  A.yaz = m => { for (const c of String(m).replace(/\s+/g, ' ').slice(0, 500)) { const t = A.ekranlar[A.acik]; if (!t || !t.yaziyor || !t.yaziyor()) return; A.tus(c, true); } };

  /* Klavye dinleyicisi (prototip ve odaktaki MTA tarayıcısı) */
  A.klavye = function () {
    addEventListener('keydown', ev => {
      if (ev.ctrlKey || ev.metaKey || ev.altKey) return;
      const t = A.ekranlar[A.acik];
      if (ev.target === yaz && ev.key.length === 1) return; /* harfler giriş kutusundan gelir */
      if (ev.repeat && !/^Arrow|Backspace/.test(ev.key)) { ev.preventDefault(); return; }
      if (ev.target.closest && ev.target.closest('[data-disari]') && !/^Arrow/.test(ev.key) && !t) return;
      if (A.tus(ev.key, true)) ev.preventDefault();
    });
    addEventListener('keyup', ev => A.tus(ev.key, false));
  };
  /* 1 rem = ekranın 1/192'si x oyuncunun seçtiği büyüklük. Büyütünce sığmayan ekran, açık kaldığı sürece sığacak kadar küçültülür (sig);
     gösterge ve sohbet bundan etkilenmesin diye --og ve --os aynı oranda geri büyür. */
  let en = 1920, boy = 1080, sig = 1;
  A.olcek = (w, h) => {
    if (w) { en = w; boy = h; }
    const k = document.documentElement.style, a = A.ayarlar;
    k.fontSize = Math.min(en / 192, boy / 108) * a.genel / 100 * sig + 'px'; k.setProperty('--og', a.olcek / 100 / sig); k.setProperty('--os', a.sohbet / 100 / sig);
  };
  function sigdir() {
    const t = A.ekranlar[A.acik], s = govde && govde.firstChild; if (!t || !s || A.ayarlar.genel <= 100) return;
    const rem = parseFloat(document.documentElement.style.fontSize), p = s.classList, el = p.contains('el'); let z = 1;
    if (p.contains('masa') || p.contains('oyna') || el) [...s.children].forEach(x => { z = Math.min(z, (boy - (el ? 2 : p.contains('masa') ? 9 : 11.6) * rem) / x.offsetHeight, (en - 4 * rem) / x.offsetWidth); });
    const sr = serit.offsetWidth; if (sr) z = Math.min(z, (en - 4 * rem) / sr);
    if (z < .995) { sig *= Math.max(z, 100 / A.ayarlar.genel / sig); A.olcek(); }
  }
})();
