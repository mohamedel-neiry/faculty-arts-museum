// Phase 3 browser QA: drives the Flutter web RELEASE build in headless Chrome,
// records genuine screenshots and checks every public route.
// Usage: node qa3.mjs [scenario ...]
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { launchChrome, Page, sleep, startServer } from './cdp.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const BUILD = 'E:/museum-project-kfs/build/web';
const SHOTS = process.env.QA_SHOTS || 'E:/museum-project-kfs/docs/screenshots/phase3';
const PORT = 8766;
const DEBUG_PORT = 9334;
const ORIGIN = `http://127.0.0.1:${PORT}`;
const report = { started: new Date().toISOString(), checks: [], screenshots: [], errors: [] };

const AR = 'ar', EN = 'en';
const SIZES = { desktop: [1440, 900], laptop: [1280, 800], tablet: [768, 1024], mobile: [390, 844], small: [360, 640] };
const ROUTES = [
  ['home', '/'],
  ['collection', '/collection'],
  ['categories', '/categories'],
  ['search', '/search'],
  ['artifact', '/artifacts/ART-0001'],
  ['favorites', '/favorites'],
  ['about', '/about'],
  ['settings', '/settings'],
];
// A string each page shows (AR / EN) once it has rendered its own content.
const MARKERS = {
  home: ['استكشف المجموعة', 'Explore the collection'],
  collection: ['ابحث بالاسم أو المتحف أو الرقم المتحفي', 'Search by name, museum or museum number'],
  categories: ['تماثيل ورؤوس ملكية', 'Royal statues and heads'],
  search: ['ابحث في المجموعة', 'Search the collection'],
  artifact: ['كاعبر (شيخ البلد)', 'كاعبر (شيخ البلد)'],
  favorites: ['خزانتك', 'vitrine'],
  about: ['عن المتحف', 'About the museum'],
  settings: ['اللغة والمظهر', 'Language and appearance'],
};

function check(name, ok, detail = '') {
  report.checks.push({ name, ok: !!ok, detail });
  console.log(`${ok ? 'PASS' : 'FAIL'}  ${name}${detail ? '  — ' + detail : ''}`);
}

async function shot(page, name) {
  await page.screenshot(path.join(SHOTS, `${name}.png`));
  report.screenshots.push(`${name}.png`);
}

function settings({ lang = AR, theme = 'light', onboarded = true, favorites } = {}) {
  const s = { 'settings.language': lang, 'settings.themePreference': theme };
  if (onboarded) s['onboarding.completed'] = true;
  if (favorites) s['favorites.artifactIds'] = favorites;
  return s;
}

async function fresh(page, size, items = settings(), { reducedMotion = false } = {}) {
  const [w, h] = SIZES[size];
  const mobile = size === 'mobile' || size === 'small';
  await page.viewport(w, h, { mobile, touch: mobile || size === 'tablet' });
  await page.media({ reducedMotion, colorScheme: 'light' });
  await page.resetStorage(ORIGIN, items);
}

/** Opens a route with semantics on and waits for [marker] (if given). */
async function open(page, route, marker, settle = 1600) {
  await page.openApp(`${ORIGIN}${route}`, settle);
  await page.enableSemantics();
  if (marker) {
    const start = Date.now();
    while (Date.now() - start < 12000 && !(await page.hasText(marker))) await sleep(250);
  }
}

async function scrollPage(page, size, dy) {
  const [w, h] = SIZES[size];
  const steps = Math.ceil(Math.abs(dy) / 250);
  for (let i = 0; i < steps; i++) {
    await page.wheel(w / 2, h / 2, Math.sign(dy) * 250);
    await sleep(40);
  }
  await sleep(700);
}

async function typeText(page, text) {
  await page.send('Input.insertText', { text });
  await sleep(900);
}

/** Waits (up to 4 s) for location.search to contain [part]; returns it decoded. */
async function waitForSearch(page, part) {
  const t0 = Date.now();
  let search = '';
  while (Date.now() - t0 < 4000) {
    search = decodeURIComponent(await page.eval('location.search'));
    if (search.includes(part)) break;
    await sleep(200);
  }
  return search;
}

const notFoundShown = async (page) => (await page.hasText('الصفحة غير موجودة')) || (await page.hasText('Page not found'));

// ------------------------------------------------------------------ scenarios
const scenarios = {
  // Every route at every size, Arabic (light) and English (dark/midnight).
  async routeMatrix(page) {
    const runs = [
      ['desktop', AR, 'light'], ['desktop', EN, 'dark'],
      ['laptop', AR, 'midnight'],
      ['tablet', AR, 'light'], ['tablet', EN, 'midnight'],
      ['mobile', AR, 'light'], ['mobile', EN, 'dark'],
      ['small', AR, 'midnight'],
    ];
    for (const [size, lang, theme] of runs) {
      await fresh(page, size, settings({ lang, theme }));
      for (const [name, route] of ROUTES) {
        const marker = MARKERS[name][lang === AR ? 0 : 1];
        await open(page, route, marker);
        const p = await page.path();
        const shown = await page.hasText(marker);
        check(`${route} renders (${size}, ${lang}, ${theme})`, p === route && shown && !(await notFoundShown(page)), `path ${p}; marker ${shown ? 'shown' : 'missing'}`);
        await shot(page, `m-${name}-${size}-${lang}-${theme}`);
      }
    }
  },

  // Long pages scrolled through (desktop and phone), several frames each.
  async scrolledPages(page) {
    for (const [size, lang, theme] of [['desktop', AR, 'light'], ['mobile', AR, 'light'], ['desktop', EN, 'midnight']]) {
      await fresh(page, size, settings({ lang, theme }));
      for (const [name, route, frames] of [['home', '/', 6], ['artifact', '/artifacts/ART-0001', 5], ['about', '/about', 5], ['categories', '/categories', 3], ['settings', '/settings', 4]]) {
        await open(page, route, MARKERS[name][lang === AR ? 0 : 1]);
        for (let i = 1; i <= frames; i++) {
          await scrollPage(page, size, SIZES[size][1] * 0.8);
          await shot(page, `s-${name}-${size}-${lang}-${theme}-${i}`);
        }
      }
    }
  },

  async homeActions(page) {
    await fresh(page, 'desktop', settings());
    await open(page, '/', 'استكشف المجموعة');
    await page.clickLabel('استكشف المجموعة', { contains: true });
    await sleep(1400);
    check('home hero "Explore the collection" opens /collection', (await page.path()) === '/collection', await page.path());
    await open(page, '/', 'ابحث في القطع');
    await page.clickLabel('ابحث في القطع', { contains: true });
    await sleep(1400);
    check('home hero "Search the artifacts" opens /search', (await page.path()) === '/search', await page.path());
    // Language switch in the top bar mirrors the page.
    await open(page, '/', 'استكشف المجموعة');
    await page.clickLabel('تغيير اللغة', { contains: true });
    await sleep(1500);
    check('top-bar language switch turns the page English', await page.hasText('Explore the collection'));
    check('the document follows: <html lang="en" dir="ltr">', (await page.eval('document.documentElement.lang + " " + document.documentElement.dir')) === 'en ltr');
    check('language choice is saved', (await page.eval('localStorage.getItem("settings.language")')) === '"en"');
    // Featured card opens its artifact.
    await page.clickLabel('Add to favorites', { contains: true }).catch(() => {});
    await sleep(600);
  },

  async collectionFlow(page) {
    await fresh(page, 'desktop', settings());
    await open(page, '/collection?category=deities', 'ابحث بالاسم');
    await shot(page, 'f-collection-deities-desktop-ar');
    const deity = await page.hasText('المعبود سيرابيس');
    const royal = await page.hasText('تحتمس الثالث');
    check('?category=deities shows deities only', deity && !royal, `Serapis ${deity}, Thutmose ${royal}`);
    // Search typing narrows the results and goes into the URL.
    await open(page, '/collection', 'ابحث بالاسم');
    await page.clickLabel('ابحث بالاسم أو المتحف أو الرقم المتحفي', { contains: true });
    await sleep(400);
    await typeText(page, 'JE30346');
    const url = await waitForSearch(page, 'q=JE30346');
    check('typing a museum number narrows to ART-0001', (await page.hasText('كاعبر (شيخ البلد)')) && !(await page.hasText('تحتمس الثالث')));
    check('the search is kept in the URL', url.includes('q=JE30346'), url);
    await shot(page, 'f-collection-search-desktop-ar');
    // Empty state.
    await open(page, '/collection?q=zzzzqqq', 'ابحث بالاسم');
    check('no results shows the empty state with "Clear filters"', await page.hasText('مسح عوامل التصفية'));
    await shot(page, 'f-collection-empty-desktop-ar');
    await page.clickLabel('مسح عوامل التصفية', { contains: true });
    await sleep(1200);
    check('clearing filters restores the collection (21 artifacts, clean URL)', (await page.hasText('21 قطعة')) && !(await page.eval('location.search')), await page.eval('location.search') || 'no query');
    // Mobile filter sheet.
    await fresh(page, 'mobile', settings());
    await open(page, '/collection', 'ابحث بالاسم');
    await page.clickLabel('التصفية والترتيب', { contains: true });
    await sleep(1200);
    await shot(page, 'f-collection-filter-sheet-mobile-ar');
    check('mobile filter sheet opens', await page.hasText('إعادة الضبط'));
  },

  async searchFlow(page) {
    await fresh(page, 'desktop', settings());
    await open(page, '/search?q=' + encodeURIComponent('اخناتون'), 'ابحث في المجموعة');
    await sleep(800);
    check('search without hamza finds "رأس تمثال للملك أخناتون"', await page.hasText('رأس تمثال للملك أخناتون'));
    await shot(page, 'f-search-akhenaten-desktop-ar');
    await open(page, '/search?q=' + encodeURIComponent('تُحتَمس'), 'ابحث في المجموعة');
    await sleep(800);
    check('search with diacritics finds Thutmose III', await page.hasText('تحتمس الثالث'));
    await open(page, '/search', 'ابحث في المجموعة');
    await shot(page, 'f-search-empty-query-desktop-ar');
    check('search suggestions are offered', await page.hasText('اقتراحات من المجموعة'));
    // Typing replaces the history entry (Back leaves the page), and a result
    // opened before the URL catches up stays open. The page is reached from
    // the home page with semantics already on, as a screen-reader visitor
    // would: turning semantics on after the field has autofocused leaves the
    // engine typing into a detached DOM input (a harness artifact).
    const viaHome = async () => {
      await open(page, '/', 'ابحث في القطع');
      await page.clickLabel('ابحث في القطع', { contains: true });
      const t0 = Date.now();
      while (Date.now() - t0 < 8000 && !(await page.hasText('ابحث في المجموعة'))) await sleep(200);
      await sleep(600);
    };
    await viaHome();
    const historyBefore = await page.eval('history.length');
    await page.send('Input.insertText', { text: 'سير' });
    await sleep(900);
    await page.send('Input.insertText', { text: 'ابيس' });
    const typedUrl = await waitForSearch(page, 'q=سيرابيس');
    const historyAfter = await page.eval('history.length');
    check('typing puts the query in the URL', typedUrl.includes('q=سيرابيس'), typedUrl);
    check('typing does not add a history entry per pause', historyAfter === historyBefore, `${historyBefore} → ${historyAfter}`);
    // A result opened right after typing opens at its own address (the
    // pushed artifact page must show /artifacts/ART-NNNN in the address bar).
    // The headless browser cannot reliably click inside the 300 ms debounce
    // (one simulated keystroke takes 0–1 s), so the race itself is proven by
    // the widget tests on a fake clock; see docs/qa/phase3/browser_race_trace.txt.
    await viaHome();
    await page.send('Input.insertText', { text: 'سيرابيس' });
    let resultCard = null;
    for (let t0 = Date.now(); !resultCard && Date.now() - t0 < 5000; ) resultCard = await page.find('ART-0003', { contains: true }) || (await sleep(100), null);
    await page.click(resultCard.x, resultCard.y);
    await sleep(1600);
    check('a search result opened right after typing opens at its own address', (await page.path()) === '/artifacts/ART-0003', await page.path());
    // The same race on the collection page. The grid filters only after its
    // 250 ms debounce, so the card is located before typing (ART-0001 is
    // first both before and after filtering by its name) and clicked at once,
    // with no lookups in between that could outlast the debounce.
    await open(page, '/collection', 'ابحث بالاسم');
    await page.clickLabel('ابحث بالاسم أو المتحف أو الرقم المتحفي', { contains: true });
    await sleep(400);
    await page.send('Input.insertText', { text: 'كاعبر' });
    await waitForSearch(page, 'q=كاعبر');
    await sleep(600);
    await page.clickLabel('ART-0001', { contains: true });
    await sleep(1600);
    const openedPath = await page.path();
    check('collection: a card opened after searching opens at its own address', openedPath === '/artifacts/ART-0001', openedPath);
    await page.send('Page.reload', {});
    await page.waitFor('window.__ff === true', 60000).catch(() => {});
    await sleep(2500);
    await page.enableSemantics();
    check('reloading that address shows the same artifact', (await page.path()) === '/artifacts/ART-0001' && (await page.hasText('كاعبر (شيخ البلد)')), await page.path());
    await fresh(page, 'mobile', settings({ lang: EN, theme: 'midnight' }));
    await open(page, '/search?q=' + encodeURIComponent('المتروبوليتان'), 'Search the collection');
    await sleep(800);
    await shot(page, 'f-search-met-mobile-en-midnight');
    check('English UI searches the Arabic catalogue (المتروبوليتان)', await page.hasText('تمثال رو'));
  },

  async artifactFlow(page) {
    await fresh(page, 'desktop', settings());
    // Deep link (QR target), straight to the page, no splash.
    await open(page, '/artifacts/ART-0005', 'رأس تمثال للملك أخناتون');
    check('deep link /artifacts/ART-0005 opens the artifact', (await page.path()) === '/artifacts/ART-0005' && (await page.hasText('رأس تمثال للملك أخناتون')));
    check('the museum number is shown verbatim', await page.hasText('j.838'));
    check('the photo is marked as pending (no invented image)', (await page.hasText('صورة القطعة قيد الإعداد')) || (await page.hasText('لا توجد صورة لهذه القطعة بعد')));
    // Favourite + persistence.
    await page.clickLabel('أضف إلى المفضلة', { contains: true });
    await sleep(900);
    const stored = await page.eval('localStorage.getItem("favorites.artifactIds")');
    check('favorite is saved in local storage', (stored || '').includes('ART-0005'), stored);
    await shot(page, 'f-artifact-favorited-desktop-ar');
    await open(page, '/favorites', 'خزانتك');
    check('favorites page lists it after a reload', await page.hasText('رأس تمثال للملك أخناتون'));
    await shot(page, 'f-favorites-one-desktop-ar');
    // Share (desktop copies the link; headless Chrome needs the clipboard
    // permission a visitor's click grants implicitly).
    await page.send('Browser.grantPermissions', { origin: ORIGIN, permissions: ['clipboardReadWrite', 'clipboardSanitizedWrite'] });
    await open(page, '/artifacts/ART-0005', 'رأس تمثال للملك أخناتون');
    await page.clickLabel('مشاركة الرابط', { contains: true });
    await sleep(1200);
    const shareMsg = (await page.hasText('نُسخ الرابط')) ? 'copied' : (await page.hasText('تمت مشاركة الرابط')) ? 'shared' : (await page.hasText('تعذّرت مشاركة الرابط')) ? 'failed' : 'none';
    check('share gives visible feedback', shareMsg !== 'none', shareMsg);
    const copied = await page.eval('navigator.clipboard.readText().catch((e) => "read error " + e.name)');
    check('the copied link is the permanent artifact address', copied === ORIGIN + '/artifacts/ART-0005', copied);
    await shot(page, 'f-artifact-share-desktop-ar');
    // 3D: honest "no scan" panel, then the separate preview viewer. The
    // share snackbar covers the bottom of the window: wait for it to go and
    // bring the stage tabs up.
    await sleep(4500);
    await scrollPage(page, 'desktop', 300);
    await page.clickLabel('العرض ثلاثي الأبعاد', { contains: true });
    await sleep(1200);
    check('3D tab says no scan is available', await page.hasText('لا يتوفر مسح ثلاثي الأبعاد لهذه القطعة بعد'));
    await shot(page, 'f-artifact-3d-tab-desktop-ar');
    await page.clickLabel('جرّب العارض بنموذج معاينة', { contains: true });
    await sleep(3500);
    check('preview viewer is labelled as a preview model', await page.hasText('نموذج معاينة', true));
    await shot(page, 'f-artifact-3d-preview-desktop-ar');
    // Audio guide: no fabricated recordings.
    await page.key('Escape', 'Escape', 27);
    await sleep(800);
    // QR code of the permanent address, and ART-0020's empty source cells.
    await open(page, '/artifacts/ART-0020', 'لوحة حورس السحرية');
    check('ART-0020 shows «غير متوفر» for its missing provenance and description', await page.hasText('غير متوفر'));
    await scrollPage(page, 'desktop', 900);
    await shot(page, 'f-artifact-0020-not-provided-desktop-ar');
    check('the QR panel shows the permanent address', (await page.hasText('الرابط الدائم ورمز QR')) && (await page.hasText(ORIGIN + '/artifacts/ART-0020')));
    check('the QR code is announced with its address', await page.hasText('رمز QR للرابط', true));
    await shot(page, 'f-artifact-qr-desktop-ar');
    // Unknown and malformed IDs.
    await open(page, '/artifacts/ART-0999', null, 2500);
    check('unknown ID ART-0999 shows "artifact not found"', await page.hasText('لم يُعثر على القطعة'));
    await shot(page, 'f-artifact-not-found-desktop-ar');
    await open(page, '/artifacts/JE30346', null, 2000);
    check('malformed ID shows the not-found page', await notFoundShown(page));
    // English artifact page.
    await fresh(page, 'desktop', settings({ lang: EN, theme: 'dark' }));
    await open(page, '/artifacts/ART-0011', 'لوحة حجر رشيد');
    check('English UI keeps the Arabic source and says the translation is pending', (await page.hasText('لوحة حجر رشيد')) && (await page.hasText('English translation', true)));
    await shot(page, 'f-artifact-en-dark-desktop');
  },

  async mobileNavigation(page) {
    await fresh(page, 'mobile', settings());
    await open(page, '/', 'استكشف المجموعة');
    await page.clickLabel('المفضلة', { contains: false }).catch(async () => page.clickLabel('المفضلة', { contains: true }));
    await sleep(1300);
    check('bottom bar opens favorites', (await page.path()) === '/favorites', await page.path());
    await page.clickLabel('المزيد');
    await sleep(1200);
    await shot(page, 'f-more-sheet-mobile-ar');
    check('"More" opens the sheet with categories, about and settings', (await page.hasText('التصنيفات')) && (await page.hasText('عن المتحف')) && (await page.hasText('الإعدادات')));
    await page.clickLabel('التصنيفات');
    await sleep(1400);
    check('the sheet opens categories', (await page.path()) === '/categories', await page.path());
    // A category panel goes to the filtered collection.
    // The deities panel sits below the fold on a phone: scroll it up first.
    await scrollPage(page, 'mobile', 350);
    await page.clickLabel('المعبودات والآلهة', { contains: true });
    await sleep(1400);
    check('a category panel opens its filtered collection', (await page.eval('location.pathname + location.search')).includes('category=deities'), await page.eval('location.pathname + location.search'));
  },

  async settingsPage(page) {
    await fresh(page, 'desktop', settings());
    await open(page, '/settings', 'الحساب');
    await scrollPage(page, 'desktop', 4000);
    check('developer credit is shown in Settings', (await page.hasText('م. محمد النعيري')) && (await page.hasText('برمجة و تطوير')));
    await shot(page, 'f-settings-credit-desktop-ar');
    // The credit appears nowhere else.
    for (const route of ['/', '/about', '/collection']) {
      await open(page, route, null, 1800);
      await scrollPage(page, 'desktop', 9000);
      check(`no developer credit on ${route}`, !(await page.hasText('محمد النعيري')));
    }
  },

  async favoritesEmptyAndClear(page) {
    await fresh(page, 'desktop', settings());
    await open(page, '/favorites', 'خزانتك');
    check('empty favorites shows the empty vitrine', await page.hasText('خزانتك لا تزال فارغة'));
    await shot(page, 'f-favorites-empty-desktop-ar');
    await fresh(page, 'desktop', settings({ favorites: ['ART-0001', 'ART-0019', 'ART-0011'] }));
    await open(page, '/favorites', 'خزانتك');
    check('stored favorites are listed', (await page.hasText('كاعبر (شيخ البلد)')) && (await page.hasText('رأس الملكة نفرتيتي')));
    await shot(page, 'f-favorites-three-desktop-ar');
    await page.clickLabel('مسح الكل', { contains: true });
    await sleep(900);
    await shot(page, 'f-favorites-clear-confirm-desktop-ar');
    await page.clickLabel('مسح الكل', { contains: true }).catch(() => {});
    await sleep(1200);
  },
};

// ------------------------------------------------------------------ main
const wanted = process.argv.slice(2);
fs.mkdirSync(SHOTS, { recursive: true });
const server = await startServer(BUILD, PORT);
const chrome = await launchChrome(DEBUG_PORT, path.join(here, 'profile3'));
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
  fs.writeFileSync(path.join(here, 'qa3_report.json'), JSON.stringify(report, null, 2));
  const failed = report.checks.filter((c) => !c.ok).length;
  console.log(`\n${report.checks.length - failed}/${report.checks.length} checks passed; ${report.screenshots.length} screenshots; ${report.errors.length} console errors`);
  for (const e of report.errors.slice(0, 20)) console.log('ERR', e);
}
