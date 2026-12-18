# DESIGN.md — Digital Museum, Faculty of Arts, Kafrelsheikh University

## 1. Concept: "The Vitrine"

A premium digital museum of Egyptian archaeology. The interface behaves like the
architecture of a fine museum gallery: deep green gallery walls, warm sandstone
and ivory light, antique-gold labels, and **natural architectural glass**
(museum display cases / vitrines) that frames the objects without competing with them.

Audience: university presidents, ministers, senior officials, international
visitors, students. Tone: calm, authoritative, cultural, timeless. Never a
generic university website or SaaS dashboard.

Design principles

1. **The object is the hero.** Glass frames content; it never decorates for its own sake.
2. **Natural glass, not plastic.** Subtle frosted translucency, realistic background
   blur, a single hairline edge catching warm light, soft long natural shadows.
3. **Quiet luxury.** Generous whitespace, restrained gold (gold covers < 5% of any
   screen: eyebrows, hairline rules, small icons, focus details), clear hierarchy.
4. **Arabic first.** Arabic (RTL) is the default language; English (LTR) is equal in quality.
   Layouts mirror correctly; numbers and Latin IDs stay left-to-right inside Arabic text.
5. **Cinematic but calm.** Slow, eased, purposeful motion; nothing bounces or glows.

Strictly avoid: neon, cyberpunk, glowing borders, artificial golden reflections,
chrome/metallic gradients, excessive shine, bright saturated gradients, heavy
glass stacks, busy ornament, generic dashboard templates, stock "tech" visuals.

## 2. Colour palette (fixed identity)

| Token | Hex | Role |
|---|---|---|
| Deep museum green | #0B302B | primary brand, primary actions (light theme), gallery walls |
| Dark green | #09231F | dark theme background, primary text on light |
| Muted antique gold | #C6A05E | accent: eyebrows, hairlines, icons, primary actions (dark themes) |
| Warm sand | #EAD7B9 | light pools, secondary surfaces, text on dark (Midnight) |
| Museum ivory | #FAF3E8 | light background, text on dark |
| Ancient brown | #49352A | secondary text (light), warm shadows, tertiary accents |

Supporting (functional only): success #3F7A5A (light) / #8CC7A4 (dark),
error #9E2B25 (light) / #F2B8B5 (dark), warning #A8741A.

### Themes (same identity, designed — not inverted)

- **Light Museum Glass** — ivory gallery in daylight. Background ivory #FAF3E8 with a
  soft warm-sand light pool and a faint deep-green vignette at the edges. Glass: ivory
  at 55–70 % opacity, blur 24 px, 1 px hairline (white 55 % on the lit edge, brown 10 %
  elsewhere). Text: dark green #09231F; secondary brown #49352A. Primary button: deep
  green fill, ivory label. Accent: gold darkened toward brown for contrast (#9C7B45).
- **Dark Museum Glass** — the evening gallery. Background dark green #09231F → deep
  green #0B302B with one faint warm gold light pool (≤ 10 % opacity). Glass: deep green at
  45–55 % opacity, blur 28 px, 1 px hairline gold at 18 %. Text ivory; secondary warm sand
  at 75 %. Primary button: muted gold fill, dark-green label.
- **Midnight Glass** — the night exhibition / projection room. Background near-black
  green #040F0D. Glass almost invisible: ivory at 4–6 % opacity, blur 32 px, hairline sand
  at 10 %. Text warm sand #EAD7B9. Gold used even more sparingly. Highest drama, lowest light.

## 3. Typography

| Role | Arabic | English |
|---|---|---|
| Display / headlines | Cairo (600–700) | Manrope (600–700) |
| Body / UI text | IBM Plex Sans Arabic (400–500) | Inter (400–500) |

Scale (px): display 56 / 44 / 36, headline 32 / 28 / 24, title 22 / 16 / 14,
body 16 / 14 / 12, label 14 / 12 / 11. Arabic line height 1.7 (body) / 1.45
(headings); English 1.5 / 1.25. Eyebrows: label size, letter-spacing +8 % (English
only, uppercase); Arabic eyebrows never letter-spaced, never uppercase.

## 4. Space, shape, depth

- Spacing scale: 4, 8, 12, 16, 24, 32, 48, 64, 96. Section rhythm on desktop 96 px.
- Radii: 8 (inputs, chips), 16 (buttons, small cards), 24 (cards, panels), 32 (hero
  panels, sheets), full (pills, icon buttons).
- Glass levels: **subtle** (inline panels), **regular** (cards), **elevated**
  (navigation, dialogs, sheets). Higher levels: slightly more opaque, a softer and
  longer shadow; never brighter edges.
- Shadows: warm and diffuse — e.g. 0 24 48 -12 brown/dark-green at 12–24 %, never black glow.
- Content width: 1200 px max on desktop; readable text columns ≤ 72 characters.

## 5. Components

GlassContainer, GlassCard (hover: lift 2 px, shadow deepens; no glow), GlassButton
(primary / secondary glass / quiet text; 48 px min height; pill radius 16),
GlassIconButton (48 px circle, tooltip), GlassAppBar (blurred, hairline bottom edge),
GlassNavigationBar (mobile floating bottom pill; tablet rail; desktop top bar),
GlassDialog, GlassConfirmDialog, GlassBottomSheet (32 px top radius, grabber),
GlassSearchField (pill, leading search icon, clear button), GlassDropdown,
GlassSettingsTile, GlassSectionHeader (gold eyebrow + hairline + title),
GlassLoadingIndicator (thin gold arc), GlassSkeleton (slow, low-contrast sheen),
GlassEmptyState / GlassErrorState (retry) / GlassSuccessState,
Glass3DViewer (stage with soft contact shadow, controls: rotate hint, zoom −/+, reset,
auto-rotate, light presets "Gallery" and "Raking light", fullscreen).

Focus: 2 px focus ring in the theme's primary colour with a 2 px gap — always visible.
Touch targets ≥ 48 px. Icons: outlined, 1.5 px stroke, mirrored in RTL when directional.

## 6. Imagery

No stock photos of real artifacts in the product. Until the museum supplies
photography, use abstract, architectural compositions: arches, light pools, the
sun-disk circle, papyrus-stem lines, stepped forms — drawn in palette colours with
low contrast. Any 3D object shown is an explicitly labelled **preview model**, never
presented as an authentic artifact or a 3D scan.

## 7. Motion

Durations: 150 (micro), 300 (standard), 600 (emphasis), 900 (cinematic entrance).
Curves: emphasized decelerate (0.05, 0.7, 0.1, 1) for entrances, standard (0.2, 0, 0, 1).
Entrances: fade + 12–24 px rise, staggered 60–80 ms. Page transitions: fade-through with
a 2 % scale. Subtle parallax (≤ 12 px). Respect reduced motion: replace movement with
short fades.
