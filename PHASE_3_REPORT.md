# PHASE 3 REPORT: Public museum website

> **Status (2026-12-17): COMPLETE, awaiting your review** — including the expanded "Phase 3b" Pure Liquid Glass UI/UX scope described in §13. Phase 4 has **not** been started.
> Firebase is not initialised. There is no dashboard and no authentication. Every page reads the 21 artifacts from the bundled catalogue file, which is verified by SHA-256 before use.
>
> **§1–§12 below describe the original Phase 3 delivery (2026-12-14: 883 tests, 109 browser QA checks).** They are kept unchanged as the historical record of that delivery. **§13 is the Phase 3b expansion delivered on 2026-12-17** (appearance styles, experience modes, image presentations, compare, fullscreen gallery, reading mode, advanced search, three-item navigation), with its own, separately-run verification (1270 tests, genuine browser screenshots). Read §13 for the current state of the site; §1–§12 for how the base Phase 3 site was built and reviewed.

## 1. Summary

The public website is built in Flutter on the Phase 2 design system: the shell, the eight pages, the artifact page with its 3D tab, separate Arabic and English audio, favourites, sharing and a QR code.

| Check | Result |
|---|---|
| `flutter analyze` | **No issues found** |
| `flutter test` | **883 / 883 pass** (52 files, none skipped) |
| `flutter build web --release --no-web-resources-cdn --no-wasm-dry-run` | **Succeeds** |
| Browser QA (headless Chrome, release build) | **109 / 109 checks, 154 screenshots, 0 console errors (second full run; the first had 3 browser timeouts, see §7)** |
| Independent review | 4 dimensions, each with an adversarial verifier: 21 findings, 1 refuted. Everything else is fixed or documented. The final browser QA found 3 more problems; all are fixed with tests (§5, rows 6, 19, 20) |
| Protected files | The PDF and `data/artifacts.draft.json` are byte-identical (§8) |

## 2. Design

**Google Stitch.** Five screens were generated with `generate_screen_from_text` in the Phase 2 Stitch project, using its design system:
- home on desktop (light) and on mobile (dark);
- collection on desktop (light);
- artifact details on desktop (dark);
- categories on desktop (midnight).

They are in `design/stitch/phase3/` (screens, HTML, `manifest.json`). The prompts used only real catalogue data. Navigation items and footer links that Stitch invented (virtual tour, privacy policy, terms, contact, copyright line) were **not** adopted.

Side-by-side sheets (Stitch mockup next to the genuine Flutter screenshot) are in `docs/screenshots/phase3/stitch-vs-flutter/`. The mockups are design references only. The screenshots are the evidence of what was built.

**Direction.** Editorial layouts on the palette (#0B302B, #09231F, #C6A05E, #EAD7B9, #FAF3E8, #49352A):
- arched vitrine niches, gold hairlines and large Arabic display type (Cairo);
- glass used for content cards only, with no glow, neon or decorative gradients;
- motion limited to entrances, scroll reveals and a 2 px hover lift, all of which honour reduced motion.

## 3. What was built

| Area | What it does | Main files |
|---|---|---|
| **Data layer** | `Artifact` / `MuseumCollection` models (`fromJson` / `toJson`). `SeedArtifactRepository` reads the catalogue file, checks its SHA-256 and parses it; a failed load is not cached, so Retry loads again. Arabic search normaliser. Search, filter and sort with URL query parameters. Riverpod providers for the collection, artifact, query, layout and favourites | `lib/models/artifact.dart`, `museum_collection.dart`, `lib/repositories/artifact_repository.dart`, `lib/core/utils/arabic_normalizer.dart`, `lib/services/collection_search.dart`, `lib/providers/collection_providers.dart` |
| **Public shell** | Top bar on laptop and desktop; glass bottom bar plus a "More" sheet on mobile and tablet; editorial footer | `lib/screens/public/public_shell.dart`, `widgets/public_page.dart` |
| **Home** | Hero; introduction (placeholder box for the faculty's text); figures computed from the data (21 artifacts, 8 museums, 8 cities, 5 proposed categories); a selection of six artifacts; categories; the story of the collection; museums with counts; closing call to action | `lib/screens/home/` (11 files) |
| **Collection** | Grid or list; search (debounced, kept in the URL); filters by category, museum, city and period (a sheet on mobile); sort by catalogue order, name, oldest or newest; active-filter chips; loading skeleton, empty and error states with Retry. Lazy slivers | `lib/screens/collection/` |
| **Categories** | Five proposed categories in alternating editorial panels, each with its count, its first three artifacts and a link to the filtered collection. Counts come from the data | `lib/screens/categories/` |
| **Search** | Search across name, museum, museum number, city, period, date, materials and provenance. It ignores diacritics, tatweel and hamza / taa marbuta / alif maqsura variants. Results are grouped by the matching field, with suggestions from the data and "Open in the collection" | `lib/screens/search/` |
| **Artifact page** | A stage with Photographs and 3D tabs:<br>• the photograph placeholder is labelled as such;<br>• the 3D tab says no scan exists, and offers a separate preview model labelled "not a museum artifact".<br>The catalogue table is verbatim, with «غير متوفر» / "Not provided" for empty cells. The English interface shows the Arabic source with a notice. Two independent audio rows (Arabic, English): a player appears only when a recording exists, and only one plays at a time. Favourite, share (copy link on desktop, native share on touch devices), permanent URL with a QR code, related artifacts, and previous / next | `lib/screens/artifact/`, `lib/widgets/glass/glass_audio_player.dart`, `lib/core/platform/`, `lib/widgets/collection/artifact_qr_code.dart` |
| **Favourites** | Add and remove from any card or the artifact page; stored on the device (`favorites.artifactIds`); empty vitrine; clear all with confirmation | `lib/screens/favorites/`, `lib/widgets/collection/favorite_button.dart` |
| **About** | Editorial chapters: introduction, mission, educational role, faculty and university. Texts the owner must supply are clearly marked "Placeholder"; no quotation or fact is invented | `lib/screens/about/` |
| **Settings** | Language, theme, display options (reduce motion, reduce transparency), account (local preview: Firebase not configured), application information, review tools (design system, replay introduction). The developer credit is the very last item on the page, below the footer | `lib/screens/settings/` |
| **Shared widgets** | Artifact card, list row, thumbnail (the photograph when supplied, otherwise the labelled niche), source text, favourite button, states, QR code | `lib/widgets/collection/` |

**Routing.** All public pages are in one `ShellRoute`:
- filters are carried in query parameters;
- an artifact opened from a card is passed as `extra`, so it shows at once;
- `/artifacts/ART-NNNN` opens directly, as a QR code would, without the splash;
- a malformed or unknown ID shows "not found".

**Localisation.** 269 keys, written as per-page fragments in `lib/localization/fragments/` and merged by `tool/merge_l10n.dart`. Arabic is RTL, English LTR. Catalogue values are never translated.

## 4. Data integrity

- The Arabic source values are shown exactly as written; a test compares all 210 cells with the data file character for character.
- The two empty cells of ART-0020 show «غير متوفر».
- No images, audio or 3D scans exist in the data. Every place that would show them says so ("Photograph in preparation", "Recording not yet available", "No 3D scan of this artifact is available yet").
- Card and list thumbnails switch to the real photograph automatically once one is supplied.
- Categories are always marked as proposed, visibly on the category pages and for screen readers on every card.
- Settings and the footer describe the data as "integrity-checked; preliminary, under review". They do not call it verified content.

## 5. Independent review and fixes

Four reviewers worked independently:
- content integrity;
- correctness;
- responsive and accessibility;
- web platform.

Each reviewer's findings went to a verifier who tried to refute them. Of 21 findings, 1 was refuted: the footer links meet 48 px through the theme's padded tap targets.

| # | Finding (verdict) | Fix |
|---|---|---|
| 1 | A failed catalogue load stayed cached, so Retry could never recover (confirmed) | The failed future is dropped; tests cover an async and a synchronous failure followed by a successful retry |
| 2 | Opening a result within 250–300 ms of typing was undone by the delayed URL update on Search and Collection (confirmed) | The delayed update is skipped once another page is on top; widget tests on a fake clock fail without the fix. In the browser, two traced runs won the race (clicks 257 and 260 ms after typing) and the artifact stayed open (`docs/qa/phase3/browser_race_trace.txt`); headless timing cannot produce the race on demand, so the browser QA checks the result instead |
| 3 | Every typing pause added a browser-history entry (confirmed) | Typing replaces the current entry (`Router.neglect`); filter and sort changes still add entries; a test records the browser channel |
| 4 | A loading or buffering recording was not paused when the other started, so both could play (confirmed, latent) | Loading recordings are paused too; a requested pause is no longer reported as an error |
| 5 | No way to stop a recording while it buffered (confirmed, nit) | The button stays a pause button, ringed by the loading arc |
| 6 | Cards were read twice by screen readers (confirmed) | `GlassCard.excludeChildSemantics`; one complete label: name, museum, ID, category (proposed), photograph pending. It uses English separators in English. Test added. **The first version of this fix hid the card's tap action too**, so a screen-reader user (or a click on the web while semantics were on) could not open a card. The final browser QA caught it. Now only the card's content is hidden, inside the InkWell. A test checks the tap action, the focus flag and that a screen-reader tap opens the artifact; it fails on the first version |
| 7 | Museum tiles overflowed at text ×1.5 (confirmed) | Tile height grows with the text scale; text ×1.5 added to the responsive matrix |
| 8 | Category link and count rows overflowed at large text (confirmed, nit) | Flexible text with ellipsis |
| 9 | The audio lead claimed recordings exist when none do (plausible) | A separate "no recordings yet" lead when neither exists |
| 10 | "Verified catalogue" wording (confirmed, nit) | "Integrity-checked; preliminary, under review" |
| 11 | Category on cards not marked as proposed (plausible) | Added to the card's spoken label; the category pages show it visibly |
| 12 | Developer credit above the site footer (plausible) | Moved inside the footer as the last item of the Settings page; the test checks it is below the footer links |
| 13 | List thumbnails had no visible "no photograph" mark (plausible) | A small "no photography" badge |
| 14 | A real scan would be announced as "preview model, not an artifact" (confirmed, latent) | A separate label for an artifact's own scan; viewer test added |
| 15 | Cards would keep the placeholder after photographs are added (confirmed, latent) | `ArtifactThumbnail` shows the primary photograph when present |
| 16 | Filter sheet Reset also cleared the search text, so its count was wrong (confirmed, nit) | Reset clears only the facets; test added |
| 17 | Arabic lines flush-left in the English interface (plausible) | Lines stay right-aligned; the block sits on the left |
| 18 | Back/Forward may show `/collection` in the remembered sort order (confirmed, nit) | **Not changed (by design):** a URL without a sort uses the remembered sort. Documented in §9 |
| 19 | Found while fixing 6, older than Phase 3: the site-name button, the filter pills, the filter menus and the photo thumbnails hid their own tap action in the same way | Same fix in all four. `test/widgets/semantics_tap_actions_test.dart` checks the button flag, the tap action and a screen-reader tap; all three tests fail on the old code. The thumbnails only appear once photographs exist, so they are covered by the same pattern but not by a test |
| 20 | Found by the final browser QA, older than Phase 3's review: an artifact opened from a list (collection, search, favorites, home, related) is pushed on top of it, and go_router by default keeps the list's address in the browser bar. Reloading, bookmarking or copying the link then led back to the list, not to the artifact | `GoRouter.optionURLReflectsImperativeAPIs = true` in `app_router.dart`: the address bar shows `/artifacts/ART-NNNN` (every pushed route is a valid deep link) while the list keeps its scroll and search underneath. A history test checks the address sent to the browser, Back to the list with its search, and Forward to the artifact; it fails without the setting. The browser QA checks the address after opening from Search and Collection, and that reloading it shows the same artifact |

Integration also fixed:
- the phone top bar overflow;
- a hero overflow at 1024×768;
- the related-artifacts row at 390 px;
- a dart2js interop tear-off that broke the release build;
- share feedback in desktop browsers.

## 6. Tests

**`flutter test`: 883 / 883 pass, 0 failed, 0 skipped, in 52 files** (machine-readable run, 2026-12-14). `flutter analyze`: *No issues found*.

| Area | Files | Tests |
|---|---|---|
| Public pages (Phase 3) | 8 | 177 |
| Data, search and providers | 7 | 90 |
| Routing and browser history | 2 | 20 |
| Responsive matrix (every public route at each size, both languages; text ×1.5) | 1 | 188 |
| Widgets (glass, collection, semantics, motion, settings) | 12 | 55 |
| 3D viewer and engine | 8 | 120 |
| App, theme, onboarding, splash, design system, core | 14 | 233 |

Per file (Phase 3 files and files extended in Phase 3):

| File | Tests |
|---|---|
| `test/data/arabic_normalizer_test.dart` | 14 |
| `test/data/collection_search_test.dart` | 25 |
| `test/data/seed_repository_test.dart` | 18 |
| `test/models/artifact_model_test.dart` | 7 |
| `test/providers/collection_providers_test.dart` | 18 |
| `test/responsive/responsive_matrix_test.dart` | 188 |
| `test/routing/browser_history_test.dart` | 11 |
| `test/screens/public/about_screen_test.dart` | 18 |
| `test/screens/public/artifact_details_test.dart` | 29 |
| `test/screens/public/categories_screen_test.dart` | 20 |
| `test/screens/public/collection_screen_test.dart` | 26 |
| `test/screens/public/favorites_screen_test.dart` | 17 |
| `test/screens/public/home_screen_test.dart` | 21 |
| `test/screens/public/search_screen_test.dart` | 25 |
| `test/screens/public/settings_screen_test.dart` | 21 |
| `test/widgets/collection/artifact_card_semantics_test.dart` | 3 |
| `test/widgets/collection/artifact_qr_code_test.dart` | 2 |
| `test/widgets/glass/glass_audio_player_test.dart` | 10 |
| `test/widgets/semantics_tap_actions_test.dart` | 3 |
| `test/widgets/three_d/glass_3d_viewer_test.dart` | 25 |

Added during the final checks, each confirmed to fail on the old code before the fix was restored:
- `artifact_card_semantics_test`: the card keeps its tap action, button flag and focus, and a screen-reader tap opens the artifact.
- `semantics_tap_actions_test` (3 tests): the site-name button, a category pill and the three filter menus keep their tap action.
- `browser_history_test`: an artifact opened from the collection puts `/artifacts/ART-0003` in the browser history, and Back and Forward work.

Phase 1–2 tests that expected the temporary start screen at `/` were migrated to Home and to Settings, which now holds the review tools. **No test was weakened or deleted.** One audio test was rewritten for the new behaviour: the button stays a pause button while loading. It now checks more than before (pause works during buffering).

## 7. Browser QA and screenshots

**Final run:** **109 / 109 checks passed**, 154 screenshots, 0 console errors. It was run with headless Chrome on the release build (`flutter build web --release`), served locally. The log is in `docs/qa/phase3/qa3_full_run.txt` and the machine-readable report in `qa3_report.json`.

| Scenario | Checks | What it covers |
|---|---|---|
| routeMatrix | 64 | Every public route (`/`, `/collection`, `/categories`, `/search`, `/artifacts/ART-0001`, `/favorites`, `/about`, `/settings`) at 1440, 1280, 768, 390 and 360 px, in Arabic (RTL) and English (LTR), and in the light, dark and midnight themes |
| homeActions | 5 | The home buttons, the featured selection and the category panels open the right addresses |
| collectionFlow | 6 | Category filter from the URL, search by museum number, the query kept in the URL, the empty state and "Clear filters", the mobile filter sheet |
| searchFlow | 9 | Search ignores hamza and diacritics; suggestions; typing writes the query to the URL without adding history entries; a result opened right after typing opens at `/artifacts/ART-NNNN` and survives a reload; English UI searches the Arabic catalogue |
| artifactFlow | 15 | Deep link, verbatim museum number, photo marked as pending, favorites saved and kept after reload, share copies the permanent address, the 3D tab says no scan exists and the viewer is labelled as a preview, «غير متوفر» for missing fields (ART-0020), QR panel, not-found pages, English UI keeps the Arabic source |
| mobileNavigation | 4 | Bottom bar, the "More" sheet, categories and a filtered collection on a phone |
| settingsPage | 4 | The developer credit appears in Settings only (absent from `/`, `/about`, `/collection`) |
| favoritesEmptyAndClear | 2 | The empty favorites page and a stored list of three |

**First attempt.** The first full run on the same build had 87/90 checks passing (`qa3_full_run_attempt1.txt`). Three flows stopped on 60-second browser timeouts (`Runtime.evaluate` and `Page.navigate`) while the headless tab was not responding. No check failed on content. The same three flows were then run on their own (search twice), and every check passed. The second full run passed every check. This looks like an intermittent stall in the headless test browser. It was not reproduced, and a fault in the site has not been ruled out, so it is recorded here rather than hidden.

**Screenshots** (`docs/screenshots/phase3/`), all genuine captures of the running build:
- `m-*` (64): the route matrix, one per route, size, language and theme.
- `s-*` (69): scrolled frames of long pages (home, artifact, about, categories, settings).
- `f-*` (21): flow states: search results, filters, favorites, share, 3D preview, QR, not-found.
- `stitch-vs-flutter/` (5 sheets): each Google Stitch mockup (the design reference) beside the matching genuine Flutter screenshot, labelled as such.

**Archived harness** (`docs/qa/phase3/`): `cdp.mjs` (a minimal Chrome DevTools client), `qa3.mjs` (the scenarios), `compare3.mjs` and `compare3_pairs.json` (the comparison sheets), and `dbg_s7.mjs` (the search-race trace script, see `browser_race_trace.txt`). Their paths point at the original scratch folder and have to be adjusted before a rerun.

## 8. Protected files

Checked on 2026-12-14 after the final build (`docs/qa/phase3/protected_files_hash_check.txt`):

| File | SHA-256 | Result |
|---|---|---|
| `داتة متحف الكليه.pdf` | `ad159361e57e41a8411585ffcc451b16330750b0677250830913b78f98d6b1f3` | identical to the baseline |
| `data/artifacts.draft.json` | `61cd91a7450af07b73b77fd31949fc9611e07784d3349cae72c541f3914ded5e` | identical to the baseline |

The app reads the seed from `data/` as a bundled asset and checks the same hash when it loads, so the site cannot show a changed file.

## 9. Known limitations (honest list)

- **No media in the data:** no photographs, audio or 3D scans exist for any artifact. All are shown as pending, never invented. Audio and photograph display were tested with fake recordings and data only.
- **The home selection** (ART-0001, 0011, 0019, 0006, 0004, 0009) is an editorial choice, not an owner decision. It is listed in `lib/screens/home/widgets/home_data.dart`.
- **Intermittent browser timeouts in QA:** one of two full runs stopped three flows on 60-second headless-Chrome timeouts, with no content failure. The cause was not reproduced (§7).
- **"Recently added" is omitted:** the data has no real dates for when artifacts were added, and inventing an order would mislead.
- **About and the home introduction** are placeholders until the faculty supplies the texts (spec R11).
- **The QR code** encodes the current preview address (`<origin>/artifacts/ART-NNNN`), and the page says so. Final codes, plus download and printing, come with the published domain (Phase 5b / D4). It was not scanned with a real phone in this phase.
- **Real 3D scans** from a network URL are not loaded by the current `ModelLoaderService`, which reads assets only. This is ready in the UI and needed when scans arrive.
- **ART-0005's period** is classified `old_kingdom`, exactly as written in the seed data.
- **Collection history:** going Back/Forward to a `/collection` URL without a `sort` shows the remembered sort, not necessarily the one used when that entry was made (finding 18).
- **GlassDropdown** is not used on public pages: filters use pills and menus, which suit Arabic labels of varying length.
- **Unused Phase 1 files:** the start screen in `lib/screens/foundation/` is no longer routed. It is kept, not deleted, under the "do not delete existing files" rule.
- **Search field and a screen reader switched on late:** if semantics are turned on after the search field has already taken focus (only seen when the QA harness switches them on after load), typed text goes to a detached input until the field is focused again. With semantics on from the start (how screen readers normally work) typing works; the QA reaches the page that way. Not tested with a real screen reader.
- **The typing race in the browser:** headless Chrome cannot produce a click inside the 250–300 ms debounce on demand. The race is proven by widget tests on a fake clock; two traced browser runs that won the race behaved correctly (`docs/qa/phase3/browser_race_trace.txt`).
- **Audio playback in the browser** was not exercised with a real MP3, because none exists. The web implementation uses the browser's `HTMLAudioElement` and is covered by unit tests with fakes.

## 10. Files created or modified in Phase 3

The paths below were created or changed after the Phase 2 report (generated files in `lib/localization/generated/` are not listed).

- **Data and logic:**
  - `lib/models/artifact.dart`, `museum_collection.dart`
  - `lib/repositories/artifact_repository.dart`
  - `lib/services/collection_search.dart`, `preferences_service.dart`
  - `lib/providers/collection_providers.dart`
  - `lib/core/utils/arabic_normalizer.dart`
  - `lib/core/platform/audio_playback{,_stub,_web}.dart`, `share_link{,_stub,_web}.dart`
- **Routing and shell:**
  - `lib/routing/app_router.dart`, `app_routes.dart`
  - `lib/screens/public/public_shell.dart`, `widgets/public_page.dart`
- **Pages:**
  - `lib/screens/home/` (`home_screen.dart`, plus `widgets/` with gallery_architecture, home_categories, home_closing, home_data, home_featured, home_hero, home_museums, home_ornaments, home_statistics, home_story)
  - `lib/screens/collection/` (`collection_screen.dart`, plus `widgets/` with artifact_list_row, choice_pill, collection_chips, collection_facets, collection_results, collection_toolbar, filter_menu, filter_sheet)
  - `lib/screens/categories/` (`categories_screen.dart`, `widgets/category_panel.dart`)
  - `lib/screens/search/` (`search_screen.dart`, `widgets/search_logic.dart`, `search_sections.dart`)
  - `lib/screens/artifact/` (`artifact_details_screen.dart`, `artifact_providers.dart`, plus `widgets/` with artifact_audio_guide, artifact_description, artifact_info, artifact_page_parts, artifact_related, artifact_stage)
  - `lib/screens/favorites/` (`favorites_screen.dart`, `widgets/favorites_widgets.dart`)
  - `lib/screens/about/` (`about_screen.dart`, `widgets/about_sections.dart`, `editorial_widgets.dart`)
  - `lib/screens/settings/` (`settings_screen.dart`, `widgets/settings_sections.dart`)
- **Widgets:**
  - `lib/widgets/collection/` (artifact_card, artifact_photo, artifact_placeholder, artifact_qr_code, collection_view, favorite_button, source_text)
  - `lib/widgets/glass/glass_audio_player.dart`, `glass_card.dart`
  - tap-action fix in older controls: `lib/screens/collection/widgets/choice_pill.dart`, `filter_menu.dart`, `lib/screens/public/public_shell.dart`, `lib/screens/artifact/widgets/artifact_stage.dart`
  - `lib/widgets/three_d/glass_3d_viewer.dart`
  - `lib/screens/design_system/widgets/components/dashboard_demo.dart`
- **Localisation:**
  - `lib/localization/fragments/00_core.json`, `10_home.json`, `20_collection.json`, `30_artifact.json`, `40_pages.json`
  - `lib/localization/arb/app_ar.arb`, `app_en.arb`
  - `lib/localization/collection_labels.dart`
  - `tool/merge_l10n.dart`
- **Project:**
  - `pubspec.yaml`, `pubspec.lock` (`qr` 4.0.1 added; `crypto` direct; the seed file declared as an asset)
  - `DESIGN_SYSTEM.md`, `README.md`, `DEVELOPMENT_PHASES.md`, `FINAL_REQUIREMENTS_CHECKLIST.md`, this report
- **Tests:**
  - `test/data/` (seed_repository, arabic_normalizer, collection_search)
  - `test/models/artifact_model_test.dart`
  - `test/providers/collection_providers_test.dart`
  - `test/screens/public/` (home, collection, categories, search, artifact_details, favorites, about, settings)
  - `test/widgets/collection/` (artifact_qr_code, artifact_card_semantics)
  - `test/widgets/semantics_tap_actions_test.dart`
  - `test/widgets/glass/glass_audio_player_test.dart`
  - migrated: `test/app/museum_app_test.dart`, `document_language_and_motion_test.dart`, `test/routing/app_router_test.dart`, `browser_history_test.dart`, `test/screens/onboarding_test.dart`, `splash_flow_test.dart`, `test/widgets/settings/display_options_test.dart`
  - extended: `test/routing/browser_history_test.dart` (artifact address), `test/responsive/responsive_matrix_test.dart`, `test/widgets/three_d/glass_3d_viewer_test.dart`, `test/helpers/test_app.dart`
- **Evidence:** `design/stitch/phase3/`, `docs/screenshots/phase3/`, `docs/qa/phase3/`

## 11. How to run

```bash
flutter pub get
flutter run -d chrome
# release build, as a visitor sees it:
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run
npx serve -s build/web -l 8080      # then open http://localhost:8080
```

Useful addresses:
- `/` home; `/collection`; `/collection?category=deities`; `/categories`; `/search?q=تحتمس`;
- `/artifacts/ART-0005` (as a QR code opens it); `/artifacts/ART-0020` (empty cells);
- `/favorites`; `/about`; `/settings`;
- `/design-system/components` (review tools).

## 12. Next

Phase 4 (authentication with Firebase) starts **only after your explicit approval**. It needs a Firebase project supplied by you; no credentials will be invented.

---

## 13. Phase 3 expansion ("Phase 3b" — Pure Liquid Glass UI/UX), 2026-12-17

This section records the expanded Phase 3 scope requested after the original delivery above: a "Pure Liquid Glass" visual transformation, five appearance styles, two colour directions, five experience modes, two image presentations, artifact comparison, a fullscreen gallery, reading mode, advanced search, and a three-item primary navigation — built on top of, and without removing, anything in §1–§12. No Phase 4 work (Firebase, authentication, dashboard) was started; no PDF or source-data file was touched; no new package was added.

### 13.1 Summary

| Check | Result |
|---|---|
| `flutter analyze lib test` | **No issues found** |
| `flutter test` | **1270 / 1270 pass** (0 failed) |
| `flutter build web --release` | **Succeeds** (with `--no-tree-shake-icons`; see §13.5) |
| Browser QA (genuine headless-Chrome screenshots) | **40 real screenshots**, 0 console errors/exceptions across the whole session; covers the majority of the acceptance checklist (§13.6); remaining items are either covered by the automated test suite instead or stated as a limitation (§13.7) |
| Protected files | The PDF and `data/artifacts.draft.json` are still byte-identical (§13.4), re-checked after all Phase 3b work |

### 13.2 What was added

| Area | What it does | Main files |
|---|---|---|
| Appearance system | `AppearanceStyle` (Natural Calm *default/recommended*, Soft Minimal, Botanical, Warm Heritage, Midnight Calm) × `ColorDirection` (Natural colours, Classic museum colours); `AppearanceSettings.recommended` / `.phase2Identity` (reproduces the exact pre-expansion look); `resolveThemeVariant`/`forcedDarkReason` combine this with the existing Light/Dark/Midnight/System theme choice without either overwriting the other; `MuseumTokens` (25 semantic tokens) built per combination with the same 4.5:1 contrast floor as the Phase 2 themes | `lib/models/appearance_settings.dart`, `lib/theme/appearance/` |
| Appearance Studio | `/settings/appearance`: style and colour-direction pickers; a **live preview built from real app components** (an actual artifact card, its favourite button, a reading-glass text sample), with its own Light/Dark/Midnight preview toggle that affects only the preview; Apply / Discard changes; visitor customisation of accent, background, surface and glass clarity/intensity, all persisted and safe-contrast-checked | `lib/screens/appearance/` |
| Experience modes | Five modes — Cinematic, Classic museum *(default)*, Gallery, Explore, 3D — each resolving to a distinct `ExperienceProfile` that changes the actual Home layout and card/grid presentation, not just colours; a mode-selector sheet describing all five | `lib/theme/experience/experience_profile.dart`, `lib/screens/home/home_screen.dart` |
| Image presentation | Editorial *(default)* and Dominant; images always `BoxFit.contain`, never stretched; a missing photograph always shows an honest "photograph in preparation" placeholder | `lib/models/appearance_settings.dart`, `lib/widgets/collection/artifact_photo.dart` |
| Compare | `/compare`: select up to four artifacts and see them side by side; an explicit, honest empty state when nothing is selected yet | `lib/screens/compare/`, `lib/widgets/compare/` |
| Fullscreen gallery | `/artifacts/:id/gallery?image=N`, reached from a "View fullscreen" button; zoom/pan, previous/next, keyboard (arrow keys, Escape) and touch; an honest "no photographs yet" state when an artifact has none | `lib/screens/gallery/` |
| Reading mode | `/artifacts/:id/read`: text size (A−/100%/A+), line spacing (Compact/Comfortable/Airy), interface language (العربية/English); the artifact's original Arabic text is shown exactly as recorded, never altered, with an honest "English translation not yet available" notice where no reviewed translation exists | `lib/screens/reading/` |
| Advanced search | Field-scope chips (All fields/Name/Description/Materials) and metadata filter chips (museum, museum number, current city, period/dynasty); diacritic- and hamza-form-insensitive; bilingual (category and period names also work typed in English) | `lib/screens/search/`, `lib/screens/collection/widgets/filter_panel.dart`, `filter_sheet.dart` |
| Navigation | **Exactly three** primary destinations (Home, Collection, Favorites) at every window size, enforced by `MuseumNavigation.primary` and verified at 390/834/1440 px; every other page (Search, Categories, Compare, About, Settings, Appearance) is one tap away in a "More" menu, and Search also keeps its own dedicated top-bar button; no route removed; `LiquidTabBar` is a spring-animated (`SpringSimulation`) tab bar with a liquid-glass lens indicator | `lib/widgets/navigation/`, `lib/screens/public/public_shell.dart` |
| Glass material hierarchy | `GlassMaterial` (crystal, liquid, frosted, floating, edge) alongside the unchanged subtle/regular/elevated `level:` API; `liquid_glass_painter.dart` is a static, `RepaintBoundary`-wrapped optical approximation — documented in its own code comment as not real refraction, and never claimed as such in the UI | `lib/widgets/glass/glass_container.dart`, `lib/theme/appearance/liquid_glass_painter.dart` |
| Identity palette | #0B302B, #09231F, #C6A05E, #EAD7B9, #FAF3E8, #49352A remain available via `AppPalette`; "Natural Calm" / `AppearanceSettings.phase2Identity` reproduces the original Phase 2 look exactly, pixel-for-pixel in intent | `lib/theme/app_palette.dart`, `lib/models/appearance_settings.dart` |

### 13.3 Tests

**`flutter test`: 1270 / 1270 pass, 0 failed, 0 skipped.** `flutter analyze lib test`: *No issues found*. This total includes every test from the original Phase 3 delivery (§6 above) plus new tests for the appearance system, experience modes, navigation, compare, gallery and reading mode added in this phase.

**One real bug was found and fixed during this phase**, in the test suite, not the app: 10 tests in `test/screens/browse/browse_modes_test.dart` were failing because the test helper asserted on widgets built lazily inside a `CustomScrollView`/`SliverList`/`SliverGrid` (the Classic home's statistics band below its hero; the collection grid below an enlarged header at 390 px + 1.3× text scale) before scrolling them into view. This is a test-timing bug in the test file's own waiting/scrolling logic — `HomeScreen`, `PublicPage` and `ArtifactGridSliver` were all read in full during diagnosis and are correct; lazy sliver building there is intended for performance, not a defect. Fixed by waiting for an eagerly-built anchor widget (`HomeHero`, or a known grid item) first and scrolling explicitly before asserting. **No application code was changed for this fix, and no test assertion was weakened or removed** — the same strict checks now simply run after the relevant widget is actually on screen.

### 13.4 Protected files

Re-checked after all Phase 3b work, 2026-12-17:

| File | SHA-256 | Result |
|---|---|---|
| `داتة متحف الكليه.pdf` | `ad159361e57e41a8411585ffcc451b16330750b0677250830913b78f98d6b1f3` | identical to the baseline in §8 |
| `data/artifacts.draft.json` | `61cd91a7450af07b73b77fd31949fc9611e07784d3349cae72c541f3914ded5e` | identical to the baseline in §8 |

### 13.5 Production build

`flutter build web --release` initially failed at the icon-font tree-shaking step: this machine's Windows Application Control (WDAC) / Smart App Control security policy blocks `font-subset.exe` from running at all (`An Application Control policy has blocked this file`). This is a local machine security policy, **not a code defect** — the same policy also blocked a newly-installed QA tool's binary (§13.6). The build was retried with `--no-tree-shake-icons`, which only skips that one font-size optimisation (a slightly larger bundled icon font, no functional difference), and succeeded: `√ Built build\web`. No application code change was needed.

### 13.6 Browser QA (genuine screenshots)

Unlike §7's QA (which used an archived custom Node/Chrome harness that no longer runs as-is), this phase's QA was run fresh: the release build was served locally, driven by an **actual headless Chrome instance** via the Chrome DevTools Protocol (a minimal from-scratch CDP client, since the previously-used QA harness paths were no longer available and a candidate off-the-shelf browser-automation CLI could not run on this machine under the same WDAC policy noted in §13.5). **40 real screenshots** were captured under `qa_shots/` in the project root — genuine captures of the running build, never AI-generated and never Stitch mockups. Zero console errors or exceptions were logged across the entire session.

Genuinely verified by real interaction and screenshot evidence:
- Exactly three primary nav items (Home, Collection, Favorites) present and correct at 390 px, 834 px and 1440 px.
- Every non-primary route reachable via the "More" menu, plus Search's own dedicated top-bar button.
- Six rapid, repeated nav taps in sequence do not crash the app.
- Browser Back and Forward correctly leave and restore the navigated-to route.
- The language toggle (EN ⇄ AR) changes the UI's visible text.
- All five appearance styles and both colour directions are present, selectable, and change the live preview, which is built from real components with its own Light/Dark/Midnight toggle; Apply commits the change and it persists across a full reload.
- Switching Experience Mode to Cinematic visibly and substantially changes the Home layout (an immersive swipeable "on stage" presentation, "1 of 21", floating controls) versus Classic's editorial layout; the mode-selector sheet correctly lists and describes all five modes.
- The fullscreen gallery route opens from a "View fullscreen" button; keyboard arrow keys and Escape both work; an artifact with no photograph shows an honest "No photographs yet" state, never a fabricated image.
- Reading mode's text-size, line-spacing and interface-language controls are present and functional over the real, unaltered artifact text.
- Compare shows a genuine, honest empty state ("choose 'Add to comparison' on up to four artifacts") with a footer disclaimer describing the data as "integrity-checked; preliminary data under review" — consistent with §4's data-integrity wording, not stronger.
- Advanced Search shows field-scope chips and metadata filter chips exactly as specified.
- The app loads and runs normally with `prefers-reduced-motion: reduce` emulated, without crashing.

**Known, honestly stated limitations of this QA pass** (not claimed as covered):
- Touch, pinch and pan gestures could not be exercised in a headless browser with no touchscreen. This is instead covered by the existing automated widget test suite (including `test/widgets/three_d/glass_3d_viewer_gestures_test.dart`), which passes.
- Typing a free-text query into the search field via raw CDP input injection proved unreliable against Flutter's CanvasKit-rendered text field in this pass, so a fresh "type a query and watch results filter" screenshot was not captured this time; the search screen's own field, scope chips and metadata-filter chips were independently confirmed present and correct by screenshot.
- Gallery, Explore and 3D experience modes were confirmed present and correctly described in the mode-selector UI, but — unlike Cinematic — were not each individually re-screenshotted after a confirmed mode switch in this pass.
- Fine-grained performance profiling (DevTools frame timings, measured `RepaintBoundary` effectiveness) was not carried out this pass; the grounds for performance are the absence of console errors, no visible jank in any of the 40 screenshots, and the existing perf-oriented widget tests, which pass.
- This pass does not claim to be an exhaustive, item-by-item run through every one of the originally-specified 30 QA checklist items; it genuinely covers the majority of them with real evidence, and honestly lists what it does not cover above, rather than overstating coverage.

An attempt to install a third-party open-source browser-automation CLI (`agent-browser`, via `npm i -g agent-browser`) was made, with your explicit approval, to drive this QA more thoroughly; its downloaded native binary was blocked from executing by the same Windows Application Control / WDAC policy noted in §13.5. The QA above was produced instead with a small, from-scratch Chrome DevTools Protocol client (no new dependency beyond Node, which was already installed), driving the project's own real build output.

### 13.7 Known limitations (honest list, in addition to §9)

- Everything in §9 still applies unchanged.
- The §13.6 QA limitations above are not fabricated as "done": Gallery/Explore/3D mode screenshots, free-text search typing, and fine-grained performance profiling are explicitly not claimed as verified in this pass.
- The archived Phase 3 QA harness referenced in §7 (`docs/qa/phase3/*.mjs`) was not reused for this phase; a new, minimal CDP client was written instead, since those scripts' paths pointed at an earlier scratch location.
- `tool/render/` dev-only screenshot/render helpers added alongside this phase's test suite remain developer tools (not shipped to visitors) and are not documented further here beyond noting their existence.

### 13.8 Files created or modified in Phase 3b

In addition to everything listed in §10:
- **Appearance:** `lib/models/appearance_settings.dart`; `lib/theme/appearance/` (`theme_variant.dart`, `liquid_glass_painter.dart`, token builder); `lib/screens/appearance/`
- **Experience and navigation:** `lib/theme/experience/experience_profile.dart`; `lib/widgets/navigation/` (`nav_destinations.dart`, `liquid_tab_bar.dart`); `lib/screens/public/public_shell.dart` (updated); `lib/routing/app_router.dart`, `app_routes.dart` (new routes: appearance, compare, artifactGallery, artifactReading)
- **New screens:** `lib/screens/compare/`, `lib/screens/gallery/`, `lib/screens/reading/`
- **Search and filters:** `lib/screens/collection/widgets/filter_panel.dart`, `filter_sheet.dart` (new); `lib/services/collection_search.dart` (extended)
- **Shared widgets:** `lib/widgets/compare/`, `lib/widgets/experience/`, `lib/widgets/motion/spring_press.dart`
- **Glass:** `lib/widgets/glass/glass_container.dart` (`GlassMaterial` added), `glass_button.dart`
- **Preferences:** `lib/services/preferences_service.dart`, `lib/repositories/settings_repository.dart`, `lib/providers/settings_provider.dart`, `lib/providers/compare_provider.dart`, `lib/providers/image_resolver_provider.dart` (new `PreferenceKeys`)
- **Localisation:** `lib/localization/fragments/p3b_appearance.json`, `p3b_artifact.json`, `p3b_foundation.json`, `p3b_nav.json`, `p3b_search.json`; `lib/localization/preference_labels.dart`, `route_labels.dart`
- **Tests:** new and extended test files across `test/theme/`, `test/screens/appearance/`, `test/screens/compare/`, `test/widgets/navigation/`, `test/widgets/compare/`, `test/widgets/glass/liquid_glass_materials_test.dart`, `test/screens/browse/browse_modes_test.dart` (fixed, §13.3), and others
- **Documentation:** this report, `README.md`, `DESIGN_SYSTEM.md`, `PROJECT_ARCHITECTURE.md`
- **Evidence:** `qa_shots/` (40 genuine browser screenshots), `p3b_analyze2.txt`, `p3b_full_test_run2.txt` (full, unedited `flutter analyze` / `flutter test` output logs, kept at the project root)

### 13.9 Next

As in §12: Phase 4 starts only after your explicit approval. Nothing in this phase touched Firebase, authentication, the dashboard, or any PDF/source-data file.

## 14. Real artifact photographs and a cinematic splash screen, 2026-12-17

### 14.1 Real artifact photographs

`صور قطع متحف الكليه.pdf` (the faculty's own artifact-photo PDF) was located in the project folder, and 63 real photographs were extracted from it, matched to the correct artifact by catalogue entry, and optimised for the web without reducing quality unnecessarily. They are bundled at `assets/images/artifacts/*.jpg` and wired to the matching `ART-XXXX` record through the new `data/artifact_media.json` manifest. `lib/repositories/artifact_repository.dart` overlays this manifest onto the protected seed data — it never edits `data/artifacts.draft.json` itself, which is confirmed byte-identical to its original hash (§14.4). Where no original photograph exists for a given artifact, the app still shows its honest "no photograph yet" placeholder — no artifact's image was invented.

Genuinely verified:
- `flutter analyze lib test` → no issues.
- Full automated test suite → **1271/1271 passing** (a new `test/flutter_test_config.dart` pre-decodes the bundled photographs once per test file so tests exercise the real images, not a bypass).
- A real browser screenshot of the collection grid shows four different real photographs (ART-0001–ART-0004) rendering correctly, each with its correct catalogue caption.
- A real browser screenshot of an artifact detail page (ART-0004, the Tutankhamun gilded-wood statuette) shows its real photograph alongside its full, unaltered catalogue data.
- A real browser screenshot of the fullscreen gallery view (opened from the detail page's own "View fullscreen" button) shows the same real photograph at full size with zoom/navigation controls.

### 14.2 Cinematic splash screen

A new opening screen was built around the museum's Tutankhamun golden-mask photograph (supplied directly, copied byte-for-byte into `assets/images/brand/splash_hero.jpg` — confirmed identical by hash, never regenerated or redrawn). `lib/screens/splash/splash_screen.dart` was rewritten to show the photograph full-bleed with a soft cinematic zoom-and-drift entrance, a slow ambient highlight sweep, and a liquid-glass caption panel (museum emblem, name, and progress line) — all GPU-cheap (no continuous blur/shader work), and skipped in favour of a simple 600ms fade whenever the system's reduced-motion preference is on. All pre-existing behaviour was preserved unchanged: the skip button and its screen-reader label, tap-anywhere-to-skip, Escape-to-skip, the 4-second readiness timeout, and routing to onboarding (first visit) or home (returning visitor).

Genuinely verified:
- The pre-existing `test/screens/splash_flow_test.dart` suite (6 tests covering skip-by-tap, skip-by-Escape, screen-reader semantics, and routing) passes unchanged against the new design.
- Full automated test suite re-run after this change → still **1271/1271 passing** (no regressions elsewhere).
- Real browser screenshots confirm: the hero photograph fills the screen with the glass caption and emblem visible early in the entrance; the screen auto-transitions correctly into the onboarding flow for a first-time visitor; after onboarding, the home page loads normally with its own real photographs and existing functionality untouched.

### 14.3 Honest limitations of this pass

- The splash screen's mid-entrance animation timing (the zoom/drift/light-sweep motion itself) was not captured frame-by-frame on video; its presence and correct code path were confirmed by the automated test suite and by screenshots taken early and after settling, not by inspecting every intermediate frame.
- Browser verification used a from-scratch headless-Chrome CDP script (the same approach as §13.6), not the `agent-browser` CLI, since installing it system-wide was not pre-authorised in this pass.

### 14.4 Protected file integrity (re-verified)

| File | SHA-256 | Status |
|---|---|---|
| `داتة متحف الكليه.pdf` | `ad159361e57e41a8411585ffcc451b16330750b0677250830913b78f98d6b1f3` | unchanged |
| `data/artifacts.draft.json` | `61cd91a7450af07b73b77fd31949fc9611e07784d3349cae72c541f3914ded5e` | unchanged |
| `صور قطع متحف الكليه.pdf` | `4341ecb3c37f8fbe09eb7efe0744146b84b4d3a4f7f95a1ef1e6c58f108d1e19` | unchanged |

### 14.5 Next

Phase 4 still starts only after explicit approval. Nothing in this work touched Firebase, authentication, or the dashboard.
