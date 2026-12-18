# PROJECT_ARCHITECTURE

> **Status (2026-12-17):** **Phases 1, 2 and 3 (including the expanded "Phase 3b" Pure Liquid Glass UI/UX work) are implemented.** Phase 1 delivered the foundation (project, entry point, routing skeleton, Riverpod, settings persistence, theme and localisation). Phase 2 delivered the design system, the glass components, splash, onboarding, the design system preview, the motion system and the 3D viewer. Phase 3 delivered the public museum website plus, in its expanded scope, an Appearance Studio (five styles × two colour directions, live preview, visitor customisation), five experience modes, two image presentations, artifact comparison, fullscreen gallery, reading mode, advanced search and a three-item primary navigation. Everything else in this document (Firebase, auth, dashboard, dio/Wikimedia) is still design, scheduled from Phase 4 onward. §18, §18.1 and §18.2 record exactly what exists. The stack is fixed by the owner: Flutter Web + Firebase, using go_router, Riverpod, dio and shared_preferences.
> Related documents: [MASTER_PROJECT_SPECIFICATION.md](MASTER_PROJECT_SPECIFICATION.md) · [DEVELOPMENT_PHASES.md](DEVELOPMENT_PHASES.md) · [CONTENT_ANALYSIS.md](CONTENT_ANALYSIS.md)

## 1. Principles

1. **Source text is sacred.** PDF text is imported once, and the security rules make it immutable. Corrections and translations are separate layers.
2. **Identity is independent of content.** `ART-NNNN` is the document ID, the URL and the QR code.
3. **Media is incremental.** Every media slot is optional and attachable at any time.
4. **Security lives on the server.** Router guards make the UI convenient, but Firestore and Storage rules decide what is allowed.
5. **Layered code.** Screens depend on providers. Providers depend on repositories. Repositories depend on services (Firebase, dio, prefs). Widgets never call Firebase or dio directly.
6. **No dead UI.** A control exists only when its action is implemented.
7. **Bilingual by construction.** RTL/LTR, mirrored icons and Arabic-aware search are part of the base, not added later.

## 2. Technology and packages

Final versions are chosen in Phase 1 for compatibility with the installed **Flutter 3.50.2 / Dart 3.14.2**. Each package has a stated purpose, and nothing is added without one.

| Package | Purpose |
|---|---|
| `material_ui` (1.13.0, added in Phase 1) | Material widgets. **Flutter 3.47+ deprecates `package:flutter/material.dart`**, and the 3.50 project template imports `package:material_ui/material_ui.dart` instead. go_router 18.2, Riverpod 3.5 and gen-l10n already use it. All project code imports `material_ui`, never the deprecated library, and uses `GlobalMaterialLocalizations.delegates` from `material_ui`. |
| `flutter_riverpod` | State management (Provider, FutureProvider, NotifierProvider, ConsumerWidget) |
| `go_router` | Routing, parameters, guards, redirects |
| `dio` | Wikimedia API client |
| *(no package)* 3D viewer | Phase 2 added **no dependency** for 3D: the GLB/glTF loader and the renderer are written in Dart (`lib/core/three_d/`, §10.1) |
| `shared_preferences` | Favorites and settings |
| `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage` | Backend |
| `flutter_localizations` + `intl` (gen-l10n, ARB) | Arabic and English UI strings, date and number formatting |
| `qr_flutter` | QR rendering, plus PNG export via the `QrPainter` image API |
| `just_audio` (web support) | Arabic and English audio playback |
| `file_picker` | Selecting images and MP3s for upload in the browser |
| `web` (`package:web`) | Download and print of QR codes, browser-only APIs |
| `uuid` | Storage object names |
| Dev: `flutter_test`, `flutter_lints`, `fake_cloud_firestore`, `firebase_auth_mocks`, `mocktail` | Tests without live Firebase |

**Fonts:** Cairo, IBM Plex Sans Arabic, Inter and Manrope. All are under the SIL Open Font License and are **bundled** in `assets/fonts/`. They are not fetched at runtime, so Arabic glyphs and diacritics render consistently.

**Tools needed on this machine:**
- Already installed: Flutter, Node 24, Chrome and Edge.
- Missing: Firebase CLI (`npm i -g firebase-tools`) for deploy and emulators, the FlutterFire CLI (`dart pub global activate flutterfire_cli`), and a **Java runtime (JDK 21 or later)** for the Firestore and Storage emulators. These are installed in Phases 1, 4 and 7 with your approval.

## 3. Runtime modes

| Mode | When | Behaviour |
|---|---|---|
| **Local preview** | No Firebase configuration present | Reads the bundled seed (`data/artifacts.draft.json`) through `SeedArtifactRepository`, showing all 21 artifacts. A visible "Preview data — not connected" banner appears. Sign-in and the dashboard are disabled, with an explanation. |
| **Connected** | `firebase_options.dart` generated from your project | `FirestoreArtifactRepository`. Visitors see published artifacts only. The full dashboard is available to members. |

The repository is chosen by a single Riverpod provider, so screens are identical in both modes. This lets the public site be built and tested before you supply Firebase credentials. Nothing pretends to be connected.

## 4. Folder structure

```
lib/
  main.dart                    bootstrap: URL strategy, Firebase init (if configured), ProviderScope
  app/                         MuseumApp (MaterialApp.router), app-level config
  core/                        constants, errors (Failure types), result helpers, Arabic text normaliser, validators, utils
  models/                      Artifact, ArtifactSource, FieldCorrection, EnglishField, ArtifactMedia, ImageAsset, AudioAsset,
                               Category, Museum, City, Issue, AuditEntry, AppUser, WikiSummary (all with fromJson / toJson)
  services/                    FirebaseAuthService, FirestoreService, StorageService, WikimediaApiService (dio),
                               PreferencesService, QrExportService, AudioService
  repositories/                ArtifactRepository (interface) + Seed / Firestore implementations, CategoryRepository,
                               MediaRepository, AuthRepository, FavoritesRepository, SettingsRepository, IssueRepository,
                               AuditRepository, WikimediaRepository
  providers/                   auth, settings (theme / locale), favorites, artifacts (list, detail, filters, search),
                               categories, dashboard stats, media upload, wikimedia
  routing/                     app_router.dart (GoRouter), route names, guards / redirect logic
  core/three_d/                3D engine: glTF/GLB loader, mesh, orbit camera, lighting, canvas renderer (Phase 2)
  theme/                       tokens (colours, radii, blur, elevation, spacing, motion), typography, ThemeData builders
                               for Light Museum Glass / Dark Museum Glass / Midnight Glass
  localization/                ARB files (app_ar.arb, app_en.arb), generated delegates, locale helpers
  widgets/
    glass/                     GlassContainer, GlassCard, GlassNavigationBar, GlassAppBar, GlassButton, GlassIconButton,
                               GlassDialog, GlassBottomSheet, GlassSearchField, GlassDropdown, GlassSettingsTile,
                               GlassAudioPlayer, GlassDashboardCard
    common/                    section card, content scaffold, runtime banner, artifact card, field row
    motion/                    Entrance, RevealOnScroll, parallax, magnetic hover (Phase 2)
    brand/                     MuseumBackdrop, ArchOrnament, MuseumEmblem (placeholder) (Phase 2)
    three_d/                   Glass3DViewer, Glass3DViewerControls, Viewer3DController (Phase 2)
    settings/                  theme / language / display-option controls (Phase 2)
  screens/
    splash/  onboarding/  design_system/ (review preview, Phase 2)  home/  collection/  artifact_details/  categories/  search/  favorites/  about/  settings/
    explore/ (Wikimedia)   auth/ (login, register, forgot password, profile)
    dashboard/ (overview, artifacts list, artifact form, media, qr, categories, issues, audit, trash)
assets/
  fonts/  images/ (placeholders, logo placeholder)  seed/ (copy of data/artifacts.draft.json, checked by hash)
  models/preview/              illustrative 3D preview models (generated by tool/generate_preview_models.dart; not artifacts)
design/stitch/                 Google Stitch mockups and brief (design reference only, not part of the build)
tool/                          generate_preview_models.dart
data/                          the analysis seed and schema (unchanged; source of the bundled copy)
firebase/                      firestore.rules, storage.rules, firestore.indexes.json, storage CORS configuration
test/                          unit, widget, router, repository and rules tests
```

## 5. Firestore data model

### `artifacts/{artifactId}`

The document ID equals `artifactId`, for example `ART-0001`.

```
artifactId        "ART-0001"                 (equals doc id; immutable)
origin            "pdf" | "dashboard"
status            "draft" | "published" | "unpublished" | "deleted"
categoryId, museumId, cityId                 (references; nullable)
sortOrder         int
featured          bool                       (Home "featured" section)
source            { name, currentCity, museum, date, museumNumber, materialsTechniques, dimensions,
                    periodDynasty, provenance, description,            ← verbatim, null where empty
                    pdfPage, workingId, seedSha256 }                   ← immutable when origin == "pdf"
                    (for origin == "dashboard": the member-entered Arabic original)
corrections       { <field>: { text, reason, status: draft|approved, by, at } }      Arabic corrections
en                { <field>: { text, status: draft|approved, by, at } }              English text
editorial         { materials, techniques, period, dynasty } (ar / en, optional; decision D6)
derived           { dateRange {min,max,era}, dynasties[], periodKey, heightCm, widthCm, discoveryYear, … }
proposed          { categoryId, objectType, confidence }
notes             string (members only; stripped from public reads by the repository)
media             { images: [ { id, path, url, order, width, height, altAr, altEn, captionAr, captionEn, credit,
                                uploadedBy, uploadedAt } ],
                    primaryImageId,
                    audioAr: { path, url, bytes, durationS, uploadedBy, uploadedAt } | null,
                    audioEn: { … } | null }
externalRef       { lang, title } | null     (Wikipedia article chosen by a member; A7)
searchIndex       { ar: normalised Arabic text, en: lower-cased English text }
createdAt/By, updatedAt/By, publishedAt, deletedAt/By, lastAuditId
```

### Other collections

| Path | Contents |
|---|---|
| `artifacts/{id}/issues/{issueId}` | The 64 imported findings plus new ones: `field, code, severity, quote, note, state (open/acknowledged/resolved), resolutionNote, by, at` |
| `artifacts/{id}/mediaHistory/{entryId}` | Replaced audio and images awaiting confirmed removal |
| `categories/{id}` | `nameAr, nameEn, descriptionAr, descriptionEn, imagePath, order, origin (proposed/member)` |
| `museums/{id}`, `cities/{id}` | Names as written plus all variants; `country` only where the source states it |
| `users/{uid}` | `displayName, email, createdAt, role: "member"`. **No password.** |
| `auditLog/{entryId}` | `who, when, action, entity, entityId, before, after`. Append-only. |
| `counters/artifacts` | `next: 22`. Incremented in a transaction and never decremented, so IDs are never reused. |
| `meta/seedImport` | `seedSha256, importedAt, by, counts` (the import receipt) |

**Public reads:** the collection queries use `where status == "published"`. The search over published artifacts runs client-side on the `searchIndex` field. That is appropriate for tens to a few hundred items; beyond that, a search service would be needed (§17).

## 6. Storage layout

```
artifacts/ART-0001/images/<uuid>.jpg|png|webp
artifacts/ART-0001/audio/ar/<uuid>.mp3
artifacts/ART-0001/audio/en/<uuid>.mp3
categories/<categoryId>/<uuid>.jpg
site/branding/…   site/hero/…
```

- Paths are keyed on the permanent ID and never on the museum number.
- UUID names mean a replacement never overwrites a file in place.
- A bucket CORS configuration is required so Flutter Web can load images and audio.

## 7. Security rules (outline)

### Firestore

```
isSignedIn()   = request.auth != null
isMember()     = isSignedIn() && request.auth.token.email_verified == true   // if D1 is approved; else isSignedIn()

artifacts/{id}:
  read:   resource.data.status == "published" || isMember()
  create: isMember() && id matches ^ART-\d{4}$ && request.resource.data.artifactId == id
          && existsAfter(auditLog/<lastAuditId>)
  update: isMember()
          && request.resource.data.artifactId == resource.data.artifactId
          && (resource.data.origin != "pdf" || request.resource.data.source == resource.data.source)  // R1
          && existsAfter(auditLog/<request.resource.data.lastAuditId>)
  delete: isMember()   (only the "delete permanently" path, D2)
artifacts/{id}/issues/*, mediaHistory/*: read/write isMember()
categories, museums, cities:  read: true;  write: isMember()
users/{uid}:                  read: isMember() (display names in the audit log);  write: request.auth.uid == uid
auditLog/*:                   read: isMember();  create: isMember();  update, delete: false
counters/*:                   read/write: isMember()   (transactional increment)
```

### Storage

```
read:   true for files of published artifacts (cross-service firestore.get on the artifact), or isMember()
write:  isMember() && content type image/(jpeg|png|webp) ≤ 15 MB  |  audio/mpeg ≤ 30 MB
```

The rules are unit-tested with the Firebase emulator in Phase 7.

## 8. Routing (go_router)

| Name | Path | Notes |
|---|---|---|
| `splash` | `/splash` | Initial location (used only when the browser opens `/`). Continues to `onboarding` (first visit) or `home`. |
| `onboarding` | `/welcome` | Skippable. Sets `onboarding.completed`. |
| `designSystem` | `/design-system` → `/design-system/foundations` | Design system preview for the review (Phase 2). Kept until Phase 8, then removed or restricted. |
| `designSystemSection` | `/design-system/:section` | `foundations`, `components`, `motion`, `viewer`, inside a `ShellRoute` so the navigation frame stays while sections transition. Unknown sections show not-found. |
| `home` | `/` | |
| `collection` | `/collection?category=&museum=&city=&sort=&q=` | Filters are carried in query parameters, so they can be shared. |
| `artifact` | `/artifacts/:artifactId` | **Permanent QR target.** Accepts `extra: Artifact` for instant display, then refreshes from the repository. Handles not-found and unpublished. |
| `categories` | `/categories` | Opens `collection?category=` |
| `search` | `/search` | |
| `favorites` | `/favorites` | |
| `about` | `/about` | |
| `explore` | `/explore` | Wikimedia, labelled external |
| `settings` | `/settings` | |
| `login` / `register` / `forgotPassword` / `profile` | `/login?from=` … | `from` returns the user to where they started after login |
| `dashboard` (shell) | `/dashboard`, `/dashboard/artifacts`, `/dashboard/artifacts/new`, `/dashboard/artifacts/:artifactId/edit`, `…/media`, `…/qr`, `/dashboard/categories`, `/dashboard/issues`, `/dashboard/audit`, `/dashboard/trash` | Guarded |

**Redirect logic:**
- `/dashboard/**` and `/profile` require a member, otherwise they redirect to `/login?from=…`.
- Signed-in users are sent away from `/login` and `/register`.
- In local preview mode, `/dashboard` shows an explanation.
- Deep links to `/artifacts/:id` skip onboarding (A9).

The router listens to the auth state through a Riverpod-backed `refreshListenable`. URLs use the path strategy (`usePathUrlStrategy`), with a Firebase Hosting rewrite of `**` to `/index.html`.

## 9. State management (Riverpod)

| Kind | Examples |
|---|---|
| `Provider` | repository and service instances, `appRouterProvider`, the active `ArtifactRepository` (preview or connected) |
| `FutureProvider` | `artifactDetailProvider(id)` (family), `categoriesProvider`, `dashboardStatsProvider`, `wikiSummaryProvider(title)` |
| `StreamProvider` | `authStateProvider`, live dashboard lists |
| `NotifierProvider` / `AsyncNotifierProvider` | `settingsProvider` (theme, locale), `favoritesProvider`, `collectionFilterProvider`, `artifactFormController`, `mediaUploadController` (progress and errors), `wikiSearchController` (loading, error, empty, retry) |

Screens are `ConsumerWidget`s (or `ConsumerStatefulWidget`s where a controller must be disposed). `ref.watch` is used for rendering and `ref.read(...notifier)` for actions. Business logic stays in notifiers and repositories.

## 10. Theme and design system

The full reference is [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md). In short:

- **Tokens** live in `lib/theme/`:
  - `app_palette.dart`: the only colour literals.
  - `app_tokens.dart`: spacing, radii, touch targets, breakpoints and `WindowClass`.
  - `app_motion.dart`: durations, curves and the reduced-motion helpers.
  - `app_typography.dart`: fonts, the type scale and the eyebrow style.
- **Themes:** one builder, `AppTheme.build(variant, language, reduceTransparency:)`, makes Light Museum Glass, Dark Museum Glass and Midnight Glass. Results are cached per argument set. Two `ThemeExtension`s carry the museum-specific roles: `MuseumColors` (accent, muted text, hairline, focus ring, success, warning, skeleton) and `GlassTheme` (three glass levels, edge, sheen, barrier, backdrop colours, reduce-transparency flag). "System" follows the device, using the light theme or the dark theme.
- **Glass components** (`lib/widgets/glass/`) blur through `BackdropFilter`. Filters inside one page list share a capture (`BackdropGroup`), and glass nested in glass skips the blur. Shadows are painted outside the shape only.
  - **Reduce transparency** is a persisted visitor setting. It removes blur and makes fills nearly opaque, which is also the lighter path for weak devices.
  - **Reduce motion** is a persisted visitor setting, combined with the operating-system preference. It is applied app-wide through `MediaQuery.disableAnimations` in `MuseumAppShell`.
- **Backdrop:** `MuseumBackdrop` is painted once behind the Navigator (`MaterialApp.builder` → `MuseumAppShell`). Pages and scaffolds are transparent.
- **Responsive breakpoints** (`WindowClass`):

  | Width | Class | Navigation |
  |---|---|---|
  | < 600 | mobile | floating glass bottom bar |
  | 600–1023 | tablet | compact navigation rail |
  | 1024–1439 | laptop | extended rail with header and footer |
  | ≥ 1440 | desktop | extended rail, wider margins |

  Phase 3 decides whether the public site uses a top bar on desktop. `GlassScaffold` encapsulates the choice.
- **Motion:**
  - pages use a fade-through transition (`MuseumPageTransitionsBuilder`, set in `pageTransitionsTheme` for every platform);
  - entrances are staggered (`Entrance`);
  - other effects: scroll reveal, pointer and scroll parallax, and magnetic hover (mouse only);
  - the theme change cross-fades over 420 ms.
  - Everything respects reduced motion.
- **Web pre-boot:** `web/index.html` shows a background in the saved theme's colour and a thin loader until `flutter-first-frame`. It also sets `lang` and `dir` from the saved language, and honours `prefers-reduced-motion`.

### 10.1 3D viewer

**Why a Dart renderer.** The phase requires a real, interactive 3D viewer with no unnecessary dependencies and no WebView or HTML substitute. The viewer is therefore pure Flutter. A small engine in `lib/core/three_d/` loads glTF 2.0 / GLB geometry and draws it on a `Canvas` with `drawVertices`.

| Part | File | Responsibility |
|---|---|---|
| Loader | `gltf_loader.dart` | Parses GLB (binary chunk, `data:` URIs) and `.gltf` (with a resolver for external buffers). Applies node transforms and reads positions, normals, vertex colours and `baseColorFactor`. Rejects files that require extensions such as Draco or meshopt, with a clear error. Exposes `asset.extras`, so placeholder files are detected. |
| Geometry | `mesh.dart`, `vec3.dart` | Typed-array mesh, smooth normals, bounds, normalisation to a unit sphere |
| Camera | `orbit_camera.dart` | Orbit around the model (yaw, clamped pitch, clamped distance, field of view). Shortest-arc interpolation for animated resets. |
| Lighting | `lighting.dart` | Key, fill and rim lights with hemisphere ambient and Blinn-Phong highlights. Two presets: **Gallery** (soft) and **Raking** (a grazing light that reveals relief). Lights follow the viewer, like a turntable in a lit vitrine. |
| Renderer | `mesh_renderer.dart`, `model_painter.dart` | Perspective projection and per-vertex lighting in linear space with an sRGB look-up table. Back-face culling, then a depth bucket sort (painter's algorithm). A soft floor light pool, a projected key-light shadow and a contact shadow. Measures the Dart-side render time. Limit: 120,000 triangles. |
| Viewer state | `widgets/three_d/viewer_controller.dart` | `Viewer3DController`, a `ChangeNotifier` with its own ticker. Handles drag inertia, auto-rotation (resuming 2.4 s after the last interaction), animated zoom and reset, and the lighting cross-fade. Under reduced motion every move jumps to its end and the ticker never runs. The ticker stops whenever nothing moves. |
| Widget | `widgets/three_d/glass_3d_viewer.dart`, `glass_3d_viewer_controls.dart` | Glass stage and gestures: drag, pinch, Ctrl/⌘ + wheel, double-tap reset, keyboard, focus ring and semantics. Floating controls; an in-app full-screen overlay; the theme-driven floor and shadows. A visible "preview model" label whenever the model is a placeholder. |
| Data | `models/model_source.dart`, `services/model_loader_service.dart`, `providers/model_provider.dart` | `ModelSource` (an asset path today), `ModelLoaderService` (loading and validation), and `modelProvider` (a `FutureProvider.family` that caches parsed models; retries are manual) |

**Preview models.** `assets/models/preview/preview_vessel.glb` (11,664 triangles) and `preview_obelisk.glb` (422 triangles) are generated by `tool/generate_preview_models.dart`. The output is deterministic and byte-identical on every run. Each file marks itself as a placeholder in `asset.extras`, and the node and material names say "procedural placeholder, not an artifact". The UI always labels them **"Preview model — not a museum artifact"**. They are not scans and do not depict any object in the collection.

**Limits, stated honestly:**
- Triangles are sorted by their centre (no z-buffer), so large intersecting triangles can occasionally draw in the wrong order.
- Lighting is per vertex. There are no textures, normal maps or transparency, and no self-shadowing.
- Compressed glTF (Draco, meshopt, quantisation) is not supported.
- Rendering runs on the CPU in Dart. It is fast for the preview models (about 1 ms of Dart time per frame for the 11,664-triangle vessel in the test VM). High-resolution photogrammetry scans with millions of triangles and 4K textures need a GPU path.

**Integration path for the collection's real models** (Phase 5b/7, once scans exist):
1. Members upload a `.glb` per artifact to Storage (`artifacts/ART-NNNN/models/<uuid>.glb`). The artifact document gets `media.model { path, url, triangles, bytes }`.
2. `ModelSource` gains a network variant, and `ModelLoaderService` downloads it (dio or Storage).
3. Models within the budget (decimated to ≤ 120k triangles, with baked vertex colours or a base colour) use this viewer unchanged.
4. Textured or heavy scans use a GPU renderer behind the same widget API. Options to evaluate then: a Flutter GPU/`Scene` based renderer when it is stable on the web, or a WebGL web component wrapped with `HtmlElementView` (for example Google's `<model-viewer>`). Either one is a new dependency and needs your approval.

## 11. Localisation and Arabic specifics

- gen-l10n ARB files hold every UI string. `Directionality` comes from the locale, and directional icons use `Icons.adaptive` or are mirrored explicitly.
- Arabic text is rendered with bundled fonts. A test sheet uses real data samples: `يُقدم`, `مطّعمة`, `رجلاً`, and the date `2435 – 2429 قبل الميلاد`.
- Mixed-direction strings (Arabic with Latin museum numbers and digits) are wrapped with Unicode isolates or `Directionality` so they keep the PDF's visual order.
- `ArabicNormalizer` strips diacritics and tatweel and unifies أ/إ/آ→ا, ة→ه and ى→ي. It is used for `searchIndex` and queries only, never for display.

## 12. External API integration (dio + Wikimedia)

- `WikimediaApiService` uses `Dio(BaseOptions(baseUrl: 'https://{lang}.wikipedia.org/'))` and calls the REST summary and search endpoints. It sends the `Api-User-Agent` header, because browsers forbid setting `User-Agent`, and uses `origin=*` where the Action API needs CORS.
- **Models:** `WikiSummary.fromJson`, `WikiSearchResult.fromJson`.
- **Errors:** `DioException` is mapped by type (timeouts, `badResponse` with 404 / 429 / 5xx, `connectionError`, `cancel`) to typed `Failure`s with localised messages and a retry action.
- **Boundaries:** the UI labels every card "Wikipedia — external, not museum-verified". Nothing from the API is written to Firestore.

## 13. Local storage

`PreferencesService` wraps `SharedPreferencesWithCache` with an allow-list of keys (`PreferenceKeys.all`). **Implemented keys:**
- `settings.language`
- `settings.themePreference`
- `settings.reduceMotion`
- `settings.reduceTransparency`
- `onboarding.completed`
- `favorites.artifactIds`, `collection.sort`, `collection.layout` (Phase 3)
- `appearance.*` (style, colour direction, accent, background, surface, glass clarity/intensity), `experience.mode`, `display.imagePresentation`, `display.textSize`, `reading.textScale`, `reading.lineSpacing`, `compare.artifactIds` (Phase 3's expanded "Phase 3b" scope)

Settings load before the first frame, so the saved theme, language and motion preferences apply immediately. The web pre-boot loader reads the same keys. Favorites that point to deleted or unpublished artifacts will be hidden, not erased.

## 14. Key flows

| Flow | Steps |
|---|---|
| **Seed import** (Phase 5, once, by a member) | Dashboard "Import initial collection" → app checks the bundled seed's SHA-256 against the value in this document → validates the 21 records → batch-writes the artifacts (`ART-0001…0021`, status per D3), categories, museums, cities, issues, `counters/artifacts.next = 22` and the `meta/seedImport` receipt → reads every document back and compares all 210 source cells character by character → shows a report. Re-running detects `meta/seedImport` and changes nothing. |
| **Create artifact** | A transaction increments `counters/artifacts` and creates `ART-NNNN` (status `draft`) together with an audit entry. |
| **Edit** | The form writes `corrections`, `en`, `editorial` and references. For a PDF artifact, `source` is never touched; the rules enforce this. |
| **Upload media** | Pick → validate type and size client-side → `putData` with metadata → progress stream to the UI → on success, update `media` and the audit entry in one batch. On failure, show the error and allow retry; orphaned uploads are removed. |
| **Replace** | Upload the new file → move the old entry to `mediaHistory` → remove the old file only after confirmation. |
| **Publish / unpublish** | The gate (D3) is checked → status changes → audit entry. |
| **Delete** (D2) | Soft delete: `status = deleted` and the artifact appears in Trash. Restore returns it to its previous status. Permanent delete removes the Storage files and the document. The ID is retired either way. |
| **QR** | `qr_flutter` renders `https://<domain>/artifacts/ART-NNNN`. PNG download through `QrPainter.toImageData`, SVG through a small builder, and printing through a print-only page that calls `window.print()`. |

## 15. Testing strategy

- **Unit tests:** Arabic normaliser, validators, the `fromJson` and `toJson` round trips, the seed parser (all 210 cells equal the seed), the date and derived helpers, and the publish gate.
- **Provider and repository tests:** favorites and settings persistence (mock `SharedPreferences`), the artifact repository with `fake_cloud_firestore`, auth with `firebase_auth_mocks`, and the Wikimedia service with a mocked dio adapter covering success, 404, timeout and retry.
- **Widget tests:** navigation and guards, language and RTL switching, theme switching, the form validation messages, the artifact page hiding absent audio, empty and error states, and layouts at 360, 768 and 1440 px.
- **Security rules tests:** the emulator plus `@firebase/rules-unit-testing` (Node). They check that anonymous users cannot write or read drafts, that members can manage content, that `source` is immutable and that the audit log is append-only.
- **Gates:** `flutter analyze` (no issues) and `flutter build web` at every phase.

## 16. Deployment

The default is Firebase Hosting (`firebase.json` with a SPA rewrite and caching headers), deployed with `flutter build web --release` and then `firebase deploy`. The public domain is decided in D4. The README documents the steps.

## 17. Risks and dependencies

| Risk / dependency | Impact | Mitigation |
|---|---|---|
| Open registration combined with delete rights (D1) | Anyone could damage content | Email verification in the rules, soft delete and trash, the append-only audit log, a backup export |
| **Firebase credentials not yet available** | Auth, dashboard and storage cannot be tested live | Local preview mode (§3); Phases 1–3 do not need Firebase; credentials needed by Phase 4 |
| **Cloud Storage requires the Blaze plan** (pay-as-you-go, with a no-cost quota) for new projects | Billing account needed | Confirm at project setup; set budget alerts |
| Storage CORS on web | Images or audio fail to load | Apply a `cors.json` to the bucket (documented in README) |
| Glass and blur performance on low-end phones (Flutter web CanvasKit/skwasm) | Jank | Limit stacked blurs, use the reduced-effects fallback, profile in Phase 7 |
| Flutter Web initial load size | Slow first visit, especially over mobile data | Splash screen, deferred loading for the dashboard and Wikimedia, compressed images, caching headers |
| SEO and link previews: Flutter Web pages are not crawlable like HTML | Artifact pages are poorly indexed | Static meta and Open Graph tags in `index.html`; accepted limitation for v1 |
| Domain change after printing QR codes (D4) | Printed codes break | Fix the domain before printing |
| Client-side search does not scale indefinitely | Slow with thousands of items | Fine for the expected size; Algolia or Typesense could be added later |
| Audit log written by the client | A malicious client could write misleading entries | `existsAfter` binds every artifact write to an audit entry; Cloud Functions could harden this later (Blaze plan) |
| Emulator tests need Java and Firebase CLI | Rules tests cannot run | Install during Phase 7 with approval |
| Arabic rendering of mixed-direction dates | Wrong visual order | Unicode isolates and a test sheet built from the 21 real date cells |
| Unresolved content items (D7) | Possible wrong history shown | Shown as written; the issue register is visible to members; nothing invented |
| Material moved out of the SDK (`material_ui`) | Third-party packages still importing the deprecated `flutter/material.dart` would use a second, separate copy of the Material classes | Check every new package for `material_ui` compatibility before adding it (Phases 4–6) |

## 18. Implementation status (Phase 1, 2026-12-12)

| Area | Implemented | Files |
|---|---|---|
| Project | Flutter Web project (`kfs_digital_museum`) created in this folder. The template was generated in a separate folder and copied without overwriting anything. Web only; no Android or iOS folders. | `pubspec.yaml`, `analysis_options.yaml`, `l10n.yaml`, `web/` |
| Entry point | Path URL strategy; `PreferencesService` created before the first frame; `ProviderScope` override | `lib/main.dart` |
| App | `MaterialApp.router` with locale, themes and delegates from Riverpod | `lib/app/museum_app.dart` |
| Runtime mode | `AppEnvironment.current = localPreview` (constant until Phase 4). No Firebase package, no credentials | `lib/app/app_environment.dart` |
| Routing | `AppRoute` enum (names, paths, planned phase); `appRouterProvider`; artifact route validates `ART-NNNN`; localised not-found page; placeholders for pages of later phases | `lib/routing/`, `lib/screens/placeholder/`, `lib/screens/not_found/` |
| State | `Provider` (services, repositories, router, environment), `NotifierProvider` (`settingsProvider`), `ConsumerWidget` screens, `ref.watch` / `ref.read` | `lib/providers/` |
| Local storage | `SharedPreferencesWithCache` with a key allow-list; language and theme persisted | `lib/services/`, `lib/repositories/` |
| Theme | Palette (the only colour literals); tokens; typography (bundled fonts, variable `wght` axis); `MuseumColors` extension; Light, Dark and Midnight themes plus System | `lib/theme/`, `assets/fonts/` |
| Localisation | gen-l10n with Arabic (default) and English ARB files; RTL/LTR from the locale; route labels | `lib/localization/` |
| Bidi | `Bidi.isolateLtr` for IDs and paths inside Arabic text (built from code points, so no invisible characters in source) | `lib/core/utils/bidi.dart` |
| Temporary start screen | Language and theme selectors, a local-preview banner, an Arabic rendering check with verbatim seed strings, and links to every route. Replaced by Home in Phase 3 | `lib/screens/foundation/` |
| Tests | 24 tests: models, settings persistence (reload), themes and fonts, app language/RTL and theme switching, 360 px layout, routing (parameter, invalid ID, unknown path, named navigation), seed fidelity of the rendering samples, ID pattern, bidi helper | `test/` |

**Not yet present, by design:** splash and onboarding (Phase 2); glass components (Phase 2); public pages (Phase 3); auth, guards and Firebase (Phase 4); dashboard (Phase 5); dio and Wikimedia (Phase 6). The folders `models/`, `services/`, `repositories/` and `providers/` contain only the settings slice so far.

## 18.1 Implementation status (Phase 2, 2026-12-13; awaiting review)

| Area | Implemented | Files |
|---|---|---|
| Tokens and themes | Light, Dark and Midnight glass themes plus System (follows the OS live); `GlassTheme` extension (subtle / regular / elevated fill, blur, edge, sheen, outside-only shadows); reduce-transparency fallback; contrast measured on the real backdrop | `lib/theme/` |
| Glass components | Container, card, button, icon button, app bar, navigation bar and rail, scaffold, dialog, bottom sheet, search field, dropdown, segmented control, settings tile, section header, text field, loading indicator, skeleton, empty / error / success states, dashboard card | `lib/widgets/glass/` |
| Motion | Page transitions, reveal on scroll, scroll and pointer parallax, magnetic hover, `TickWhilePainted` (pauses loops that are not drawn), reduced motion from the OS **or** the visitor (`SystemReducedMotion`, `MuseumAppShell`) | `lib/widgets/motion/`, `lib/app/museum_app_shell.dart` |
| Splash and onboarding | Splash (replaces its history entry; separate Skip button for assistive technology); three-step onboarding in Arabic and English, skippable, saved, with the preview 3D model on step 3; `/welcome` sends a finished visitor home except for an explicit replay | `lib/screens/splash/`, `lib/screens/onboarding/`, `lib/routing/` |
| Design-system preview | `/design-system/{foundations,components,motion,viewer}`; specimen blocks are badged "Demo"; real controls (theme, language, display options, Reset) are not | `lib/screens/design_system/` |
| 3D viewer | Pure-Dart glTF/GLB engine (§10.1); `Glass3DViewer` with an early-claiming stage gesture (`StageScaleGestureRecognizer`) so touch drags on the stage never scroll the page or change an onboarding step; ticking pauses while the stage is not painted; the stage's glass draws no backdrop blur (`GlassContainer.blurBackdrop: false`), because on the web every frame of a moving model would redo it | `lib/core/three_d/`, `lib/widgets/three_d/` |
| Web host | `<html lang dir>` follows the language at run time (`DocumentLanguageSync`, conditional `dart:js_interop` import); `flutter-view { direction: ltr }` keeps Flutter's absolutely-positioned accessibility and text-input DOM in place under `dir="rtl"`; pre-boot loader in the saved theme | `lib/app/document_language_sync.dart`, `lib/core/platform/`, `web/index.html` |
| Tests | 512 tests in 35 files (all passing, none skipped): components, sections, responsive matrix (8 routes × 5 sizes × 2 languages), gestures, browser history, contrast (including a rasterised backdrop), projection maths | `test/` |

**Deviations from the plan:** the component gallery is a normal route (`/design-system/…`) rather than debug-only, so it can be reviewed in the release build; GlassAudioPlayer moves to Phase 3 (no audio package or recordings yet). Evidence and limits: [PHASE_2_REPORT.md](PHASE_2_REPORT.md).

## 18.2 Implementation status (Phase 3, including the expanded "Phase 3b" scope, 2026-12-17; awaiting review)

| Area | Implemented | Files |
|---|---|---|
| Public website | Home, Collection, Categories, Search, Artifact, Favorites, About, Settings — the public museum site specified for Phase 3 | `lib/screens/home/`, `collection/`, `categories/`, `search/`, `artifact/`, `favorites/`, `about/`, `settings/` |
| Appearance system | `AppearanceSettings` model (5 `AppearanceStyle` × 2 `ColorDirection`); `resolveThemeVariant`/`forcedDarkReason` integrating it with the existing Light/Dark/Midnight/System theme choice without either overwriting the other; `MuseumTokens` (25 semantic tokens) built per combination by `AppearanceTokenBuilder`, contrast-checked the same way as §2.3/§10 | `lib/models/appearance_settings.dart`, `lib/theme/appearance/` |
| Appearance Studio screen | `/settings/appearance`: style and colour-direction pickers, a live preview built from real app components (artifact card, favourite button, reading-glass sample) with its own Light/Dark/Midnight preview toggle, Apply / Discard changes, visitor customisation (accent, background, surface, glass clarity/intensity) | `lib/screens/appearance/` |
| Experience modes | `ExperienceMode` (Cinematic, Classic museum [default], Gallery, Explore, 3D) resolved to an `ExperienceProfile` (`HomeLayout`, `ArtifactCardStyle`, `ArtifactLayout`, `StageTab`) that `HomeScreen` and the collection/artifact screens switch on; a mode-selector sheet reachable from the top bar | `lib/theme/experience/experience_profile.dart`, `lib/screens/home/home_screen.dart`, `lib/widgets/experience/` |
| Image presentation | `ImagePresentation` (Editorial [default], Dominant); images always `BoxFit.contain`, never stretched; an artifact with no supplied photograph shows an honest placeholder, never a fabricated image | `lib/models/appearance_settings.dart`, `lib/widgets/collection/artifact_photo.dart` |
| Compare | `/compare`: select up to four artifacts (`compareSelectionProvider`, `CompareToggleButton`, `CompareTray`) and see them side by side; empty state is explicit, never silently blank | `lib/screens/compare/`, `lib/widgets/compare/`, `lib/providers/compare_provider.dart` |
| Fullscreen gallery | `/artifacts/:id/gallery?image=N`: zoom/pan, previous/next, keyboard (arrow keys, Escape) and touch, reached from a "View fullscreen" button on the artifact page | `lib/screens/gallery/` |
| Reading mode | `/artifacts/:id/read`: text size, line spacing (Compact/Comfortable/Airy) and interface-language controls over the artifact's original text, which is never altered | `lib/screens/reading/` |
| Advanced search | Field-scope chips (All fields/Name/Description/Materials) plus metadata filter chips (museum, museum number, current city, period/dynasty), diacritic-insensitive, bilingual | `lib/screens/search/`, `lib/screens/collection/widgets/` (filter_panel.dart, filter_sheet.dart), `lib/services/collection_search.dart` |
| Navigation | `MuseumNavigation.primary` enforces **exactly three** primary destinations (Home, Collection, Favorites) at every window size; every other route lives in a "More" menu, and Search keeps its own top-bar button; `LiquidTabBar` (spring-animated, `SpringSimulation`-driven, liquid-glass lens indicator) implements the bar; no Phase 1–2 route removed | `lib/widgets/navigation/`, `lib/screens/public/public_shell.dart` |
| Glass material hierarchy | `GlassMaterial` (crystal, liquid, frosted, floating, edge) added alongside the existing subtle/regular/elevated `level:` API (§6/§10 of DESIGN_SYSTEM.md); `liquid_glass_painter.dart` is a static, `RepaintBoundary`-wrapped optical approximation, documented as such, never claimed as real refraction | `lib/widgets/glass/glass_container.dart`, `lib/theme/appearance/liquid_glass_painter.dart` |
| Verification | `flutter analyze lib test`: clean ("No issues found!"). Full `flutter test`: 1270/1270 passing. Protected source files (`داتة متحف الكليه.pdf`, `data/artifacts.draft.json`) re-verified byte-identical by SHA-256 before and after this phase's work. `flutter build web --release` succeeds (with `--no-tree-shake-icons` on a machine whose Windows Application Control/WDAC policy blocks the icon-font subsetting step — a local machine policy, not a code defect). Genuine browser QA (real headless-Chrome screenshots, not AI-generated or Stitch mockups) covers the majority of the acceptance checklist; full detail and the remaining known limitations are in [PHASE_3_REPORT.md](PHASE_3_REPORT.md) | `test/`, `qa_shots/` |

**One real bug found and fixed in this phase:** 10 tests in `test/screens/browse/browse_modes_test.dart` were failing because the test helper asserted on widgets built lazily inside a `CustomScrollView`/`SliverList`/`SliverGrid` before scrolling them into view — a test-timing bug in the test file itself, not a defect in `HomeScreen`, `PublicPage` or `ArtifactGridSliver`. Fixed by waiting for an eagerly-built anchor widget first and scrolling explicitly before asserting; no application code changed, no test assertion weakened.
