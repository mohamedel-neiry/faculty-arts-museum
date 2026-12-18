# DEVELOPMENT_PHASES

> **Status (2026-12-17):**
> - Phase 0: approved.
> - Phase 1: approved.
> - Phase 2: approved. Report: [PHASE_2_REPORT.md](PHASE_2_REPORT.md).
> - **Phase 3, including the expanded "Phase 3b" Pure Liquid Glass UI/UX scope: complete, awaiting your review.** Report: [PHASE_3_REPORT.md](PHASE_3_REPORT.md) (§1–§12 base Phase 3, §13 the Phase 3b expansion).
> - Phase 4: not started (waits for your approval).
>
> Each phase ends with verification, a documentation update and **your explicit approval** before the next phase begins.
> The sequence follows the owner's eight phases. Firestore and Storage are introduced where they are first needed (Phases 4–5), not left until Phase 6, because the dashboard cannot be built without them. Every requirement is still covered; the mapping is in [FINAL_REQUIREMENTS_CHECKLIST.md](FINAL_REQUIREMENTS_CHECKLIST.md), where each item carries its phase tag.
> Related documents: [MASTER_PROJECT_SPECIFICATION.md](MASTER_PROJECT_SPECIFICATION.md) · [PROJECT_ARCHITECTURE.md](PROJECT_ARCHITECTURE.md)

**Every phase ends with:**
- `flutter pub get`, `flutter analyze` with no issues, and the tests added so far passing;
- `flutter build web` succeeding;
- docs updated: checklist ticks for verified items only, plus README and ASSET_TRACKER where relevant;
- a short report to you;
- a stop until you approve the next phase.

## Phase 0 — Content analysis and documentation *(done; approved 2026-12-12)*

- **Delivered:**
  - CONTENT_ANALYSIS.md
  - `data/artifacts.draft.json` with its schema
  - MASTER_PROJECT_SPECIFICATION, PROJECT_ARCHITECTURE and DEVELOPMENT_PHASES
  - ASSET_TRACKER and FINAL_REQUIREMENTS_CHECKLIST
  - README
- **Gate:** you approve Phase 1. Decisions D1–D6 can be answered now or before the phase that needs them (specification §19).

## Phase 1 — Project setup and architecture *(complete 2026-12-12; approved)*

**Result:**
- **Checks:** `flutter pub get` succeeds; `flutter analyze` reports *No issues found*; `flutter test` passes 24/24; `flutter build web --release` succeeds.
- **Browser check:** the release build was served locally and opened in headless Chrome. It showed the start screen, `/artifacts/ART-0005` and the not-found page, in Arabic RTL at 1280 px and 390 px.
- **Preserved files:** the PDF, both data files and the existing documents are byte-identical to before Phase 1. Only README, PROJECT_ARCHITECTURE, DEVELOPMENT_PHASES and FINAL_REQUIREMENTS_CHECKLIST were edited intentionally.
- **Deviations from the plan below:**
  - Material comes from the `material_ui` package, because `flutter/material.dart` is deprecated in Flutter 3.47+.
  - Splash, onboarding, auth and dashboard routes are not registered yet. They arrive with their phases rather than as placeholders.
  - The start screen at `/` is a temporary foundation screen, replaced by Home in Phase 3.

Details are in PROJECT_ARCHITECTURE.md §18.

**Plan:**

- **Setup:**
  - Back up the existing docs and `data/`.
  - Create the Flutter project **in this folder** (A1) with `--platforms web`. Keep the existing README and data, and verify the PDF hash is unchanged.
  - Add the dependencies from architecture §2 at pinned compatible versions, configure `analysis_options` (`flutter_lints`), and create the folder structure from architecture §4.
- **Foundation:**
  - `MaterialApp.router`, a go_router skeleton with named routes for every page and placeholder screens that are clearly marked "coming in Phase N" (no fake actions), and the path URL strategy.
  - Riverpod `ProviderScope`; `PreferencesService` plus the settings notifier (theme mode and locale persisted).
  - Localisation foundation: ARB files for Arabic and English, RTL/LTR switching, bundled fonts.
  - Theme token file and three base themes (refined in Phase 2).
  - Runtime-mode detection: **local preview** when Firebase is not configured. `firebase_options` stays a documented placeholder; no fake credentials.
- **Exit test:** the app runs in Chrome; language and theme switch and persist after a reload; an RTL test sheet renders the real Arabic samples correctly; `flutter analyze` is clean; `flutter build web` passes; the PDF is unchanged.

## Phase 2 — Design system *(complete 2026-12-13; approved)*

**Result** (full evidence in [PHASE_2_REPORT.md](PHASE_2_REPORT.md)):
- **Checks:** `flutter analyze` reports *No issues found*. `flutter test` passes **512 / 512** (35 files, none skipped). `flutter build web --release --no-web-resources-cdn` succeeds.
- **Browser QA** (headless Chrome on the release build, at 1440, 1280, 768, 390 and 360 px, in Arabic RTL and English LTR, in all themes):
  - **79 / 80 checks** pass, with 0 console errors and 79 genuine screenshots in `docs/screenshots/phase2/`.
  - The one failure is 3D auto-rotation on the software renderer (SwiftShader) at 4× CPU. On the real GPU at 4× CPU the same check passes, but only at its limit (frame median 33.4 ms ≈ 30 fps, 25 fps average; touch drag 40 fps).
  - Mobile touch on the 3D stage rotates, tilts and zooms the model without scrolling the page or changing the onboarding step.
- **Stitch:** 11 side-by-side sheets (Stitch mockup vs the genuine Flutter screenshot) in `docs/screenshots/phase2/stitch-vs-flutter/`; the decisions are in STITCH_DESIGN_HANDOFF.md.
- **Independent review:** four groups of findings were fixed and verified, plus two found in integration:
  - RTL screen-reader node offset, fixed with `flutter-view { direction: ltr; }`;
  - the 3D stage's own backdrop blur, recomputed every frame while the model moves, is turned off with `GlassContainer(blurBackdrop: false)`. This is a precaution: repeated measurements showed no gain beyond run-to-run noise (PHASE_2_REPORT §4).
- **Preserved files:** the PDF, `data/*`, the Phase 0 documents and the bundled fonts are byte-identical to the pre-Phase-2 baseline (18 / 18 SHA-256 hashes, `docs/qa/phase2/protected_files_hash_check.txt`).
- **Deviations from the plan below:**
  - A real interactive 3D viewer was added at your request (GLB/glTF-ready; preview models are always labelled "not a museum artifact").
  - The component gallery is a normal route, `/design-system/...`, so it can be reviewed in the release build.
  - **GlassAudioPlayer moves to Phase 3**, with the real audio feature.
  - The responsive widget test covers 360, 390, 768, 1024 and 1440 px; the browser QA covers 360, 390, 768, 1280 and 1440 px.

**Plan:**

- Full design tokens: palette, semantic colours, blur and opacity, radii, shadows, spacing, breakpoints, motion.
- Typography scales for Arabic (Cairo / IBM Plex Sans Arabic) and English (Manrope / Inter).
- All 13 glass components (specification §10), with a reduced-effects fallback.
- Responsive scaffold with adaptive navigation (bottom bar, rail or top bar).
- Page transitions and micro-interactions, plus a reduced-motion setting.
- Common states: loading skeletons, empty, error with retry, and placeholders for images and the logo.
- Splash screen and onboarding (skippable; shown once; deep links bypass it).
- A component gallery route, shown in debug builds only, for review.
- **Exit test:**
  - Every component renders in all 3 themes, in both directions and at 360, 768 and 1440 px without overflow.
  - Widget tests cover the components and the theme and locale switch.
  - You review the visual direction. This is a **design approval gate**.

## Phase 3 — Public website (on local preview data) *(complete 2026-12-14; awaiting review)*

**Result** (full evidence in [PHASE_3_REPORT.md](PHASE_3_REPORT.md)):
- **Checks:** `flutter analyze` reports *No issues found*. `flutter test` passes **883 / 883** (52 files, none skipped). `flutter build web --release --no-web-resources-cdn --no-wasm-dry-run` succeeds.
- **Browser QA** (headless Chrome on the release build; 1440, 1280, 768, 390 and 360 px; Arabic RTL and English LTR; light, dark and midnight): **109 / 109 checks, 154 screenshots, 0 console errors (one earlier full run stopped on 3 browser timeouts; the flows passed when rerun, see PHASE_3_REPORT.md §7)**. Screenshots are in `docs/screenshots/phase3/`; the run log, report and harness are in `docs/qa/phase3/`.
- **Pages:** Home, Collection (grid and list, search, category, museum and sort filters, all states), Categories, Search, Artifact details (photograph stage, 3D viewer, original Arabic fields, English notice, Arabic and English audio guides, QR preview, related artifacts, favourite and share), Favorites (persistent), About and Settings. Routes, query parameters and the not-found page work as planned.
- **Data integrity:** the bundled seed is hash-checked on load and all 210 cells are compared in tests; nothing was invented. Missing photographs, audio and scans are labelled as pending; categories are labelled as proposed.
- **Independent review:** four reviewers, each checked by an adversarial verifier: 21 findings, 1 refuted, 19 fixed, 1 kept by design (remembered sort on Back). The final browser QA then found three more problems, all fixed with tests that fail on the old code: the screen-reader fix for cards had also hidden their tap action; four older controls had the same problem; and an artifact opened from a list kept the list's address in the browser bar (now `/artifacts/ART-NNNN`, so reloading or sharing opens the artifact).
- **Protected files:** the PDF and `data/artifacts.draft.json` are byte-identical (SHA-256 in PHASE_3_REPORT §8).
- **Deviations from the plan below:**
  - Home replaces the Phase 1 start screen at `/`; the review tools (component gallery and design checks) moved to Settings.
  - "Recently added" is omitted: the data has no real dates for when artifacts were added.
  - A QR panel was added to the artifact page. It encodes the current preview address and says so; final codes come with the published domain (Phase 5b / D4).
  - The 3D viewer from Phase 2 is used on the artifact page. Without a real scan it shows a labelled preview model, never presented as the artifact.
  - The audio section is not hidden: each language shows a "recording not yet available" panel in place of its player, and the player appears automatically once a recording is supplied.

**Plan:**

- **Data layer:** models with `fromJson`/`toJson`, the `ArtifactRepository` interface, and `SeedArtifactRepository` reading the bundled seed, with the hash verified at load and all 210 cells checked in tests.
- **Content and Arabic search:** effective-content resolution (source → approved correction; English → approved, otherwise a notice), and the Arabic normaliser plus search.
- **Pages:**
  - Home: hero, featured, categories, recent, statistics, introduction, footer.
  - Collection: grid, search, filters by category, museum and city (country only where stated), sorting, lazy loading, all states.
  - Artifact details: photograph-first layout, all fields, "not provided" for empty source cells, English notice, audio players hidden while no audio exists, a QR preview for the URL, related artifacts.
  - Also Categories, Search, Favorites (shared_preferences), About (placeholder text clearly marked until you supply it) and Settings, with the developer credit at the bottom only.
- **Routing:** route parameters (`/artifacts/:artifactId`), passing the artifact via `extra`, filters in query parameters, and a not-found page.
- **Exit test:**
  - Every page is reachable and works in both languages, all themes and at all breakpoints.
  - Favorites persist after a reload.
  - Search finds names with and without diacritics or hamza variants.
  - `/artifacts/ART-0005` opens directly.
  - The ART-0020 description shows «غير متوفر».
  - Router, widget and search tests pass.
- **Needs:** D5 (what the faculty museum holds) and D6 (field structure) are answered, or kept at their safe defaults.

### Phase 3 expansion — "Pure Liquid Glass" UI/UX ("Phase 3b") *(complete 2026-12-17; awaiting review)*

Requested after the base Phase 3 delivery above, as a visual and feature expansion of the same public website — no Phase 4 work, no new package, no PDF or source-data change. Full evidence in [PHASE_3_REPORT.md](PHASE_3_REPORT.md) §13.

**Result:**
- **Checks:** `flutter analyze lib test` reports *No issues found*. `flutter test` passes **1270 / 1270**. `flutter build web --release` succeeds (with `--no-tree-shake-icons`, needed only because this machine's Windows Application Control/WDAC policy blocks the icon-font subsetting step — a local machine policy, not a code defect).
- **Browser QA:** 40 genuine headless-Chrome screenshots (not AI-generated, not Stitch mockups), 0 console errors across the session, covering the majority of the acceptance checklist; remaining items are covered by the automated test suite or honestly listed as a limitation (PHASE_3_REPORT §13.6, §13.7).
- **Delivered:** five appearance styles × two colour directions with a live preview from real components and persisted Apply/Discard; five experience modes that change the actual Home/collection layout; two image presentations; artifact comparison; a fullscreen gallery; reading mode; advanced search filter chips; navigation reduced to exactly three primary destinations with every other page one tap away in a "More" menu plus its own Search button; a `GlassMaterial` hierarchy (crystal/liquid/frosted/floating/edge) alongside the unchanged Phase 2 glass levels.
- **One real bug found and fixed:** a test-timing bug in `test/screens/browse/browse_modes_test.dart` (asserting on lazily-built sliver content before scrolling it into view) — fixed in the test file only; no application code changed, no assertion weakened.
- **Protected files:** the PDF and `data/artifacts.draft.json` re-checked byte-identical after this expansion.
- **Deviations / honestly stated limitations:** performance profiling under DevTools was not carried out this pass (only indirect evidence: no console errors, no visible jank, passing perf-oriented tests); Gallery/Explore/3D experience modes were confirmed present in the mode selector but not each individually re-screenshotted after a mode switch; typing a live search query was not captured as a fresh screenshot due to a CDP/CanvasKit text-input limitation; touch/pinch gestures were not exercised in the headless browser (covered instead by the existing 3D-viewer gesture tests).

## Phase 4 — Authentication (Firebase)

- **Needs from you:** a Firebase project and web configuration (specification §21) and decision D1.
- **Setup:** FlutterFire configuration; `firebase_core` initialisation with the preview fallback kept.
- **Screens:** login, registration, forgot password, profile (display name, email-verification status, resend link, password reset, logout). Every form uses `Form`, `TextFormField`, `GlobalKey<FormState>` and validators with localised errors.
- **Users and guards:** a `users/{uid}` profile document with no password; go_router guards and redirects with the `from` return path; `authStateProvider`.
- **Rules:** a first version of the Firestore rules (users and read-only public collections).
- **Exit test:**
  - Register, then verify the email (if D1 is approved), log out and log in.
  - Reset the password.
  - The guard redirects anonymous users from `/dashboard` and returns them after login.
  - Auth tests run with mocks.
  - No password appears in Firestore.

## Phase 5 — Admin dashboard (Firestore + Storage)

Split into two reviewable parts.

**5a — Content management**
- Firestore repositories.
- **Seed import**: verified, idempotent, all 210 cells compared after writing; status per D3.
- Overview cards and charts.
- Artifact list with search, filter and sort.
- Add/edit form with all fields. Source is read-only for PDF artifacts, and edits go to corrections and `en`.
- Delete with confirmation, plus Trash and restore (D2).
- Publish and unpublish with the gate (D3); preview.
- Category management: create, edit, delete when safe, reassign.
- Issue register and audit log.
- The public site switches to the Firestore repository (published only).

**5b — Media and QR**
- Images: multiple upload with progress and errors, preview, remove, replace, reorder, choose the primary.
- Arabic and English MP3: upload, preview playback, replace, remove, with progress and errors.
- Storage rules and bucket CORS.
- QR: preview, PNG/SVG download and print, stable per ID (**the domain must be decided first, D4**).
- Live tracker view: missing photographs, Arabic audio or English audio.

**Exit test:**
- A member performs the full lifecycle on a test artifact.
- Anonymous users cannot see drafts, even by direct URL.
- `source` edits are rejected by the rules.
- Every write has an audit entry.
- The seed-fidelity report shows 210/210.
- Replacing audio keeps the old file until confirmed.
- The QR code opens the right page on a phone.

## Phase 6 — Integrations and data completion

- **Wikimedia API with dio:** `WikimediaApiService`, models with `fromJson`, Riverpod state, loading, error, empty and retry states, `DioException` mapping, and the "Explore more" page plus the optional per-artifact external link. Everything is labelled as external.
- **Persistence and offline:** a review of shared_preferences coverage and Firestore offline caching for web.
- **Hardening:** security rules hardened and finalised; Storage rules using cross-service checks on published status.
- **Exit test:** API tests with a mocked adapter cover success, 404, timeout and retry; no external text is stored in Firestore.

## Phase 7 — Testing and optimisation

- Responsive testing on real devices and sizes, plus an accessibility pass: contrast on glass, keyboard, semantics, focus, reduced motion.
- Performance: blur budget, image sizes, deferred loading, first-load time.
- Security rules tests on the emulator. This **needs Java and the Firebase CLI installed**, with your approval.
- An error-handling review: no dead buttons, no unhandled futures.
- **Exit test:** the full test suite passes; `flutter analyze` reports no issues; `flutter build web --release` succeeds; the rules tests pass.

## Phase 8 — Final review and deployment

- Complete FINAL_REQUIREMENTS_CHECKLIST, ticking verified items only and listing anything deferred with a reason.
- README covering run, build, deploy, Firebase configuration, CORS and the content workflow.
- Firebase Hosting configuration (SPA rewrite), deployment to the chosen domain (D4), and a production smoke test.
- **Ongoing:** attach the media you send, artifact by artifact, and update ASSET_TRACKER. Publish artifacts as they are ready. Resolve flagged items when you answer them (D7).

## Recommended order and dependencies

`0 → 1 → 2 → 3 → 4 → 5a → 5b → 6 → 7 → 8`

| Dependency | First needed |
|---|---|
| Your approval to start | Phase 1 |
| Design approval | End of Phase 2 |
| D5, D6 | Phase 3 (safe defaults otherwise) |
| Firebase project and configuration, D1 | Phase 4 |
| D2, D3 | Phase 5a |
| D4 (domain) | Phase 5b, before printing QR codes |
| Java, Firebase CLI | Phase 7 (the Firebase CLI may be used earlier, for deploys and rules) |
| Logo, About text, hero photos, artifact media | Any time; placeholders until then |

**Why this order:**
1. The design system (2) comes before any page, so every page uses the shared components.
2. The public site (3) can be finished and reviewed on the verified seed data **before Firebase credentials exist**.
3. Authentication (4) comes before the dashboard (5), because the guards and rules depend on it.
4. The Wikimedia integration (6) is independent and is placed after the core museum features.
