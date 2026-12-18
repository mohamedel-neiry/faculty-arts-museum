// A frozen copy of the Phase 2 theme colour code (lib/theme/app_theme.dart
// before the appearance system), kept only as the reference that
// test/theme/phase2_identity_test.dart compares the Warm Heritage + classic
// appearance against. Do not change it: it is the definition of "the Phase 2
// identity themes, exactly".
// ignore_for_file: prefer_const_constructors
import 'package:kfs_digital_museum/theme/app_palette.dart';
import 'package:kfs_digital_museum/theme/app_theme.dart';
import 'package:kfs_digital_museum/theme/glass_theme.dart';
import 'package:kfs_digital_museum/theme/museum_colors.dart';
import 'package:material_ui/material_ui.dart';

ColorScheme phase2ColorScheme(AppThemeVariant variant) => Phase2Reference._colorScheme(variant);

MuseumColors phase2MuseumColors(AppThemeVariant variant) =>
    Phase2Reference._museumColors(variant, Phase2Reference._colorScheme(variant));

GlassTheme phase2GlassTheme(AppThemeVariant variant, {bool reduceTransparency = false}) =>
    Phase2Reference._glassTheme(variant, reduceTransparency: reduceTransparency);

abstract final class Phase2Reference {
  static ColorScheme _colorScheme(AppThemeVariant variant) {
    switch (variant) {
      case AppThemeVariant.light:
        return ColorScheme(
          brightness: Brightness.light,
          primary: AppPalette.deepMuseumGreen,
          onPrimary: AppPalette.museumIvory,
          primaryContainer: AppPalette.warmBeige,
          onPrimaryContainer: AppPalette.darkGreen,
          secondary: AppPalette.historicalBrown,
          onSecondary: AppPalette.museumIvory,
          secondaryContainer: Color.lerp(AppPalette.warmBeige, AppPalette.mutedGold, 0.35),
          onSecondaryContainer: AppPalette.darkGreen,
          tertiary: AppPalette.mutedGold,
          onTertiary: AppPalette.darkGreen,
          error: AppPalette.errorOnLight,
          onError: AppPalette.museumIvory,
          surface: AppPalette.museumIvory,
          onSurface: AppPalette.darkGreen,
          onSurfaceVariant: AppPalette.historicalBrown,
          surfaceContainerLowest: AppPalette.museumIvory,
          surfaceContainerLow: Color.lerp(AppPalette.museumIvory, AppPalette.warmBeige, 0.2),
          surfaceContainer: Color.lerp(AppPalette.museumIvory, AppPalette.warmBeige, 0.35),
          surfaceContainerHigh: Color.lerp(AppPalette.museumIvory, AppPalette.warmBeige, 0.55),
          surfaceContainerHighest: AppPalette.warmBeige,
          outline: Color.lerp(AppPalette.historicalBrown, AppPalette.museumIvory, 0.35),
          outlineVariant: Color.lerp(AppPalette.warmBeige, AppPalette.historicalBrown, 0.2),
          shadow: AppPalette.historicalBrown,
          inverseSurface: AppPalette.darkGreen,
          onInverseSurface: AppPalette.museumIvory,
        );
      case AppThemeVariant.dark:
        return _darkScheme(
          surface: AppPalette.darkGreen,
          container: AppPalette.deepMuseumGreen,
          onSurface: AppPalette.museumIvory,
        );
      case AppThemeVariant.midnight:
        return _darkScheme(
          surface: AppPalette.midnightGreen,
          container: AppPalette.darkGreen,
          onSurface: AppPalette.warmBeige,
        );
    }
  }

  static ColorScheme _darkScheme({
    required Color surface,
    required Color container,
    required Color onSurface,
  }) {
    return ColorScheme(
      brightness: Brightness.dark,
      primary: AppPalette.mutedGold,
      onPrimary: AppPalette.darkGreen,
      primaryContainer: AppPalette.historicalBrown,
      onPrimaryContainer: AppPalette.warmBeige,
      secondary: AppPalette.warmBeige,
      onSecondary: AppPalette.darkGreen,
      secondaryContainer: Color.lerp(container, AppPalette.mutedGold, 0.25),
      onSecondaryContainer: AppPalette.museumIvory,
      tertiary: AppPalette.warmBeige,
      onTertiary: AppPalette.historicalBrown,
      error: AppPalette.errorOnDark,
      onError: AppPalette.darkGreen,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: Color.lerp(onSurface, surface, 0.25),
      surfaceContainerLowest: surface,
      surfaceContainerLow: Color.lerp(surface, container, 0.5),
      surfaceContainer: container,
      surfaceContainerHigh: Color.lerp(container, AppPalette.mutedGold, 0.08),
      surfaceContainerHighest: Color.lerp(container, AppPalette.mutedGold, 0.14),
      outline: Color.lerp(AppPalette.mutedGold, surface, 0.45),
      outlineVariant: Color.lerp(AppPalette.mutedGold, surface, 0.7),
      shadow: AppPalette.midnightShadow,
      inverseSurface: AppPalette.museumIvory,
      onInverseSurface: AppPalette.darkGreen,
    );
  }

  static MuseumColors _museumColors(AppThemeVariant variant, ColorScheme scheme) {
    switch (variant) {
      case AppThemeVariant.light:
        return MuseumColors(
          // Gold taken two thirds of the way to brown (a bronze), so small
          // eyebrow text keeps 4.5:1 not only on flat ivory but also under the
          // backdrop's beige pools of light, where the wall is darker
          // (about 4.9:1 at their peak, and 4.6:1 in the darkest vignetted
          // corner; see test/theme/app_theme_test.dart and
          // test/theme/backdrop_contrast_test.dart).
          accentGold: Color.lerp(AppPalette.mutedGold, AppPalette.historicalBrown, 0.65)!,
          mutedText: scheme.onSurfaceVariant,
          hairline: AppPalette.historicalBrown.withValues(alpha: 0.14),
          focusRing: AppPalette.deepMuseumGreen,
          success: AppPalette.successOnLight,
          warning: AppPalette.warningOnLight,
          skeletonBase: AppPalette.historicalBrown.withValues(alpha: 0.07),
          skeletonHighlight: AppPalette.glassWhite.withValues(alpha: 0.65),
        );
      case AppThemeVariant.dark:
        return MuseumColors(
          accentGold: AppPalette.mutedGold,
          mutedText: scheme.onSurfaceVariant,
          hairline: AppPalette.mutedGold.withValues(alpha: 0.16),
          focusRing: AppPalette.mutedGold,
          success: AppPalette.successOnDark,
          warning: AppPalette.warningOnDark,
          skeletonBase: AppPalette.museumIvory.withValues(alpha: 0.06),
          skeletonHighlight: AppPalette.museumIvory.withValues(alpha: 0.13),
        );
      case AppThemeVariant.midnight:
        return MuseumColors(
          accentGold: AppPalette.mutedGold,
          mutedText: scheme.onSurfaceVariant,
          hairline: AppPalette.warmBeige.withValues(alpha: 0.10),
          focusRing: AppPalette.warmBeige,
          success: AppPalette.successOnDark,
          warning: AppPalette.warningOnDark,
          skeletonBase: AppPalette.museumIvory.withValues(alpha: 0.05),
          skeletonHighlight: AppPalette.museumIvory.withValues(alpha: 0.10),
        );
    }
  }

  static GlassTheme _glassTheme(AppThemeVariant variant, {required bool reduceTransparency}) {
    switch (variant) {
      case AppThemeVariant.light:
        const Color fill = AppPalette.glassWhite;
        final Color solid = Color.lerp(AppPalette.museumIvory, AppPalette.glassWhite, 0.6)!;
        const Color shade = AppPalette.historicalBrown;
        return GlassTheme(
          reduceTransparency: reduceTransparency,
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
            shadows: [_shadow(shade, 0.10, 40, 18, -14), _shadow(AppPalette.darkGreen, 0.04, 4, 1, 0)],
          ),
          elevated: GlassLayerStyle(
            fill: fill.withValues(alpha: 0.72),
            fallbackFill: solid.withValues(alpha: 0.98),
            blurSigma: 28,
            shadows: [_shadow(shade, 0.16, 64, 28, -18), _shadow(AppPalette.darkGreen, 0.06, 8, 2, 0)],
          ),
          edge: shade.withValues(alpha: 0.13),
          edgeHighlight: AppPalette.glassWhite.withValues(alpha: 0.95),
          sheen: AppPalette.glassWhite.withValues(alpha: 0.38),
          barrier: AppPalette.darkGreen.withValues(alpha: 0.30),
          backdrop: MuseumBackdropColors(
            top: AppPalette.museumIvory,
            bottom: Color.lerp(AppPalette.museumIvory, AppPalette.warmBeige, 0.42)!,
            lightPool: AppPalette.warmBeige.withValues(alpha: 0.62),
            secondaryPool: Color.lerp(AppPalette.warmBeige, AppPalette.mutedGold, 0.3)!.withValues(alpha: 0.22),
            vignette: AppPalette.deepMuseumGreen.withValues(alpha: 0.07),
            ornament: AppPalette.historicalBrown.withValues(alpha: 0.09),
          ),
        );
      case AppThemeVariant.dark:
        final Color fill = Color.lerp(AppPalette.deepMuseumGreen, AppPalette.museumIvory, 0.05)!;
        final Color solid = Color.lerp(AppPalette.darkGreen, AppPalette.deepMuseumGreen, 0.7)!;
        const Color shade = AppPalette.midnightShadow;
        return GlassTheme(
          reduceTransparency: reduceTransparency,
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
          edge: AppPalette.mutedGold.withValues(alpha: 0.17),
          edgeHighlight: AppPalette.museumIvory.withValues(alpha: 0.22),
          // Kept faint: card eyebrows (gold) sit at the top of the glass, where
          // the sheen is strongest, and must keep 4.5:1 there even over the
          // second pool of light (see test/theme/backdrop_contrast_test.dart).
          sheen: AppPalette.museumIvory.withValues(alpha: 0.035),
          barrier: AppPalette.midnightShadow.withValues(alpha: 0.55),
          backdrop: MuseumBackdropColors(
            top: AppPalette.darkGreen,
            bottom: AppPalette.deepMuseumGreen,
            lightPool: AppPalette.mutedGold.withValues(alpha: 0.10),
            secondaryPool: Color.lerp(AppPalette.deepMuseumGreen, AppPalette.warmBeige, 0.10)!.withValues(alpha: 0.55),
            vignette: AppPalette.midnightShadow.withValues(alpha: 0.45),
            ornament: AppPalette.mutedGold.withValues(alpha: 0.11),
          ),
        );
      case AppThemeVariant.midnight:
        const Color fill = AppPalette.museumIvory;
        final Color solid = Color.lerp(AppPalette.midnightGreen, AppPalette.darkGreen, 0.6)!;
        const Color shade = AppPalette.midnightShadow;
        return GlassTheme(
          reduceTransparency: reduceTransparency,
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
          edge: AppPalette.warmBeige.withValues(alpha: 0.11),
          edgeHighlight: AppPalette.warmBeige.withValues(alpha: 0.18),
          sheen: AppPalette.warmBeige.withValues(alpha: 0.03),
          barrier: AppPalette.midnightShadow.withValues(alpha: 0.70),
          backdrop: MuseumBackdropColors(
            top: AppPalette.midnightGreen,
            bottom: Color.lerp(AppPalette.midnightGreen, AppPalette.darkGreen, 0.55)!,
            lightPool: AppPalette.mutedGold.withValues(alpha: 0.055),
            secondaryPool: AppPalette.darkGreen.withValues(alpha: 0.85),
            vignette: AppPalette.midnightShadow.withValues(alpha: 0.60),
            ornament: AppPalette.warmBeige.withValues(alpha: 0.06),
          ),
        );
    }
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

