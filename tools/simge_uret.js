// Harita simgelerini arayüzün kendi piktogramlarından üretir: node tools/simge_uret.js (CHROME ve playwright gerekir)
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
const KOK = path.join(__dirname, '..', 'resources', '[exo]', 'arayuz'), CIK = path.join(KOK, 'harita', 'simge');
const S = { polis: ['yildiz', '#1f5fd0'], hastane: ['arti', '#d9372c'], taksi: ['taksi', '#e0a100'], tamir: ['alet', '#6b7680'], yemek: ['yemek', '#d8622a'], pizza: ['pizza', '#d8622a'], silah: ['tabanca', '#3c444b'], benzin: ['yakit', '#2f8f5b'], ev: ['anahtar', '#2f8f5b'], hal: ['cuval', '#9a6b2f'], yuk: ['kamyon', '#9a6b2f'], is: ['pin', '#7a4fc0'] };
(async () => {
  const b = await chromium.launch({ executablePath: process.env.CHROME, args: ['--no-sandbox'] }), p = await b.newPage({ viewport: { width: 64, height: 64 } });
  fs.mkdirSync(CIK, { recursive: true });
  await p.setContent('<style>*{margin:0}body{width:64px;height:64px}svg{display:block}</style><div id="arayuz"></div>');
  await p.addScriptTag({ content: 'window.Arayuz=window.Arayuz||{}' }); await p.addScriptTag({ path: path.join(KOK, 'ui/js/ikonlar.js') });
  const cek = async (ad, svg) => { await p.evaluate(s => { document.getElementById('arayuz').innerHTML = s; }, svg); await p.screenshot({ path: path.join(CIK, ad + '.png'), omitBackground: true }); };
  for (const [ad, [ik, renk]] of Object.entries(S)) {
    const ic = await p.evaluate(ik => { const d = document.createElement('div'); d.innerHTML = Arayuz.ikon(ik); return d.querySelector('svg').innerHTML; }, ik);
    await cek(ad, '<svg width="64" height="64" viewBox="0 0 64 64"><rect x="4" y="4" width="56" height="56" rx="15" fill="#0b0d0f"/><rect x="7.500" y="7.500" width="49" height="49" rx="12" fill="' + renk + '"/><g transform="translate(16 16)" fill="#fff" color="#fff">' + ic + '</g></svg>');
  }
  await cek('ben', '<svg width="64" height="64" viewBox="0 0 64 64"><path d="M32 5L54 56 32 45 10 56z" fill="#fff" stroke="#0b0d0f" stroke-width="5" stroke-linejoin="round"/></svg>');
  await cek('hedef', '<svg width="64" height="64" viewBox="0 0 64 64"><circle cx="32" cy="32" r="25" fill="#0b0d0f"/><circle cx="32" cy="32" r="21" fill="#fff"/><circle cx="32" cy="32" r="12" fill="#2f7be0"/></svg>');
  await cek('kuzey', '<svg width="64" height="64" viewBox="0 0 64 64"><circle cx="32" cy="32" r="25" fill="#0b0d0f"/><path d="M32 11l11 34-11-7-11 7z" fill="#fff"/></svg>');
  await b.close();
})();
