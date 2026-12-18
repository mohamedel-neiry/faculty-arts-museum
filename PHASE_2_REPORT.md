# PHASE 2 REPORT: Design system, splash, onboarding and 3D viewer

> **Status (2026-12-13): Phase 2 complete, awaiting your review and approval.**
> Phase 3 has **not** been started.
> Related documents: [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) · [STITCH_DESIGN_HANDOFF.md](STITCH_DESIGN_HANDOFF.md) · [PROJECT_ARCHITECTURE.md](PROJECT_ARCHITECTURE.md) §18.1 · [DEVELOPMENT_PHASES.md](DEVELOPMENT_PHASES.md) · [FINAL_REQUIREMENTS_CHECKLIST.md](FINAL_REQUIREMENTS_CHECKLIST.md)

Every result below was produced on this machine with the current code and the current release build. Nothing here is estimated or taken from a design file. The raw outputs are kept in [`docs/qa/phase2/`](docs/qa/phase2/), together with the QA scripts that produced them (`docs/qa/phase2/harness/`).

---

## 1. What Phase 2 delivers

| Area | Delivered |
|---|---|
| **Tokens and themes** | The six-colour palette plus semantic colours, glass tokens (blur, fill, border, sheen), radii, spacing, shadows, breakpoints and motion tokens.<br>Themes: **Light Museum Glass**, **Dark Museum Glass**, **Midnight Glass** and **System**. System follows the OS **live**, with no reload. |
| **Typography** | Arabic uses Cairo (display) and IBM Plex Sans Arabic (text). English uses Manrope (display) and Inter (text). All four are bundled with their OFL licences. |
| **Glass components** | Natural frosted glass, with no neon, glow or golden lighting:<br>GlassContainer, GlassCard, GlassAppBar, GlassNavigationBar and GlassNavigationRail, GlassButton, GlassIconButton, GlassDialog, GlassBottomSheet, GlassSearchField, GlassDropdown, GlassSettingsTile, GlassDashboardCard, GlassSegmentedControl, GlassTextFormField, GlassLoadingIndicator, GlassSkeleton, the empty/error/retry states, and FocusRing.<br>Each one falls back cleanly when **reduce transparency** is on. |
| **Motion** | Entrances, scroll reveal, parallax, magnetic hover, page transitions and the onboarding transition.<br>All of it respects the **OS reduced-motion setting** and the **in-app setting**. Endless animations pause while off-screen. |
| **Splash** | Brand mark, short animation and a separate **Skip** button. Shown on a first visit only; QR deep links bypass it. |
| **Onboarding** | Three steps in Arabic/English with RTL/LTR, Skip, Back/Continue and swipe. Completion persists in `onboarding.completed`. Step 3 contains the live 3D viewer with the full disclaimer. |
| **3D viewer** | A real, interactive 3D renderer drawn by the app (pure Dart, perspective projection, lighting). See §5. |
| **Design System Preview** | `/design-system/{foundations,components,motion,viewer}`, a working gallery of every token and component. Demo blocks are labelled "Demo". |
| **Display options** | Language, theme, reduce motion and reduce transparency, all persisted. Reachable from the start page, onboarding and every design-system page. The temporary placeholder and not-found pages offer only a way back to the start; Phase 3 replaces them with the real pages. |
| **Web host** | `<html lang dir>` follows the language at runtime. `flutter-view { direction: ltr; }` keeps screen-reader focus boxes in the right place under RTL (§6, fix 5). |

**Deviations from the original plan, kept on purpose:**
- The component gallery is a normal route, not debug-only, so you can review it in the release build.
- **GlassAudioPlayer moves to Phase 3.** It needs the real audio feature, and shipping a player with nothing to play would be a placeholder pretending to work.

---

## 2. Final checks

| Check | Command | Result |
|---|---|---|
| Static analysis | `flutter analyze` | **No issues found** |
| Tests | `flutter test` | **512 passed, 0 failed, 0 skipped** (35 test files) |
| Release build | `flutter build web --release --no-web-resources-cdn` | **Succeeded** (~85 s; Wasm dry run passed) |
| Protected files | SHA-256 against the pre-Phase-2 baseline | **18 / 18 unchanged**: the PDF `داتة متحف الكليه.pdf`, `data/*`, CONTENT_ANALYSIS, MASTER_PROJECT_SPECIFICATION, ASSET_TRACKER and the fonts (`docs/qa/phase2/protected_files_hash_check.txt`) |
| Browser QA, full suite | Headless Chrome on the release build, through the DevTools protocol | **79 / 80 passed, 0 console errors, 79 screenshots** (the single failure is explained in §4; `docs/qa/phase2/browser_qa_full_run.txt`) |
| Browser QA, performance on the real GPU | Same suite, `mobilePerf` scenario, D3D11 GPU | **2 / 2 passed** (`docs/qa/phase2/browser_qa_mobile_perf_gpu.txt`) |

No test was weakened or deleted. One existing test encoded the old behaviour "the inline 3D stage keeps its backdrop blur". It was updated because that behaviour was changed deliberately (§6, fix 6). Four new tests in `test/widgets/glass/glass_container_test.dart` pin the new rule.

---

## 3. Browser QA: what was checked

All checks ran against `build/web` served locally, in Chrome. Viewports:
- desktop 1440×900
- laptop 1280×800
- tablet 768×1024
- phone 390×844
- small phone 360×640

| Group | Checks | Result |
|---|---|---|
| First visit | Splash → onboarding → home; completion saved; **browser Back after onboarding does not return to `/welcome` or `/splash`**; returning visitor skips onboarding; a finished visitor opening `/welcome` is taken home | 8 / 8 |
| Splash | First visit on desktop (dark) and on mobile (midnight) | 2 / 2 |
| Onboarding | Skip on mobile; full preview disclaimer on step 3; **a drag on the 3D model rotates it and stays on step 3** (it does not swipe to another step) | 3 / 3 |
| Deep link | The QR route `/artifacts/ART-0005` opens directly, with no splash or onboarding; an unknown section shows not-found | 2 / 2 |
| Design-system pages | 11 page/size/language/theme combinations render | 11 / 11 |
| 3D viewer (mouse/keyboard) | Controls exposed to assistive technology; stage label; drag rotates; zoom button; Ctrl + wheel; lighting preset; arrow keys; full screen | 8 / 8 |
| Overlays | Confirm dialog; bottom sheet | 2 / 2 |
| Reduced modes | OS `prefers-reduced-motion` reaches the app; the in-app setting works | 2 / 2 |
| **Touch, tablet and phone** | One-finger drag rotates; pinch zooms; **a vertical drag on the stage tilts the model and the page moves 0 px**; a swipe *below* the stage still scrolls the page (−200 px) | 10 / 10 |
| Themes | Light `#ECE0CC`, Dark `#0C2A26`, Midnight `#051713` (darker than Dark); System follows the OS (light and dark) | 5 / 5 |
| System theme, live | OS switches light → dark → light while the page is open; the app follows each time with no reload | 3 / 3 |
| Every control | Rail navigation to all four sections; theme control (Dark and Midnight switch and are saved; Light switches back); language button (saved; `<html lang/dir>` becomes `ar/rtl`, then `en/ltr`); display-options sheet; reduce-motion toggle (saved); back to start; replay the introduction; onboarding Continue and Skip | 17 / 17 |
| Memory | JS heap over 24 section changes: 20.5 → 23.5 MB (limit +15 MB) | 1 / 1 |
| Mirroring | Start page mirrors correctly for RTL and LTR on tablet and phone, and for LTR on desktop (desktop Arabic is shown in screenshots `02`, `05`) | 5 / 5 |
| Performance on the software renderer | See §4 | 0 / 1 |

**Mobile touch (your explicit request).** On a phone and on a tablet, touching the 3D stage belongs to the model:
- one finger rotates and tilts;
- two fingers zoom;
- the page does **not** scroll;
- onboarding does **not** change step.

The stage claims the gesture after 6 px of movement (`StageScaleGestureRecognizer`). The same swipe one centimetre below the stage scrolls the page normally, so the viewer never traps the visitor. The widget tests (`glass_3d_viewer_gestures_test.dart`, 13 tests; `onboarding_test.dart`) cover the same cases.

---

## 4. Performance and memory

### 4.1 Earlier figures that were wrong, and have been replaced

1. An early QA run reported "60 fps auto-rotation". That figure was **invalid**. The click on "Auto-rotate" had missed, because of the RTL semantics offset (§6, fix 5), so nothing was rotating while frames were counted.
2. A one-off measurement after that suggested the stage's own backdrop blur dropped rotation to about 6 fps at 4× CPU, and that removing it gave 23 fps. **Controlled repeats did not reproduce this.** The current code was built a second time with only that blur switched back on, and the two builds were measured alternately three times each (table below). The difference is within run-to-run noise. The early figure was most likely disturbed by other load on the machine. The blur stays off as a harmless precaution (§6, fix 6), and no speed-up is claimed for it.

### 4.2 Measurements

All measured in headless Chrome on this laptop: Intel UHD Graphics through ANGLE/D3D11, on a 390×844 touch phone viewport. "N×" means the CPU was slowed N times; 4× approximates a mid-range phone.

**Auto-rotation, frames per second, three alternating runs per build** (English, Midnight theme, `/design-system/viewer`; raw output in `docs/qa/phase2/viewer_perf_sweep_gpu.txt`):

| CPU | Stage blur on (comparison build) | Stage blur off (shipped build) |
|---|---|---|
| 1× | 60 · 60 · 60 | 60 · 60 · 60 |
| 2× | 58 · 60 · 60 | 60 · 60 · 60 |
| 4× | 26 · 29 · 32 | 33 · 31 · 30 |
| 6× | 12 · 17 · 20 | 21 · 20 · 19 |

**Final QA run, `mobilePerf` scenario, 4× CPU** (Arabic, Dark theme; first the onboarding replay, then the viewer page):

| Measurement | Real GPU | Software GL (SwiftShader) |
|---|---|---|
| Idle page | 60 fps | 60 fps |
| Auto-rotation | 25 fps average; frame median 33.4 ms (≈ 30 fps); p95 50 ms; 66 of 124 frames slower than 33 ms | 7 fps |
| Touch drag on the stage | **40 fps**; median 16.7 ms | 8 fps |
| Onboarding transition | 38 fps; median 16.7 ms | 11 fps |
| JS heap with the viewer loaded | 17.3 MB | 17.3 MB |
| JS heap before and after 24 navigations | 20.7 → 23.6 MB | 20.5 → 23.5 MB |

**How to read this:**
- **Normal speed (1–2×).** The 3D stage rotates at a steady 60 fps.
- **4× CPU.** Rotation runs at about 25–33 fps. The QA check "median frame ≤ 33.4 ms" passes exactly at its limit, so a **steady 30 fps is not guaranteed** on a mid-range phone: expect 25–30 fps while the model turns by itself. Touch drag, which is what a visitor actually does, holds about 40 fps.
- **SwiftShader.** Headless Chrome without a GPU emulates the GPU on the CPU, so every pixel costs CPU time. This is the one failed check in the full run. It does not represent a phone, which always has a GPU, but it is reported, not hidden.
- **Why it costs this much.** Flutter on the web redraws the whole scene on every frame while something moves, and the 3D model itself is projected and lit on the CPU every frame (§5).
- **Memory.** No growth beyond the normal settle: +3 MB over 24 navigations, against a limit of +15 MB. The Wasm/CanvasKit heap is not part of the JS heap figure.

---

## 5. 3D viewer

**What it is.** A real 3D renderer written in Dart (`lib/core/three_d/`):
- perspective projection;
- per-vertex lighting (hemisphere ambient, key, fill and rim lights, key specular) and a soft ground shadow;
- back-face culling and depth sorting;
- an orbit camera with inertia.

It reads **GLB and glTF 2.0** (`GltfLoader`, tested), so real scans can be loaded in later phases.

**Controls (each verified in Chrome):**

| Input | Action |
|---|---|
| Mouse drag, or one-finger drag | Rotate and tilt |
| Wheel with Ctrl, pinch, or the + / − buttons | Zoom |
| Arrow keys and + / − keys | Rotate and zoom |
| Double tap, or the reset button | Reset the view |
| Buttons | Auto-rotate, lighting preset (gallery and raking), full screen |

**Preview label.** Both built-in models (the "Vessel" and the "Obelisk") are geometry generated for the design stage. Every view of them carries the badge **«نموذج معاينة — ليس قطعة أثرية»** / **"Preview model — not a museum artifact"**: inline, full screen, onboarding step 3 and the gallery. The compact badge keeps the full text for screen readers and as a tooltip. Nothing is presented as a scan or as an archaeological object.

**Robustness:**
- The viewer shows a loading indicator.
- It shows error states for an empty model, a model that is too large (limit 120,000 triangles) and a model that failed to load.
- Retry is offered only when it can help.
- Ticking stops while the stage is not painted.
- Reduce motion turns auto-rotation and inertia off.

**Limits, stated plainly:**
- A CPU renderer, not WebGL.
- No textures yet.
- Faces are depth-sorted, not z-buffered, so rare overlaps can show on complex scans.
- The triangle limit is 120k.

These are fine for preview geometry and typical decimated museum scans. Phase 3 can revisit them when real models arrive.

---

## 6. Independent review: findings and fixes

After the main build, an independent review of the whole phase was run in four groups (viewer, shared components and routing, onboarding, design-system pages). A separate verifier then checked each group's fixes. Integration then found two more problems in the browser. All fixes are in the code, with tests.

1. **3D viewer.**
   - Touch on the stage could start a page scroll or an onboarding swipe. **Fixed:** a dedicated gesture recogniser claims the touch after 6 px, and the hint ignores pointer input.
   - Full screen redrew the blurred page behind it. **Fixed:** a dense barrier (≥ 86% opaque) with no blur.
   - The badge text could be cut off. **Fixed:** it is never truncated.
   - Retry was offered where it could not help. **Fixed:** retry shows a loader, and there is no Retry for empty or too-large models.
   - The control bar rebuilt on every frame. **Fixed:** it rebuilds only on its own state.
   - The ticker ran while the stage was off-screen. **Fixed:** it pauses.
   - Tests: viewer_controller 32, glass_3d_viewer 24, viewer_section 18, gestures 13.
2. **Shared components and routing.**
   - **Browser Back after onboarding returned to the splash.** **Fixed:** splash, onboarding and redirect exits use `Router.neglect`, and `/welcome` sends finished visitors home unless they chose "replay the introduction".
   - The language button's screen-reader label was unclear. **Fixed:** "Change language: العربية/English".
   - Segmented controls could shrink below the touch target. **Fixed:** minimum 48 px, never scaled down.
   - Endless animations kept running off-screen. **Fixed:** `TickWhilePainted`.
   - Parallax and hover widgets rebuilt their subtree when toggled. **Fixed:** the tree stays constant.
   - The focus ring ignored switching between mouse and keyboard. **Fixed.**
   - `<html lang dir>` never changed. **Fixed:** it is synced at runtime.
   - New tests in `browser_history_test`, `document_language_and_motion_test`, `display_options_test`, `focus_ring_test`, `glass_segmented_control_test`, `perpetual_animation_pause_test`, `reduced_motion_tree_test` and `splash_flow_test`.
3. **Onboarding.**
   - The exit could be undone by Back. **Fixed** with `Router.neglect`.
   - The disclaimer could be shortened on small screens. **Fixed:** the full text shows on small and regular phones and on desktop, and on phones also at 1.5× text size (tested in both languages).
   - `onboarding_test.dart` now has 61 tests, including a drag on the stage versus a swipe outside it.
4. **Design-system pages.**
   - Demo blocks were not marked. **Fixed:** a "Demo" badge on 9 blocks.
   - The form demo offered browser autofill. **Fixed:** removed.
   - The contrast check measured only flat page colours. **Fixed:** it now uses the worst case over the real page backgrounds and the glass, including the sheen.
   - Two tokens adjusted to pass 4.5:1: the light gold is now ≈ `#755A3C`, and the dark sheen alpha changed from 0.05 to 0.035.
   - New rasterised test `backdrop_contrast_test.dart`; the lowest ratio it finds is 4.61.
5. **Found in integration: screen-reader focus boxes in the wrong place in Arabic.**
   - Cause: Flutter's accessibility layer assumes a left-to-right container, but `<html dir="rtl">` shifted every node by its own width. On a 1440 px window the 3D stage's node was hundreds of pixels away from the painted stage, and on a tablet some nodes were off-screen.
   - **Fixed:** `flutter-view { direction: ltr; }` in `web/index.html` (Flutter still lays out RTL itself). Regression test: `web_host_direction_test.dart`. Re-measured after the fix (`docs/qa/phase2/rtl_semantics_positions.txt`): at 1440×900 in Arabic the stage node spans x = 494–1128 and the rail button x = 1188–1412, matching the painted controls; at 768 px every node is inside the window. The touch QA finds the stage through these nodes and drives it successfully.
6. **Considered in integration: the 3D stage's own backdrop blur.**
   - The stage panel's glass blur is recomputed on every frame while the model moves.
   - **Change:** a new `GlassContainer(blurBackdrop: false)` keeps the same glass fill, border and sheen without the blur, used only for the stage. Behind the stage is only the smooth museum wall, where the blur was barely visible. All other glass is unchanged.
   - **Measured effect: none beyond noise** (§4.1, §4.2). A one-off early reading suggested a large gain, but controlled repeats did not confirm it. The change is kept as a cheap precaution for weaker GPUs, not presented as a speed-up.

**Contrast after the fixes**, as shown live by the contrast block on `/design-system/foundations` (for each pair, the worst of three sampled page colours, and of regular glass with its sheen over each):

| Pair | Light | Dark | Midnight |
|---|---|---|---|
| Body text on page | 12.71 | 11.38 | 11.89 |
| Muted text on page | 8.85 | 6.75 | 6.87 |
| Gold on page | 4.90 | 5.13 | 6.84 |
| Button label | 12.94 | 6.75 | 6.75 |
| Body text on glass | 14.61 | 10.28 | 9.63 |
| Muted text on glass | 10.18 | 6.10 | 5.57 |
| Gold on glass | 5.63 | 4.63 | 5.54 |

A stricter check, `test/theme/backdrop_contrast_test.dart`, rasterises the real backdrop and measures text against every fourth pixel. It finds lower minima in some cells: the lowest of all is **4.61** (gold on the light page). Every pair passes WCAG AA 4.5:1 in both checks.

---

## 7. Genuine screenshots and the Stitch comparison

All screenshots were captured from the running release build by the QA run above. None was drawn, edited or generated.

- **79 screenshots** are in [`docs/screenshots/phase2/`](docs/screenshots/phase2/). The file name states the screen, size, language and theme. Highlights:
  - `01*` splash
  - `02–04`, `06–07`, `09`, `81-*` onboarding (`09b` = model rotated by touch on step 3)
  - `05`, `08`, `70-*`, `80-*` start page in every theme and size
  - `11–21` design-system pages (each with a scrolled view)
  - `30–37` viewer: before, rotated, zoomed, Ctrl + wheel, raking light, reset, keyboard, full screen
  - `38a–d`, `39a–d` touch on tablet and phone: rotate, pinch, tilt, page scrolled by a swipe below the stage
  - `40–41` dialog and bottom sheet
  - `50–52` reduced motion (OS and app) and reduce transparency
  - `60–61` 360 px
  - `71–72` System theme following the OS, including the live switch
  - `73–75` controls after use
- **11 comparison sheets** are in [`docs/screenshots/phase2/stitch-vs-flutter/`](docs/screenshots/phase2/stitch-vs-flutter/). Each puts a Google Stitch mockup (left, the design reference) next to the genuine Flutter screenshot (right): splash desktop and mobile, onboarding desktop and mobile, onboarding 3D on mobile, viewer desktop and mobile, foundations, components, design system on tablet, overlays on mobile.

What was adopted from Stitch, and where the build differs on purpose (for example, real controls in place of the mockups' decorative ones), is recorded screen by screen in [STITCH_DESIGN_HANDOFF.md](STITCH_DESIGN_HANDOFF.md) §3–4. The Stitch images are design references only and are never presented as the implementation.

---

## 8. Known limitations (not hidden)

1. **Performance numbers are indicative.** They come from headless Chrome on this laptop's GPU with CPU throttling, not from a real phone. Measuring on a physical mid-range Android phone is scheduled for Phase 7. On the 4× profile, expect **25–30 fps while the model rotates by itself**, not a guaranteed 60 (§4.2).
2. **The web redraws the whole scene while anything moves.** This is how Flutter web (CanvasKit) works. Any glass blur visible during an animation is recomputed every frame. The 3D stage avoids it, and other screens are animated only briefly. Reduce transparency (in display options) removes all glass and backdrop blur for slow devices.
3. **At 1440×900 with 1.5× system text size**, onboarding's Continue button needs a small scroll to reach. This was observed by hand and is not covered by an automated test.
4. **The 3D renderer:** no textures, painter's-order depth, and a 120k-triangle limit (§5).
5. **Firebase is not configured** (Phase 4), as agreed. The app runs in local preview mode and says so on the start page.
6. **The start page is still the temporary foundation screen.** Home and the public pages come in Phase 3.

---

## 9. How to run it

From `e:\museum-project-kfs`:

```bash
flutter pub get
flutter run -d chrome --release          # opens the app in Chrome
```

Or serve the release build:

```bash
flutter build web --release --no-web-resources-cdn
npx serve -s build/web -l 8080           # then open http://localhost:8080
```

**Useful addresses:**
- `/`: start page
- `/welcome?replay=1`: replay the introduction
- `/design-system/foundations`
- `/design-system/components`
- `/design-system/motion`
- `/design-system/viewer`

To see the splash and onboarding as a first-time visitor, use a private window, or clear the site data.

---

## 10. Gate

Phase 2 is complete and verified as described above. **Phase 3 will not start until you approve this phase**, the visual direction included (the design approval gate in DEVELOPMENT_PHASES.md).
