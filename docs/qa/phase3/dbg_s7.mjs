import path from 'node:path';
import { launchChrome, Page, sleep, startServer } from './cdp.mjs';
const PORT = 8771, DBG = 9339, ORIGIN = `http://127.0.0.1:${PORT}`;
const server = await startServer('E:/museum-project-kfs/build/web', PORT);
const chrome = await launchChrome(DBG, path.resolve('profile_dbg3'));
const HOOK = `(()=>{window.__h=[];for(const k of ['pushState','replaceState']){const o=history[k].bind(history);history[k]=(s,t,u)=>{window.__h.push(performance.now().toFixed(0)+' '+k+' '+decodeURIComponent(u));return o(s,t,u)}};addEventListener('popstate',()=>window.__h.push(performance.now().toFixed(0)+' popstate '+decodeURIComponent(location.href)))})()`;
try {
  const page = await Page.open(DBG);
  await page.viewport(1440, 900);
  await page.resetStorage(ORIGIN, { 'settings.language': 'ar', 'settings.themePreference': 'light', 'onboarding.completed': true });
  for (let i = 0; i < 4; i++) {
    await page.openApp(`${ORIGIN}/`, 1600);
    await page.enableSemantics();
    let s = Date.now(); while (Date.now() - s < 12000 && !(await page.hasText('ابحث في القطع'))) await sleep(250);
    await page.clickLabel('ابحث في القطع', { contains: true });
    s = Date.now(); while (Date.now() - s < 8000 && !(await page.hasText('ابحث في المجموعة'))) await sleep(200);
    await sleep(600);
    await page.eval(HOOK);
    const a = await page.eval('performance.now().toFixed(0)');
    await page.send('Input.insertText', { text: 'سيرابيس' });
    const b = await page.eval('performance.now().toFixed(0)');
    await sleep(120);
    const t = await page.find('المعبود سيرابيس', { contains: true });
    const c = await page.eval('performance.now().toFixed(0)');
    await page.click(t.x, t.y);
    await sleep(1600);
    console.log(i, 'typed', a, '->', b, 'click', c, JSON.stringify(t), '=>', await page.path(), await page.eval('JSON.stringify(window.__h)'));
  }
} finally { chrome.kill(); server.close(); }
