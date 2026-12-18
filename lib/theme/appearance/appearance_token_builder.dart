import 'package:material_ui/material_ui.dart';

import '../../core/utils/contrast.dart';
import '../../models/app_settings.dart';
import '../glass_theme.dart';
import '../museum_colors.dart';
import 'backdrop_sampler.dart';
import 'museum_tokens.dart';
import 'style_palette.dart';
import 'style_palettes.dart';
import 'theme_variant.dart';

/// One curated accent in its light-theme and dark-theme tones.
@immutable
class AccentSwatch {
  const AccentSwatch({required this.onLight, required this.onDark, required this.preview});

  /// Used on light themes (dark enough for small text before enforcement).
  final Color onLight;

  /// Used on dark and midnight themes.
  final Color onDark;

  /// A mid tone for swatches in the Appearance Studio.
  final Color preview;
}

/// The result of resolving an appearance: the palette every theme role is
/// built from, and its semantic tokens.
@immutable
class ResolvedAppearance {
  const ResolvedAppearance({required this.palette, required this.tokens});

  final StylePalette palette;
  final MuseumTokens tokens;
}

/// Applies the visitor's curated customisations to a style's base palette
/// and enforces contrast (spec Part 4.6: "safe contrast constraints").
///
/// Order: background tone and accent preset (on the palette seed) -> base
/// palette -> surface tone, glass clarity, glass intensity, high-contrast
/// text -> contrast enforcement -> tokens.
///
/// Enforcement moves a colour's lightness towards black or white until it
/// reaches its target against every background it can sit on: the lightest
/// and darkest pixels of the backdrop ([BackdropSampler]), the opaque
/// surface, and every text-bearing glass material (translucent and
/// reduced-transparency fills, with the sheen and the specular highlight)
/// over those pixels. Targets: text and accents 4.5:1 (7:1 with
/// high-contrast text), onPrimary 4.5:1 on primary, focus ring 3:1. The
/// Phase 2 identity already meets them, so enforcement leaves it unchanged
/// (checked by test/theme/phase2_identity_test.dart).
abstract final class AppearanceTokenBuilder {
  /// Curated accents (spec Part 4.6).
  static const Map<AccentPreset, AccentSwatch> accents = {
    AccentPreset.sage: AccentSwatch(onLight: Color(0xFF4A6A4E), onDark: Color(0xFFA9C5A5), preview: Color(0xFF8AA98A)),
    AccentPreset.forest: AccentSwatch(onLight: Color(0xFF0B302B), onDark: Color(0xFF8FC2AA), preview: Color(0xFF1F5A4C)),
    AccentPreset.gold: AccentSwatch(onLight: Color(0xFF7A5B24), onDark: Color(0xFFC6A05E), preview: Color(0xFFC6A05E)),
    AccentPreset.terracotta:
        AccentSwatch(onLight: Color(0xFF8C4630), onDark: Color(0xFFDB9C7E), preview: Color(0xFFC0714F)),
    AccentPreset.olive: AccentSwatch(onLight: Color(0xFF575E2C), onDark: Color(0xFFBCC287), preview: Color(0xFF8D9450)),
    AccentPreset.slate: AccentSwatch(onLight: Color(0xFF3D4C57), onDark: Color(0xFFAABAC6), preview: Color(0xFF6E8191)),
  };

  /// Small margin above each threshold, absorbing 8-bit rounding of the
  /// real rasterised backdrop.
  static const double margin = 0.1;

  static final Map<(AppThemeVariant, AppearanceSettings), ResolvedAppearance> _cache = {};

  /// The resolved appearance (reduce transparency is applied by the theme).
  static ResolvedAppearance resolve(AppThemeVariant variant, AppearanceSettings appearance) {
    final AppThemeVariant effective =
        appearance.style.isDarkOnly && variant == AppThemeVariant.light ? AppThemeVariant.dark : variant;
    return _cache.putIfAbsent((effective, appearance), () => _resolve(effective, appearance));
  }

  static ResolvedAppearance _resolve(AppThemeVariant variant, AppearanceSettings a) {
    StylePalette palette = _basePalette(variant, a);
    final bool dark = variant.isDark;
    palette = _applySurfaceTone(palette, a.surface, dark: dark);
    palette = _applyClarity(palette, a.clarity, dark: dark);
    palette = _applyIntensity(palette, a.intensity);
    if (a.highContrastText) palette = _strengthenEdges(palette);
    palette = _enforce(palette, highContrast: a.highContrastText);
    return ResolvedAppearance(palette: palette, tokens: tokensOf(palette));
  }

  // ---- Seeds: background tone and accent ----

  static StylePalette _basePalette(AppThemeVariant variant, AppearanceSettings a) {
    if (a.background == BackgroundTone.auto && a.accent == AccentPreset.auto) {
      return StylePalettes.of(a.style, a.direction, variant);
    }
    final AccentSwatch? accent = accents[a.accent];
    switch (variant) {
      case AppThemeVariant.light:
        LightPaletteSeed s = StylePalettes.lightSeed(a.style, a.direction);
        final (Color paper, Color tint) = switch (a.background) {
          BackgroundTone.auto => (s.paper, s.tint),
          BackgroundTone.warm => (
              Color.lerp(s.paper, const Color(0xFFF6E8D0), 0.5)!,
              Color.lerp(s.tint, const Color(0xFFE6CDA6), 0.45)!,
            ),
          BackgroundTone.neutral => (
              Color.lerp(s.paper, const Color(0xFFF3F2F0), 0.6)!,
              Color.lerp(s.tint, const Color(0xFFE1DFDB), 0.6)!,
            ),
          BackgroundTone.deep => (Color.lerp(s.paper, s.tint, 0.45)!, Color.lerp(s.tint, s.earth, 0.12)!),
        };
        s = LightPaletteSeed(
          primary: accent?.onLight ?? s.primary,
          paper: paper,
          tint: tint,
          ink: s.ink,
          earth: s.earth,
          accent: accent?.preview ?? s.accent,
          accentText: accent?.onLight ?? s.accentText,
          glassWhite: s.glassWhite,
          error: s.error,
          success: s.success,
          warning: s.warning,
        );
        return StylePalette.light(s);
      case AppThemeVariant.dark:
      case AppThemeVariant.midnight:
        final bool midnight = variant == AppThemeVariant.midnight;
        DarkPaletteSeed s = midnight
            ? StylePalettes.midnightSeed(a.style, a.direction)
            : StylePalettes.darkSeed(a.style, a.direction);
        final (Color surface, Color container) = switch (a.background) {
          BackgroundTone.auto => (s.surface, s.container),
          BackgroundTone.warm => (
              Color.lerp(s.surface, const Color(0xFF2A1E16), 0.45)!,
              Color.lerp(s.container, const Color(0xFF38291F), 0.45)!,
            ),
          BackgroundTone.neutral => (
              Color.lerp(s.surface, const Color(0xFF1C1D1E), 0.55)!,
              Color.lerp(s.container, const Color(0xFF28292A), 0.55)!,
            ),
          // Deeper, but never pure black: mixed only part of the way to the shadow tone.
          BackgroundTone.deep => (Color.lerp(s.surface, s.shadow, 0.35)!, Color.lerp(s.container, s.surface, 0.3)!),
        };
        s = DarkPaletteSeed(
          surface: surface,
          container: container,
          onSurface: s.onSurface,
          accent: accent?.onDark ?? s.accent,
          accentSoft: s.accentSoft,
          earth: s.earth,
          light: s.light,
          ink: s.ink,
          shadow: s.shadow,
          snackAction: accent?.onLight ?? s.snackAction,
          accentText: accent?.onDark ?? s.accentText,
          error: s.error,
          success: s.success,
          warning: s.warning,
        );
        return midnight ? StylePalette.midnight(s) : StylePalette.dark(s);
    }
  }

  // ---- Glass customisations ----

  static GlassTheme _mapLayers(GlassTheme glass, GlassLayerStyle Function(GlassLayerStyle style, bool frosted) map) {
    return glass.copyWith(
      subtle: map(glass.subtle, false),
      regular: map(glass.regular, false),
      elevated: map(glass.elevated, false),
      frosted: map(glass.frosted, true),
    );
  }

  static StylePalette _applySurfaceTone(StylePalette p, SurfaceTone tone, {required bool dark}) {
    if (tone == SurfaceTone.clear) return p;
    final Color target = switch (tone) {
      SurfaceTone.clear => p.glass.regular.fill,
      SurfaceTone.pearl => dark ? p.scheme.inverseSurface : const Color(0xFFFFFFFF),
      SurfaceTone.tinted => p.scheme.primary,
    };
    final double amount = switch (tone) {
      SurfaceTone.clear => 0,
      SurfaceTone.pearl => dark ? 0.10 : 0.7,
      SurfaceTone.tinted => dark ? 0.20 : 0.10,
    };
    final double extraAlpha = tone == SurfaceTone.pearl ? (dark ? 0.03 : 0.08) : 0;
    Color shift(Color c, double extra) =>
        Color.lerp(c.withValues(alpha: 1), target, amount)!.withValues(alpha: (c.a + extra).clamp(0.0, 1.0));
    return p.copyWith(
      glass: _mapLayers(
        p.glass,
        (s, frosted) => s.copyWith(fill: shift(s.fill, extraAlpha), fallbackFill: shift(s.fallbackFill, 0)),
      ),
    );
  }

  static StylePalette _applyClarity(StylePalette p, GlassClarity clarity, {required bool dark}) {
    if (clarity == GlassClarity.balanced) return p;
    final double alphaScale = switch (clarity) {
      GlassClarity.clear => dark ? 0.6 : 0.5,
      GlassClarity.balanced => 1,
      GlassClarity.frosted => 1.3,
    };
    final double blurScale = switch (clarity) {
      GlassClarity.clear => 0.3,
      GlassClarity.balanced => 1,
      GlassClarity.frosted => 1.3,
    };
    return p.copyWith(
      glass: _mapLayers(p.glass, (s, frosted) {
        // Frosted glass stays frosted: it exists for readability.
        if (frosted && clarity == GlassClarity.clear) return s;
        return s.copyWith(
          fill: s.fill.withValues(alpha: (s.fill.a * alphaScale).clamp(0.0, 0.92)),
          blurSigma: s.blurSigma * blurScale,
        );
      }),
    );
  }

  static StylePalette _applyIntensity(StylePalette p, GlassIntensity intensity) {
    if (intensity == GlassIntensity.standard) return p;
    final double k = intensity == GlassIntensity.soft ? 0.55 : 1.45;
    Color s(Color c) => c.withValues(alpha: (c.a * k).clamp(0.0, 1.0));
    final GlassTheme g = p.glass;
    return p.copyWith(
      glass: g.copyWith(
        edgeHighlight: s(g.edgeHighlight),
        sheen: s(g.sheen),
        optics: LiquidGlassOptics(
          rimLight: s(g.optics.rimLight),
          rimShade: s(g.optics.rimShade),
          specular: s(g.optics.specular),
          reflection: s(g.optics.reflection),
          streak: s(g.optics.streak),
        ),
      ),
    );
  }

  static StylePalette _strengthenEdges(StylePalette p) {
    Color s(Color c, double k) => c.withValues(alpha: (c.a * k).clamp(0.0, 1.0));
    return p.copyWith(
      glass: p.glass.copyWith(edge: s(p.glass.edge, 2.2)),
      museum: p.museum.copyWith(hairline: s(p.museum.hairline, 1.8)),
    );
  }

  // ---- Contrast enforcement ----

  /// Every opaque colour text can sit on in [p] (see the class comment).
  static List<Color> textBackgrounds(StylePalette p) {
    final GlassTheme g = p.glass;
    final List<Color> pixels = [...BackdropSampler.extremes(g.backdrop), p.scheme.surface];
    final List<Color> result = [...pixels];
    for (final GlassMaterial m in const [
      GlassMaterial.crystal,
      GlassMaterial.liquid,
      GlassMaterial.frosted,
      GlassMaterial.floating,
    ]) {
      final GlassLayerStyle style = g.materialStyle(m);
      for (final Color fill in [style.fill, style.fallbackFill]) {
        final Color sheened = Color.alphaBlend(g.sheen, fill);
        // The top edge, where the specular band and the light streak can
        // overlap the sheen, and the bottom edge with the internal reflection.
        final Color lit = Color.alphaBlend(g.optics.specular, Color.alphaBlend(g.optics.streak, sheened));
        final Color reflected = Color.alphaBlend(g.optics.reflection, fill);
        for (final Color pixel in pixels) {
          result
            ..add(compositeOver(fill, pixel))
            ..add(compositeOver(sheened, pixel))
            ..add(compositeOver(lit, pixel))
            ..add(compositeOver(reflected, pixel));
        }
      }
    }
    return result;
  }

  /// The lowest contrast of [foreground] over [backgrounds].
  static double minContrast(Color foreground, List<Color> backgrounds) {
    double lowest = double.infinity;
    for (final Color background in backgrounds) {
      final double ratio = contrastRatio(compositeOver(foreground, background), background);
      if (ratio < lowest) lowest = ratio;
    }
    return lowest;
  }

  /// [color] moved towards black or white (whichever the backgrounds are
  /// furthest from) until it reaches [target] + [margin] on all of
  /// [backgrounds]. Unchanged when it already reaches [target].
  static Color ensureContrast(Color color, List<Color> backgrounds, double target) {
    // A colour that already meets the target is kept exactly (so palettes
    // designed to pass, like the Phase 2 identity, are never altered); a
    // colour that has to move is moved to the target plus the margin.
    if (minContrast(color, backgrounds) >= target) return color;
    final double goal = target + margin;
    double mean = 0;
    for (final Color b in backgrounds) {
      mean += relativeLuminance(b);
    }
    mean /= backgrounds.length;
    final Color pole = mean > 0.18 ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
    final Color opaque = color.withValues(alpha: 1);
    for (double t = 0.04; t < 1; t += 0.04) {
      final Color candidate = Color.lerp(opaque, pole, t)!;
      if (minContrast(candidate, backgrounds) >= goal) return candidate;
    }
    return pole;
  }

  /// Calms the glass until the best possible text colour (black or white)
  /// can reach [target] on it: fills move towards the opaque surface and
  /// the light details (sheen, specular, streak, reflection) fade. Only
  /// extreme combinations need it (e.g. tinted, frosted, rich glass with
  /// high-contrast text on a dark theme).
  static StylePalette _calmGlassFor(StylePalette p, double target) {
    for (int i = 0; i < 8; i++) {
      final List<Color> bgs = textBackgrounds(p);
      final Color best = ensureContrast(p.scheme.onSurface, bgs, target);
      if (minContrast(best, bgs) >= target) return p;
      final GlassTheme g = p.glass;
      final Color base = p.scheme.surface;
      Color fade(Color c) => c.withValues(alpha: c.a * 0.6);
      p = p.copyWith(
        glass: _mapLayers(
          g,
          (s, frosted) => s.copyWith(fill: Color.lerp(s.fill.withValues(alpha: 1), base, 0.25)!.withValues(alpha: s.fill.a)),
        ).copyWith(
          sheen: fade(g.sheen),
          optics: LiquidGlassOptics(
            rimLight: g.optics.rimLight,
            rimShade: g.optics.rimShade,
            specular: fade(g.optics.specular),
            reflection: fade(g.optics.reflection),
            streak: fade(g.optics.streak),
          ),
        ),
      );
    }
    return p;
  }

  static StylePalette _enforce(StylePalette p, {required bool highContrast}) {
    final double text = highContrast ? WcagContrast.aaa : WcagContrast.aa;
    p = _calmGlassFor(p, text);
    final List<Color> bgs = textBackgrounds(p);
    final ColorScheme s = p.scheme;
    final MuseumColors m = p.museum;

    final Color onSurface = ensureContrast(s.onSurface, bgs, text);
    final Color muted = ensureContrast(s.onSurfaceVariant, bgs, text);
    final Color accentText = ensureContrast(m.accentGold, bgs, text);
    final Color primary = ensureContrast(s.primary, bgs, highContrast ? WcagContrast.aaa : WcagContrast.aa);
    final Color onPrimary = ensureContrast(s.onPrimary, [primary], text);
    final Color secondary = s.brightness == Brightness.light ? ensureContrast(s.secondary, bgs, WcagContrast.aa) : s.secondary;
    final Color error = ensureContrast(s.error, bgs, WcagContrast.aa);
    final Color success = ensureContrast(m.success, bgs, WcagContrast.aa);
    final Color warning = ensureContrast(m.warning, bgs, WcagContrast.aa);
    final Color focus = ensureContrast(m.focusRing, bgs, WcagContrast.aaLarge);

    final ThemeChrome c = p.chrome;
    final Color tooltipBg = compositeOver(c.tooltipBackground, s.surface);
    final Color snackBg = compositeOver(c.snackBackground, s.surface);

    return p.copyWith(
      scheme: s.copyWith(
        onSurface: onSurface,
        onSurfaceVariant: muted,
        primary: primary,
        onPrimary: onPrimary,
        secondary: secondary,
        error: error,
      ),
      museum: m.copyWith(
        mutedText: muted,
        accentGold: accentText,
        success: success,
        warning: warning,
        focusRing: focus,
      ),
      chrome: c.copyWith(
        tooltipForeground: ensureContrast(c.tooltipForeground, [tooltipBg], WcagContrast.aa),
        snackForeground: ensureContrast(c.snackForeground, [snackBg], WcagContrast.aa),
        snackAction: ensureContrast(c.snackAction, [snackBg], WcagContrast.aa),
      ),
    );
  }

  // ---- Tokens ----

  /// The semantic tokens of a (resolved) palette.
  static MuseumTokens tokensOf(StylePalette p) {
    final ColorScheme s = p.scheme;
    final MuseumColors m = p.museum;
    final GlassTheme g = p.glass;
    final bool dark = s.brightness == Brightness.dark;
    return MuseumTokens(
      background: g.backdrop.top,
      backgroundSecondary: g.backdrop.bottom,
      surface: s.surface,
      surfaceElevated: g.elevated.fallbackFill.withValues(alpha: 1),
      textPrimary: s.onSurface,
      textSecondary: s.onSurfaceVariant,
      textMuted: m.mutedText,
      accentPrimary: s.primary,
      accentSecondary: m.accentGold,
      onAccent: s.onPrimary,
      border: m.hairline,
      borderStrong: s.outline,
      glassTint: g.regular.fill,
      glassHighlight: g.optics.specular,
      glassEdge: g.edge,
      shadow: s.shadow,
      hover: s.onSurface.withValues(alpha: 0.04),
      pressed: s.onSurface.withValues(alpha: 0.10),
      selected: s.primary.withValues(alpha: dark ? 0.18 : 0.10),
      focus: m.focusRing,
      disabled: s.onSurface.withValues(alpha: 0.10),
      disabledText: s.onSurface.withValues(alpha: 0.38),
      success: m.success,
      warning: m.warning,
      error: s.error,
    );
  }
}
