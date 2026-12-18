import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/core/utils/contrast.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/theme/app_theme.dart';
import 'package:kfs_digital_museum/theme/appearance/backdrop_sampler.dart';
import 'package:kfs_digital_museum/theme/appearance/museum_tokens.dart';
import 'package:kfs_digital_museum/theme/glass_theme.dart';
import 'package:kfs_digital_museum/theme/museum_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Contrast of every appearance: style x colour direction x variant x
/// accent preset x high-contrast text (plus every background tone, surface
/// tone, glass clarity and glass intensity with the default accent), with
/// and without reduced transparency.
///
/// Backgrounds are computed here independently of the builder's own
/// enforcement: the lightest and darkest pixels of a fine (41 x 41) sampling
/// of the backdrop at eight window sizes in both directions, the opaque
/// surface, and every text-bearing glass material (translucent and
/// reduced-transparency fills, the sheen, and the worst case of the top
/// edge where the specular highlight and light streak overlap the sheen,
/// and the bottom edge with the internal reflection) over those pixels.
/// The real painter's pixels are checked by appearance_backdrop_raster_test.dart.
void main() {
  final Map<MuseumBackdropColors, List<Color>> extremesCache = {};

  List<Color> pixelExtremes(MuseumBackdropColors colors) => extremesCache.putIfAbsent(colors, () {
        Color? darkest;
        Color? lightest;
        double low = double.infinity;
        double high = -1;
        for (final Size size in BackdropSampler.sizes) {
          for (final bool rtl in [false, true]) {
            for (int iy = 0; iy <= 40; iy++) {
              for (int ix = 0; ix <= 40; ix++) {
                final Color pixel =
                    BackdropSampler.pixelAt(colors, size, size.width * ix / 40, size.height * iy / 40, rtl: rtl);
                final double l = relativeLuminance(pixel);
                if (l < low) (low, darkest) = (l, pixel);
                if (l > high) (high, lightest) = (l, pixel);
              }
            }
          }
        }
        return [darkest!, lightest!];
      });

  Map<String, Color> backgroundsOf(ThemeData theme) {
    final GlassTheme glass = theme.extension<GlassTheme>()!;
    final List<Color> pixels = [...pixelExtremes(glass.backdrop), theme.colorScheme.surface];
    final Map<String, Color> result = {for (int i = 0; i < pixels.length; i++) 'page[$i]': pixels[i]};
    for (final GlassMaterial material in [
      GlassMaterial.crystal,
      GlassMaterial.liquid,
      GlassMaterial.frosted,
      GlassMaterial.floating,
    ]) {
      final Color fill = glass.fillForMaterial(material);
      final LiquidGlassOptics optics = glass.activeOptics;
      final Color sheened = Color.alphaBlend(glass.sheen, fill);
      final Color top = Color.alphaBlend(optics.specular, Color.alphaBlend(optics.streak, sheened));
      final Color bottom = Color.alphaBlend(optics.reflection, fill);
      for (int i = 0; i < pixels.length; i++) {
        result['${material.name} over page[$i]'] = compositeOver(fill, pixels[i]);
        result['${material.name} top edge over page[$i]'] = compositeOver(top, pixels[i]);
        result['${material.name} bottom edge over page[$i]'] = compositeOver(bottom, pixels[i]);
      }
    }
    return result;
  }

  void expectReadable(AppThemeRequest request) {
    final ThemeData theme = AppTheme.build(request);
    final MuseumColors museum = theme.extension<MuseumColors>()!;
    final MuseumTokens tokens = theme.extension<MuseumTokens>()!;
    final ColorScheme scheme = theme.colorScheme;
    final double text = request.appearance.highContrastText ? WcagContrast.aaa : WcagContrast.aa;
    final Map<String, (Color, double)> foregrounds = {
      'onSurface': (scheme.onSurface, text),
      'mutedText': (museum.mutedText, text),
      'accentGold': (museum.accentGold, text),
      'primary (text buttons)': (scheme.primary, text),
      'tokens.textPrimary': (tokens.textPrimary, text),
      'tokens.textSecondary': (tokens.textSecondary, text),
      'tokens.accentSecondary': (tokens.accentSecondary, text),
      'error': (scheme.error, WcagContrast.aa),
      'success': (museum.success, WcagContrast.aa),
      'warning': (museum.warning, WcagContrast.aa),
      'focusRing': (museum.focusRing, WcagContrast.aaLarge),
    };
    final Map<String, Color> backgrounds = backgroundsOf(theme);
    for (final MapEntry<String, (Color, double)> fg in foregrounds.entries) {
      for (final MapEntry<String, Color> bg in backgrounds.entries) {
        final double ratio = contrastRatio(compositeOver(fg.value.$1, bg.value), bg.value);
        expect(
          ratio,
          greaterThanOrEqualTo(fg.value.$2),
          reason: '$request: ${fg.key} on ${bg.key} is ${formatContrastRatio(ratio)}',
        );
      }
    }
    expect(contrastRatio(scheme.onPrimary, scheme.primary), greaterThanOrEqualTo(text), reason: '$request onPrimary');
    expect(contrastRatio(tokens.onAccent, tokens.accentPrimary), greaterThanOrEqualTo(text));
    final Color tooltip = compositeOver((theme.tooltipTheme.decoration! as BoxDecoration).color!, scheme.surface);
    expect(contrastRatio(theme.tooltipTheme.textStyle!.color!, tooltip), greaterThanOrEqualTo(WcagContrast.aa));
    final Color snack = compositeOver(theme.snackBarTheme.backgroundColor!, scheme.surface);
    expect(contrastRatio(theme.snackBarTheme.contentTextStyle!.color!, snack), greaterThanOrEqualTo(WcagContrast.aa));
    expect(contrastRatio(theme.snackBarTheme.actionTextColor!, snack), greaterThanOrEqualTo(WcagContrast.aa));
  }

  for (final AppearanceStyle style in AppearanceStyle.values) {
    for (final ColorDirection direction in ColorDirection.values) {
      for (final AppThemeVariant variant in AppThemeVariant.values) {
        test('${style.name} / ${direction.name} / ${variant.name}: every accent, high contrast on and off', () {
          for (final AccentPreset accent in AccentPreset.values) {
            for (final bool highContrast in [false, true]) {
              for (final bool reduceTransparency in [false, true]) {
                expectReadable(AppThemeRequest(
                  variant: variant,
                  appearance: AppearanceSettings(
                    style: style,
                    direction: direction,
                    accent: accent,
                    highContrastText: highContrast,
                  ),
                  reduceTransparency: reduceTransparency,
                ));
              }
            }
          }
        });

        test('${style.name} / ${direction.name} / ${variant.name}: every background, surface, clarity, intensity', () {
          for (final BackgroundTone background in BackgroundTone.values) {
            for (final SurfaceTone surface in SurfaceTone.values) {
              for (final GlassClarity clarity in GlassClarity.values) {
                for (final GlassIntensity intensity in GlassIntensity.values) {
                  for (final bool highContrast in [false, true]) {
                    expectReadable(AppThemeRequest(
                      variant: variant,
                      appearance: AppearanceSettings(
                        style: style,
                        direction: direction,
                        background: background,
                        surface: surface,
                        clarity: clarity,
                        intensity: intensity,
                        highContrastText: highContrast,
                      ),
                    ));
                  }
                }
              }
            }
          }
        });
      }
    }
  }

  test('high-contrast text really is stronger', () {
    for (final AppearanceStyle style in AppearanceStyle.values) {
      final ThemeData normal = AppTheme.build(AppThemeRequest(
        variant: AppThemeVariant.light,
        appearance: AppearanceSettings(style: style),
      ));
      final ThemeData strong = AppTheme.build(AppThemeRequest(
        variant: AppThemeVariant.light,
        appearance: AppearanceSettings(style: style, highContrastText: true),
      ));
      final Color page = normal.colorScheme.surface;
      expect(
        contrastRatio(strong.extension<MuseumColors>()!.mutedText, page),
        greaterThanOrEqualTo(contrastRatio(normal.extension<MuseumColors>()!.mutedText, page)),
      );
      expect(contrastRatio(strong.extension<MuseumColors>()!.mutedText, page), greaterThanOrEqualTo(WcagContrast.aaa));
    }
  });
}
