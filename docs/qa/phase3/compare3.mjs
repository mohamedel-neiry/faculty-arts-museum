// Builds labelled side-by-side sheets: a Google Stitch mockup (design
// reference) next to a genuine screenshot of the running Flutter Web build.
// Usage: node compare.mjs   (after run_qa.mjs has produced the screenshots)
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { launchChrome, Page, sleep, startServer } from './cdp.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const ROOT = 'E:/museum-project-kfs';
const OUT = `${ROOT}/docs/screenshots/phase3/stitch-vs-flutter`;
const PORT = 8767;
const DEBUG_PORT = 9335;

const pairs = JSON.parse(fs.readFileSync(path.join(here, 'compare3_pairs.json'), 'utf8'));

fs.mkdirSync(OUT, { recursive: true });
const server = await startServer(ROOT, PORT);
const chrome = await launchChrome(DEBUG_PORT, path.join(here, 'profile-compare3'));
const made = [];
try {
  const page = await Page.open(DEBUG_PORT);
  for (const [i, p] of pairs.entries()) {
    const stitch = `/design/stitch/phase3/screens/${p.stitch}.png`;
    const flutter = `/docs/screenshots/phase3/${p.flutter}.png`;
    if (!fs.existsSync(ROOT + stitch) || !fs.existsSync(ROOT + flutter)) { console.log('skip (missing)', p.stitch, p.flutter); continue; }
    const html = `<!DOCTYPE html><meta charset="utf-8"><style>
      body{margin:0;background:#1d1f1e;font:14px/1.4 system-ui,sans-serif;color:#eee}
      .row{display:flex;gap:24px;padding:24px;align-items:flex-start}
      figure{margin:0;display:flex;flex-direction:column;gap:10px}
      img{height:${p.height || 640}px;border:1px solid #555;border-radius:6px;display:block}
      figcaption b{display:block;font-size:15px}
      h1{font-size:16px;margin:20px 24px 0;font-weight:600}
    </style><h1>${p.title}</h1><div class="row">
      <figure><img src="${stitch}"><figcaption><b>Google Stitch mockup — design reference</b>${p.stitch} · ${p.stitchNote || ''}</figcaption></figure>
      <figure><img src="${flutter}"><figcaption><b>Flutter Web — genuine screenshot of the running build</b>${p.flutter}.png</figcaption></figure>
    </div>`;
    const file = `qa-compare3-${i}.html`;
    fs.writeFileSync(path.join(ROOT, 'build', file), html);
    await page.viewport(2400, 1200);
    await page.navigate(`http://127.0.0.1:${PORT}/build/${file}`);
    await page.waitFor('document.readyState === "complete" && [...document.images].every(i => i.complete && i.naturalWidth > 0)', 15000);
    await sleep(200);
    const size = await page.eval('({w: Math.ceil(document.querySelector(".row").scrollWidth), h: Math.ceil(document.body.scrollHeight)})');
    const r = await page.send('Page.captureScreenshot', { format: 'png', clip: { x: 0, y: 0, width: size.w, height: size.h, scale: 1 } });
    const name = `${String(i + 1).padStart(2, '0')}-${p.name}.png`;
    fs.writeFileSync(path.join(OUT, name), Buffer.from(r.data, 'base64'));
    fs.rmSync(path.join(ROOT, 'build', file));
    made.push(name);
    console.log('made', name);
  }
  await page.close();
} finally {
  chrome.kill();
  server.close();
}
console.log(`${made.length} comparison sheets`);
