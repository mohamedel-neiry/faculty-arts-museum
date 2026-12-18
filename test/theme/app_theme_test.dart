import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/core/utils/contrast.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/theme/app_palette.dart';
import 'package:kfs_digital_museum/theme/app_theme.dart';
import 'package:kfs_digital_museum/theme/app_typography.dart';
import 'package:kfs_digital_museum/theme/glass_theme.dart';
import 'package:kfs_digital_museum/theme/museum_colors.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('every theme variant builds for both languages with museum colours', () {
    for (final variant in AppThemeVariant.values) {
      for (final language in AppLanguage.values) {
        final ThemeData theme = AppTheme.build(AppThemeRequest.identity(variant: variant, language: language));
        expect(theme.extension<MuseumColors>(), isNotNull, reason: '$variant/$language');
      }
    }
  });

  test('palette is applied to each variant', () {
    expect(AppTheme.build(const AppThemeRequest.identity(variant: AppThemeVariant.light, language: AppLanguage.arabic)).colorScheme.primary,
        AppPalette.deepMuseumGreen);
    expect(AppTheme.build(const AppThemeRequest.identity(variant: AppThemeVariant.dark, language: AppLanguage.arabic)).colorScheme.primary,
        AppPalette.mutedGold);
    expect(AppTheme.build(const AppThemeRequest.identity(variant: AppThemeVariant.midnight, language: AppLanguage.arabic)).colorScheme.surface,
        AppPalette.midnightGreen);
  });

  test('Arabic uses Cairo + IBM Plex Sans Arabic, English uses Manrope + Inter', () {
    final TextTheme arabic = AppTheme.build(const AppThemeRequest.identity(variant: AppThemeVariant.light, language: AppLanguage.arabic)).textTheme;
    final TextTheme english = AppTheme.build(const AppThemeRequest.identity(variant: AppThemeVariant.light, language: AppLanguage.english)).textTheme;

    expect(arabic.headlineMedium!.fontFamily, AppFontFamilies.cairo);
    expect(arabic.bodyMedium!.fontFamily, AppFontFamilies.ibmPlexSansArabic);
    expect(english.headlineMedium!.fontFamily, AppFontFamilies.manrope);
    expect(english.bodyMedium!.fontFamily, AppFontFamilies.inter);
    // Arabic text inside English pages is covered by a bundled Arabic font.
    expect(english.bodyMedium!.fontFamilyFallback, contains(AppFontFamilies.ibmPlexSansArabic));
  });

  test('withWeight sets both the weight and the variable-font axis', () {
    final TextStyle style = AppTypography.withWeight(const TextStyle(), FontWeight.w700);
    expect(style.fontWeight, FontWeight.w700);
    expect(style.fontVariations, [const FontVariation.weight(700)]);
  });

  test('theme preference maps to theme mode and dark variant', () {
    expect(AppThemePreference.system.themeMode, ThemeMode.system);
    expect(AppThemePreference.light.themeMode, ThemeMode.light);
    expect(AppThemePreference.midnight.themeMode, ThemeMode.dark);
    expect(AppThemePreference.midnight.darkVariant, AppThemeVariant.midnight);
    expect(AppThemePreference.dark.darkVariant, AppThemeVariant.dark);
  });

  _contrastTests();
}

/// Text must keep WCAG AA (4.5:1) wherever it can sit: on the flat surface,
/// under the peaks of the backdrop's pools of light (pages are transparent
/// over the backdrop), and on regular glass over all of those, including
/// its top edge where the sheen lies over the fill.
void _contrastTests() {
  group('text contrast over the gallery backdrop', () {
    for (final AppThemeVariant variant in AppThemeVariant.values) {
      for (final bool reduceTransparency in [false, true]) {
        final String name = '$variant${reduceTransparency ? ' (reduced transparency)' : ''}';
        test('$name: body, muted and accent text reach 4.5:1 everywhere', () {
          final ThemeData theme = AppTheme.build(AppThemeRequest.identity(variant: variant, language: AppLanguage.arabic, reduceTransparency: reduceTransparency));
          final MuseumColors museum = theme.extension<MuseumColors>()!;
          final GlassTheme glass = theme.extension<GlassTheme>()!;
          final Color surface = theme.colorScheme.surface;
          final Color topPool = compositeOver(glass.backdrop.lightPool, surface);
          final Color bottomPool = compositeOver(glass.backdrop.secondaryPool, glass.backdrop.bottom);
          final Color fill = glass.fillFor(GlassLevel.regular);
          // The top edge of every glass surface: the sheen over the fill
          // (where card eyebrows sit).
          final Color sheened = Color.alphaBlend(glass.sheen, fill);
          final Map<String, Color> backgrounds = {
            'surface': surface,
            'surface + lightPool': topPool,
            'bottom + secondaryPool': bottomPool,
            'glass over surface': compositeOver(fill, surface),
            'glass over surface + lightPool': compositeOver(fill, topPool),
            'glass over bottom + secondaryPool': compositeOver(fill, bottomPool),
            'glass sheen over surface': compositeOver(sheened, surface),
            'glass sheen over surface + lightPool': compositeOver(sheened, topPool),
            'glass sheen over bottom + secondaryPool': compositeOver(sheened, bottomPool),
          };
          final Map<String, Color> texts = {
            'onSurface': theme.colorScheme.onSurface,
            'mutedText': museum.mutedText,
            'accentGold': museum.accentGold,
          };
          for (final MapEntry<String, Color> text in texts.entries) {
            for (final MapEntry<String, Color> background in backgrounds.entries) {
              final double ratio = contrastRatio(compositeOver(text.value, background.value), background.value);
              expect(
                ratio,
                greaterThanOrEqualTo(WcagContrast.aa),
                reason: '$name: ${text.key} on ${background.key} is ${formatContrastRatio(ratio)}',
              );
            }
          }
        });
      }
    }

    test('the light pool really is darker than the ivory surface (the case being guarded)', () {
      final ThemeData light = AppTheme.build(const AppThemeRequest.identity(variant: AppThemeVariant.light, language: AppLanguage.arabic));
      final Color surface = light.colorScheme.surface;
      final Color pool = compositeOver(light.extension<GlassTheme>()!.backdrop.lightPool, surface);
      expect(relativeLuminance(pool), lessThan(relativeLuminance(surface)));
      final Color accent = light.extension<MuseumColors>()!.accentGold;
      expect(contrastRatio(accent, pool), lessThan(contrastRatio(accent, surface)));
    });
  });
}
