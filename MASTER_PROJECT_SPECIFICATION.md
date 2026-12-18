# MASTER_PROJECT_SPECIFICATION — Digital Museum

**Flutter Web application · Faculty of Arts, Kafr El-Sheikh University**

> **Status (2026-12-12):** documentation only. No application code exists, and no Flutter project or Firebase project has been created. Phase 1 starts only after your explicit approval.
> This document merges the owner's full specification (received 2026-12-12) with the earlier content rules R1–R9. Items marked **[D#]** need your decision (§19). Items marked **[A#]** are defaults I will apply unless you object (§20).
> Related documents: [CONTENT_ANALYSIS.md](CONTENT_ANALYSIS.md) · [PROJECT_ARCHITECTURE.md](PROJECT_ARCHITECTURE.md) · [DEVELOPMENT_PHASES.md](DEVELOPMENT_PHASES.md) · [ASSET_TRACKER.md](ASSET_TRACKER.md) · [FINAL_REQUIREMENTS_CHECKLIST.md](FINAL_REQUIREMENTS_CHECKLIST.md) · [README.md](README.md)

## 1. Overview

This is a premium, production-quality digital museum for the Faculty of Arts museum. It is not a template or a demo. Visitors can:

- browse the collection;
- read artifact details;
- view photographs;
- listen to Arabic and English audio;
- search, filter and save favorites;
- open an artifact page by scanning its QR code.

Every registered user can manage all content through the dashboard, so no source code needs to be edited to change the content.

The initial collection is the **21 artifacts** in `داتة متحف الكليه.pdf`. They were extracted verbatim into `data/artifacts.draft.json`, which validates against `data/artifact.schema.json`; see [CONTENT_ANALYSIS.md](CONTENT_ANALYSIS.md). The PDF is never modified. Its SHA-256 is `ad159361e57e41a8411585ffcc451b16330750b0677250830913b78f98d6b1f3`.

## 2. Platform and technology (fixed by the owner)

| Concern | Choice |
|---|---|
| Platform | **Flutter Web only.** No Android or iOS builds unless you request them later. |
| Routing | `go_router` |
| State management | `flutter_riverpod` |
| HTTP / external API | `dio` + Wikimedia public API |
| Local persistence | `shared_preferences` |
| Backend | Firebase: `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage` |
| Other | QR and audio packages chosen for web compatibility and maintenance ([PROJECT_ARCHITECTURE.md](PROJECT_ARCHITECTURE.md) §2) |

This replaces the earlier Next.js / PostgreSQL proposal (former question Q2), which is withdrawn.

## 3. Content rules (binding)

| # | Rule | How it is honoured |
|---|---|---|
| R1 | Preserve the original Arabic exactly. Never silently correct spelling, dates, history or descriptions. | PDF-imported text is stored in an **immutable `source` layer**. Firestore rules reject any change to it. A correction is a separate, attributed and reversible record (§6). |
| R2 | Keep every flagged issue documented. Invent nothing, for ART-0020 or any other artifact. | The 64 findings are imported into an **issue register**. Empty cells stay empty and display "not provided" / «غير متوفر». |
| R3 | The proposed categories are an editable initial classification. | Categories are Firestore documents, seeded with the 5 proposals and fully manageable from the dashboard. |
| R4 | Original Arabic is kept apart from translations, corrections, derived values, suggested categories and editorial notes. | Separate layers: `source` · `corrections` · `en` · `derived` · `proposed` · `notes` (§6). |
| R5 | The site is in Arabic and English. No generated historical translations. | The interface is fully localised. English artifact text is entered by people only. When it is missing, the page says so (§8). |
| R6 | Every artifact has a permanent unique ID, independent of its museum number. | `ART-NNNN`, used as the Firestore document ID, in the URL and in the QR code (§5). |
| R7 | Images and Arabic/English audio arrive gradually, artifact by artifact. | Media is optional, attachable at any time, and tracked per artifact (§7, §9). |
| R8 | Every registered, authenticated user can manage all content. Public visitors browse published artifacts only. | One `member` permission level, enforced in the app **and** in Firestore/Storage security rules (§4). |
| R9 | Work in approved phases; nothing is built before approval. | See [DEVELOPMENT_PHASES.md](DEVELOPMENT_PHASES.md). |
| R10 | External API content is never mixed with the verified collection. | Wikimedia content lives only in clearly labelled "external source" UI and is never stored in artifact documents (§13). |
| R11 | Do not invent institutional facts. | The About page, statistics wording and museum identity use only text you supply. Placeholders are visibly marked as such. |

## 4. Users, authentication and permissions

| Actor | Can |
|---|---|
| **Visitor** (not signed in) | Browse, search, filter and view **published** artifacts. View photos, play audio, use favorites, settings and the QR links. Cannot create, edit, delete or manage anything. |
| **Member** (registered and signed in) | Everything a visitor can do, plus the **complete dashboard**: add, edit and delete artifacts; manage categories; upload and manage photographs and audio; manage QR codes; publish and unpublish. |

- Authentication is Firebase Authentication with email and password: login, registration, forgot password (reset email), profile and logout.
- **No single predefined administrator.** Access is decided by "is authenticated" (plus email verification if D1 is approved), never by a hard-coded account.
- Passwords are never stored in Firestore. `users/{uid}` holds only profile data: display name, email, creation date and a reserved `role: "member"` field so permissions can be narrowed later without migrating data.
- The rules are enforced in **two places**: go_router guards in the app, and Firestore and Storage security rules on the server. The server rules are what actually protect the data.
- **Risk you need to decide on (D1):** with open self-registration, anyone on the internet can create an account and then delete content. See §19.

## 5. Artifact identity, URLs and QR codes

- **Permanent ID:** `ART-` followed by 4 digits. The 21 imported artifacts receive `ART-0001`…`ART-0021` in PDF order (working id `a01` = `ART-0001` = PDF page 2). New artifacts take the next number from a transactional counter. An ID is **never edited, never reused** (even after a delete), and is **independent of the museum number**.
- The museum number is an ordinary field. It may be empty, and its format differs between museums.
- **Permanent URL:** `https://<public-domain>/artifacts/ART-0001`. The URL contains no language prefix, and the page opens in the visitor's chosen language (A8).
- **QR code:** encodes the permanent URL only. Editing the artifact never changes its ID, URL or QR code. Members can preview, download (PNG and SVG) and print it. The domain must be final **before any QR code is printed** (D4).

## 6. Content model and layers

Each artifact is one Firestore document. Its text is split into layers:

| Layer | Contents | Who writes it |
|---|---|---|
| `source` | For PDF artifacts, the 10 verbatim Arabic fields, the PDF page and the seed hash. | Import only. **Immutable.** |
| `corrections` | Optional replacement Arabic per field, with reason, author, date and status. The source value stays visible beside it in the dashboard. | Members. Audited and revertible. |
| `en` | English text per field, with status (`draft` / `approved`). | Members, using translations you supply. |
| `derived` | Parsed numbers, era, dimensions, dynasties and discovery year. Used only for sorting and filtering. | Import or the app. Never authoritative. |
| `proposed` | Suggested category and object type. | The analysis. Editable classification. |
| `notes` | Editorial notes. | Members. Not shown publicly. |

**What the public sees:** in Arabic, the approved correction if one exists, otherwise the source. In English, the approved English text; otherwise the Arabic text with a clear notice «الترجمة الإنجليزية غير متوفرة بعد» / "English translation not yet available". Nothing is machine-translated.

**Artifacts created in the dashboard** have no PDF source. Their Arabic as entered *is* the original (`origin: "dashboard"`). It is editable, and every change is kept in the audit log.

**The 10 fields follow the PDF template** (labels exactly as printed in the PDF):

| # | PDF label | Field |
|---|---|---|
| 1 | اسم القطعة | name |
| 2 | المدينة الحالية | current city |
| 3 | المتحف الذي يحوي القطعة | museum |
| 4 | تاريخ القطعة | date |
| 5 | الرقم المتحفي للقطعة | museum number |
| 6 | مواد وتقنيات صنع القطعة | materials & techniques |
| 7 | ابعاد القطعة | dimensions |
| 8 | الفترة ، الاسرة الحاكمة | period & dynasty |
| 9 | مكان صنع القطعة او العثور عليها | provenance |
| 10 | وصف القطعة | description |

The owner's form lists materials, techniques, period and dynasty as separate fields, but the PDF combines them in two cells. How to reconcile this is decision **D6**.

**Categories:** each artifact has one category. Categories are managed in the dashboard (create, edit, delete when safe, reassign). They are seeded with the 5 proposals, which are not authoritative historical classifications.

## 7. Media

| Media | Per artifact | Rules |
|---|---|---|
| Photographs | Any number, ordered, with **one primary** | Upload several at once, preview, remove, replace, reorder, choose the primary, show upload progress and errors. Files in Firebase Storage, metadata in Firestore. Optional alt text and caption in Arabic and English, and an optional credit (A4). |
| Arabic audio | 0 or 1 current | **MP3.** Upload, preview, replace, remove, progress, errors. |
| English audio | 0 or 1 current | Same as Arabic audio, kept independent of it. |

- An audio player appears on the public page **only if that file exists**. Both recordings can be played whichever interface language is active (A5).
- **Replacing** a file keeps the previous one until the replacement is confirmed. A file is removed only through an explicit, confirmed action.
- Until real media arrives, tasteful placeholders are shown. They are clearly not artifact photos.

## 8. Languages and localisation

- Arabic (RTL, default) and English (LTR), with a language switcher and the choice persisted.
- Everything in the interface is translated through ARB files: navigation, buttons, labels, messages, settings, validation, empty and error states.
- Alignment and directional icons (back arrows, chevrons, carousels) are mirrored correctly in RTL.
- Numbers and dates in artifact text are shown exactly as written in the source (A6). Mixed Arabic and Latin text keeps the on-page order of the PDF, for example `2435 – 2429 قبل الميلاد`.
- Arabic search ignores diacritics and tatweel and treats أ/إ/آ/ا, ة/ه and ى/ي as equivalent. The stored text is not changed.

## 9. Gradual media delivery and the asset tracker

You will send assets artifact by artifact: photographs, Arabic audio, English audio, English text, logo and identity files, and museum photographs. For each delivery:

1. Identify the artifact by `ART-NNNN`, and confirm the match with you if there is any doubt.
2. Attach the asset to that artifact only. Preserve all existing data.
3. Never replace existing media without your confirmation.
4. Update [ASSET_TRACKER.md](ASSET_TRACKER.md) and, if needed, the documentation.

The tracker shows per artifact: ID, information status, images received, primary image, Arabic audio, English audio, QR status and publication status. From Phase 5 the dashboard computes the same view live: artifacts missing photographs, missing Arabic audio or missing English audio.

## 10. Design and user experience

- **Direction:** premium Liquid Glass, advanced glassmorphism, a museum identity, cinematic transitions, micro-interactions, refined typography, and controlled light and shadow. It should read as a premium museum, not a university template.
- **Palette** (centralised tokens only; no hard-coded colours in widgets):

  | Colour | Hex |
  |---|---|
  | Deep Museum Green | `#0B302B` |
  | Dark Green | `#09231F` |
  | Muted Gold | `#C6A05E` |
  | Warm Beige | `#EAD7B9` |
  | Museum Ivory | `#FAF3E8` |
  | Historical Brown | `#49352A` |

- **Themes:** Light Museum Glass, Dark Museum Glass, Midnight Glass, plus a "follow system" setting.
- **Typography:**
  - Arabic: Cairo (display) and IBM Plex Sans Arabic (body).
  - English: Manrope (display) and Inter (body).
  - All fonts are bundled with the app, so nothing is fetched at runtime.
- **Responsive design:** mobile, tablet, laptop and desktop, with adaptive navigation (bottom bar, navigation rail or top bar). No overflow or clipping.
- **Accessibility:** contrast checked on glass surfaces, keyboard focus, semantics labels and a reduced-motion setting. A lighter glass fallback is used on low-power devices (see the risks in [PROJECT_ARCHITECTURE.md](PROJECT_ARCHITECTURE.md) §17).
- **Reusable components:** GlassContainer, GlassCard, GlassNavigationBar, GlassAppBar, GlassButton, GlassIconButton, GlassDialog, GlassBottomSheet, GlassSearchField, GlassDropdown, GlassSettingsTile, GlassAudioPlayer, GlassDashboardCard.

## 11. Public pages

| Page | Content |
|---|---|
| A. Splash | Identity, logo placeholder, loading animation, transition to Home. Shown at app start; QR deep links go straight to the artifact (A9). |
| B. Onboarding | A short introduction and the main features. Skippable. Shown once per browser. |
| C. Home | Cinematic hero, Explore Collection call to action, featured artifacts, categories, recently added artifacts, statistics computed from the data, a short museum introduction (your text, R11), footer. |
| D. Collection | Grid; search; filters by category, museum and city (country only where the data states it, A3); sorting; pagination or lazy loading; empty, loading and error states. |
| E. Artifact details | Permanent page `/artifacts/ART-NNNN`. Photograph-first layout. Shows name, photos, museum, city, museum number, date, period and dynasty, materials and techniques, dimensions, provenance and description. Arabic and English audio players appear only when the files exist. QR code and related artifacts. **Only information that exists and is approved is shown.** |
| F. Categories | Category cards with image or placeholder and artifact count. Opening a card shows the filtered collection. |
| G. Search | Search by name, museum, museum number, city and period (from derived data). |
| H. Favorites | Saved artifacts. Add and remove. Persisted in the browser with shared_preferences. |
| I. About | Introduction, mission, educational importance, university and faculty information, all **from text you supply** (R11). |
| J. Settings | Language, theme, account settings (profile when signed in, sign-in link otherwise), application information. Notification preferences are not shown, because v1 has no notifications (A10). |

**Developer credit:** it appears **only** at the bottom of the Settings page. It is small, centred, in muted gold and unobtrusive:

> برمجة و تطوير
> م. محمد النعيري

It appears nowhere else: not in the footer, About page, splash screen or metadata.

## 12. Dashboard (any signed-in member)

- **Overview:**
  - Counts: total, published and unpublished artifacts; categories.
  - Gaps: artifacts missing photographs, Arabic audio or English audio.
  - Recently updated artifacts, shown as glass cards with simple charts.
- **Artifacts:** list, search, filter, sort, add, edit, delete with confirmation, publish and unpublish, preview as the public page.
- **Add / edit form:** `Form`, `TextFormField`, `GlobalKey<FormState>` and validators.
  - Covers all fields: Arabic, English when available, category and publication status.
  - Only the Arabic name is required. Unknown information may stay empty.
  - For PDF artifacts, the source is shown read-only and edits go to `corrections`.
- **Photographs and audio:** as in §7.
- **QR codes:** preview, download and print. The code is stable across edits.
- **Categories:** create, edit, delete (only when no artifact uses the category, or after its artifacts are reassigned), assign and reassign.
- **Issue register:** the 64 flagged items. A member can mark each one open, acknowledged or resolved, with a note. Resolving an item never edits `source`.
- **Audit log:** a record of who changed what and when. It is the safety net, because every member can delete.

## 13. External API (Wikimedia)

- `dio` calls the public Wikipedia/Wikimedia REST API in Arabic and English. Models have `fromJson`, there is a dedicated `WikimediaApiService`, and Riverpod providers hold the state. The UI covers loading, error, empty and retry states, and `DioException` is handled by type.
- The content appears on a separate "Explore more / استكشف المزيد" page. Each artifact page may also show a link panel labelled **"External source — Wikipedia, not museum-verified"**, and only for an article a member has chosen (A7).
- External text is **never** written into artifact documents or shown as museum information.

## 14. Local storage (`shared_preferences`, exposed through Riverpod)

The following are stored locally: favorites, language, theme mode, onboarding seen, reduced motion and last collection view settings. Nothing sensitive is stored.

## 15. Academic technology requirements

| Area | Must demonstrate |
|---|---|
| Routing (go_router) | named routes, navigation, route parameters (`:artifactId`), passing data between routes (`extra` / query parameters), authentication guards, redirects |
| Riverpod | `Provider`, `FutureProvider`, `NotifierProvider`, `ConsumerWidget`, `ref.watch`, `ref.read`; business logic kept out of widgets |
| dio | a real public API, models with `fromJson`, an API service, Riverpod API state, loading / error / empty / retry, `DioException` handling |
| shared_preferences | favorites, language, theme and settings, connected to Riverpod |
| Forms | `Form`, `TextFormField`, `GlobalKey<FormState>`, validators |
| Firebase | `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage` |
| Architecture | folders `app`, `core`, `models`, `services`, `repositories`, `providers`, `screens`, `widgets`, `routing`, `theme`, `localization`, `assets`. UI, logic, data access, API, Firebase and state are kept separate. |

## 16. Code quality, testing and build

- **Code:** `const` constructors, `super.key`, meaningful names, small widgets, controllers disposed, no unused imports or code, no duplicated logic, no needless rebuilds, proper error handling.
- **No dead buttons:** every visible action works. No static mockups stand in for functionality.
- **Must pass:**
  - `flutter pub get`
  - `flutter analyze` with no issues
  - the relevant tests
  - `flutter build web`
- **Tested areas:** navigation, language, theme, responsive layouts, authentication, forms, search and filter, favorites persistence, artifact management, image upload, audio playback, QR navigation, API error handling, security rules (emulator) and seed fidelity.
- [FINAL_REQUIREMENTS_CHECKLIST.md](FINAL_REQUIREMENTS_CHECKLIST.md) items are ticked **only when implemented and verified**.

## 17. Documentation maintained

The following documents are kept up to date: MASTER_PROJECT_SPECIFICATION · DEVELOPMENT_PHASES · PROJECT_ARCHITECTURE · CONTENT_ANALYSIS · ASSET_TRACKER · FINAL_REQUIREMENTS_CHECKLIST · README. They are updated at the end of every phase.

## 18. Working rules

1. Inspect the project before modifying anything.
2. Never overwrite a working file without checking it first.
3. Never delete files or data without explaining why.
4. Preserve completed work.
5. Do not fabricate museum content or Firebase credentials.
6. Do not mark anything complete before it is verified.
7. Update the documentation after every phase.
8. Explain significant technical decisions.
9. Work incrementally and verify each phase.
10. **Ask for approval before each new phase.**
11. Stay aligned with this specification.

## 19. Decisions that need your approval

| # | Decision | Needed before | Recommendation |
|---|---|---|---|
| **D1** | **Registration policy.** The specification gives every registered user full rights, including delete. With open self-registration, anyone online can do that. | Phase 4 | Keep open registration as specified, but **require a verified email before any write**, enforced in the security rules. Combine this with soft delete, trash and the audit log (D2). If the site will be public, consider an additional "approved by an existing member" step. |
| **D2** | **Delete behaviour.** The specification says "delete with confirmation". | Phase 5 | **Soft delete** with a Trash view and restore. A separate, confirmed "delete permanently" action also removes the files. The ID is retired in both cases. |
| **D3** | **Publish gate and the initial status of the 21 imported artifacts.** | Phase 5 | Import all 21 as **draft**. Any member can publish an artifact once it has an Arabic name; photos, audio and English are not required. Publishing shows a warning, but does not block, while the artifact has open flagged items. |
| **D4** | **Permanent public address.** Choose a Firebase Hosting default domain (`<project>.web.app`) or a faculty or university domain. | Before any QR code is printed (Phase 5) | Use the address you can keep permanently. A university subdomain is best if IT can provide one. Otherwise use `web.app`. Never change it after printing. |
| **D5** | **What the faculty museum holds.** The PDF lists the *holding museum* of each piece (Egyptian Museum, British Museum, Metropolitan, Berlin and others). I cannot tell whether the faculty's pieces are replicas or models of those originals, or something else. This affects labels («المتحف الذي يحوي القطعة»), the statistics wording and the About page. | Phase 3 | Tell me in your own words. Until then the field keeps its PDF label and the site makes no claim either way. |
| **D6** | **Field structure.** The PDF combines materials with techniques, and period with dynasty, in single cells. The specification's form lists them separately. | Phase 3 | Keep the two **combined cells as written** (authoritative, displayed as-is). Add optional **separate editorial fields** (materials, techniques, period, dynasty) that members may fill, stored outside `source`. Filters use the derived period and dynasty. Nothing is split automatically into "facts". |
| **D7** | **Answers on the flagged content:** ART-0005 period versus dynasty · ART-0009 museum versus CG number · ART-0015 date "1323_1323" · ART-0003 and ART-0007 missing era · ART-0018 unlabelled 55 cm · ART-0020 empty find-place and description. | Any time (not blocking) | Leave them as written and flagged until you answer. |

## 20. Defaults I will apply unless you object

| # | Default |
|---|---|
| A1 | The Flutter project is created **in this folder** (`e:\museum-project-kfs`) so `data/` and the docs sit beside the code. Existing files are backed up before `flutter create` and checked afterwards; `flutter create` also generates a README.md, and the existing one is kept. |
| A2 | Museum spelling variants are merged for filtering, and every spelling is preserved as written. |
| A3 | A country filter appears only where the source states a country (New York, Berlin). No countries are added from outside knowledge unless you supply them. |
| A4 | The image credit is optional. A missing credit shows as a tracker flag. |
| A5 | Audio: MP3 only, at most 30 MB per file. Both recordings are playable whatever the interface language. |
| A6 | Numerals and dates are shown as written. Normalised values are used only for sorting and filtering. |
| A7 | Wikimedia content appears on a separate "Explore more" page, plus an optional article link that a member chooses per artifact. It is always labelled as external. |
| A8 | Artifact URLs have no language prefix. The language comes from the visitor's setting, and an optional `?lang=en` is supported for shared links. |
| A9 | QR and deep links open the artifact directly, skipping onboarding. The splash screen is brief. |
| A10 | No notification feature in v1, so no notification setting is shown (no dead controls). |
| A11 | **No in-app QR scanner.** Visitors scan with their phone camera, which opens the URL. An in-app scanner can be added later if you want one. |
| A12 | Favorites are per browser (shared_preferences), as specified. They are not synced to the account. |
| A13 | Before Firebase is configured, the app runs in a clearly labelled **local preview mode** from the bundled seed. The dashboard and sign-in are disabled with an explanation. The app never pretends to be connected. |

## 21. What I need from you (dependencies)

| Item | Needed by |
|---|---|
| A **Firebase project** with Authentication (email and password), Firestore and Storage enabled, and a registered web app. Send me its web configuration, or run `flutterfire configure` yourself. Cloud Storage for Firebase now requires the pay-as-you-go **Blaze plan**, which has a no-cost usage quota; please confirm this at setup. | Phase 4 |
| Logo and identity files | Phase 2 (placeholders until then) |
| About-page text: introduction, mission, educational importance, faculty and university information | Phase 3 (placeholder until then) |
| Hero and museum photographs | Phase 3 (placeholders until then) |
| Artifact photographs, Arabic and English audio, English translations | Any time, artifact by artifact |
| Answers to D1–D7 | As listed in §19 |

## 22. Changes from the previous version of this document

- **Stack:** Next.js / PostgreSQL is replaced by Flutter Web + Firebase, as fixed by the owner.
- **Favorites:** previously "out of scope", now in scope, stored locally.
- **Removed from scope:** `/ar` and `/en` URL prefixes (replaced by A8) and server-side rendering. Search-engine indexing is now a known limitation ([PROJECT_ARCHITECTURE.md](PROJECT_ARCHITECTURE.md) §17).
- **Added to scope:** splash, onboarding, three glass themes, settings, favorites, QR management, Wikimedia integration, academic technology requirements and the developer credit.
- **Former questions:**

  | Former | Now |
  |---|---|
  | Q1 | D1 |
  | Q2 | resolved |
  | Q3 | D3 |
  | Q4 | D2 |
  | Q5 | A5 (MP3 fixed by the specification) |
  | Q6 | A6 |
  | Q7 | A4 |
  | Q8 | D7 |
  | Q9 | A2 + A3 |

- **New decisions:** D4 (domain for QR), D5 (what the faculty museum holds) and D6 (field structure).
