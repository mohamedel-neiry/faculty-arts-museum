import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/theme/app_palette.dart';
import 'package:kfs_digital_museum/theme/app_theme.dart';
import 'package:kfs_digital_museum/theme/glass_theme.dart';
import 'package:kfs_digital_museum/theme/museum_colors.dart';
import 'package:material_ui/material_ui.dart';

import 'phase2_identity_reference.dart';

/// Warm Heritage + classic colour direction (with the Phase 2 balanced
/// glass) must be exactly the Phase 2 identity themes: every colour role,
/// every glass layer and every backdrop colour, after contrast enforcement.
void main() {
  test('the identity appearance is Warm Heritage + classic with balanced glass', () {
    const AppearanceSettings identity = AppearanceSettings.phase2Identity;
    expect(identity.style, AppearanceStyle.warmHeritage);
    expect(identity.direction, ColorDirection.classic);
    expect(identity.clarity, GlassClarity.balanced);
    expect(identity.accent, AccentPreset.auto);
    expect(identity.background, BackgroundTone.auto);
    expect(identity.highContrastText, isFalse);
    expect(const AppThemeRequest.identity(variant: AppThemeVariant.light).appearance, identity);
  });

  void expectLayer(GlassLayerStyle actual, GlassLayerStyle expected, String name) {
    expect(actual.fill, expected.fill, reason: '$name fill');
    expect(actual.fallbackFill, expected.fallbackFill, reason: '$name fallbackFill');
    expect(actual.blurSigma, expected.blurSigma, reason: '$name blur');
    expect(actual.shadows, expected.shadows, reason: '$name shadows');
  }

  for (final AppThemeVariant variant in AppThemeVariant.values) {
    for (final bool reduceTransparency in [false, true]) {
      test('$variant${reduceTransparency ? ' (reduced transparency)' : ''} equals the Phase 2 theme', () {
        final ThemeData theme = AppTheme.build(
          AppThemeRequest.identity(variant: variant, reduceTransparency: reduceTransparency),
        );
        expect(theme.colorScheme, phase2ColorScheme(variant));

        final MuseumColors museum = theme.extension<MuseumColors>()!;
        final MuseumColors expectedMuseum = phase2MuseumColors(variant);
        expect(museum.accentGold, expectedMuseum.accentGold);
        expect(museum.mutedText, expectedMuseum.mutedText);
        expect(museum.hairline, expectedMuseum.hairline);
        expect(museum.focusRing, expectedMuseum.focusRing);
        expect(museum.success, expectedMuseum.success);
        expect(museum.warning, expectedMuseum.warning);
        expect(museum.skeletonBase, expectedMuseum.skeletonBase);
        expect(museum.skeletonHighlight, expectedMuseum.skeletonHighlight);

        final GlassTheme glass = theme.extension<GlassTheme>()!;
        final GlassTheme expectedGlass = phase2GlassTheme(variant, reduceTransparency: reduceTransparency);
        expectLayer(glass.subtle, expectedGlass.subtle, 'subtle');
        expectLayer(glass.regular, expectedGlass.regular, 'regular');
        expectLayer(glass.elevated, expectedGlass.elevated, 'elevated');
        expect(glass.edge, expectedGlass.edge);
        expect(glass.edgeHighlight, expectedGlass.edgeHighlight);
        expect(glass.sheen, expectedGlass.sheen);
        expect(glass.barrier, expectedGlass.barrier);
        expect(glass.backdrop, expectedGlass.backdrop);
        expect(glass.reduceTransparency, reduceTransparency);
        for (final GlassLevel level in GlassLevel.values) {
          expect(glass.fillFor(level), expectedGlass.fillFor(level));
          expect(glass.blurFor(level), expectedGlass.blurFor(level));
        }

        // Tooltips and snack bars, as written in the Phase 2 theme.
        final bool dark = variant != AppThemeVariant.light;
        expect(
          (theme.tooltipTheme.decoration! as BoxDecoration).color,
          (dark ? AppPalette.museumIvory : AppPalette.darkGreen).withValues(alpha: 0.94),
        );
        expect(theme.tooltipTheme.textStyle!.color, dark ? AppPalette.darkGreen : AppPalette.museumIvory);
        expect(
          theme.snackBarTheme.backgroundColor,
          (dark ? AppPalette.museumIvory : AppPalette.darkGreen).withValues(alpha: 0.96),
        );
        expect(theme.snackBarTheme.contentTextStyle!.color, dark ? AppPalette.darkGreen : AppPalette.museumIvory);
        expect(theme.snackBarTheme.actionTextColor, dark ? AppPalette.deepMuseumGreen : AppPalette.mutedGold);
        expect(
          theme.inputDecorationTheme.fillColor,
          dark
              ? AppPalette.museumIvory.withValues(alpha: variant == AppThemeVariant.midnight ? 0.03 : 0.05)
              : AppPalette.glassWhite.withValues(alpha: 0.62),
        );
      });
    }
  }
}
