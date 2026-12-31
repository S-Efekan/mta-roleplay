/* Çekirdek: ekran açma, tuş yönlendirme, oyunla konuşma.
   Aynı dosya hem MTA'daki tarayıcıda hem prototip sayfasında çalışır. */
(function () {
  'use strict';
  const A = window.Arayuz = { ekranlar: {}, acik: null, sahne: null };

  A.e = s => String(s == null ? '' : s).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  A.sayi = n => String(Math.abs(Math.round(n))).replace(/\B(?=(\d{3})+$)/g, '.');
  A.para = (n, isaret) => (n < 0 ? '−' : isaret && n > 0 ? '+' : '') + A.sayi(n) + '\u00a0$';
  A.sure = sn => { sn = Math.max(0, Math.round(sn)); return Math.floor(sn / 60) + ':' + String(sn % 60).padStart(2, '0'); };
  A.sinir = (v, a, b) => Math.max(a, Math.min(b, v));
  A.dongu = (v, n) => (v % n + n) % n;

  /* Elle atılmış onay ve çarpı: yazı tipinde olmadığı için çizim */
  A.im = t => '<svg class="im" viewBox="0 0 24 24"><path d="' + (t ? 'M2 13q4 2 6 8Q12 10 22 3' : 'M4 4q8 7 16 17M20 3Q12 11 4 20') + '"/></svg>';

  /* Oyuna haber ver. MTA'da mta.triggerEvent vardır; senaryo oynarken sahne cevaplar. */
  A.gonder = function (ekran, eylem, veri) {
    if (window.mta && mta.triggerEvent) mta.triggerEvent('arayuz:eylem', ekran, eylem, JSON.stringify(veri || {}));
    if (A.sahne) A.sahne(ekran, eylem, veri || {});
  };

  const AD = { ArrowUp: '↑', ArrowDown: '↓', ArrowLeft: '←', ArrowRight: '→', ' ': 'Boşluk', Backspace: 'Backspace' };
  const capi = k => AD[k] || (k.length === 1 ? k.toLocaleUpperCase('tr') : k);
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
    kok.innerHTML = '<div id="gosterge"></div><div id="govde"></div><div id="serit" class="kontur"></div>';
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

  A.ekran = (ad, tanim) => { tanim.ad = ad; A.ekranlar[ad] = tanim; };

  A.ac = function (ad, veri) {
    if (A.acik) A.kapat(true);
    const t = A.ekranlar[ad];
    if (!t) return false;
    A.acik = ad;
    if (t.ac) t.ac(veri || {});
    govde.innerHTML = '<section class="ekran ' + (t.yer || 'masa') + ' e-' + ad + ' ilk"></section>';
    A.tazele();
    clearTimeout(ilkZaman); ilkZaman = setTimeout(() => { const s = govde.firstChild; if (s) s.classList.remove('ilk'); }, 700);
    document.documentElement.classList.toggle('masada', (t.yer || 'masa') === 'masa');
    document.documentElement.classList.toggle('elde', t.yer === 'el');
    document.documentElement.classList.toggle('insada', ad === 'insa');
    A.gonder(ad, 'acildi');
    return true;
  };
  A.kapat = function (sessiz) {
    if (!A.acik) return;
    const ad = A.acik, t = A.ekranlar[ad];
    A.acik = null; tut = null;
    if (t.kapan) t.kapan();
    govde.innerHTML = ''; serit.innerHTML = '';
    document.documentElement.classList.remove('masada', 'elde', 'insada');
    A.gonder(ad, 'kapandi', { sessiz: !!sessiz });
    if (A.gostergeSerit) A.gostergeSerit();
    yaziAyar();
  };
  A.guncelle = function (ad, veri) { const t = A.ekranlar[ad]; if (t && A.acik === ad && t.guncelle) { t.guncelle(veri); A.tazele(); } };

  A.tazele = function () {
    const t = A.ekranlar[A.acik]; if (!t) return;
    const s = govde.firstChild;
    const kayan = [...s.querySelectorAll('[data-kay]')].map(x => [x.dataset.kay, x.scrollTop]);
    s.innerHTML = t.ciz();
    kayan.forEach(([k, y]) => { const x = s.querySelector('[data-kay="' + k + '"]'); if (x) x.scrollTop = y; });
    const g = s.querySelector('[data-gor]'); if (g) g.scrollIntoView({ block: 'nearest' });
    A.seritCiz(t.tuslar ? t.tuslar() : []);
    if (t.ciz2) t.ciz2(s);
    yaziAyar();
  };
  A.govde = () => govde.firstChild;

  /* tuslar: [{k:['ArrowUp','ArrowDown'], e:'Seç', tut:ms, kapali:true}] */
  A.seritCiz = function (l, ek) {
    A.tusBildir(l.filter(x => x && !x.kapali).flatMap(x => x.k).concat(ek || []));
    serit.innerHTML = l.filter(Boolean).filter(x => !x.kapali).map(x =>
      '<span class="is">' + x.k.map(k => '<button class="tus' + (x.tut ? ' tut' : '') + '" data-tus="' + A.e(k) + '"><i>' + A.e(x.y || capi(k)) + '</i></button>').join('') +
      '<span>' + A.e(x.e) + (x.tut ? ' <span class="tut-not">(basılı tut)</span>' : '') + '</span></span>').join('');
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
  A.tus = function (k, basili) {
    const kk = k.length === 1 ? k.toLocaleLowerCase('tr') : k;
    if (!basili) { tutBirak(kk); const t0 = A.ekranlar[A.acik]; if (t0 && t0.birak) t0.birak(kk); return false; }
    const t = A.ekranlar[A.acik];
    if (!t) return A.gostergeTus ? A.gostergeTus(kk) : false;
    const x = t.tuslar && t.tuslar().find(y => y && y.tut && !y.kapali && y.k.includes(kk));
    if (x) { tutBasla(x); return true; }
    const ham = t.yaziyor && t.yaziyor() ? k : kk;
    if (t.tus(ham)) { if (A.acik) A.tazele(); return true; }
    if (kk === 'Backspace' || kk === 'Escape') { A.kapat(); return true; }
    return false;
  };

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
  A.olcek = (w, h) => { document.documentElement.style.fontSize = Math.min(w / 192, h / 108) + 'px'; };
})();
