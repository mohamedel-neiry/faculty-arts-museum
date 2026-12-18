# Stitch Design Handoff — Phase 2 (and the Phase 3b addendum below)

This document records how Google Stitch was used to design Phase 2, what it
produced, which design decisions were taken from it, and how those decisions
map to the Flutter implementation. The Stitch mockups are **design references
only**. The evidence of the implementation is the running Flutter app; see the
screenshots in `docs/screenshots/phase2/` and [PHASE_2_REPORT.md](PHASE_2_REPORT.md).

> **§7 below is a 2026-12-17 addendum** covering the small set of Stitch
> mockups generated for the expanded Phase 3 ("Phase 3b") scope. Everything
> above (§1–§6) describes the original Phase 2 usage and is unchanged.

---

## 1. How Stitch was accessed (stated honestly)

- The Google Stitch MCP server (`https://stitch.googleapis.com/mcp`) was
  configured in the project owner's Claude Code settings **during** the Phase 2
  session. The running session therefore did not load its tools natively.
- Stitch was instead called **directly over the MCP protocol** (JSON-RPC over
  streamable HTTP), using the owner's configured API key. The key was read at
  run time and was never printed or stored in the project.
- The server reported 18 tools. **The tools actually used:**

| Tool | Calls | Purpose |
|---|---|---|
| `create_project` | 1 | Private project "Digital Museum — Faculty of Arts, Kafrelsheikh University · Phase 2 Design System" (`projects/14399101758680967020`) |
| `create_design_system` | 1 | Design system "Museum Vitrine — Natural Liquid Glass" (`assets/12549786240044492591`), built from the brief `design/stitch/DESIGN.md` |
| `update_design_system` | 1 | Re-applied the theme overrides and the brief |
| `generate_screen_from_text` | 12 | Representative screens s01–s12 |
| `edit_screens` | 1 (2 screens) | Content-integrity fix: removed invented museum records |
| `generate_variants` | 2 (4 variants) | Viewer colour-scheme study (REFINE) and onboarding layout exploration (EXPLORE) |
| `download_file` | 2 per screen (plus retries) | The screenshot and the HTML of each screen |

The tools **not used** were `get_project`, `update_project`,
`delete_project`, `list_projects`, `get_screen`, `update_screen`,
`upload_design_md`, `create_design_system_from_design_md`,
`list_design_systems`, `apply_design_system` and `list_screens`. No other
Stitch features are claimed.

**Stitch limitations met:**
- Stitch's font list has no Arabic families. The design system was set to
  Manrope and Inter, and the brief asked for Cairo and IBM Plex Sans Arabic.
  The Flutter app bundles all four fonts.
- Two downloads timed out on the network and were fetched again from the saved
  results.
- Stitch invented sample museum records in the first drafts. This was fixed;
  see §3.

---

## 2. Design system set up in Stitch

| Setting | Value |
|---|---|
| Colour mode | Light (the dark themes were specified in the brief and studied through variants) |
| Primary | `#0B302B` deep museum green |
| Secondary | `#C6A05E` muted antique gold |
| Tertiary | `#49352A` ancient brown |
| Neutral | `#EAD7B9` warm sand |
| Colour variant | FIDELITY (keep the brand colours exact) |
| Roundness | ROUND_TWELVE |
| Fonts | Manrope (headlines), Inter (body and labels) |
| Brief (`designMd`) | `design/stitch/DESIGN.md`: concept, principles, palette with roles, three themes, type scale, spacing, radii, glass levels, components, imagery rules, motion |

---

## 3. Screens produced

Exported at half size into `design/stitch/screens/`, with the Stitch HTML in
`design/stitch/html/` and the full list in `design/stitch/manifest.json`.

| Label | Stitch screen id | Screen | Outcome |
|---|---|---|---|
| s01_splash_desktop | 38767630cac443c78550dc4c98f69df2 | Splash, desktop, dark | **Adopted**: hairline arch, sun-disk and doorway emblem, thin gold loader |
| s02_splash_mobile | 65052ec958284a95af5c656a255cd346 | Splash, mobile | Adopted |
| s03_onb1_mobile | 67dd0be5a4b0408588e604d84e05f0f6 | Onboarding 1, light | Reference; layout replaced by r3 variant 1 |
| s04_onb2_mobile | 7984c3112848454287ea97945e48ee76 | Onboarding 2, dark | Idea adopted: a vitrine of fanned glass cards |
| s05_onb3_mobile | 50d247504e194f1486ee3a6a50675580 | Onboarding 3, midnight | Idea adopted: a 3D object with a "preview model" chip, and "ابدأ الجولة" |
| s06_onb_desktop | ffb96ef3029340d4ad33a2fb6ca947b5 | Onboarding, desktop split | **Adopted** for laptop and desktop |
| s07_ds_foundations_desktop | 174f9c7f4c30448cbb970485e74e9d6b | Foundations, first draft | **Superseded** (invented content); not copied |
| s08_ds_components_desktop | 86ecdd6057ff4077a6ac7cf65fe2ac75 | Components, first draft | **Superseded** (invented content); not copied |
| s09_overlays_mobile | d91630c6efcf48608558d6466625a513 | Confirm dialog and bottom sheet | Adopted |
| s10_viewer_desktop | addefd13d0ee4df6a8147e8948ea9fc2 | 3D viewer, desktop | **Adopted**: stage, preview chip, floating control bar, info panel |
| s11_viewer_mobile | 9f41e4a62c6e47b886df230fa659807a | 3D viewer, mobile | Adopted |
| s12_ds_tablet | a59a3acf98ba4503be933a7ccb4f309b | Design system, tablet | Adopted: compact rail on tablets |
| r1_edit_content_1 | 36982ef0b27d473291e8ffb9182537e2 | Foundations, refined | **Adopted**: palette with contrast badges, type specimens, glass levels, spacing and radii |
| r1_edit_content_2 | 3fa68e8bb6d044e1a5cf9b76a668b6aa | Components, refined | **Adopted**: button shapes, circular icon buttons, pill search, settings tiles, states |
| r2_viewer_themes_1 / _2 | a3efa45b…, 8c830ad0… | Viewer in other themes (variants) | Used to tune the Light and Midnight stage |
| r3_onb_layouts_1 | c26d448bbcc04efbb6432ea2363ffafe | Onboarding layout variant 1 | **Adopted** for mobile: floating architectural composition |
| r3_onb_layouts_2 | ab8b66dff0cc4cfaa0b2ee8bf908834b | Onboarding layout variant 2 | Not adopted |

**Content-integrity fix.** The first drafts of Foundations and Components (s07
and s08) contained sample museum records that Stitch had invented: a vessel
"from the Eighteenth Dynasty", a hall name, a record number in the form
`KSU-ARC-…`, a "late period" label and an "ushabti statue". An `edit_screens`
pass (r1) replaced all of them with neutral interface copy. A text search of
the refined HTML found none of the invented strings left. The first drafts are
not copied into this repository. **No Stitch text is used in the app**: every
string in Flutter comes from the reviewed localisation files.

---

## 4. Critical review: what was kept and what was changed

**Kept from Stitch**
- The arch motif and the sun-disk and doorway emblem (still a placeholder
  until the official faculty logo is supplied).
- Gold eyebrows with a two-digit index and a hairline.
- Buttons with a 16 px radius, circular 48 px icon buttons and a pill search
  field.
- A side rail whose active item has a gold start edge and a tinted fill.
- Settings tiles with a 40 px rounded-square icon tile.
- The viewer layout: a glass stage, a preview chip at the top start, a
  floating control bar, and an information panel beside the stage (below it on
  mobile).
- Onboarding: the r3 floating composition on mobile and the split layout on
  desktop.

**Changed or rejected**
- **Contrast badges.** Stitch's AA/AAA labels were guesses. The app computes
  real WCAG ratios live, both on the palette swatches and for the active
  theme's text pairs.
- **Glass values.** Stitch's opacity and blur numbers were re-tuned per theme
  (§6 of DESIGN_SYSTEM.md). Shadows are drawn only outside the glass, and
  nested glass does not blur twice.
- **Invented content.** Rejected entirely (see §3).
- **Digits.** Western digits in interface counters, as in the refined screens.
- **Desktop navigation.** Stitch also drew a top bar with a search field. The
  design-system preview uses the rail plus a glass app bar with the theme
  control. Search arrives with the Search page in Phase 3.
- **Stitch-generated images.** The mockups include an image of a vessel. The
  app shows no image here: it uses a **live 3D preview model** with a visible
  label instead.

---

## 5. From Stitch to Flutter: component mapping

| Stitch element | Flutter |
|---|---|
| Gallery background, light pools, vignette | `MuseumBackdrop` (painted once, behind the Navigator) |
| Arch line art | `ArchOrnament` |
| Emblem | `MuseumEmblem` (placeholder) |
| Glass panels | `GlassContainer` (subtle / regular / elevated) |
| Cards | `GlassCard`, `SectionCard`, `GlassDashboardCard` |
| Buttons, icon buttons | `GlassButton`, `GlassIconButton` |
| Top bar, side rail, bottom bar | `GlassAppBar`, `GlassNavigationRail`, `GlassNavigationBar`, `GlassScaffold` |
| Theme switcher | `ThemeSegmentedControl` (on `GlassSegmentedControl`) |
| Search, dropdown, form fields | `GlassSearchField`, `GlassDropdown`, `GlassTextFormField` |
| Dialog, sheet | `GlassDialog`, `GlassConfirmDialog`, `GlassBottomSheet` |
| Settings rows | `GlassSettingsTile` |
| Section headings | `GlassSectionHeader` |
| Loader, skeleton, states | `GlassLoadingIndicator`, `GlassSkeleton`, `GlassEmptyState` / `GlassErrorState` / `GlassSuccessState` |
| 3D stage and controls | `Glass3DViewer`, `Glass3DViewerControls`, `Viewer3DController` |
| Splash | `SplashScreen` (`/splash`) |
| Onboarding | `OnboardingScreen` (`/welcome`) |
| Design system pages | `DesignSystemShell` with Foundations, Components, Motion and 3D viewer sections (`/design-system/...`) |

Everything is rebuilt as Flutter widgets. No Stitch HTML is used or bundled in
the app: `design/` is outside `web/` and `lib/`.

---

## 6. Files

- `design/stitch/DESIGN.md`: the brief sent to Stitch.
- `design/stitch/manifest.json`: screen ids, the tool that made each screen,
  the decisions and the excluded drafts.
- `design/stitch/screens/*.png`: the mockup screenshots at half size.
- `design/stitch/html/*.html`: the Stitch HTML exports, for reference only.
  They load Stitch's own fonts and styles from the web.

---

## 7. Phase 3 expansion ("Phase 3b") addendum, 2026-12-17

Five further screens were generated with `generate_screen_from_text` in the
same Stitch project (`projects/14399101758680967020`) and the same design
system (`assets/12549786240044492591`) used for Phase 2, as references for
the expanded Phase 3 scope (liquid glass, Appearance Studio, three-item
navigation, gallery mode, comparison, experience modes). Recorded verbatim
from `design/stitch/phase3b/manifest.json`:

| Label | Stitch screen id | Reference for |
|---|---|---|
| q01_appearance_desktop | 4f7885bc79dd461eabe2ff072ac6be57 | Appearance Studio layout, desktop |
| q02_home_mobile_nav | 6689bb94b10f412cad8ad5aa66a15d8f | Three-item primary navigation, mobile (retried once after a network reset) |
| q03_artifact_gallery_mode | 369bcfbec7d94cceb5bfffbd86ed0204 | Fullscreen gallery mode |
| q04_compare_desktop | 8fb142d40a124f22a4c88bcbcfd200d1 | Artifact comparison, desktop |
| q05_modes_sheet_mobile | f854b1f6cf78426e823b404ff5d9a4da | Experience-mode selector sheet, mobile |

Screenshots are in `design/stitch/phase3b/screens/`, the HTML exports in
`design/stitch/phase3b/html/`. As recorded in the manifest, prompts used only
real catalogue data, and image areas in the mockups are labelled placeholders.

**As with Phase 2, these five mockups are design references only, not
implementation evidence.** The evidence of what was actually built and how it
behaves is the genuine browser QA screenshots in `qa_shots/` (40 real
headless-Chrome captures of the running release build) referenced in
[PHASE_3_REPORT.md](PHASE_3_REPORT.md) §13.6 — none of which are Stitch
mockups, and none of which are claimed to be. No Stitch-generated text or
image is used in the shipped app; every string comes from the reviewed
localisation files, exactly as in Phase 2.
