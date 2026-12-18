# Digital Museum — Faculty of Arts, Kafr El-Sheikh University

A bilingual (Arabic / English) digital museum built with **Flutter Web**. Firebase (Authentication, Cloud Firestore, Storage) is planned from Phase 4. The app uses `go_router`, `flutter_riverpod`, `dio` (from Phase 6) and `shared_preferences`.

> **Current status (2026-12-17): Phase 3, including the expanded "Phase 3b" Pure Liquid Glass UI/UX work (appearance styles, experience modes, image presentations, compare, fullscreen gallery, reading mode, advanced search, three-item navigation), is complete and awaiting review.** Phases 1 and 2 are approved. Phase 4 has not been started. See [PHASE_3_REPORT.md](PHASE_3_REPORT.md) for the full verification record (tests, analyze, build, browser QA).
>
> The app runs in **local preview mode**: Firebase is not configured and no credentials exist in the project. The public site reads the 21 artifacts from the bundled catalogue file (verified by SHA-256 before use). Authentication and the dashboard are not built yet. Sections marked *(Phase N)* are written when that phase is built.

## Project overview

The site presents the faculty museum's artifacts.
- **Visitors** can browse, search and filter the collection, view photographs, listen to Arabic and English audio, save favorites, and open any artifact from its QR code.
- **Registered members** manage all content through a dashboard.

The initial collection is the 21 artifacts extracted verbatim from `داتة متحف الكليه.pdf`.

## Documentation

| Document | Purpose |
|---|---|
| [MASTER_PROJECT_SPECIFICATION.md](MASTER_PROJECT_SPECIFICATION.md) | Complete requirements, rules, open decisions |
| [PROJECT_ARCHITECTURE.md](PROJECT_ARCHITECTURE.md) | Technical design: folders, data model, rules, routing, state, theme |
| [DEVELOPMENT_PHASES.md](DEVELOPMENT_PHASES.md) | Phased plan with exit tests and status |
| [CONTENT_ANALYSIS.md](CONTENT_ANALYSIS.md) | Analysis of the source PDF, verbatim records, flagged issues |
| [ASSET_TRACKER.md](ASSET_TRACKER.md) | Per-artifact status of photographs, audio, QR and publication |
| [FINAL_REQUIREMENTS_CHECKLIST.md](FINAL_REQUIREMENTS_CHECKLIST.md) | Acceptance checklist (ticked only when verified) |
| [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md) | Visual language: colour, themes, type, spacing, glass, motion, components, 3D viewer |
| [STITCH_DESIGN_HANDOFF.md](STITCH_DESIGN_HANDOFF.md) | How Google Stitch was used, the mockups produced, design decisions, mapping to Flutter |
| [PHASE_2_REPORT.md](PHASE_2_REPORT.md) | Phase 2 delivery report: what was built, test and build results, screenshots, limitations |
| [PHASE_3_REPORT.md](PHASE_3_REPORT.md) | Phase 3 delivery report: the public website, review findings and fixes, test and QA results, screenshots, limitations |

## Architecture

The code is organised in layers:

```
screens / widgets  →  providers (Riverpod)  →  repositories  →  services  →  browser storage / Firebase / HTTP
```

- **Widgets** never call storage, Firebase or HTTP directly. They watch providers, and providers call repositories.
- **Repositories** translate between models and services.
- **Services** wrap platform APIs.

The full design is in [PROJECT_ARCHITECTURE.md](PROJECT_ARCHITECTURE.md).

## Folder structure

```
lib/
  main.dart                  entry point: path URL strategy, preferences, ProviderScope
  app/                       MuseumApp (MaterialApp.router), MuseumAppShell (backdrop, reduced motion), AppEnvironment
  core/constants/            AppConstants (permanent artifact ID pattern)
  core/platform/             browser audio (HTMLAudioElement) and link sharing / clipboard, with VM stubs
  core/three_d/              3D engine: glTF/GLB loader, mesh, orbit camera, lighting, canvas renderer
  core/utils/                Bidi (Unicode isolates), contrast (WCAG ratios), ArabicNormalizer (search)
  models/                    AppSettings, AppLanguage, AppThemePreference, ModelSource, Artifact, MuseumCollection,
                             AppearanceSettings (AppearanceStyle, ColorDirection, ExperienceMode, ImagePresentation, …)
  services/                  PreferencesService, ModelLoaderService, CollectionSearch (search, filter, sort, URL query)
  repositories/              SettingsRepository, OnboardingRepository, SeedArtifactRepository (catalogue file + SHA-256)
  providers/                 core providers, settings, onboarding, 3D model, collection / artifact / query / layout / favorites,
                             compareSelectionProvider, artifactImageResolverProvider
  routing/                   AppRoute (named routes), appRouterProvider (GoRouter), initialLocationProvider
  theme/                     AppPalette, tokens, motion, typography, MuseumColors, GlassTheme, AppTheme (3 themes), page transitions
  theme/appearance/          theme_variant.dart (resolveThemeVariant, forcedDarkReason), MuseumTokens (25 semantic design
                             tokens) + AppearanceTokenBuilder, liquid_glass_painter.dart (static optical approximation)
  theme/experience/          ExperienceProfile (HomeLayout, ArtifactCardStyle, ArtifactLayout, StageTab) + experienceProfileProvider
  localization/fragments/    per-page string fragments, merged into the ARB files by tool/merge_l10n.dart
  localization/arb/          app_ar.arb, app_en.arb  (merged source strings)
  localization/generated/    generated AppLocalizations (do not edit)
  screens/                   public shell + pages: home, collection, categories, search, artifact, favorites, about, settings;
                             splash, onboarding, design_system (review tools), placeholder (/explore), not_found;
                             foundation (the Phase 1 start screen, no longer routed)
  screens/appearance/        Appearance Studio (/settings/appearance): style, colour direction, live preview, apply/reset
  screens/compare/           Compare up to four artifacts side by side (/compare)
  screens/gallery/           Fullscreen gallery (/artifacts/:id/gallery): zoom/pan, keyboard + touch navigation
  screens/reading/           Reading mode (/artifacts/:id/read): text size, line spacing, interface language
  widgets/glass/             the glass component library (GlassMaterial: crystal/liquid/frosted/floating/edge),
                             GlassAudioPlayer included (see DESIGN_SYSTEM.md §8)
  widgets/navigation/        nav_destinations.dart (MuseumNavigation: exactly 3 primary destinations + "More" menu),
                             liquid_tab_bar.dart (spring-animated primary navigation bar)
  widgets/collection/        artifact card, thumbnail / photo / placeholder, QR code, favorite button, source text, states
  widgets/compare/           compare selection toggle and tray
  widgets/three_d/           Glass3DViewer, Glass3DViewerControls, Viewer3DController
  widgets/motion/            Entrance, RevealOnScroll, parallax, MagneticHover, SpringPress
  widgets/brand/             MuseumBackdrop, ArchOrnament, MuseumEmblem (placeholder)
  widgets/settings/          theme, language and display-option controls
  widgets/common/            ContentScaffold, SectionCard, RuntimeModeBanner
assets/fonts/                Cairo, IBM Plex Sans Arabic, Inter, Manrope (+ OFL licences)
assets/models/preview/       illustrative 3D preview models (generated; NOT artifacts, NOT scans)
design/stitch/               Google Stitch brief, mockups and manifest (design reference only)
docs/screenshots/phase2/     screenshots of the running app (Phase 2 review)
docs/screenshots/phase3/     screenshots of the running public site (Phase 3 review)
docs/qa/phase2/, phase3/     raw QA and hash-check outputs, plus the QA scripts
tool/                        generate_preview_models.dart, merge_l10n.dart
data/                        artifacts.draft.json + artifact.schema.json (source data, unchanged)
test/                        unit, provider, widget and routing tests
web/                         index.html, manifest, icons (Flutter default icons until the logo arrives)
```

## Packages

| Package | Version | Purpose |
|---|---|---|
| `material_ui` | 1.13.0 | Material widgets. In Flutter 3.47+ `package:flutter/material.dart` is deprecated, so this project imports `package:material_ui/material_ui.dart`. |
| `flutter_riverpod` | 3.5.0 | State management |
| `go_router` | 18.2.0 | Routing |
| `shared_preferences` | 2.5.6 | Local settings (uses `SharedPreferencesWithCache`) |
| `intl` | 0.20.3 | Localisation formatting (gen-l10n) |
| `flutter_localizations` | SDK | Required by gen-l10n |
| `flutter_web_plugins` | SDK | Path URL strategy (`/artifacts/ART-0001` without `#`) |
| `crypto` | (direct) | SHA-256 check of the bundled catalogue file before it is used |
| `qr` | 4.0.1 | QR code matrix for the artifact's permanent address (drawn by the app; web-compatible, no platform code) |
| dev: `flutter_lints` | 6.0.0 | Lints |
| dev: `shared_preferences_platform_interface` | 2.4.2 | In-memory storage for tests |

Phase 2 added **no packages**: the 3D viewer, motion and glass are built with Flutter itself. Phase 3 added `qr` and made `crypto` a direct dependency. Audio plays through the browser's own audio element, so no audio package is needed. `dio`, the Firebase packages and the file picker are added in the phases that use them.

## State management

Riverpod 3:

| Provider | Kind | Role |
|---|---|---|
| `preferencesServiceProvider` | `Provider` | Overridden in `main()` with the initialised service |
| `settingsRepositoryProvider` | `Provider` | Settings repository |
| `appEnvironmentProvider` | `Provider` | Local preview or Firebase mode |
| `settingsProvider` | `NotifierProvider<SettingsNotifier, AppSettings>` | Language, theme, reduce motion, reduce transparency, persisted on change |
| `onboardingProvider` | `NotifierProvider<OnboardingNotifier, bool>` | Whether the introduction was completed (persisted) |
| `modelProvider` | `FutureProvider.family<LoadedModel, ModelSource>` | Loads and caches a 3D model |
| `artifactRepositoryProvider` | `Provider` | The catalogue repository (seed file now, Firestore from Phase 5) |
| `collectionProvider` | `FutureProvider<MuseumCollection>` | The 21 artifacts, categories, museums and cities |
| `artifactProvider` | `FutureProvider.family<Artifact?, String>` | One artifact by permanent ID |
| `collectionQueryProvider`, `collectionLayoutProvider` | `NotifierProvider` | Remembered sort and grid/list layout (persisted) |
| `favoritesProvider` | `NotifierProvider` | Favorite artifact IDs (persisted) |
| `experienceProfileProvider` | `Provider` | Derives `ExperienceProfile` (home layout, card style, grid layout) from `settingsProvider`'s `experienceMode` |
| `compareSelectionProvider` | `NotifierProvider` | Up to four artifact IDs selected for comparison (persisted) |
| `artifactImageResolverProvider` | `Provider` | Resolves the image(s) shown for an artifact under the active image presentation |
| `initialLocationProvider` | `Provider<String>` | Where the app starts at `/` (the splash); overridden in tests |
| `appRouterProvider` | `Provider<GoRouter>` | The router |

Screens are `ConsumerWidget`s. They use `ref.watch` to render and `ref.read(...notifier)` for actions.

## Routing

`go_router`, with names from the `AppRoute` enum.

| Route | Path | State |
|---|---|---|
| splash | `/splash` | Brand splash; the start when the browser opens `/`. Continues to onboarding (first visit) or home |
| onboarding | `/welcome` | Three-step introduction; skippable; completion persisted |
| designSystem | `/design-system/:section` | Design system review tools (`foundations`, `components`, `motion`, `viewer`), linked from Settings |
| home | `/` | Home: hero, introduction, figures, selection, categories, story, museums, closing call to action |
| collection | `/collection` | Grid or list, search, filters and sort. Filters live in the URL: `?q=`, `category=`, `museum=`, `city=`, `period=`, `sort=` |
| artifact | `/artifacts/:artifactId` | Artifact page (the QR target). Only permanent IDs (`ART-NNNN`) are accepted; anything else shows "not found". Opened from a card, the artifact is passed as `extra` |
| categories | `/categories` | The five proposed categories, each opening the filtered collection |
| search | `/search?q=` | Search across name, museum, museum number, city, period, date, materials and provenance |
| favorites | `/favorites` | Saved artifacts (stored on this device) |
| about | `/about` | About the museum (owner texts marked as pending) |
| settings | `/settings` | Language, theme, display options, account (local preview), application information, review tools, developer credit |
| appearance | `/settings/appearance` | Appearance Studio: appearance style, colour direction, live preview from real components, apply/reset |
| compare | `/compare` | Compare up to four selected artifacts side by side |
| artifactGallery | `/artifacts/:artifactId/gallery?image=N` | Fullscreen gallery for one artifact's images: zoom/pan, prev/next, keyboard and touch |
| artifactReading | `/artifacts/:artifactId/read` | Reading mode: adjustable text size, line spacing and interface language |
| explore | `/explore` | Placeholder (Phase 6) |

Primary navigation shows **exactly three** destinations (Home, Collection, Favorites) at every window size; every other route above is reachable through the "More" menu, and Search also has its own dedicated button in the top bar. No route has been removed.

- Unknown paths show a localised not-found page.
- Guards and redirects arrive with authentication in Phase 4.
- Deep links (for example a QR code to `/artifacts/ART-0005`) open directly, without the splash or onboarding.
- Dashboard routes arrive in Phase 5.

## Localisation

- UI strings live in `lib/localization/arb/` (`app_en.arb` is the template, `app_ar.arb` the Arabic). Code is generated into `lib/localization/generated/` on `flutter pub get` or `flutter run` (`l10n.yaml`, `generate: true`).
- Arabic is the default.
- The locale drives `Directionality`: right-to-left for Arabic, left-to-right for English. Directional icons such as chevrons mirror automatically.
- Material, Cupertino and widget strings come from `GlobalMaterialLocalizations.delegates` in `material_ui`.
- Since Phase 3, strings are written in `lib/localization/fragments/*.json` (one fragment per area, each key with `en`, `ar` and a description) and merged into both ARB files: `dart tool/merge_l10n.dart && flutter gen-l10n`. The tool refuses duplicate keys and is idempotent.
- Catalogue values are never translated: the English interface shows the Arabic source text, with a notice that the English translation is pending.

## Theme system

| Part | Where | What it holds |
|---|---|---|
| Palette | `theme/app_palette.dart` | The only place colour values are written |
| Tokens | `theme/app_tokens.dart` | Spacing, radii, touch targets, breakpoints, `WindowClass` |
| Motion | `theme/app_motion.dart`, `theme/museum_page_transitions.dart` | Durations, curves, reduced-motion helpers, page transition |
| Glass | `theme/glass_theme.dart` | `GlassTheme` extension: five `GlassMaterial` kinds (crystal, liquid, frosted, floating, edge), edges, barrier, backdrop colours |
| Typography | `theme/app_typography.dart` | Arabic: Cairo + IBM Plex Sans Arabic. English: Manrope + Inter. All bundled. `AppTypography.withWeight` sets both the weight and the variable-font `wght` axis |
| Themes | `theme/app_theme.dart` | Light Museum Glass, Dark Museum Glass, Midnight Glass, plus "System" — integrated with, not overwritten by, the appearance system below |
| Extra colour roles | `theme/museum_colors.dart` | `MuseumColors` theme extension |
| Appearance | `theme/appearance/` | `AppearanceSettings` (5 styles × 2 colour directions), `resolveThemeVariant`/`forcedDarkReason`, `MuseumTokens` (25 semantic tokens) with contrast-safe `AppearanceTokenBuilder`, `liquid_glass_painter.dart` (a static, cheap, `RepaintBoundary`-wrapped optical approximation — documented as not real refraction) |
| Experience | `theme/experience/experience_profile.dart` | `ExperienceProfile`: derives Home layout and card/grid presentation from the visitor's chosen `ExperienceMode` (Cinematic, Classic museum, Gallery, Explore, 3D) |

The complete design system (glass levels, motion, components, 3D viewer) is documented in [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md). It can be browsed live in the app at `/design-system`, linked from Settings → review tools.

## Local storage

`PreferencesService` wraps `SharedPreferencesWithCache` with an explicit list of allowed keys: `settings.language`, `settings.themePreference`, `settings.reduceMotion`, `settings.reduceTransparency`, `onboarding.completed`, and since Phase 3 `favorites.artifactIds`, `collection.sort` and `collection.layout`. Since the Phase 3 "Pure Liquid Glass" expansion, the allowlist (`PreferenceKeys.all`) also includes `appearance.*` (style, colour direction, accent, background, surface, glass clarity/intensity), `experience.mode`, `display.imagePresentation`, `display.textSize`, `reading.textScale`, `reading.lineSpacing` and `compare.artifactIds`. Settings load before the first frame, and the web pre-boot loader in `index.html` uses the same keys.

## Firebase configuration
*(Phase 4)*

Firebase is **not configured**. There is no `firebase_options.dart` and no Firebase package yet. Settings (Account) and the site footer say that this is a local preview. A Firebase project with Auth, Firestore and Storage, supplied by the owner, is needed before Phase 4. Credentials are never invented.

## API integration
*(Phase 6, Wikimedia via dio)*

## How to run

Requirements: Flutter 3.50.2 or later (Dart 3.14.2) and Chrome or Edge.

```bash
flutter pub get
flutter run -d chrome          # or: -d edge
```

To try the optimised build as a visitor would see it:

```bash
flutter run -d chrome --release
# or serve the built files (after "How to build for web" below) with any
# server that returns index.html for unknown paths, for example:
npx serve -s build/web -l 8080   # then open http://localhost:8080
```

Useful addresses: `/` (home; a first visit shows the splash and the
introduction), `/collection`, `/collection?category=deities`, `/categories`,
`/search?q=تحتمس`, `/artifacts/ART-0005` (an artifact page, as a QR code opens
it), `/favorites`, `/about`, `/settings`, `/welcome?replay=1` (the
introduction again) and `/design-system/components` (review tools).

## Quality checks

```bash
flutter analyze                # must report "No issues found!"
flutter test                   # unit, provider, widget and routing tests
```

To regenerate the 3D preview models (deterministic, byte-identical output):

```bash
dart run tool/generate_preview_models.dart
```

## How to build for web

```bash
flutter build web --release --no-web-resources-cdn --no-wasm-dry-run
```

The output is written to `build/web/`.
- The site uses path URLs, so the web server must return `index.html` for every unknown path (SPA rewrite). Without it, opening `/artifacts/ART-0001` directly returns a 404.
- `--no-web-resources-cdn` bundles the CanvasKit renderer instead of loading it from Google's CDN.
- On a machine where a Windows Application Control / WDAC policy blocks `font-subset.exe` (the icon-font tree-shaking step), add `--no-tree-shake-icons`. This is a local machine security policy, not a project defect; the flag only skips that optimisation, with no functional difference to the app.

## How to deploy
*(Phase 8, Firebase Hosting with an SPA rewrite)*
