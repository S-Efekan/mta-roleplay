// ekranlar.lua'nın kaydettiği çağrıları gerçek arayuz sayfasında oynatır: node ekranlar.js kayit.json cikti-klasoru [en boy]
const { chromium } = require('playwright'), fs = require('fs'), path = require('path');
(async () => {
  const [, , kayit, cikti, en = 1600, boy = 900] = process.argv, k = JSON.parse(fs.readFileSync(kayit, 'utf8'));
  fs.mkdirSync(cikti, { recursive: true });
  const b = await chromium.launch({ executablePath: process.env.CHROME || undefined, args: ['--no-sandbox', '--allow-file-access-from-files'] });
  const s = await b.newPage({ viewport: { width: +en, height: +boy } }), hata = [];
  let ad = '';
  s.on('pageerror', e => hata.push(ad + ': ' + e.message));
  await s.goto('file://' + path.resolve(__dirname, '../../resources/[exo]/arayuz/ui/index.html'));
  await s.addStyleTag({ content: 'body{background:#7f8b8f!important}' });
  await s.waitForTimeout(400);
  const cek = async () => { if (!ad) return; await s.waitForTimeout(350); await s.screenshot({ path: path.join(cikti, ad + '.png') }); };
  for (const [is, a] of k) {
    if (is === '#') { await cek(); ad = a[0]; continue; }
    if (!['ac', 'kapat', 'guncelle', 'bildirim', 'ayarla'].includes(is) && is !== 'sayfa') continue; // gösterge ve harita istemci/*.lua içinde işlenir
    if (is === 'kapat') await cek(), ad = '';
    if (is === 'sayfa') { // sekmeye basılmış gibi
      await s.evaluate(b => [...document.querySelectorAll('[data-e^="sayfa"]')].find(x => x.textContent.trim() === b).click(), a[0]);
      continue;
    }
    await s.evaluate(([is, a]) => window.Kopru(is, a), [is, a]).catch(e => hata.push(ad + ' ' + is + ': ' + e.message));
  }
  await cek();
  console.log(hata.length ? hata.join('\n') : 'tamam, sayfa hatası yok');
  await b.close();
  process.exit(hata.length ? 1 : 0);
})();
