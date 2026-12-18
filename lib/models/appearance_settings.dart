/// Visitor preferences added in the expanded Phase 3: appearance styles,
/// colour directions, curated customisations, glass preferences, experience
/// modes, image presentation, text size and reading-mode settings.
///
/// Every enum's [Enum.name] is its persisted value. Each `fromName` falls
/// back to the enum's default for missing or unknown values (hand-edited or
/// outdated storage never crashes the app or produces an odd look).
library;

import 'package:flutter/foundation.dart' show immutable;

T _byName<T extends Enum>(List<T> values, String? name, T fallback) {
  for (final T value in values) {
    if (value.name == name) return value;
  }
  return fallback;
}

/// The five visual identities a visitor can choose (spec Part 4.1).
enum AppearanceStyle {
  /// Warm ivory, cream and muted sage. The recommended default.
  naturalCalm,

  /// Warm off-white, soft grey and subtle beige; minimal visual noise.
  softMinimal,

  /// Sage, muted olive and earthy backgrounds.
  botanical,

  /// Warm sand, beige and muted terracotta. With [ColorDirection.classic] it
  /// is exactly the Phase 2 museum identity.
  warmHeritage,

  /// Deep forest green and soft charcoal. Dark-only: it always renders with
  /// a dark variant (never pure black), without changing the stored theme.
  midnightCalm;

  static const AppearanceStyle defaultStyle = AppearanceStyle.naturalCalm;

  /// Whether this style only exists in dark variants.
  bool get isDarkOnly => this == AppearanceStyle.midnightCalm;

  static AppearanceStyle fromName(String? name) => _byName(values, name, defaultStyle);
}

/// The two colour directions (spec Part 4.2), independent of the style.
enum ColorDirection {
  /// The style's own natural palette.
  natural,

  /// Blends the museum identity (deep forest green, dark green, muted gold,
  /// warm beige, ivory, brown) into the style.
  classic;

  static ColorDirection fromName(String? name) => _byName(values, name, ColorDirection.natural);
}

/// Curated accent colours. [auto] keeps the style's own accent. Every preset
/// is contrast-checked against the resolved theme (see `AppearanceTokenBuilder`).
enum AccentPreset {
  auto,
  sage,
  forest,
  gold,
  terracotta,
  olive,
  slate;

  static AccentPreset fromName(String? name) => _byName(values, name, AccentPreset.auto);
}

/// Background tone. [auto] keeps the style's own wall colour.
enum BackgroundTone {
  auto,

  /// Shifted towards warm sand / warm umber.
  warm,

  /// Shifted towards a quiet neutral grey.
  neutral,

  /// A deeper, more saturated wall (richer cream by day, deeper night).
  deep;

  static BackgroundTone fromName(String? name) => _byName(values, name, BackgroundTone.auto);
}

/// Colour of the glass itself.
enum SurfaceTone {
  /// Water-clear glass in the style's own neutral tint (default).
  clear,

  /// Slightly milky, pearl-white glass.
  pearl,

  /// Glass faintly tinted with the accent colour.
  tinted;

  static SurfaceTone fromName(String? name) => _byName(values, name, SurfaceTone.clear);
}

/// How transparent the glass is (spec Part 5).
enum GlassClarity {
  /// Very transparent, like clean water: low fill, little blur (default).
  clear,

  /// The Phase 2 glass: moderate fill and blur.
  balanced,

  /// More diffusion and fill, for visitors who prefer calmer surfaces.
  frosted;

  static GlassClarity fromName(String? name) => _byName(values, name, GlassClarity.clear);
}

/// How strong the optical details (rim light, specular highlight,
/// reflections) are.
enum GlassIntensity {
  soft,
  standard,
  rich;

  static GlassIntensity fromName(String? name) => _byName(values, name, GlassIntensity.standard);
}

/// App-wide text size, multiplied with the operating system's text scale.
enum TextSizePreference {
  small(0.9),
  standard(1),
  large(1.15),
  extraLarge(1.3);

  const TextSizePreference(this.scale);

  /// Factor applied on top of the operating system's text scale.
  final double scale;

  static TextSizePreference fromName(String? name) => _byName(values, name, TextSizePreference.standard);
}

/// The four visitor experience modes (spec Part 6). Read the concrete layout
/// consequences from `ExperienceProfile.of(mode)`.
enum ExperienceMode {
  /// Immersive and dark; large dominant imagery; floating controls.
  cinematic,

  /// Warm editorial museum layouts (default).
  classic,

  /// Very large imagery and minimal text.
  gallery,

  /// Rich, information-dense browsing with filters.
  explore;

  static const ExperienceMode defaultMode = ExperienceMode.classic;

  /// Whether this mode always renders with a dark theme variant.
  bool get forcesDark => this == ExperienceMode.cinematic;

  static ExperienceMode fromName(String? name) => _byName(values, name, defaultMode);
}

/// How large artifact imagery is presented (spec Part 7).
enum ImagePresentation {
  /// Large images balanced with information (default).
  editorial,

  /// Very large images that dominate the layout.
  dominant;

  static ImagePresentation fromName(String? name) => _byName(values, name, ImagePresentation.editorial);
}

/// Line spacing of reading mode.
enum ReadingLineSpacing {
  compact(1.45),
  comfortable(1.75),
  airy(2.05);

  const ReadingLineSpacing(this.height);

  /// Line height (multiple of the font size) for body text in reading mode.
  final double height;

  static ReadingLineSpacing fromName(String? name) => _byName(values, name, ReadingLineSpacing.comfortable);
}

/// Everything that defines the museum's look, saved and applied as one unit
/// (the Appearance Studio's Apply commits one of these atomically).
@immutable
class AppearanceSettings {
  const AppearanceSettings({
    this.style = AppearanceStyle.naturalCalm,
    this.direction = ColorDirection.natural,
    this.accent = AccentPreset.auto,
    this.background = BackgroundTone.auto,
    this.surface = SurfaceTone.clear,
    this.clarity = GlassClarity.clear,
    this.intensity = GlassIntensity.standard,
    this.highContrastText = false,
  });

  /// The recommended first-visit appearance: Natural Calm, natural colours,
  /// clear glass.
  static const AppearanceSettings recommended = AppearanceSettings();

  /// The Phase 2 museum identity, reproduced exactly: Warm Heritage with the
  /// classic colour direction and the Phase 2 (balanced) glass.
  static const AppearanceSettings phase2Identity = AppearanceSettings(
    style: AppearanceStyle.warmHeritage,
    direction: ColorDirection.classic,
    clarity: GlassClarity.balanced,
  );

  final AppearanceStyle style;
  final ColorDirection direction;
  final AccentPreset accent;
  final BackgroundTone background;
  final SurfaceTone surface;
  final GlassClarity clarity;
  final GlassIntensity intensity;

  /// Raises text contrast to at least 7:1 (WCAG AAA) and strengthens edges.
  final bool highContrastText;

  /// Whether this is exactly the Phase 2 identity (used to keep those
  /// themes byte-for-byte unchanged).
  bool get isPhase2Identity => this == phase2Identity;

  AppearanceSettings copyWith({
    AppearanceStyle? style,
    ColorDirection? direction,
    AccentPreset? accent,
    BackgroundTone? background,
    SurfaceTone? surface,
    GlassClarity? clarity,
    GlassIntensity? intensity,
    bool? highContrastText,
  }) {
    return AppearanceSettings(
      style: style ?? this.style,
      direction: direction ?? this.direction,
      accent: accent ?? this.accent,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      clarity: clarity ?? this.clarity,
      intensity: intensity ?? this.intensity,
      highContrastText: highContrastText ?? this.highContrastText,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppearanceSettings &&
      other.style == style &&
      other.direction == direction &&
      other.accent == accent &&
      other.background == background &&
      other.surface == surface &&
      other.clarity == clarity &&
      other.intensity == intensity &&
      other.highContrastText == highContrastText;

  @override
  int get hashCode =>
      Object.hash(style, direction, accent, background, surface, clarity, intensity, highContrastText);

  @override
  String toString() => 'AppearanceSettings(${style.name}, ${direction.name}, accent: ${accent.name}, '
      'background: ${background.name}, surface: ${surface.name}, clarity: ${clarity.name}, '
      'intensity: ${intensity.name}, highContrastText: $highContrastText)';
}
