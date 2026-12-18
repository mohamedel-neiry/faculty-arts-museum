import 'package:material_ui/material_ui.dart';

import '../app_palette.dart';
import '../glass_theme.dart';
import '../museum_colors.dart';

/// Colours of theme chrome that are not part of [ColorScheme] or the
/// extensions (inputs, tooltips, snack bars).
@immutable
class ThemeChrome {
  const ThemeChrome({
    required this.inputFill,
    required this.tooltipBackground,
    required this.tooltipForeground,
    required this.snackBackground,
    required this.snackForeground,
    required this.snackAction,
  });

  final Color inputFill;
  final Color tooltipBackground;
  final Color tooltipForeground;
  final Color snackBackground;
  final Color snackForeground;
  final Color snackAction;

  ThemeChrome copyWith({
    Color? inputFill,
    Color? tooltipBackground,
    Color? tooltipForeground,
    Color? snackBackground,
    Color? snackForeground,
    Color? snackAction,
  }) {
    return ThemeChrome(
      inputFill: inputFill ?? this.inputFill,
      tooltipBackground: tooltipBackground ?? this.tooltipBackground,
      tooltipForeground: tooltipForeground ?? this.tooltipForeground,
      snackBackground: snackBackground ?? this.snackBackground,
      snackForeground: snackForeground ?? this.snackForeground,
      snackAction: snackAction ?? this.snackAction,
    );
  }
}

/// Base colours of a light palette. [StylePalette.light] derives every
/// role from them with the exact formulas of the Phase 2 light theme, so the
/// identity seed reproduces that theme.
@immutable
class LightPaletteSeed {
  const LightPaletteSeed({
    required this.primary,
    required this.paper,
    required this.tint,
    required this.ink,
    required this.earth,
    required this.accent,
    required this.accentText,
    required this.glassWhite,
    this.error = AppPalette.errorOnLight,
    this.success = AppPalette.successOnLight,
    this.warning = AppPalette.warningOnLight,
  });

  /// Primary actions and selected states (dark enough for light text on it).
  final Color primary;

  /// The wall and opaque surfaces (lightest).
  final Color paper;

  /// Containers, pools of light (a deeper tone of the paper).
  final Color tint;

  /// Body text (darkest).
  final Color ink;

  /// Secondary text, outlines and warm shadows.
  final Color earth;

  /// Decorative accent (ornaments, second pool of light).
  final Color accent;

  /// The accent in a tone dark enough for small text.
  final Color accentText;

  /// The white of glass fills and lit edges.
  final Color glassWhite;
  final Color error;
  final Color success;
  final Color warning;

  /// Mixes this seed with [other] by [t] (0 = this, 1 = other).
  LightPaletteSeed blend(LightPaletteSeed other, double t) {
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return LightPaletteSeed(
      primary: l(primary, other.primary),
      paper: l(paper, other.paper),
      tint: l(tint, other.tint),
      ink: l(ink, other.ink),
      earth: l(earth, other.earth),
      accent: l(accent, other.accent),
      accentText: l(accentText, other.accentText),
      glassWhite: l(glassWhite, other.glassWhite),
      error: l(error, other.error),
      success: l(success, other.success),
      warning: l(warning, other.warning),
    );
  }
}

/// Base colours of a dark or midnight palette (see [StylePalette.dark] and
/// [StylePalette.midnight]).
@immutable
class DarkPaletteSeed {
  const DarkPaletteSeed({
    required this.surface,
    required this.container,
    required this.onSurface,
    required this.accent,
    required this.accentSoft,
    required this.earth,
    required this.light,
    required this.ink,
    required this.shadow,
    required this.snackAction,
    Color? accentText,
    this.error = AppPalette.errorOnDark,
    this.success = AppPalette.successOnDark,
    this.warning = AppPalette.warningOnDark,
  }) : accentText = accentText ?? accent;

  /// The wall and opaque surfaces (never pure black).
  final Color surface;

  /// Containers and the lower wall.
  final Color container;

  /// Body text.
  final Color onSurface;

  /// Primary accent (light enough for dark text on it).
  final Color accent;

  /// A soft, pale accent (secondary roles, midnight text).
  final Color accentSoft;

  /// A deep warm tone (containers of the primary).
  final Color earth;

  /// The lightest tone (inverse surfaces, glass light).
  final Color light;

  /// The darkest tone used as text on light accents.
  final Color ink;

  /// Shadows and vignettes.
  final Color shadow;

  /// Action colour of snack bars (on [light]).
  final Color snackAction;

  /// The accent used for small text (eyebrows).
  final Color accentText;
  final Color error;
  final Color success;
  final Color warning;

  DarkPaletteSeed blend(DarkPaletteSeed other, double t) {
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return DarkPaletteSeed(
      surface: l(surface, other.surface),
      container: l(container, other.container),
      onSurface: l(onSurface, other.onSurface),
      accent: l(accent, other.accent),
      accentSoft: l(accentSoft, other.accentSoft),
      earth: l(earth, other.earth),
      light: l(light, other.light),
      ink: l(ink, other.ink),
      shadow: l(shadow, other.shadow),
      snackAction: l(snackAction, other.snackAction),
      accentText: l(accentText, other.accentText),
      error: l(error, other.error),
      success: l(success, other.success),
      warning: l(warning, other.warning),
    );
  }
}

/// A complete palette of one style x direction x variant: the Material
/// scheme, the museum colours, the glass at Phase 2 (balanced) clarity and
/// standard intensity, and the chrome colours. Customisations and contrast
/// enforcement are applied on top of it by `AppearanceTokenBuilder`.
@immutable
class StylePalette {
  const StylePalette({required this.scheme, required this.museum, required this.glass, required this.chrome});

  final ColorScheme scheme;
  final MuseumColors museum;
  final GlassTheme glass;
  final ThemeChrome chrome;

  StylePalette copyWith({ColorScheme? scheme, MuseumColors? museum, GlassTheme? glass, ThemeChrome? chrome}) {
    return StylePalette(
      scheme: scheme ?? this.scheme,
      museum: museum ?? this.museum,
      glass: glass ?? this.glass,
      chrome: chrome ?? this.chrome,
    );
  }

  /// A light palette. With the identity seed this is exactly the Phase 2
  /// "Light Museum Glass" theme.
  factory StylePalette.light(LightPaletteSeed s) {
    final ColorScheme scheme = ColorScheme(
      brightness: Brightness.light,
      primary: s.primary,
      onPrimary: s.paper,
      primaryContainer: s.tint,
      onPrimaryContainer: s.ink,
      secondary: s.earth,
      onSecondary: s.paper,
      secondaryContainer: Color.lerp(s.tint, s.accent, 0.35),
      onSecondaryContainer: s.ink,
      tertiary: s.accent,
      onTertiary: s.ink,
      error: s.error,
      onError: s.paper,
      surface: s.paper,
      onSurface: s.ink,
      onSurfaceVariant: s.earth,
      surfaceContainerLowest: s.paper,
      surfaceContainerLow: Color.lerp(s.paper, s.tint, 0.2),
      surfaceContainer: Color.lerp(s.paper, s.tint, 0.35),
      surfaceContainerHigh: Color.lerp(s.paper, s.tint, 0.55),
      surfaceContainerHighest: s.tint,
      outline: Color.lerp(s.earth, s.paper, 0.35),
      outlineVariant: Color.lerp(s.tint, s.earth, 0.2),
      shadow: s.earth,
      inverseSurface: s.ink,
      onInverseSurface: s.paper,
    );
    final MuseumColors museum = MuseumColors(
      accentGold: s.accentText,
      mutedText: scheme.onSurfaceVariant,
      hairline: s.earth.withValues(alpha: 0.14),
      focusRing: s.primary,
      success: s.success,
      warning: s.warning,
      skeletonBase: s.earth.withValues(alpha: 0.07),
      skeletonHighlight: s.glassWhite.withValues(alpha: 0.65),
    );
    final Color fill = s.glassWhite;
    final Color solid = Color.lerp(s.paper, s.glassWhite, 0.6)!;
    final Color shade = s.earth;
    final GlassTheme glass = GlassTheme(
      reduceTransparency: false,
      subtle: GlassLayerStyle(
        fill: fill.withValues(alpha: 0.40),
        fallbackFill: solid.withValues(alpha: 0.96),
        blurSigma: 14,
        shadows: [_shadow(shade, 0.06, 18, 6, -6)],
      ),
      regular: GlassLayerStyle(
        fill: fill.withValues(alpha: 0.56),
        fallbackFill: solid.withValues(alpha: 0.97),
        blurSigma: 20,
        shadows: [_shadow(shade, 0.10, 40, 18, -14), _shadow(s.ink, 0.04, 4, 1, 0)],
      ),
      elevated: GlassLayerStyle(
        fill: fill.withValues(alpha: 0.72),
        fallbackFill: solid.withValues(alpha: 0.98),
        blurSigma: 28,
        shadows: [_shadow(shade, 0.16, 64, 28, -18), _shadow(s.ink, 0.06, 8, 2, 0)],
      ),
      frosted: GlassLayerStyle(
        fill: fill.withValues(alpha: 0.78),
        fallbackFill: solid.withValues(alpha: 0.98),
        blurSigma: 24,
        shadows: [_shadow(shade, 0.10, 40, 18, -14), _shadow(s.ink, 0.04, 4, 1, 0)],
      ),
      edge: shade.withValues(alpha: 0.13),
      edgeHighlight: s.glassWhite.withValues(alpha: 0.95),
      sheen: s.glassWhite.withValues(alpha: 0.38),
      barrier: s.ink.withValues(alpha: 0.30),
      backdrop: MuseumBackdropColors(
        top: s.paper,
        bottom: Color.lerp(s.paper, s.tint, 0.42)!,
        lightPool: s.tint.withValues(alpha: 0.62),
        secondaryPool: Color.lerp(s.tint, s.accent, 0.3)!.withValues(alpha: 0.22),
        vignette: s.primary.withValues(alpha: 0.07),
        ornament: s.earth.withValues(alpha: 0.09),
      ),
      optics: LiquidGlassOptics(
        rimLight: s.glassWhite.withValues(alpha: 0.85),
        rimShade: s.earth.withValues(alpha: 0.10),
        specular: s.glassWhite.withValues(alpha: 0.50),
        reflection: s.glassWhite.withValues(alpha: 0.22),
        streak: s.glassWhite.withValues(alpha: 0.10),
      ),
    );
    return StylePalette(
      scheme: scheme,
      museum: museum,
      glass: glass,
      chrome: ThemeChrome(
        inputFill: s.glassWhite.withValues(alpha: 0.62),
        tooltipBackground: s.ink.withValues(alpha: 0.94),
        tooltipForeground: s.paper,
        snackBackground: s.ink.withValues(alpha: 0.96),
        snackForeground: s.paper,
        snackAction: s.accent,
      ),
    );
  }

  /// A dark palette. With the identity seed this is exactly the Phase 2
  /// "Dark Museum Glass" theme.
  factory StylePalette.dark(DarkPaletteSeed s) {
    final ColorScheme scheme = _darkScheme(s);
    final MuseumColors museum = MuseumColors(
      accentGold: s.accentText,
      mutedText: scheme.onSurfaceVariant,
      hairline: s.accent.withValues(alpha: 0.16),
      focusRing: s.accent,
      success: s.success,
      warning: s.warning,
      skeletonBase: s.light.withValues(alpha: 0.06),
      skeletonHighlight: s.light.withValues(alpha: 0.13),
    );
    final Color fill = Color.lerp(s.container, s.light, 0.05)!;
    final Color solid = Color.lerp(s.surface, s.container, 0.7)!;
    final Color shade = s.shadow;
    final GlassTheme glass = GlassTheme(
      reduceTransparency: false,
      subtle: GlassLayerStyle(
        fill: fill.withValues(alpha: 0.36),
        fallbackFill: solid.withValues(alpha: 0.97),
        blurSigma: 14,
        shadows: [_shadow(shade, 0.22, 20, 8, -6)],
      ),
      regular: GlassLayerStyle(
        fill: fill.withValues(alpha: 0.50),
        fallbackFill: solid.withValues(alpha: 0.98),
        blurSigma: 20,
        shadows: [_shadow(shade, 0.34, 44, 20, -14), _shadow(shade, 0.18, 4, 1, 0)],
      ),
      elevated: GlassLayerStyle(
        fill: fill.withValues(alpha: 0.66),
        fallbackFill: solid.withValues(alpha: 0.99),
        blurSigma: 28,
        shadows: [_shadow(shade, 0.48, 72, 30, -18), _shadow(shade, 0.22, 8, 2, 0)],
      ),
      frosted: GlassLayerStyle(
        fill: fill.withValues(alpha: 0.74),
        fallbackFill: solid.withValues(alpha: 0.99),
        blurSigma: 24,
        shadows: [_shadow(shade, 0.34, 44, 20, -14), _shadow(shade, 0.18, 4, 1, 0)],
      ),
      edge: s.accent.withValues(alpha: 0.17),
      edgeHighlight: s.light.withValues(alpha: 0.22),
      sheen: s.light.withValues(alpha: 0.035),
      barrier: shade.withValues(alpha: 0.55),
      backdrop: MuseumBackdropColors(
        top: s.surface,
        bottom: s.container,
        lightPool: s.accent.withValues(alpha: 0.10),
        secondaryPool: Color.lerp(s.container, s.accentSoft, 0.10)!.withValues(alpha: 0.55),
        vignette: shade.withValues(alpha: 0.45),
        ornament: s.accent.withValues(alpha: 0.11),
      ),
      optics: LiquidGlassOptics(
        // On dark glass the light is carried by the rim: anything lighter
        // inside the surface would lower the contrast of light text (the
        // enforcement counts specular + streak + sheen over every fill).
        rimLight: s.light.withValues(alpha: 0.26),
        rimShade: shade.withValues(alpha: 0.30),
        specular: s.light.withValues(alpha: 0.009),
        reflection: s.light.withValues(alpha: 0.02),
        streak: s.light.withValues(alpha: 0),
      ),
    );
    return StylePalette(
      scheme: scheme,
      museum: museum,
      glass: glass,
      chrome: _darkChrome(s, inputAlpha: 0.05),
    );
  }

  /// A midnight palette (darker, quieter glass). With the identity seed this
  /// is exactly the Phase 2 "Midnight Glass" theme.
  factory StylePalette.midnight(DarkPaletteSeed s) {
    final ColorScheme scheme = _darkScheme(s);
    final MuseumColors museum = MuseumColors(
      accentGold: s.accentText,
      mutedText: scheme.onSurfaceVariant,
      hairline: s.accentSoft.withValues(alpha: 0.10),
      focusRing: s.accentSoft,
      success: s.success,
      warning: s.warning,
      skeletonBase: s.light.withValues(alpha: 0.05),
      skeletonHighlight: s.light.withValues(alpha: 0.10),
    );
    final Color fill = s.light;
    final Color solid = Color.lerp(s.surface, s.container, 0.6)!;
    final Color shade = s.shadow;
    final GlassTheme glass = GlassTheme(
      reduceTransparency: false,
      subtle: GlassLayerStyle(
        fill: fill.withValues(alpha: 0.035),
        fallbackFill: solid.withValues(alpha: 0.97),
        blurSigma: 16,
        shadows: [_shadow(shade, 0.40, 24, 10, -6)],
      ),
      regular: GlassLayerStyle(
        fill: fill.withValues(alpha: 0.055),
        fallbackFill: solid.withValues(alpha: 0.98),
        blurSigma: 24,
        shadows: [_shadow(shade, 0.55, 56, 24, -14), _shadow(shade, 0.30, 4, 1, 0)],
      ),
      elevated: GlassLayerStyle(
        fill: fill.withValues(alpha: 0.085),
        fallbackFill: solid.withValues(alpha: 0.99),
        blurSigma: 32,
        shadows: [_shadow(shade, 0.70, 80, 34, -18), _shadow(shade, 0.35, 8, 2, 0)],
      ),
      frosted: GlassLayerStyle(
        fill: Color.lerp(solid, s.light, 0.04)!.withValues(alpha: 0.72),
        fallbackFill: solid.withValues(alpha: 0.99),
        blurSigma: 26,
        shadows: [_shadow(shade, 0.55, 56, 24, -14), _shadow(shade, 0.30, 4, 1, 0)],
      ),
      edge: s.accentSoft.withValues(alpha: 0.11),
      edgeHighlight: s.accentSoft.withValues(alpha: 0.18),
      sheen: s.accentSoft.withValues(alpha: 0.03),
      barrier: shade.withValues(alpha: 0.70),
      backdrop: MuseumBackdropColors(
        top: s.surface,
        bottom: Color.lerp(s.surface, s.container, 0.55)!,
        lightPool: s.accent.withValues(alpha: 0.055),
        secondaryPool: s.container.withValues(alpha: 0.85),
        vignette: shade.withValues(alpha: 0.60),
        ornament: s.accentSoft.withValues(alpha: 0.06),
      ),
      optics: LiquidGlassOptics(
        rimLight: s.accentSoft.withValues(alpha: 0.18),
        rimShade: shade.withValues(alpha: 0.35),
        specular: s.light.withValues(alpha: 0.03),
        reflection: s.light.withValues(alpha: 0.02),
        streak: s.light.withValues(alpha: 0.01),
      ),
    );
    return StylePalette(
      scheme: scheme,
      museum: museum,
      glass: glass,
      chrome: _darkChrome(s, inputAlpha: 0.03),
    );
  }

  static ThemeChrome _darkChrome(DarkPaletteSeed s, {required double inputAlpha}) => ThemeChrome(
        inputFill: s.light.withValues(alpha: inputAlpha),
        tooltipBackground: s.light.withValues(alpha: 0.94),
        tooltipForeground: s.ink,
        snackBackground: s.light.withValues(alpha: 0.96),
        snackForeground: s.ink,
        snackAction: s.snackAction,
      );

  static ColorScheme _darkScheme(DarkPaletteSeed s) {
    return ColorScheme(
      brightness: Brightness.dark,
      primary: s.accent,
      onPrimary: s.ink,
      primaryContainer: s.earth,
      onPrimaryContainer: s.accentSoft,
      secondary: s.accentSoft,
      onSecondary: s.ink,
      secondaryContainer: Color.lerp(s.container, s.accent, 0.25),
      onSecondaryContainer: s.light,
      tertiary: s.accentSoft,
      onTertiary: s.earth,
      error: s.error,
      onError: s.ink,
      surface: s.surface,
      onSurface: s.onSurface,
      onSurfaceVariant: Color.lerp(s.onSurface, s.surface, 0.25),
      surfaceContainerLowest: s.surface,
      surfaceContainerLow: Color.lerp(s.surface, s.container, 0.5),
      surfaceContainer: s.container,
      surfaceContainerHigh: Color.lerp(s.container, s.accent, 0.08),
      surfaceContainerHighest: Color.lerp(s.container, s.accent, 0.14),
      outline: Color.lerp(s.accent, s.surface, 0.45),
      outlineVariant: Color.lerp(s.accent, s.surface, 0.7),
      shadow: s.shadow,
      inverseSurface: s.light,
      onInverseSurface: s.ink,
    );
  }

  static BoxShadow _shadow(Color color, double alpha, double blur, double dy, double spread) {
    return BoxShadow(
      color: color.withValues(alpha: alpha),
      blurRadius: blur,
      offset: Offset(0, dy),
      spreadRadius: spread,
    );
  }
}
