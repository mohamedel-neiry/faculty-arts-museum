import path from 'node:path';
import { launchChrome, Page, sleep, startServer } from './cdp.mjs';
const ORIGIN = 'http://127.0.0.1:8765';
const server = await startServer('E:/museum-project-kfs/build/web', 8765);
const chrome = await launchChrome(9333, path.resolve('profile-dbg'));
const lang = process.argv[2] || 'ar', route = process.argv[3] || '/design-system/viewer', w = +(process.argv[4] || 1440), h = +(process.argv[5] || 900);
try {
  const page = await Page.open(9333);
  await page.viewport(w, h, { mobile: w < 600, touch: w < 1000 });
  await page.resetStorage(ORIGIN, { 'settings.language': lang, 'settings.themePreference': 'dark', 'onboarding.completed': true });
  await page.openApp(`${ORIGIN}${route}`, 3000);
  await page.enableSemantics();
  await sleep(500);
  const out = await page.eval(`(() => {
    const want = ${JSON.stringify(process.argv[6] || 'ثلاثي الأبعاد')};
    const res = [];
    for (const n of document.querySelectorAll('flt-semantics')) {
      const lab = (n.getAttribute('aria-label') || n.textContent || '').replace(/\\s+/g,' ').trim();
      if (!lab.includes(want) && !lab.includes('3D')) continue;
      const chain = [];
      let e = n; let d = 0;
      while (e && e.tagName === 'FLT-SEMANTICS' && d < 12) { const r = e.getBoundingClientRect(); chain.push([e.id || '', e.style.transform || '', e.style.left, e.style.top, Math.round(r.left), Math.round(r.width)].join('|')); e = e.parentElement && e.parentElement.closest('flt-semantics'); d++; }
      const r = n.getBoundingClientRect();
      res.push({ lab: lab.slice(0, 50), role: n.getAttribute('role'), rect: [Math.round(r.left), Math.round(r.top), Math.round(r.width), Math.round(r.height)], chain });
    }
    return res;
  })()`);
  console.log(JSON.stringify(out, null, 1));
  await page.close();
} finally { chrome.kill(); server.close(); }
