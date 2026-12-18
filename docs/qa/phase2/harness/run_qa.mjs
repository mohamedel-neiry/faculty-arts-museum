// Drives the Flutter web release build in headless Chrome and records
// genuine screenshots and checks. Usage: node run_qa.mjs [scenario ...]
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { launchChrome, Page, sleep, startServer } from './cdp.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const BUILD = 'E:/museum-project-kfs/build/web';
const SHOTS = 'E:/museum-project-kfs/docs/screenshots/phase2';
const PORT = 8765;
const DEBUG_PORT = 9333;
const ORIGIN = `http://127.0.0.1:${PORT}`;
const report = { started: new Date().toISOString(), checks: [], screenshots: [], errors: [], metrics: {} };

const AR = 'ar', EN = 'en';
const SIZES = { desktop: [1440, 900], laptop: [1280, 800], tablet: [768, 1024], mobile: [390, 844], small: [360, 640] };

function check(name, ok, detail = '') {
  report.checks.push({ name, ok: !!ok, detail });
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${detail ? '  — ' + detail : ''}`);
}

async function shot(page, name) {
  const file = path.join(SHOTS, `${name}.png`);
  const data = await page.screenshot(file);
  report.screenshots.push(`${name}.png`);
  return data;
}

function settings({ lang = AR, theme = 'light', onboarded = true, reduceMotion = false, reduceTransparency = false } = {}) {
  const s = { 'settings.language': lang, 'settings.themePreference': theme };
  if (onboarded) s['onboarding.completed'] = true;
  if (reduceMotion) s['settings.reduceMotion'] = true;
  if (reduceTransparency) s['settings.reduceTransparency'] = true;
  return s;
}

async function fresh(page, size, opts = {}, items = settings()) {
  const [w, h] = SIZES[size];
  await page.viewport(w, h, { mobile: size === 'mobile' || size === 'small', touch: opts.touch ?? false });
  await page.media({ reducedMotion: opts.reducedMotion ?? false, colorScheme: opts.colorScheme ?? 'light' });
  await page.resetStorage(ORIGIN, items);
}

const hex = ([r, g, b]) => '#' + [r, g, b].map((v) => v.toString(16).padStart(2, '0')).join('').toUpperCase();
const lum = ([r, g, b]) => (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255;

// ------------------------------------------------------------------ scenarios
const scenarios = {
  // First visit: splash -> onboarding -> home, persisted; reload skips onboarding.
  async firstVisit(page) {
    await fresh(page, 'desktop', {}, { 'settings.themePreference': 'light' });
    await page.navigate(`${ORIGIN}/`);
    await page.waitFor('window.__ff === true', 60000);
    report.metrics.firstFrameMs = await page.eval('window.__ffAt');
    await sleep(700);
    check('first visit opens the splash', (await page.path()) === '/splash', await page.path());
    await shot(page, '01-splash-desktop-ar-light');
    await page.waitFor('location.pathname === "/welcome"', 15000);
    await sleep(1400);
    check('first visit continues to onboarding', (await page.path()) === '/welcome');
    await page.enableSemantics();
    await shot(page, '02-onboarding-1-desktop-ar-light');
    await page.clickLabel('متابعة');
    await sleep(1300);
    await shot(page, '03-onboarding-2-desktop-ar-light');
    await page.clickLabel('متابعة');
    await sleep(2500);
    check('onboarding step 3 shows the preview-model label', await page.hasText('نموذج معاينة'));
    await shot(page, '04-onboarding-3-desktop-ar-light-3d');
    await page.clickLabel('ابدأ الجولة');
    await sleep(1500);
    check('finishing onboarding opens the start page', (await page.path()) === '/', await page.path());
    check('onboarding completion is saved', (await page.eval('localStorage.getItem("onboarding.completed")')) === 'true');
    await shot(page, '05-home-desktop-ar-light');
    // Browser Back from the start page leaves the app (no splash/intro loop).
    await page.eval('history.back()');
    await sleep(1500);
    const back = await page.path();
    check('browser Back after onboarding does not return to /welcome or /splash', back !== '/welcome' && back !== '/splash', back);
    // Reload the root: splash, then straight home.
    await page.navigate(`${ORIGIN}/`);
    await page.waitFor('window.__ff === true', 60000);
    await page.waitFor('location.pathname === "/"', 15000);
    await sleep(800);
    check('returning visitor skips onboarding', (await page.path()) === '/');
    await page.navigate(`${ORIGIN}/welcome`);
    await page.waitFor('window.__ff === true', 60000);
    await sleep(2500);
    check('a finished visitor loading /welcome directly is taken home', (await page.path()) === '/', await page.path());
  },

  // The splash in the themes the Stitch mockups were drawn in.
  async splashes(page) {
    for (const [size, lang, theme, name] of [['desktop', AR, 'dark', '01b-splash-desktop-ar-dark'], ['mobile', EN, 'midnight', '01c-splash-mobile-en-midnight']]) {
      await fresh(page, size, { touch: size === 'mobile' }, settings({ lang, theme, onboarded: false }));
      await page.navigate(`${ORIGIN}/`);
      await page.waitFor('window.__ff === true', 60000);
      await sleep(500);
      check(`splash shows on a first visit (${size}, ${theme})`, (await page.path()) === '/splash');
      await shot(page, name);
    }
  },

  async skipOnboarding(page) {
    await fresh(page, 'mobile', { touch: true }, { 'settings.themePreference': 'dark', 'settings.language': 'en' });
    await page.openApp(`${ORIGIN}/welcome`, 1500);
    await page.enableSemantics();
    await shot(page, '06-onboarding-1-mobile-en-dark');
    await page.clickLabel('Continue');
    await sleep(1200);
    await shot(page, '07-onboarding-2-mobile-en-dark');
    await page.clickLabel('Skip');
    await sleep(1500);
    check('skip completes onboarding (mobile)', (await page.path()) === '/' && (await page.eval('localStorage.getItem("onboarding.completed")')) === 'true');
    await shot(page, '08-home-mobile-en-dark');
  },

  async onboardingMidnightMobile(page) {
    await fresh(page, 'mobile', { touch: true }, { 'settings.themePreference': 'midnight' });
    await page.openApp(`${ORIGIN}/welcome`, 1500);
    await page.enableSemantics();
    await page.clickLabel('متابعة'); await sleep(1100);
    await page.clickLabel('متابعة'); await sleep(2600);
    await shot(page, '09-onboarding-3-mobile-ar-midnight-3d');
    check('onboarding step 3 shows the full preview disclaimer', await page.hasText('ليس قطعة أثرية'));
    const stage = await page.find('عرض تفاعلي ثلاثي الأبعاد', { contains: true });
    if (stage) {
      const a = await page.screenshot(path.join(here, 'tmp_o0.png'));
      await page.touchDrag(stage.x + 70, stage.y, stage.x - 70, stage.y);
      await sleep(1200);
      const b = await shot(page, '09b-onboarding-3-touch-rotated');
      check('onboarding: a drag on the 3D model rotates it and stays on step 3', a !== b && (await page.hasText('ابدأ الجولة')));
    } else check('onboarding: 3D stage found', false);
  },

  async deepLink(page) {
    await fresh(page, 'mobile', {}, { 'settings.themePreference': 'light' });
    await page.openApp(`${ORIGIN}/artifacts/ART-0005`, 1200);
    check('QR deep link opens directly (no splash, no onboarding)', (await page.path()) === '/artifacts/ART-0005');
    await shot(page, '10-deeplink-artifact-mobile-ar-light');
    await page.openApp(`${ORIGIN}/design-system/unknown`, 1000);
    await page.enableSemantics();
    check('unknown design-system section shows not found', await page.hasText('الصفحة غير موجودة'));
  },

  async designSystemPages(page) {
    const combos = [
      ['foundations', 'desktop', AR, 'light'], ['foundations', 'desktop', EN, 'dark'], ['foundations', 'mobile', AR, 'midnight'],
      ['components', 'desktop', AR, 'midnight'], ['components', 'tablet', EN, 'light'], ['components', 'mobile', AR, 'dark'],
      ['motion', 'desktop', EN, 'light'], ['motion', 'laptop', AR, 'dark'],
      ['viewer', 'desktop', AR, 'dark'], ['viewer', 'tablet', AR, 'light'], ['viewer', 'mobile', EN, 'midnight'],
    ];
    let n = 11;
    for (const [section, size, lang, theme] of combos) {
      await fresh(page, size, {}, settings({ lang, theme }));
      await page.openApp(`${ORIGIN}/design-system/${section}`, 2600);
      const name = `${String(n++).padStart(2, '0')}-ds-${section}-${size}-${lang}-${theme}`;
      await shot(page, name);
      // A second screen further down the page.
      const [w, h] = SIZES[size];
      await page.wheel(w / 2, h / 2, h * 0.9);
      await sleep(1500);
      await shot(page, `${name}-scrolled`);
      check(`design system ${section} renders (${size}, ${lang}, ${theme})`, (await page.path()) === `/design-system/${section}`);
    }
  },

  async viewerInteractions(page) {
    await fresh(page, 'desktop', {}, settings({ lang: AR, theme: 'dark' }));
    await page.openApp(`${ORIGIN}/design-system/viewer`, 3000);
    await page.enableSemantics();
    const zoomIn = await page.find('تكبير');
    check('viewer controls are exposed to assistive technology', !!zoomIn);
    const stage = await page.find('عرض تفاعلي ثلاثي الأبعاد', { contains: true });
    check('viewer stage has a descriptive label', !!stage);
    const before = await shot(page, '30-viewer-before-desktop-ar-dark');
    if (stage) {
      await page.drag(stage.x - 120, stage.y, stage.x + 160, stage.y + 40);
      await sleep(1500);
    }
    const rotated = await shot(page, '31-viewer-rotated-desktop-ar-dark');
    check('dragging rotates the model (frame changed)', before !== rotated);
    if (zoomIn) { await page.click(zoomIn.x, zoomIn.y); await sleep(500); await page.click(zoomIn.x, zoomIn.y); await sleep(900); }
    const zoomed = await shot(page, '32-viewer-zoomed-desktop-ar-dark');
    check('zoom in changes the frame', zoomed !== rotated);
    if (stage) { await page.wheel(stage.x, stage.y, 400, true); await sleep(700); }
    const wheel = await shot(page, '33-viewer-ctrl-wheel-zoom-out');
    check('Ctrl + wheel zooms', wheel !== zoomed);
    const lighting = await page.find('الإضاءة', { contains: true });
    if (lighting) { await page.click(lighting.x, lighting.y); await sleep(900); }
    const raking = await shot(page, '34-viewer-raking-light-desktop-ar-dark');
    check('lighting preset switches (frame changed)', raking !== wheel);
    const reset = await page.find('إعادة ضبط العرض');
    if (reset) { await page.click(reset.x, reset.y); await sleep(1200); }
    await shot(page, '35-viewer-reset-desktop-ar-dark');
    // Keyboard: focus the stage then rotate with arrows.
    if (stage) { await page.click(stage.x, stage.y + 60); await sleep(300); }
    const k0 = await page.screenshot(path.join(here, 'tmp_k0.png'));
    for (let i = 0; i < 4; i++) { await page.key('ArrowRight', 'ArrowRight', 39); await sleep(60); }
    await sleep(500);
    const k1 = await shot(page, '36-viewer-keyboard-rotated');
    check('arrow keys rotate the model', k0 !== k1);
    const full = await page.find('ملء الشاشة');
    if (full) { await page.click(full.x, full.y); await sleep(1400); }
    await shot(page, '37-viewer-fullscreen-desktop-ar-dark');
    check('full-screen overlay opens', !!full && (await page.hasText('الخروج من ملء الشاشة')));
    // Frame rate while auto-rotating (headless, software GL: indicative only).
    const auto = await page.find('تدوير تلقائي', { contains: true });
    if (auto) { await page.click(auto.x, auto.y); await sleep(3000); }
    report.metrics.viewerRafPerSecondHeadless = await page.eval(`new Promise(r => { let n = 0; const t0 = performance.now(); function f() { n++; if (performance.now() - t0 < 3000) requestAnimationFrame(f); else r(Math.round(n / 3)); } requestAnimationFrame(f); })`);
  },

  async overlays(page) {
    await fresh(page, 'mobile', { touch: true }, settings({ lang: AR, theme: 'light' }));
    await page.openApp(`${ORIGIN}/design-system/components`, 2500);
    await page.enableSemantics();
    // Scroll until the button sits in the middle band (clear of the floating bars).
    for (let i = 0; i < 60; i++) {
      const n = await page.find('فتح نافذة تأكيد');
      if (n && n.y > 250 && n.y < 600) break;
      await page.wheel(195, 420, n && n.y <= 250 ? -150 : 300); await sleep(250);
    }
    const confirm = await page.find('فتح نافذة تأكيد');
    if (confirm) { await page.click(confirm.x, confirm.y); await sleep(900); }
    await shot(page, '40-confirm-dialog-mobile-ar-light');
    check('confirm dialog opens', await page.hasText('إعادة ضبط إعدادات العرض؟'));
    const cancel = await page.find('إلغاء');
    if (cancel) { await page.click(cancel.x, cancel.y); await sleep(700); }
    const sheet = await page.find('فتح ورقة سفلية');
    if (sheet) { await page.click(sheet.x, sheet.y); await sleep(1100); }
    await shot(page, '41-bottom-sheet-mobile-ar-light');
    check('bottom sheet opens', await page.hasText('خيارات العرض'));
  },

  async reducedModes(page) {
    // Operating-system reduced motion (emulated prefers-reduced-motion).
    await fresh(page, 'desktop', { reducedMotion: true }, settings({ lang: EN, theme: 'light' }));
    await page.openApp(`${ORIGIN}/design-system/motion`, 1500);
    await page.enableSemantics();
    const deviceOn = await page.hasText('Device setting: On');
    check('browser prefers-reduced-motion reaches the app (device setting On)', deviceOn, deviceOn ? '' : 'Flutter web did not report the media query');
    await shot(page, '50-motion-os-reduced-desktop-en-light');
    // App setting reduced motion.
    await fresh(page, 'desktop', {}, settings({ lang: EN, theme: 'light', reduceMotion: true }));
    await page.openApp(`${ORIGIN}/design-system/motion`, 1500);
    await page.enableSemantics();
    check('app reduce-motion setting is effective', await page.hasText('Movement is reduced now.'));
    await shot(page, '51-motion-app-reduced-desktop-en-light');
    // Reduce transparency.
    await fresh(page, 'desktop', {}, settings({ lang: AR, theme: 'dark', reduceTransparency: true }));
    await page.openApp(`${ORIGIN}/design-system/foundations`, 2000);
    await shot(page, '52-reduce-transparency-desktop-ar-dark');
  },

  // Touch: one-finger drag rotates, two-finger pinch zooms (tablet and phone).
  async touchViewer(page) {
    for (const [size, lang, theme, tag] of [['tablet', AR, 'light', '38'], ['mobile', EN, 'midnight', '39']]) {
      await fresh(page, size, { touch: true }, settings({ lang, theme }));
      await page.openApp(`${ORIGIN}/design-system/viewer`, 3000);
      await page.enableSemantics();
      const stage = await page.find(lang === AR ? 'عرض تفاعلي ثلاثي الأبعاد' : 'Interactive 3D view', { contains: true });
      check(`touch: viewer stage found (${size})`, !!stage);
      if (!stage) continue;
      const a = await page.screenshot(path.join(here, 'tmp_t0.png'));
      await page.touchDrag(stage.x - 90, stage.y, stage.x + 110, stage.y + 30);
      await sleep(1400);
      const b = await shot(page, `${tag}a-viewer-touch-rotated-${size}-${lang}-${theme}`);
      check(`touch: one-finger drag rotates the model (${size})`, a !== b);
      await page.pinch(stage.x, stage.y, 60, 220);
      await sleep(1000);
      const c = await shot(page, `${tag}b-viewer-pinch-zoomed-${size}-${lang}-${theme}`);
      check(`touch: pinch zooms the model (${size})`, b !== c);
      const scroll0 = await page.eval('window.scrollY');
      const before = await page.screenshot(path.join(here, 'tmp_t1.png'));
      await page.touchDrag(stage.x, stage.y + 60, stage.x, stage.y - 60);
      await sleep(1200);
      const tilted = await shot(page, `${tag}c-viewer-touch-tilted-${size}-${lang}-${theme}`);
      const stage2 = await page.find(lang === AR ? 'عرض تفاعلي ثلاثي الأبعاد' : 'Interactive 3D view', { contains: true });
      check(`touch: vertical drag on the stage tilts the model and does not scroll the page (${size})`, before !== tilted && stage2 && Math.abs(stage2.y - stage.y) < 2, stage2 ? `stage moved ${Math.round(stage2.y - stage.y)} px` : 'stage lost');
      // A swipe that starts below the stage must still scroll the page.
      const [vw, vh] = SIZES[size];
      const below = Math.min(vh - 140, stage2.y + stage2.h / 2 + 60);
      if (below > stage2.y + stage2.h / 2 + 10) {
        await page.touchDrag(vw / 2, below, vw / 2, below - 200);
        await sleep(1200);
        const stage3 = await page.find(lang === AR ? 'عرض تفاعلي ثلاثي الأبعاد' : 'Interactive 3D view', { contains: true });
        check(`touch: a swipe below the stage still scrolls the page (${size})`, !stage3 || stage3.y < stage2.y - 40, stage3 ? `stage moved ${Math.round(stage3.y - stage2.y)} px` : 'stage scrolled out of view');
        await shot(page, `${tag}d-viewer-page-scrolled-by-swipe-${size}-${lang}-${theme}`);
      } else check(`touch: room below the stage to swipe (${size})`, false, `stage bottom ${Math.round(stage2.y + stage2.h / 2)} of ${vh}`);
    }
  },

  // Each theme paints its own gallery wall; "System" follows the OS scheme.
  async themes(page) {
    const probe = async () => page.pixel(SIZES.desktop[0] - 6, SIZES.desktop[1] - 6);
    const colours = {};
    for (const theme of ['light', 'dark', 'midnight']) {
      await fresh(page, 'desktop', {}, settings({ lang: EN, theme }));
      await page.openApp(`${ORIGIN}/`, 2200);
      colours[theme] = await probe();
      await shot(page, `70-home-desktop-en-${theme}`);
    }
    for (const scheme of ['light', 'dark']) {
      await fresh(page, 'desktop', { colorScheme: scheme }, settings({ lang: EN, theme: 'system' }));
      await page.openApp(`${ORIGIN}/`, 2200);
      colours[`system-${scheme}`] = await probe();
      await shot(page, `71-home-desktop-en-system-os-${scheme}`);
    }
    report.metrics.backdropCornerColours = Object.fromEntries(Object.entries(colours).map(([k, v]) => [k, hex(v)]));
    check('light theme paints a light wall', lum(colours.light) > 0.75, hex(colours.light));
    check('dark theme paints a dark green wall', lum(colours.dark) < 0.2, hex(colours.dark));
    check('midnight is darker than dark', lum(colours.midnight) < lum(colours.dark), `${hex(colours.midnight)} < ${hex(colours.dark)}`);
    check('System theme follows OS light', hex(colours['system-light']) === hex(colours.light), hex(colours['system-light']));
    check('System theme follows OS dark', hex(colours['system-dark']) === hex(colours.dark), hex(colours['system-dark']));
  },

  // System theme follows a change of the OS scheme while the app is running.
  async systemThemeLive(page) {
    const probe = async () => hex(await page.pixel(SIZES.desktop[0] - 6, SIZES.desktop[1] - 6));
    await fresh(page, 'desktop', {}, settings({ lang: EN, theme: 'light' }));
    await page.openApp(`${ORIGIN}/`, 2000);
    const light = await probe();
    await fresh(page, 'desktop', {}, settings({ lang: EN, theme: 'dark' }));
    await page.openApp(`${ORIGIN}/`, 2000);
    const dark = await probe();
    await fresh(page, 'desktop', { colorScheme: 'light' }, settings({ lang: EN, theme: 'system' }));
    await page.openApp(`${ORIGIN}/`, 2000);
    const s0 = await probe();
    await page.media({ colorScheme: 'dark' });          // no reload
    await sleep(1600);
    const s1 = await probe();
    await shot(page, '72-system-theme-live-switched-to-dark');
    await page.media({ colorScheme: 'light' });
    await sleep(1600);
    const s2 = await probe();
    report.metrics.systemThemeLive = { light, dark, start: s0, afterOsDark: s1, afterOsLight: s2 };
    check('System theme starts light with an OS light scheme', s0 === light, s0);
    check('System theme turns dark live when the OS switches to dark', s1 === dark, s1);
    check('System theme turns light again live', s2 === light, s2);
  },

  // Real clicks on the real controls: navigation, theme, language, settings.
  async uiControls(page) {
    const probe = async () => hex(await page.pixel(SIZES.desktop[0] - 6, SIZES.desktop[1] - 6));
    const ls = (k) => page.eval(`localStorage.getItem(${JSON.stringify(k)})`);
    await fresh(page, 'desktop', {}, settings({ lang: EN, theme: 'light' }));
    await page.openApp(`${ORIGIN}/`, 2000);
    await page.enableSemantics();
    await page.clickLabel('Open the design system'); await sleep(1500);
    check('controls: start page opens the design system', (await page.path()) === '/design-system/foundations', await page.path());
    for (const [label, slug] of [['Components', 'components'], ['Motion', 'motion'], ['3D viewer', 'viewer'], ['Foundations', 'foundations']]) {
      await page.clickLabel(label); await sleep(1300);
      check(`controls: navigation rail opens ${label}`, (await page.path()) === `/design-system/${slug}`, await page.path());
    }
    const lightPx = await probe();
    await page.clickLabel('Dark'); await sleep(1400);
    const darkPx = await probe();
    check('controls: theme control switches to Dark and saves it', darkPx !== lightPx && (await ls('settings.themePreference')) === '"dark"', `${lightPx} -> ${darkPx}`);
    await page.clickLabel('Midnight'); await sleep(1400);
    const midPx = await probe();
    check('controls: theme control switches to Midnight and saves it', midPx !== darkPx && (await ls('settings.themePreference')) === '"midnight"', midPx);
    await shot(page, '73-controls-midnight-after-click');
    await page.clickLabel('Light'); await sleep(1400);
    check('controls: theme control returns to Light', (await probe()) === lightPx);
    await page.clickLabel('Change language', { contains: true }); await sleep(1400);
    check('controls: <html lang/dir> follow the language (ar/rtl)', (await page.eval('document.documentElement.lang + "/" + document.documentElement.dir')) === 'ar/rtl', await page.eval('document.documentElement.lang + "/" + document.documentElement.dir'));
    check('controls: language button switches to Arabic and saves it', (await ls('settings.language')) === '"ar"' && (await page.hasText('المكونات') || await page.hasText('المكوّنات')));
    await shot(page, '74-controls-after-language-switch-ar');
    await page.clickLabel('تغيير اللغة', { contains: true }); await sleep(1200);
    check('controls: <html lang/dir> return to en/ltr', (await page.eval('document.documentElement.lang + "/" + document.documentElement.dir')) === 'en/ltr', await page.eval('document.documentElement.lang + "/" + document.documentElement.dir'));
    await page.clickLabel('Display options'); await sleep(1200);
    check('controls: display options sheet opens', await page.hasText('Reduce motion'));
    await shot(page, '75-controls-display-options-sheet');
    await page.clickLabel('Reduce motion', { contains: true }); await sleep(800);
    check('controls: reduce-motion toggle saves the setting', (await ls('settings.reduceMotion')) === 'true', await ls('settings.reduceMotion'));
    await page.key('Escape', 'Escape', 27); await sleep(900);
    await page.clickLabel('Back to start'); await sleep(1400);
    check('controls: back to start returns home', (await page.path()) === '/', await page.path());
    await page.clickLabel('Replay the introduction'); await sleep(1500);
    check('controls: replay the introduction opens onboarding', (await page.path()) === '/welcome', await page.path());
    await page.clickLabel('Continue'); await sleep(1000);
    check('controls: onboarding Continue advances to step 2', await page.hasText('Explore archaeological artifacts'));
    await page.clickLabel('Back', { contains: false }).catch(() => null); await sleep(1000);
    await page.clickLabel('Skip'); await sleep(1400);
    check('controls: onboarding Skip returns home', (await page.path()) === '/', await page.path());
  },

  // A mid-range phone: 4x CPU slowdown, phone viewport, touch.
  async mobilePerf(page) {
    const frames = (ms) => page.eval(`new Promise(r => { const d = []; let last = performance.now(); const t0 = last;
      function f(t) { d.push(t - last); last = t; if (t - t0 < ${ms}) requestAnimationFrame(f); else {
        d.shift(); d.sort((a, b) => a - b); const q = (p) => d[Math.min(d.length - 1, Math.floor(d.length * p))];
        r({ frames: d.length, fps: Math.round(1000 * d.length / ${ms}), p50: +q(0.5).toFixed(1), p95: +q(0.95).toFixed(1), over33: d.filter(x => x > 33.4).length }); } }
      requestAnimationFrame(f); })`);
    const heap = async () => {
      await page.send('HeapProfiler.collectGarbage');
      await sleep(300);
      const m = await page.send('Performance.getMetrics');
      const get = (n) => m.metrics.find((x) => x.name === n)?.value;
      return { jsHeapUsedMB: +(get('JSHeapUsedSize') / 1048576).toFixed(1), nodes: get('Nodes') };
    };
    await page.send('Performance.enable');
    await fresh(page, 'mobile', { touch: true }, settings({ lang: AR, theme: 'dark' }));
    await page.send('Emulation.setCPUThrottlingRate', { rate: 4 });
    const m = {};
    await page.openApp(`${ORIGIN}/design-system/viewer`, 4000);
    await page.enableSemantics();
    m.heapViewerLoaded = await heap();
    m.idle = await frames(3000);
    const auto = await page.find('تدوير تلقائي', { contains: true });
    if (auto) { await page.click(auto.x, auto.y); await sleep(800); }
    m.viewerAutoRotate = await frames(5000);
    const stage = await page.find('عرض تفاعلي ثلاثي الأبعاد', { contains: true });
    if (stage) {
      const p = frames(2500);
      await page.touchDrag(stage.x - 100, stage.y, stage.x + 100, stage.y + 20, 40);
      m.viewerTouchDrag = await p;
    }
    // Leak check: move between sections repeatedly, then compare the heap.
    const before = await heap();
    for (let i = 0; i < 6; i++) {
      for (const label of ['المكونات', 'الحركة', 'العارض ثلاثي الأبعاد', 'الأساسيات']) {
        const n = await page.find(label);
        if (n) { await page.click(n.x, n.y); await sleep(900); }
      }
    }
    await sleep(1500);
    const after = await heap();
    m.heapBeforeNavigation = before; m.heapAfter24Navigations = after;
    await page.openApp(`${ORIGIN}/welcome?replay=1`, 2500);
    await page.enableSemantics();
    const p = frames(2500);
    await page.clickLabel('متابعة').catch(() => null);
    m.onboardingTransition = await p;
    await page.send('Emulation.setCPUThrottlingRate', { rate: 1 });
    report.metrics.mobilePerf4xCpu = m;
    console.log(JSON.stringify(m, null, 1));
    check('perf: viewer auto-rotation keeps ≥ 30 fps median on 4x-throttled CPU', m.viewerAutoRotate.p50 <= 33.4, `p50 ${m.viewerAutoRotate.p50} ms, p95 ${m.viewerAutoRotate.p95} ms`);
    check('perf: no heap growth over 24 section changes (> 15 MB)', after.jsHeapUsedMB - before.jsHeapUsedMB < 15, `${before.jsHeapUsedMB} -> ${after.jsHeapUsedMB} MB`);
  },

  // Start page and onboarding in both directions at three widths.
  async responsiveMatrix(page) {
    const runs = [
      ['desktop', EN, 'light'], ['tablet', AR, 'dark'], ['tablet', EN, 'midnight'], ['mobile', AR, 'light'], ['mobile', EN, 'dark'],
    ];
    for (const [size, lang, theme] of runs) {
      await fresh(page, size, { touch: size !== 'desktop' }, settings({ lang, theme }));
      await page.openApp(`${ORIGIN}/`, 2000);
      await page.enableSemantics();
      // App-bar actions sit at the reading end: left in Arabic, right in English.
      const sw = await page.find(lang === AR ? 'تغيير اللغة' : 'Change language', { contains: true });
      const [w] = SIZES[size];
      check(`start page mirrors for ${lang === AR ? 'RTL' : 'LTR'} (${size})`, !!sw && (lang === AR ? sw.x < w / 2 : sw.x > w / 2), sw ? `language button x=${Math.round(sw.x)} of ${w}` : 'language button not found');
      await shot(page, `80-home-${size}-${lang}-${theme}`);
      await fresh(page, size, { touch: size !== 'desktop' }, settings({ lang, theme, onboarded: false }));
      await page.openApp(`${ORIGIN}/welcome`, 1800);
      await shot(page, `81-onboarding-1-${size}-${lang}-${theme}`);
    }
  },

  async smallScreens(page) {
    for (const [lang, theme] of [[AR, 'light'], [EN, 'midnight']]) {
      await fresh(page, 'small', { touch: true }, settings({ lang, theme }));
      await page.openApp(`${ORIGIN}/`, 1800);
      await shot(page, `60-home-360-${lang}-${theme}`);
      await page.openApp(`${ORIGIN}/design-system/viewer`, 2600);
      await shot(page, `61-viewer-360-${lang}-${theme}`);
    }
  },
};

// ------------------------------------------------------------------ main
const wanted = process.argv.slice(2);
const server = await startServer(BUILD, PORT);
const chrome = await launchChrome(DEBUG_PORT, path.join(here, 'profile'));
try {
  for (const [name, run] of Object.entries(scenarios)) {
    if (wanted.length && !wanted.includes(name)) continue;
    console.log(`\n=== ${name}`);
    const page = await Page.open(DEBUG_PORT);
    try {
      await run(page);
    } catch (e) {
      check(`${name} completed`, false, String(e.message || e));
    }
    report.errors.push(...page.errors.map((e) => `${name}: ${e}`));
    await page.close();
  }
} finally {
  chrome.kill();
  server.close();
  report.finished = new Date().toISOString();
  fs.writeFileSync(path.join(here, 'qa_report.json'), JSON.stringify(report, null, 2));
  const failed = report.checks.filter((c) => !c.ok).length;
  console.log(`\n${report.checks.length - failed}/${report.checks.length} checks passed; ${report.screenshots.length} screenshots; ${report.errors.length} console errors`);
}
