import path from 'node:path';
import { launchChrome, Page, sleep, startServer } from './cdp.mjs';
const ORIGIN = 'http://127.0.0.1:8765';
const server = await startServer(process.env.QA_BUILD || 'E:/museum-project-kfs/build/web', 8765);
const chrome = await launchChrome(+(process.env.QA_PORT || 9333), path.resolve(process.env.QA_GPU === '1' ? 'profile-dbg-gpu' : 'profile-dbg'));
const frames = (page, ms) => page.eval(`new Promise(r => { const d = []; let last = performance.now(); const t0 = last;
  function f(t) { d.push(t - last); last = t; if (t - t0 < ${ms}) requestAnimationFrame(f); else {
  d.shift(); d.sort((a, b) => a - b); const q = (p) => d[Math.min(d.length - 1, Math.floor(d.length * p))];
  r({ fps: Math.round(1000 * d.length / ${ms}), p50: +q(0.5).toFixed(1), p95: +q(0.95).toFixed(1) }); } }
  requestAnimationFrame(f); })`);
const statText = (page) => page.eval(`(() => { for (const n of document.querySelectorAll('flt-semantics')) { const t = (n.getAttribute('aria-label')||n.textContent||''); if (/ms|ملّي/.test(t) && t.length < 40) return t; } return null; })()`);
try {
  const page = await Page.open(+(process.env.QA_PORT || 9333));
  const [w, h] = (process.argv[2] || '390x844').split('x').map(Number);
  await page.viewport(w, h, { mobile: w < 600, touch: w < 1000 });
  await page.resetStorage(ORIGIN, { 'settings.language': 'en', 'settings.themePreference': 'midnight', 'onboarding.completed': true, ...(process.argv[3] === 'rt' ? { 'settings.reduceTransparency': true } : {}) });
  await page.openApp(`${ORIGIN}/design-system/viewer`, 3500);
  await page.enableSemantics(); await sleep(500);
  const auto = await page.find('Auto-rotate', { contains: true });
  console.log('auto node', JSON.stringify(auto));
  console.log('webgl', await page.eval(`(() => { const gl = document.createElement('canvas').getContext('webgl2'); const e = gl.getExtension('WEBGL_debug_renderer_info'); return gl.getParameter(e.UNMASKED_RENDERER_WEBGL); })()`));
  for (const rate of [1, 4]) {
    await page.send('Emulation.setCPUThrottlingRate', { rate });
    console.log(`rate ${rate} idle`, JSON.stringify(await frames(page, 3000)));
  }
  await page.send('Emulation.setCPUThrottlingRate', { rate: 1 });
  const a = await page.screenshot(path.resolve('dbg_p0.png'));
  await page.click(auto.x, auto.y); await sleep(3500);
  const b = await page.screenshot(path.resolve('dbg_p1.png'));
  console.log('auto-rotate visibly running', a !== b);
  for (const rate of [1, 2, 4, 6]) {
    await page.send('Emulation.setCPUThrottlingRate', { rate });
    await sleep(500);
    console.log(`rate ${rate} auto-rotate`, JSON.stringify(await frames(page, 4000)));
  }
  await page.send('Emulation.setCPUThrottlingRate', { rate: 1 });
  // scroll the stats into view and read the CPU render time
  await page.eval('window.scrollTo(0, 0)');
  console.log('stat', await statText(page));
  await page.close();
} finally { chrome.kill(); server.close(); }
