# Digital Museum — Faculty of Arts, Kafr El-Sheikh University

A bilingual (Arabic / English) digital museum built with **Flutter Web and Android**. The app uses `go_router`, `flutter_riverpod`, `dio`, `shared_preferences` and Firebase (Authentication + Cloud Firestore, Spark/free plan) for the administrator dashboard only.

> **Current status (2026-12-18).** The public site is Firebase-free: it reads its 21 original artifacts from the bundled, SHA-256-verified catalogue file and keeps working even if every external service is unreachable. Firebase (Auth + Firestore) now exists, but strictly behind an `/admin` route guard — it is never initialised for a visitor who only browses the museum. An **Explore** section additionally calls a real external REST API (The Met Collection API, via `dio`) to show related Egyptian-art objects, entirely separate from the original catalogue. See [PHASE_2_REPORT.md](PHASE_2_REPORT.md) and [PHASE_3_REPORT.md](PHASE_3_REPORT.md) for the public-site delivery record (tests, analyze, build, browser QA) from earlier phases; the admin dashboard, Explore and the items below them in this document were added afterwards and are not yet covered by a phase report of their own.

## Project overview

The site presents the faculty museum's artifacts.
- **Visitors** can browse, search and filter the collection, view photographs, listen to Arabic and English audio, save favorites, open any artifact from its QR code, and explore related Egyptian antiquities from The Met's public collection.
- **Administrators** sign in at `/admin` and manage the artifact catalogue (create, edit, view stats) through a Firestore-backed dashboard.

The initial collection is the 21 artifacts extracted verbatim from `داتة متحف الكليه.pdf`. The Explore section's objects come from a different, external source (The Met Museum) and are never merged into this catalogue — see [API integration](#api-integration).

## Screenshots

| Welcome, mobile | Welcome, desktop |
|---|---|
| ![Welcome screen, mobile](docs/screenshots/phase4/welcome-mobile-en-390x844.png) | ![Welcome screen, desktop](docs/screenshots/phase4/welcome-desktop-1280x800.png) |

| Home, desktop | Collection, mobile |
|---|---|
| ![Home, desktop](docs/screenshots/phase2/05-home-desktop-ar-light.png) | ![Collection, mobile](docs/screenshots/phase3/m-collection-mobile-ar-light.png) |

More screenshots, across both languages, every theme and both platforms, are in [docs/screenshots/](docs/screenshots/) and in [PHASE_2_REPORT.md](PHASE_2_REPORT.md) / [PHASE_3_REPORT.md](PHASE_3_REPORT.md).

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
  core/network/              createDioClient, ApiFailure (maps DioException by type: timeout, no connection,
                             server, invalid data, cancelled, unexpected) — used by the Explore feature
  core/platform/             browser audio (HTMLAudioElement) and link sharing / clipboard, with VM stubs
  core/three_d/              3D engine: glTF/GLB loader, mesh, orbit camera, lighting, canvas renderer
  core/utils/                Bidi (Unicode isolates), contrast (WCAG ratios), ArabicNormalizer (search), SignInValidators
  models/                    AppSettings, AppLanguage, AppThemePreference, ModelSource, Artifact, MuseumCollection,
                             AppearanceSettings (AppearanceStyle, ColorDirection, ExperienceMode, ImagePresentation, …),
                             AdminArtifact (Firestore-backed), MetArtwork / MetSearchResult (The Met API)
  services/                  PreferencesService, ModelLoaderService, CollectionSearch (search, filter, sort, URL query),
                             AuthService (Firebase Auth), MetMuseumApiService (dio, The Met Collection API)
  repositories/              SettingsRepository, OnboardingRepository, SeedArtifactRepository (catalogue file + SHA-256),
                             FirestoreAdminArtifactRepository, MetCollectionRepository (search + object cache, pagination)
  providers/                 core providers, settings, onboarding, 3D model, collection / artifact / query / layout / favorites,
                             compareSelectionProvider, artifactImageResolverProvider, auth providers (firebaseInitProvider,
                             authStateProvider — started only when an admin screen is first opened), admin artifact
                             providers, Explore providers (exploreProvider, metArtworkProvider)
  routing/                   AppRoute (named routes), appRouterProvider (GoRouter) with an admin auth redirect, initialLocationProvider
  theme/                     AppPalette, tokens, motion, typography, MuseumColors, GlassTheme, AppTheme (3 themes), page transitions
  theme/appearance/          theme_variant.dart (resolveThemeVariant, forcedDarkReason), MuseumTokens (25 semantic design
                             tokens) + AppearanceTokenBuilder, liquid_glass_painter.dart (static optical approximation)
  theme/experience/          ExperienceProfile (HomeLayout, ArtifactCardStyle, ArtifactLayout, StageTab) + experienceProfileProvider
  localization/fragments/    per-page string fragments, merged into the ARB files by tool/merge_l10n.dart
  localization/arb/          app_ar.arb, app_en.arb  (merged source strings)
  localization/generated/    generated AppLocalizations (do not edit)
  screens/                   public shell + pages: home, collection, categories, search, artifact, favorites, about, settings;
                             splash, onboarding, design_system (review tools), not_found
  screens/explore/           Explore (/explore, /explore/:objectId): The Met Collection search grid, infinite scroll,
                             artifact detail, loading/empty/error states with Retry
  screens/admin/             Sign-in, dashboard, artifact list and editor — reachable only through the auth-guarded
                             /admin routes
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
| `dio` | 5.11.1 | HTTP client for the real external API (The Met Collection API) used by Explore; never used for the original catalogue |
| `firebase_core`, `firebase_auth`, `cloud_firestore` | 5.3.0 / 7.2.0 / 7.3.0 | Administrator sign-in and the Firestore-backed artifact-management dashboard (`/admin`). Started lazily on first use, never for a visitor who only browses |
| `audioplayers` | 6.8.1 | Audio guide playback on Android (web still uses the browser's own audio element) |
| `record` | 7.2.0 | Microphone recording, used by the admin artifact editor |
| `file_picker`, `cross_file` | 13.6.3 / 0.3.5+5 | File selection for admin content uploads |
| dev: `flutter_lints` | 6.0.0 | Lints |
| dev: `shared_preferences_platform_interface` | 2.4.2 | In-memory storage for tests |
| dev: `firebase_auth_mocks` | 0.16.0 | Fake `FirebaseAuth` for admin-guard and sign-in widget tests (no real Firebase project involved) |
| dev: `audioplayers_platform_interface` | 7.2.0 | Fake audio platform for tests |

The 3D viewer, motion and glass are built with Flutter itself, with no extra package. Audio on web plays through the browser's own audio element. Every package above that talks to a network or a platform API (`dio`, the Firebase packages, `audioplayers`, `record`, `file_picker`) is called only from a service or repository, never directly from a widget — see [State management](#state-management).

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
| `artifactRepositoryProvider` | `Provider` | The public catalogue repository (the bundled, SHA-256-verified seed file — deliberately kept separate from the admin's Firestore data) |
| `collectionProvider` | `FutureProvider<MuseumCollection>` | The 21 artifacts, categories, museums and cities |
| `artifactProvider` | `FutureProvider.family<Artifact?, String>` | One artifact by permanent ID |
| `collectionQueryProvider`, `collectionLayoutProvider` | `NotifierProvider` | Remembered sort and grid/list layout (persisted) |
| `favoritesProvider` | `NotifierProvider` | Favorite artifact IDs (persisted) |
| `experienceProfileProvider` | `Provider` | Derives `ExperienceProfile` (home layout, card style, grid layout) from `settingsProvider`'s `experienceMode` |
| `compareSelectionProvider` | `NotifierProvider` | Up to four artifact IDs selected for comparison (persisted) |
| `artifactImageResolverProvider` | `Provider` | Resolves the image(s) shown for an artifact under the active image presentation |
| `initialLocationProvider` | `Provider<String>` | Where the app starts at `/` (the splash); overridden in tests |
| `appRouterProvider` | `Provider<GoRouter>` | The router |
| `firebaseInitProvider` | `FutureProvider<void>` | Initialises Firebase exactly once, only when an admin screen is first opened |
| `authStateProvider` | `StreamProvider<User?>` | The signed-in administrator, or null; drives the router's admin redirect |
| `adminArtifactsProvider` | `StreamProvider<List<AdminArtifact>>` | Live Firestore artifact list for the dashboard and editor |
| `adminDashboardStatsProvider` | `Provider<AsyncValue<AdminDashboardStats>>` | Dashboard counters derived from `adminArtifactsProvider` |
| `metCollectionRepositoryProvider` | `Provider` | Wraps `MetMuseumApiService` with paging and per-object caching |
| `exploreProvider` | `NotifierProvider<ExploreNotifier, ExploreState>` | Explore's search text, loaded pages, loading/empty/error state, retry and load-more |
| `metArtworkProvider` | `FutureProvider.family<MetArtwork, int>` | One Met object by ID, used when an Explore detail page is opened directly (no `extra`) |

Screens are `ConsumerWidget`s (or a thin `StatefulWidget` only where local, UI-only state — such as an animation controller or a search field's own `TextEditingController` — is involved). They use `ref.watch` to render and `ref.read(...notifier)` for actions; no widget calls `dio`, `SharedPreferences` or Firebase directly — that always goes through a provider → repository → service chain.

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
| explore | `/explore` | The Met Collection search grid (Egyptian art), with infinite scroll |
| exploreArtwork | `/explore/:objectId` | One Met object's detail page. Opened from a card it receives the artwork via `extra` (no extra network request); opened directly (a shared link, or a reload) it is fetched by ID |
| adminSignIn | `/admin/sign-in?from=` | Administrator email/password sign-in. `from` is validated (`/admin` or `/admin/...` only) before being used as the post-sign-in redirect |
| adminDashboard | `/admin` | Dashboard: catalogue stats, recent changes, shortcuts. Behind the admin guard |
| adminArtifacts | `/admin/artifacts` | Artifact management list. Behind the admin guard |
| adminArtifactNew / adminArtifactEdit | `/admin/artifacts/new`, `/admin/artifacts/:artifactId/edit` | Create / edit an artifact through a validated `Form`. Behind the admin guard |

Primary navigation shows **exactly three** destinations (Home, Collection, Favorites) at every window size; every other public route above is reachable through the "More" menu, and Search also has its own dedicated button in the top bar. No route has been removed.

- Unknown paths show a localised not-found page.
- Every `/admin/*` route except the sign-in page has a `redirect`: it waits while the admin session is loading, lets a signed-in administrator through, and otherwise sends the visitor to `/admin/sign-in?from=<the page they asked for>` so sign-in returns them there. The redirect listens to `authStateProvider` through the router's `refreshListenable`, so signing out while on an admin page redirects immediately.
- Deep links (for example a QR code to `/artifacts/ART-0005`, or a shared Explore object link) open directly, without the splash or onboarding.
- Opening any public page never starts Firebase; only the admin routes and the sign-in screen do.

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

A Firebase project (Authentication + Cloud Firestore, **Spark/free plan** — no billing is enabled or required) backs the administrator dashboard only.

- `lib/firebase_options.dart` is the FlutterFire-generated config; `android/app/google-services.json` is the Android client config. Both identify the project, not a secret — there is no API key, password or service-account key anywhere in the repository.
- Firebase is **never initialised for a visitor who only browses the museum**: `firebaseInitProvider` is a `FutureProvider` that only ever gets read from an admin screen or the router's admin guard, so the public site's network use and bundle behaviour are unaffected.
- `AuthService` only signs an existing administrator in and out; there is no public sign-up, and the first administrator account is created directly in the Firebase console by the project owner.
- `FirestoreAdminArtifactRepository` is the only thing that reads or writes Firestore, and it is only reached through the guarded `/admin` routes. It is a separate dataset from the public catalogue (see [Project overview](#project-overview)) — nothing here changes what a visitor sees.

## API integration

**The Met Collection API** (`collectionapi.metmuseum.org`, a free, public, no-key REST API from The Metropolitan Museum of Art) powers the **Explore** section, letting visitors browse related Egyptian-art objects from a real external source alongside the museum's own catalogue.

- `GET /public/collection/v1.1/search?departmentId=10&hasImages=true&q=...&offset=...&limit=...` — searches Egyptian Art (department 10) objects that have an image; `q` is omitted when the search box is empty. Returns `{total, objectIDs}`.
- `GET /public/collection/v1/objects/{id}` — one object's full record (title, artist, date, medium, dimensions, credit line, images, …).
- Everything goes through `MetMuseumApiService` (built on `createDioClient`) → `MetCollectionRepository` (pagination, 12 objects per page, in-flight object requests cached and shared) → the `exploreProvider` `Notifier`. No widget calls `dio` directly.
- Errors are mapped from `DioException.type` to a small `ApiFailureKind` (no connection, connection/receive timeout, server error with its status code, invalid data, cancelled, unexpected) and shown with a kind-specific message and a **Retry** button (`ExploreFailureView`); a 404 for one object shows "object not found" instead of a generic error.
- Explore has its own loading, empty and error states, separate from the museum's own collection screens, and a request failing never affects the original artifact catalogue — Explore and the museum catalogue have independent state and independent failure handling.
- Automated tests (`test/services/met_museum_api_service_test.dart`, `test/providers/explore_providers_test.dart`, `test/screens/explore/`) use a controlled fake `HttpClientAdapter` (`test/helpers/fake_met_api.dart`) so they run offline and deterministically; they do not by themselves prove the real API is reachable. That was checked separately against the live endpoint in a real browser.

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
introduction again), `/design-system/components` (review tools), `/explore`
(The Met Collection) and `/admin` (redirects to sign-in until an
administrator account exists in the Firebase project).

To run on Android instead:

```bash
flutter run -d <device-or-emulator-id>   # flutter devices lists what's available
```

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

## How to build for Android

```bash
flutter build apk --release      # or: flutter build appbundle --release
```

With no signing configuration present, the release build type falls back to
the debug key (same as `flutter build apk --debug`), so the command above
always produces an installable APK — it just is not suitable for a store
release.

To produce a **properly signed** release APK:

1. Copy `android/key.properties.example` to `android/key.properties` (that
   exact filename is already in `.gitignore`, so it is never committed).
2. Generate a keystore if you don't have one, e.g.:
   ```bash
   keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
3. Fill in your copy of `key.properties` with the real `storePassword`,
   `keyPassword`, `keyAlias` and `storeFile` path. Keep the `.jks` file and
   its passwords out of the repository and out of chat — nobody but you
   needs them, and nothing in this project invents or stores them for you.
4. Run `flutter build apk --release` again; `android/app/build.gradle.kts`
   picks up `key.properties` automatically once it exists.

## How to deploy
*(Phase 8, Firebase Hosting with an SPA rewrite)*
