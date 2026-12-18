# Design System — "The Vitrine"

Digital Museum — Faculty of Arts, Kafr El-Sheikh University · Phase 2, extended in Phase 3 ("Pure Liquid Glass")

This document describes the visual language of the app and how it is built in
Flutter. The **live reference** is the Design System Preview inside the app:
`/design-system/foundations`, `/components`, `/motion` and `/viewer`. Every value
below is taken from the code in `lib/theme/`. If this document and the code
ever disagree, the code is correct and this document must be updated.

> **Phase 3 update (2026-12-17).** The Phase 2 foundations below (identity
> palette, the three built themes, typography, tokens, motion, the 3D viewer)
> are unchanged. Phase 3 adds a visitor-facing **Appearance Studio**
> (`/settings/appearance`) on top of them: five appearance styles, two colour
> directions, and a five-kind `GlassMaterial` hierarchy that replaces the
> three numeric glass "levels" described in §6 below as the implementation
> detail, while keeping the same visual language and the same "never use"
> rules. See the new §12 and §13 for what was added, and
> [PHASE_3_REPORT.md](PHASE_3_REPORT.md) for verification evidence.

How the design was produced (Google Stitch project, screens, decisions) is
recorded in [STITCH_DESIGN_HANDOFF.md](STITCH_DESIGN_HANDOFF.md).

---

## 1. Concept and principles

The interface behaves like the architecture of a quiet museum gallery: deep
green gallery walls, warm sandstone and ivory light, antique-gold labels, and
**natural architectural glass** (display cases, or *vitrines*) that frames the
content without competing with it.

1. **The object is the hero.** Glass frames content; it is never decoration
   for its own sake.
2. **Natural glass, not plastic.** Light translucency, real background blur,
   one hairline edge catching warm light, soft long shadows.
3. **Quiet luxury.** Generous space and a clear hierarchy. Gold covers less
   than 5 % of any screen: eyebrows, hairlines, small icons and focus details.
4. **Arabic first.** Arabic (RTL) is the default. English (LTR) gets the same
   quality. Numbers, IDs and codes stay left-to-right inside Arabic text.
5. **Cinematic but calm.** Slow, eased, purposeful motion. Nothing bounces or
   glows. Reduced motion is always respected.

**Never use:** neon, cyberpunk styling, glowing borders, artificial gold
reflections, metallic gradients, heavy shine, bright saturated gradients,
stacks of heavy glass, busy ornament, or generic dashboard templates.

---

## 2. Colour

### 2.1 Identity palette (fixed)

`lib/theme/app_palette.dart`. Widgets never use these directly. They read
roles from the theme (`ColorScheme`, `MuseumColors`, `GlassTheme`). The only
exception is the palette specimen in the Design System Preview.

| Code name | Hex | Name in the UI | Role |
|---|---|---|---|
| `deepMuseumGreen` | `#0B302B` | Deep museum green | Brand; primary actions in the light theme |
| `darkGreen` | `#09231F` | Dark green | Text on light; the dark theme's background |
| `mutedGold` | `#C6A05E` | Muted antique gold | Accents; primary actions in the dark themes |
| `warmBeige` | `#EAD7B9` | Warm sand | Light pools; text in Midnight |
| `museumIvory` | `#FAF3E8` | Museum ivory | Light background; text on dark |
| `historicalBrown` | `#49352A` | Ancient brown | Secondary text; warm shadows |

Supporting colours (functional only): `midnightGreen #040F0D` (Midnight
background), `midnightShadow #010605`, `glassWhite #FFFDF8` (light glass),
error `#9E2B25` / `#F2B8B5`, success `#2F6B4C` / `#8CC7A4`, warning `#85561A` /
`#E6C17A` (light / dark themes).

### 2.2 Colour roles per theme

| Role | Light Museum Glass | Dark Museum Glass | Midnight Glass |
|---|---|---|---|
| Page (`surface`) | ivory `#FAF3E8` | dark green `#09231F` | midnight `#040F0D` |
| Text (`onSurface`) | dark green `#09231F` | ivory `#FAF3E8` | sand `#EAD7B9` |
| Primary action | deep green, ivory label | gold, dark-green label | gold, dark-green label |
| Accent (`MuseumColors.accentGold`) | gold mixed 55 % toward brown (readable on ivory) | gold | gold |
| Focus ring | deep green | gold | sand |
| Hairline | brown 14 % | gold 16 % | sand 10 % |

`MuseumColors` (`lib/theme/museum_colors.dart`) adds `accentGold`,
`mutedText`, `hairline`, `focusRing`, `success`, `warning` and the two
skeleton colours.

### 2.3 Contrast

Contrast is **computed, not assumed**. The Foundations page of the preview
calculates the WCAG 2.2 ratios of the active theme live for seven pairs: body
text, secondary text and the gold eyebrow on the page; the primary-button label;
and body, secondary and gold text on regular glass. Each pair is measured on
several real backgrounds (the flat surface, the surface under the warm light
pool, the bottom of the wall under the second pool, and regular glass with its
top sheen over each of them), and the **lowest** ratio is the one reported,
with the background it was found on. It also shows the best text colour for
every palette swatch.

Two tokens were adjusted in the Phase 2 review so that every pair stays at
4.5:1 or above everywhere:
- light `accentGold` is a slightly deeper bronze (about `#755A3C`); the old
  value measured 4.22:1 under the light pool;
- the dark theme's glass sheen is ivory at 3.5 % instead of 5 %; gold on glass
  measured 4.44:1 under the old sheen.

`test/theme/backdrop_contrast_test.dart` rasterises the real backdrop painter
(including its vignette) at eight window sizes in both directions and checks
every fourth pixel; the lowest value found is 4.61:1 (light gold, a corner of a
1000 × 1000 window). The ratios measured during
the Phase 2 review are recorded in [PHASE_2_REPORT.md](PHASE_2_REPORT.md).

---

## 3. Themes

`lib/theme/app_theme.dart`. One builder produces all three variants:
`AppTheme.build(variant, language, reduceTransparency:)`.

- **Light Museum Glass:** an ivory gallery in daylight, with a warm sand light
  pool and a faint green vignette.
- **Dark Museum Glass:** the evening gallery, dark green with one faint warm
  light pool.
- **Midnight Glass:** a night exhibition. The background is almost black-green,
  the glass is almost invisible, and gold is rarer still.
- **System:** follows the device's light or dark setting. The light side uses
  Light Museum Glass and the dark side uses Dark Museum Glass.

Each theme is designed, not inverted: glass opacity, blur, shadows and the
backdrop are tuned separately. The choice is saved in the browser
(`settings.themePreference`). Changing it cross-fades the colours over 420 ms,
or 150 ms when motion is reduced. Built themes are cached per
(variant, language, reduce transparency), so rebuilding the app never starts a
spurious theme animation. Widgets contain **no hard-coded colours**. The one
exception is the 3D engine's neutral defaults (`ViewerStyle` white floor and
black shadow in `lib/core/three_d/viewer_style.dart`), which every themed viewer
replaces with theme colours.

---

## 4. Typography

`lib/theme/app_typography.dart`, with fonts bundled in `assets/fonts/` (all
under the SIL Open Font License).

| | Arabic | English |
|---|---|---|
| Display and headings | Cairo | Manrope |
| Body and interface | IBM Plex Sans Arabic | Inter |

Each language falls back to the other language's text font, so mixed text is
always covered.

| Role | Size / weight | Line height (Arabic · English) |
|---|---|---|
| display L / M / S | 56 / 44 / 36 · 700, 700, 600 | 1.45 · 1.25 |
| headline L / M / S | 32 / 28 / 24 · 600 | 1.45 · 1.25 |
| title L | 22 · 600 (display font) | 1.45 · 1.25 |
| title M / S | 16 / 14 · 600 | 1.7 · 1.5 |
| body L / M / S | 16 / 14 / 12 · 400 | 1.7 · 1.5 |
| label L / M / S | 14 / 12 / 11 · 500 | 1.7 · 1.5 |

- Weights go through `AppTypography.withWeight`, which also sets the variable
  font's `wght` axis.
- **Eyebrows** (`AppTypography.eyebrow`): label size, weight 600, gold.
  English gets +1.2 letter spacing. Arabic is never letter-spaced and never
  uppercased.
- `AppTypography.tabular` gives fixed-width figures for counters and
  measurements. The interface uses Western digits.
- Original Arabic artifact text is always shown right-to-left and exactly as
  recorded. The Foundations page shows verbatim samples (diacritics, shadda,
  tanween, a mixed-direction date).

---

## 5. Space, shape and layout

`lib/theme/app_tokens.dart`

| Token | Values |
|---|---|
| Spacing `AppSpacing` | xxs 2 · xs 4 · sm 8 · smd 12 · md 16 · lg 24 · xl 32 · xxl 48 · xxxl 64 · section 96 |
| Page padding | mobile 16 · tablet 24 · laptop 32 · desktop 48 |
| Radii `AppRadii` | xs 4 · sm 8 (chips) · smd 12 (icon tiles) · md 16 (buttons, fields) · lg 24 (cards) · xl 32 (panels, sheets, 3D stage) · pill |
| Touch targets `AppTargets` | 48 (touch) · 40 (precise pointer minimum) |
| Content width | 1200 max; readable text column 680 |

**Window classes** (`WindowClass.fromWidth`):

| Class | Width | Navigation |
|---|---|---|
| mobile | < 600 | floating glass bottom bar |
| tablet | 600 – 1023 | compact side rail (96 px) |
| laptop | 1024 – 1439 | extended rail (248 px) with header and footer |
| desktop | ≥ 1440 | extended rail, wider page padding |

Layouts are directional everywhere (`EdgeInsetsDirectional`,
`AlignmentDirectional`, start/end), so Arabic and English mirror correctly.

---

## 6. Glass

`lib/theme/glass_theme.dart` (the `GlassTheme` extension) and
`lib/widgets/glass/glass_container.dart`.

Three levels, from quiet to prominent:

| Level | Used for | Light (fill · blur σ) | Dark (fill · blur σ) | Midnight (fill · blur σ) |
|---|---|---|---|---|
| subtle | inline panels, grouped controls | 40 % · 14 | 36 % · 14 | 3.5 % · 16 |
| regular | cards | 56 % · 20 | 50 % · 20 | 5.5 % · 24 |
| elevated | navigation, dialogs, sheets | 72 % · 28 | 66 % · 28 | 8.5 % · 32 |

**Phase 3: `GlassMaterial`.** `GlassContainer` now also accepts a
`material:` parameter with five kinds — `crystal`, `liquid`, `frosted`,
`floating`, `edge` — used across the navigation, appearance and gallery
surfaces added in Phase 3. The original `level:` parameter (subtle / regular /
elevated above) still works unchanged for every Phase 1–2 call site. Each
`GlassMaterial` is, like the levels above, a static, cheap optical
approximation (blur + translucent fill + hairline + outside-only shadow) —
never a real-time refraction simulation, and never described as one in code
comments or in the UI. `lib/theme/appearance/liquid_glass_painter.dart` draws
the "liquid" highlight sheen; it is wrapped in `RepaintBoundary` and costs a
single cheap paint, not a per-frame simulation.

Fill colours: light glass is `glassWhite`; dark glass is deep green mixed 5 %
toward ivory; Midnight glass is ivory at a few percent.

How a glass surface is drawn:

1. A backdrop blur, skipped for glass nested inside glass.
2. The translucent fill, with a very soft vertical sheen.
3. A 1 px hairline edge, lit on the top edge only.
4. Warm, diffuse shadows painted **only outside** the shape. Translucent glass
   never shows a dark shadow through itself.

Higher levels are slightly more opaque, with a longer and softer shadow; their
edges are never brighter. Many glass surfaces in one list share one backdrop
capture (`BackdropGroup` in `GlassPageList`), which keeps blur affordable.

**Reduce transparency** (a visitor setting) removes all blur and makes fills
nearly opaque. This is also the lighter path for older devices.

**Surfaces that repaint every frame** can drop only their blur with
`GlassContainer(blurBackdrop: false)`; fill, sheen, edge and shadow stay. The
3D stage does this. On the web the whole scene is rasterised again on every
frame, so a blur under a moving model is recomputed for as long as it moves.
Behind the stage is only the smooth museum wall, where the blur was nearly
invisible. In repeated Chrome runs on this machine's integrated GPU with a 4×
CPU slowdown, the difference was within run-to-run noise (about 30 fps either
way; PHASE_2_REPORT.md §4), so this is a precaution for weaker GPUs, not a
measured speed-up.

**Backdrop.** `MuseumBackdrop` is painted once behind the Navigator (in
`lib/app/museum_app_shell.dart`). It draws a vertical gradient, a warm main
light pool on the reading side, a secondary pool and a soft vignette. Pages
are transparent, so page transitions never repaint it.

---

## 7. Motion

`lib/theme/app_motion.dart` and `lib/widgets/motion/`.

| Token | Duration | Typical use |
|---|---|---|
| micro | 120 ms | hover, press |
| fast | 180 ms | toggles, icons |
| medium | 320 ms | components, dialogs, lighting cross-fade |
| emphasis | 560 ms | pages, camera reset |
| cinematic | 900 ms | entrances |
| themeChange | 420 ms | theme cross-fade |
| reducedFade | 150 ms | every animation when motion is reduced |

Curves:
- `standard` is (0.2, 0, 0, 1).
- `emphasizedDecelerate` is (0.05, 0.7, 0.1, 1) and is used for entrances.
- `emphasizedAccelerate` is (0.3, 0, 0.8, 0.15).
- `gentle` is ease-in-out cubic.

Patterns:
- **Page transition** (`MuseumPageTransitionsBuilder`): a fade-through. The old
  page fades out over the first 30 %; the new page fades in with a 1.5 %
  scale and a slight rise.
- **Entrance** (`Entrance`): a fade plus an 18 px rise, staggered 70 ms per
  item and capped at 420 ms. It plays once per page.
- **Scroll reveal** (`RevealOnScroll`): an entrance that starts when the item
  scrolls into view.
- **Parallax** (`PointerParallax`, `ParallaxLayer`, `ScrollParallax`): at most
  12 px. Pointer parallax works with a mouse only.
- **Magnetic hover** (`MagneticHover`): a small pull toward the mouse pointer.
  It works with a mouse only and never on touch.
- **3D:** a short inertial glide after a drag, auto-rotation at about 35 s per
  turn, an animated camera reset and a lighting cross-fade.

**Reduced motion.** The device's setting *or* the visitor's own setting sets
`MediaQuery.disableAnimations` for the whole app, in `MuseumAppShell`.
`AppMotion.reduced(context)` reads it. Under reduced motion:
- movement becomes a 150 ms fade;
- perpetual animations (the loading arc, the skeleton sheen, auto-rotation)
  stop;
- 3D camera moves jump to their end and there is no inertia.

The visitor's setting can only add to the device's setting, never override it.

---

## 8. Components

All in `lib/widgets/`. Every interactive component:
- has at least a 48 px touch target;
- shows the theme focus ring for keyboard focus (`FocusRing`, 2 px, 3 px gap;
  it follows live switches between mouse and keyboard);
- carries tooltips or semantic labels;
- works in both reading directions.

| Component | File | Notes |
|---|---|---|
| GlassContainer | glass/glass_container.dart | Level, emphasis, radius, optional edge and shadow |
| GlassCard | glass/glass_card.dart | Static, or interactive with a 2 px hover/focus lift and button semantics |
| GlassButton | glass/glass_button.dart | primary / secondary / quiet; loading, large, expand, magnetic, destructive; 16 px radius |
| GlassIconButton | glass/glass_icon_button.dart | 48 px circle; tooltip required; optional toggle state |
| GlassAppBar | glass/glass_app_bar.dart | Elevated glass, bottom hairline, automatic back button |
| GlassNavigationBar / GlassNavigationRail | glass/glass_navigation.dart | Bottom bar (mobile) and rail (tablet and up); gold start edge on the active item |
| GlassScaffold / GlassPageList | glass/glass_scaffold.dart | Adaptive navigation; centred, width-limited, padded page list |
| GlassDialog / GlassConfirmDialog | glass/glass_dialog.dart | Blurred, dimmed barrier (the 3D full screen uses a dense barrier without blur); fade plus 4 % scale; Escape closes; Cancel is focused first |
| GlassBottomSheet | glass/glass_bottom_sheet.dart | Grabber and title; a centred 640 px panel on wide windows |
| GlassSearchField | glass/glass_search_field.dart | Pill shape; clear button; owns its controller if none is given |
| GlassDropdown | glass/glass_dropdown.dart | MenuAnchor based; keyboard and screen-reader friendly |
| GlassSegmentedControl | glass/glass_segmented_control.dart | Sliding indicator; segments at least 48 × 48 px; labels are never scaled down: they drop icons, wrap, or move to more rows (in a fixed-height bar they end in “…” and keep the full label for screen readers); used for theme, lighting and model |
| GlassSettingsTile | glass/glass_settings_tile.dart | Value tile or `.toggle`; 40 px icon tile |
| GlassSectionHeader | glass/glass_section_header.dart | Numbered gold eyebrow, hairline, title (a semantic header), subtitle |
| GlassTextFormField | glass/glass_text_field.dart | Label above the field, helper and error text, validation |
| GlassLoadingIndicator | glass/glass_loading_indicator.dart | Thin gold arc; stops under reduced motion and while it is not painted (`TickWhilePainted`) |
| GlassSkeleton / GlassSkeletonGroup | glass/glass_skeleton.dart | One shared clock; the sheen moves in the reading direction; pauses while not painted |
| GlassEmptyState / GlassErrorState / GlassSuccessState | glass/glass_states.dart | Icon disc, title, message, action; errors are a live region with Retry |
| GlassDashboardCard | glass/glass_dashboard_card.dart | Metric card. Values must come from real data |
| Glass3DViewer / Glass3DViewerControls | three_d/ | See §9 |
| MuseumBackdrop, ArchOrnament, MuseumEmblem | brand/ | The emblem is a **placeholder** until the faculty supplies its official logo |
| ThemeSegmentedControl, LanguageSwitchButton, DisplayOptionsPanel | settings/display_options.dart | Bound to the persisted settings |
| SectionCard, ContentScaffold | common/ | Phase 1 APIs, now drawn in glass |
| GlassAudioPlayer | glass/glass_audio_player.dart | Phase 3. `(url, service, title, label?, leadingIcon?)`: play/pause, seek slider, elapsed/total time, loading and error states with Retry; keyboard accessible, named controls. It is shown **only when a recording exists**: a missing recording is a plain "not yet available" row with no control, never a dead player. Browser playback: `core/platform/audio_playback*.dart` (one recording at a time) |

---

## 9. 3D viewer

`Glass3DViewer` shows a GLB or glTF model on a glass stage. The model is
rendered in real time by the app's own engine (`lib/core/three_d/`), drawn on a
Flutter canvas with perspective projection, per-vertex lighting and soft floor
shadows.

| Interaction | Mouse / trackpad | Touch | Keyboard |
|---|---|---|---|
| Orbit | drag | drag | arrow keys |
| Zoom | Ctrl/⌘ + wheel, pinch, − / + buttons | pinch, − / + buttons | `+` / `−` |
| Reset | double-click, reset button | double-tap, reset button | `R` or Home |
| Auto-rotate | button | button | through the button |
| Lighting | button: Gallery ⇄ Raking | same | through the button |
| Full screen | button (an in-app overlay) | same | through the button |

- Floor, shadow and exposure come from the active theme.
- Illustrative models always show the full **"Preview model — not a museum
  artifact"** label. It wraps and is never cut off; where space forces the short
  label, screen readers and the tooltip still give the full sentence.
- Touch: a drag or pinch that starts on the stage belongs to the stage (it is
  claimed after 6 px, before a page scroll or page swipe can take it), so
  turning the model never scrolls the page or changes an onboarding step. A
  swipe that starts outside the stage still scrolls or pages.
- The camera stops ticking when the stage is not painted (scrolled away) and
  resumes on the next paint; the control bar rebuilds only when its own state
  changes.

Architecture, formats, limits and the integration path for real scans are in
[PROJECT_ARCHITECTURE.md](PROJECT_ARCHITECTURE.md).

---

## 10. Imagery

The product uses **no stock photos of artifacts**. Until the museum supplies
photography, illustrations are abstract and architectural: arches, light pools,
the sun disk, horizon hairlines and glass vitrines, drawn in palette colours.
Any 3D object is an explicitly labelled preview model. It is never presented as
an authentic artifact or as a 3D scan.

---

## 11. Rules for contributors

- Use tokens (`AppSpacing`, `AppRadii`, `AppMotion`) and theme roles
  (`Theme.of`, `MuseumColors.of`, `GlassTheme.of`). Never hard-code colours,
  durations or magic sizes in widgets.
- Use directional APIs. Test every screen in Arabic and in English.
- Check `AppMotion.reduced(context)` for anything that moves.
- Dispose every controller, focus node and timer.
- Give every icon-only control a tooltip or semantic label.
- Write real data only. Demo screens say when they are demos.

---

## 12. Appearance Studio (Phase 3)

`lib/models/appearance_settings.dart`, `lib/theme/appearance/`,
`lib/screens/appearance/`. Reached from Settings or directly at
`/settings/appearance`.

**Five appearance styles** (`AppearanceStyle`), independent of the Light /
Dark / Midnight / System theme choice in §3:

| Style | Description shown to visitors |
|---|---|
| Natural Calm *(default, recommended)* | Warm ivory, cream and muted sage — reproduces the Phase 2 identity look exactly (`AppearanceSettings.phase2Identity`) |
| Soft Minimal | Warm off-white, soft grey and subtle beige |
| Botanical | Sage green, muted olive and earthy tones |
| Warm Heritage | Warm sand, beige and muted terracotta |
| Midnight Calm | Deep forest green and soft charcoal, always dark |

**Two colour directions** (`ColorDirection`): Natural colours and Classic
museum colours. Each style can be tried in either direction.

**Live preview.** The Appearance Studio renders real app components (an
actual artifact card, its favourite button, the reading-glass text sample)
under the style/direction currently being tried, with its own Light / Dark /
Midnight switch that affects only the preview, not the saved theme. Nothing
is applied until the visitor presses **Apply**; **Discard changes** (Reset)
returns to the last saved choice. The chosen style, direction and any
accent/background/surface/glass overrides persist locally
(`PreferenceKeys.appearance*`) and survive a reload.

**Integration with the existing theme system.** The visitor's Light / Dark /
Midnight / System choice (§3) and the appearance style/direction are two
independent preferences; `resolveThemeVariant`/`forcedDarkReason`
(`lib/theme/appearance/theme_variant.dart`) combine them without either
overwriting the other — for example choosing Midnight Calm does not change
the visitor's saved Light/Dark/Midnight/System preference, it only forces
that one style to render dark (`forcedDarkReason`), consistent with "Deep
forest green and soft charcoal, always dark" above.

**Tokens and contrast.** `MuseumTokens` is a `ThemeExtension` of 25 semantic
roles (surface, text, accent, hairline, glass fill, etc.) built per
style/direction/theme combination by `AppearanceTokenBuilder`, which enforces
the same 4.5:1 minimum contrast described in §2.3 for every combination, not
only the Phase 2 defaults.

---

## 13. Experience modes and image presentation (Phase 3)

`lib/theme/experience/experience_profile.dart`, `lib/models/appearance_settings.dart`.

**Five experience modes** (`ExperienceMode`), chosen from a mode selector
reachable from the top bar ("Display options") or Settings, and persisted
(`PreferenceKeys.experienceMode`):

| Mode | What changes |
|---|---|
| Classic museum *(default)* | Warm editorial Home and collection layouts, the Phase 2 presentation |
| Cinematic | An immersive, dark, swipe/arrow-key "on stage" Home that shows one artifact at a time with floating controls, large dominant imagery |
| Gallery | Very large images, minimal text |
| Explore | Rich browsing with search, categories and filters surfaced directly |
| 3D | 3D models shown first wherever one exists; previews stay clearly labelled, never presented as scans (§9, §10) |

Each mode resolves to an `ExperienceProfile` (`HomeLayout`,
`ArtifactCardStyle`, `ArtifactLayout`, `StageTab`) that `HomeScreen` and the
collection/artifact screens switch on directly — the mode is a real layout
change, not a colour-only reskin. Switching modes is instant and does not
reload the page.

**Two image presentations** (`ImagePresentation`), independent of the
experience mode, also persisted (`PreferenceKeys.imagePresentation`):

| Presentation | Behaviour |
|---|---|
| Editorial *(default)* | Large images balanced with information |
| Dominant | Very large images that dominate the layout |

Images are always shown with `BoxFit.contain` on their own quiet frame — they
are never stretched or cropped to fill a box, in any presentation. An
artifact with no supplied photograph shows an honest "no photographs yet /
photograph in preparation" placeholder (§10), never a fabricated or stock
image, in every mode and presentation.

**Navigation.** Primary navigation (`lib/widgets/navigation/`) always shows
**exactly three** destinations — Home, Collection, Favorites — at every
window size, implemented as a single spring-animated `LiquidTabBar`
(`SpringSimulation`-driven, with a liquid-glass lens indicator that tracks the
active tab). Every other page (Search, Categories, Compare, About, Settings,
Appearance) is one tap away in a "More" menu; Search also keeps its own
button in the top bar. No Phase 1–2 route was removed. Rapid repeated taps,
browser Back/Forward, and deep links all resolve correctly (verified in
PHASE_3_REPORT.md); reduced motion (§7) is respected by the tab bar's spring
animation exactly as by every other motion in the app.
