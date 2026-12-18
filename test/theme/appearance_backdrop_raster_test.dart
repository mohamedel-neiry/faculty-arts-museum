import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/core/utils/contrast.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/theme/app_theme.dart';
import 'package:kfs_digital_museum/theme/glass_theme.dart';
import 'package:kfs_digital_museum/theme/museum_colors.dart';
import 'package:kfs_digital_museum/widgets/brand/museum_backdrop.dart';
import 'package:material_ui/material_ui.dart';

/// Ground truth for the appearance system's contrast model: for every
/// style x colour direction x variant x background tone, the real
/// [MuseumBackdropPainter] is rasterised (phone, desktop and ultra-wide, in
/// both reading directions). Text (normal and high-contrast) must keep its
/// target on the darkest and lightest real pixels, directly on the page and
/// on every text-bearing glass material, including the worst-case top edge
/// (sheen + specular highlight + light streak) and the bottom edge
/// (internal reflection), with and without reduced transparency.
void main() {
  const List<Size> sizes = [Size(390, 844), Size(1440, 900), Size(2560, 700)];
  const int step = 6;

  Future<List<Color>> rasterExtremes(WidgetTester tester, MuseumBackdropColors colors) async {
    Color? darkest;
    Color? lightest;
    double low = double.infinity;
    double high = -1;
    await tester.runAsync(() async {
      for (final Size size in sizes) {
        for (final TextDirection direction in TextDirection.values) {
          final ui.PictureRecorder recorder = ui.PictureRecorder();
          MuseumBackdropPainter(colors: colors, textDirection: direction).paint(Canvas(recorder), size);
          final ui.Picture picture = recorder.endRecording();
          final ui.Image image = await picture.toImage(size.width.toInt(), size.height.toInt());
          final ByteData bytes = (await image.toByteData())!;
          image.dispose();
          picture.dispose();
          for (int y = 0; y < size.height; y += step) {
            for (int x = 0; x < size.width; x += step) {
              final int i = (y * size.width.toInt() + x) * 4;
              final Color pixel = Color.fromARGB(255, bytes.getUint8(i), bytes.getUint8(i + 1), bytes.getUint8(i + 2));
              final double l = relativeLuminance(pixel);
              if (l < low) (low, darkest) = (l, pixel);
              if (l > high) (high, lightest) = (l, pixel);
            }
          }
        }
      }
    });
    return [darkest!, lightest!];
  }

  for (final AppearanceStyle style in AppearanceStyle.values) {
    for (final ColorDirection direction in ColorDirection.values) {
      for (final AppThemeVariant variant in AppThemeVariant.values) {
        testWidgets('${style.name} / ${direction.name} / ${variant.name}: text readable on the real backdrop',
            (tester) async {
          for (final BackgroundTone background in BackgroundTone.values) {
            List<Color>? pixels;
            for (final bool highContrast in [false, true]) {
              for (final bool reduceTransparency in [false, true]) {
                final AppThemeRequest request = AppThemeRequest(
                  variant: variant,
                  appearance: AppearanceSettings(
                    style: style,
                    direction: direction,
                    background: background,
                    highContrastText: highContrast,
                  ),
                  reduceTransparency: reduceTransparency,
                );
                final ThemeData theme = AppTheme.build(request);
                final GlassTheme glass = theme.extension<GlassTheme>()!;
                final MuseumColors museum = theme.extension<MuseumColors>()!;
                pixels ??= await rasterExtremes(tester, glass.backdrop);
                final double target = highContrast ? WcagContrast.aaa : WcagContrast.aa;
                final Map<String, Color> texts = {
                  'onSurface': theme.colorScheme.onSurface,
                  'mutedText': museum.mutedText,
                  'accentGold': museum.accentGold,
                  'primary': theme.colorScheme.primary,
                };
                final LiquidGlassOptics optics = glass.activeOptics;
                for (final Color pixel in pixels) {
                  final Map<String, Color> backgrounds = {'page': pixel};
                  for (final GlassMaterial material in [
                    GlassMaterial.crystal,
                    GlassMaterial.liquid,
                    GlassMaterial.frosted,
                    GlassMaterial.floating,
                  ]) {
                    final Color fill = glass.fillForMaterial(material);
                    final Color sheened = Color.alphaBlend(glass.sheen, fill);
                    backgrounds[material.name] = compositeOver(fill, pixel);
                    backgrounds['${material.name} top edge'] = compositeOver(
                      Color.alphaBlend(optics.specular, Color.alphaBlend(optics.streak, sheened)),
                      pixel,
                    );
                    backgrounds['${material.name} bottom edge'] =
                        compositeOver(Color.alphaBlend(optics.reflection, fill), pixel);
                  }
                  for (final MapEntry<String, Color> text in texts.entries) {
                    for (final MapEntry<String, Color> bg in backgrounds.entries) {
                      final double ratio = contrastRatio(text.value, bg.value);
                      expect(
                        ratio,
                        greaterThanOrEqualTo(target),
                        reason: '$request: ${text.key} on ${bg.key} (${hexOf(pixel)}) is ${formatContrastRatio(ratio)}',
                      );
                    }
                  }
                }
              }
            }
          }
        });
      }
    }
  }
}
