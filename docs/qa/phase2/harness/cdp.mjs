// Minimal Chrome DevTools Protocol helpers for driving the Flutter web build.
import { spawn } from 'node:child_process';
import fs from 'node:fs';
import http from 'node:http';
import path from 'node:path';
import zlib from 'node:zlib';

export const CHROME = 'C:/Program Files/Google/Chrome/Application/chrome.exe';
export const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

// ---------------------------------------------------------------- server
export function startServer(root, port) {
  const types = {
    '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.mjs': 'text/javascript',
    '.json': 'application/json', '.wasm': 'application/wasm', '.png': 'image/png', '.ttf': 'font/ttf',
    '.otf': 'font/otf', '.frag': 'application/octet-stream', '.bin': 'application/octet-stream',
    '.glb': 'model/gltf-binary', '.symbols': 'text/plain',
  };
  const base = path.resolve(root);
  const server = http.createServer((req, res) => {
    const p = decodeURIComponent(new URL(req.url, 'http://x').pathname);
    if (p === '/qa-blank') {
      res.writeHead(200, { 'Content-Type': 'text/html' });
      res.end('<!DOCTYPE html><title>qa</title>');
      return;
    }
    let f = path.resolve(base, '.' + p);
    if (!f.startsWith(base) || !fs.existsSync(f) || fs.statSync(f).isDirectory()) f = path.join(base, 'index.html');
    if (!fs.existsSync(f)) { res.writeHead(404); res.end(); return; }
    res.writeHead(200, { 'Content-Type': types[path.extname(f)] || 'application/octet-stream' });
    fs.createReadStream(f).pipe(res);
  });
  return new Promise((resolve) => server.listen(port, '127.0.0.1', () => resolve(server)));
}

// ---------------------------------------------------------------- chrome
export async function launchChrome(port, profileDir) {
  fs.rmSync(profileDir, { recursive: true, force: true });
  const proc = spawn(CHROME, [
    '--headless=new', `--remote-debugging-port=${port}`, `--user-data-dir=${profileDir}`,
    '--no-first-run', '--no-default-browser-check', '--hide-scrollbars', '--mute-audio',
    ...(process.env.QA_GPU === '1' ? ['--use-angle=d3d11', '--enable-gpu', '--ignore-gpu-blocklist'] : ['--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist']),
    '--window-size=1440,900', 'about:blank',
  ], { stdio: 'ignore' });
  for (let i = 0; i < 100; i++) {
    try {
      const v = await getJson(`http://127.0.0.1:${port}/json/version`);
      if (v.webSocketDebuggerUrl) return proc;
    } catch { /* not ready */ }
    await sleep(200);
  }
  throw new Error('chrome did not start');
}

function getJson(url, method = 'GET') {
  return new Promise((resolve, reject) => {
    const req = http.request(url, { method }, (res) => {
      let data = '';
      res.on('data', (c) => (data += c));
      res.on('end', () => { try { resolve(JSON.parse(data)); } catch (e) { reject(e); } });
    });
    req.on('error', reject);
    req.end();
  });
}

export class Page {
  static async open(port) {
    const target = await getJson(`http://127.0.0.1:${port}/json/new?about:blank`, 'PUT');
    const page = new Page(target.webSocketDebuggerUrl, port, target.id);
    await page.connected;
    await page.send('Page.enable');
    await page.send('Runtime.enable');
    await page.send('Log.enable');
    await page.send('Page.addScriptToEvaluateOnNewDocument', {
      source: "window.__ff=false;window.__ffAt=null;window.addEventListener('flutter-first-frame',()=>{window.__ff=true;window.__ffAt=performance.now();});",
    });
    return page;
  }

  constructor(wsUrl, port, id) {
    this.port = port; this.id = id; this.nextId = 1; this.pending = new Map(); this.listeners = [];
    this.errors = [];
    this.ws = new WebSocket(wsUrl);
    this.connected = new Promise((r) => this.ws.addEventListener('open', r));
    this.ws.addEventListener('message', (ev) => {
      const msg = JSON.parse(ev.data);
      if (msg.id && this.pending.has(msg.id)) {
        const { resolve, reject } = this.pending.get(msg.id);
        this.pending.delete(msg.id);
        msg.error ? reject(new Error(`${msg.error.message}`)) : resolve(msg.result);
      } else if (msg.method) {
        if (msg.method === 'Runtime.exceptionThrown') {
          this.errors.push('exception: ' + (msg.params.exceptionDetails?.exception?.description || msg.params.exceptionDetails?.text));
        } else if (msg.method === 'Runtime.consoleAPICalled' && msg.params.type === 'error') {
          this.errors.push('console.error: ' + msg.params.args.map((a) => a.value ?? a.description).join(' '));
        } else if (msg.method === 'Log.entryAdded' && msg.params.entry.level === 'error') {
          this.errors.push('log: ' + msg.params.entry.text + ' ' + (msg.params.entry.url || ''));
        }
        for (const l of this.listeners) l(msg);
      }
    });
  }

  send(method, params = {}) {
    const id = this.nextId++;
    this.ws.send(JSON.stringify({ id, method, params }));
    return new Promise((resolve, reject) => {
      this.pending.set(id, { resolve, reject });
      setTimeout(() => {
        if (this.pending.has(id)) { this.pending.delete(id); reject(new Error(`timeout ${method}`)); }
      }, 60000);
    });
  }

  async eval(expression) {
    const r = await this.send('Runtime.evaluate', { expression, awaitPromise: true, returnByValue: true });
    if (r.exceptionDetails) throw new Error('eval failed: ' + (r.exceptionDetails.exception?.description || r.exceptionDetails.text));
    return r.result.value;
  }

  async viewport(width, height, { mobile = false, touch = false } = {}) {
    await this.send('Emulation.setDeviceMetricsOverride', { width, height, deviceScaleFactor: 1, mobile });
    await this.send('Emulation.setTouchEmulationEnabled', touch ? { enabled: true, maxTouchPoints: 5 } : { enabled: false });
  }

  /** Emulates the OS media features (one call sets both, as CDP replaces the list). */
  async media({ reducedMotion = false, colorScheme = 'light' } = {}) {
    await this.send('Emulation.setEmulatedMedia', { features: [
      { name: 'prefers-reduced-motion', value: reducedMotion ? 'reduce' : 'no-preference' },
      { name: 'prefers-color-scheme', value: colorScheme },
    ] });
  }

  async reducedMotion(on) { await this.media({ reducedMotion: on }); }

  async navigate(url) {
    await this.send('Page.navigate', { url });
  }

  /** Clears storage of the origin, applies [items] (values JSON-encoded as the app stores them). */
  async resetStorage(origin, items = {}) {
    await this.navigate(`${origin}/qa-blank`);
    await this.waitFor('document.readyState === "complete" && location.pathname === "/qa-blank"', 15000);
    const body = Object.entries(items).map(([k, v]) => `localStorage.setItem(${JSON.stringify(k)}, ${JSON.stringify(JSON.stringify(v))});`).join('');
    await this.eval(`localStorage.clear(); ${body} true`);
  }

  async waitFor(expression, timeout = 30000, interval = 150) {
    const start = Date.now();
    while (Date.now() - start < timeout) {
      try { if (await this.eval(`!!(${expression})`)) return true; } catch { /* page navigating */ }
      await sleep(interval);
    }
    throw new Error(`waitFor timed out: ${expression}`);
  }

  async openApp(url, settle = 1500) {
    await this.navigate(url);
    await this.waitFor('window.__ff === true', 60000);
    await sleep(settle);
  }

  async path() { return this.eval('location.pathname'); }

  async enableSemantics() {
    const ok = await this.eval(`(() => { const p = document.querySelector('flt-semantics-placeholder'); if (!p) return false; p.click(); return true; })()`);
    await sleep(400);
    return ok;
  }

  /** Finds a semantics node by exact aria-label or text (first match); returns its centre. */
  async find(label, { contains = false } = {}) {
    return this.eval(`(() => {
      const want = ${JSON.stringify(label)};
      const nodes = [...document.querySelectorAll('flt-semantics, [role], [aria-label]')];
      const norm = (s) => (s || '').replace(/\\s+/g, ' ').trim();
      const match = (s) => ${contains} ? norm(s).includes(want) : norm(s) === want;
      // The most specific match: the smallest visible node.
      let best = null;
      for (const n of nodes) {
        const label = n.getAttribute('aria-label');
        // Leaf text for exact matches; any node's full text when matching by
        // containment (the smallest match wins, so containers lose to leaves).
        const text = n.childElementCount === 0 || ${contains} ? n.textContent : '';
        if (match(label) || match(text)) {
          const r = n.getBoundingClientRect();
          if (r.width > 0 && r.height > 0 && (!best || r.width * r.height < best.w * best.h)) best = { x: r.left + r.width / 2, y: r.top + r.height / 2, w: r.width, h: r.height };
        }
      }
      return best;
    })()`);
  }

  async texts() {
    return this.eval(`[...document.querySelectorAll('flt-semantics, [aria-label]')].map(n => (n.getAttribute('aria-label') || (n.childElementCount === 0 ? n.textContent : '') || '').trim()).filter(Boolean)`);
  }

  async hasText(label, contains = true) { return (await this.find(label, { contains })) !== null; }

  async click(x, y) {
    await this.send('Input.dispatchMouseEvent', { type: 'mouseMoved', x, y });
    await this.send('Input.dispatchMouseEvent', { type: 'mousePressed', x, y, button: 'left', buttons: 1, clickCount: 1 });
    await sleep(40);
    await this.send('Input.dispatchMouseEvent', { type: 'mouseReleased', x, y, button: 'left', buttons: 0, clickCount: 1 });
  }

  async clickLabel(label, opts) {
    const p = await this.find(label, opts);
    if (!p) throw new Error(`no semantics node "${label}"`);
    await this.click(p.x, p.y);
    return p;
  }

  async drag(x1, y1, x2, y2, steps = 16) {
    await this.send('Input.dispatchMouseEvent', { type: 'mouseMoved', x: x1, y: y1 });
    await this.send('Input.dispatchMouseEvent', { type: 'mousePressed', x: x1, y: y1, button: 'left', buttons: 1, clickCount: 1 });
    for (let i = 1; i <= steps; i++) {
      const x = x1 + ((x2 - x1) * i) / steps;
      const y = y1 + ((y2 - y1) * i) / steps;
      await this.send('Input.dispatchMouseEvent', { type: 'mouseMoved', x, y, button: 'left', buttons: 1 });
      await sleep(16);
    }
    await this.send('Input.dispatchMouseEvent', { type: 'mouseReleased', x: x2, y: y2, button: 'left', buttons: 0, clickCount: 1 });
  }

  /** One-finger touch drag (touch events, as a phone or tablet sends them). */
  async touchDrag(x1, y1, x2, y2, steps = 16) {
    await this.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x: x1, y: y1, id: 1 }] });
    for (let i = 1; i <= steps; i++) {
      await this.send('Input.dispatchTouchEvent', { type: 'touchMove', touchPoints: [{ x: x1 + ((x2 - x1) * i) / steps, y: y1 + ((y2 - y1) * i) / steps, id: 1 }] });
      await sleep(16);
    }
    await this.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
  }

  /** Two-finger pinch centred on (cx, cy): the finger gap goes from [from] to [to] px. */
  async pinch(cx, cy, from, to, steps = 14) {
    const pts = (gap) => [{ x: cx - gap / 2, y: cy, id: 1 }, { x: cx + gap / 2, y: cy, id: 2 }];
    await this.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: pts(from) });
    for (let i = 1; i <= steps; i++) {
      await this.send('Input.dispatchTouchEvent', { type: 'touchMove', touchPoints: pts(from + ((to - from) * i) / steps) });
      await sleep(16);
    }
    await this.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
  }

  async wheel(x, y, deltaY, ctrl = false) {
    await this.send('Input.dispatchMouseEvent', { type: 'mouseWheel', x, y, deltaX: 0, deltaY, modifiers: ctrl ? 2 : 0 });
  }

  async key(key, code, keyCode) {
    await this.send('Input.dispatchKeyEvent', { type: 'rawKeyDown', key, code, windowsVirtualKeyCode: keyCode });
    await this.send('Input.dispatchKeyEvent', { type: 'keyUp', key, code, windowsVirtualKeyCode: keyCode });
  }

  async screenshot(file) {
    const r = await this.send('Page.captureScreenshot', { format: 'png' });
    fs.mkdirSync(path.dirname(file), { recursive: true });
    fs.writeFileSync(file, Buffer.from(r.data, 'base64'));
    return r.data;
  }

  /** Reads the colour of one device pixel from a real screenshot: [r, g, b]. */
  async pixel(x, y) {
    const r = await this.send('Page.captureScreenshot', { format: 'png', clip: { x, y, width: 1, height: 1, scale: 1 } });
    const png = Buffer.from(r.data, 'base64');
    let off = 8; const idat = []; let colorType = 6;
    while (off < png.length) {
      const len = png.readUInt32BE(off); const type = png.toString('ascii', off + 4, off + 8);
      const data = png.subarray(off + 8, off + 8 + len);
      if (type === 'IHDR') colorType = data[9];
      if (type === 'IDAT') idat.push(data);
      off += 12 + len;
    }
    const raw = zlib.inflateSync(Buffer.concat(idat));
    // One pixel per row: the filter byte is followed by the pixel itself
    // (filters 0 and 1 leave a lone first pixel unchanged).
    return [raw[1], raw[2], raw[3]];
  }

  async close() {
    try { this.ws.close(); } catch { /* ignore */ }
    try { await getJson(`http://127.0.0.1:${this.port}/json/close/${this.id}`); } catch { /* ignore */ }
  }
}
