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

/// Ground truth for the contrast model in app_theme_test.dart: the real
/// [MuseumBackdropPainter] is rasterised at phone, tablet and desktop sizes
/// in both reading directions, and text must keep WCAG AA (4.5:1) on every
/// sampled pixel, directly on the page and on regular glass (plain fill and
/// its top edge with the sheen). Unlike the analytic model, this includes
/// the vignette and the real geometry of the pools of light.
void main() {
  const List<Size> sizes = [
    Size(360, 640),
    Size(390, 844),
    Size(768, 1024),
    Size(1024, 768),
    Size(1000, 1000),
    Size(1440, 900),
    Size(1920, 1080),
    Size(2560, 700),
  ];
  const int step = 4;

  for (final AppThemeVariant variant in AppThemeVariant.values) {
    for (final bool reduceTransparency in [false, true]) {
      final String name = '$variant${reduceTransparency ? ' (reduced transparency)' : ''}';
      testWidgets('$name: text keeps 4.5:1 on every pixel of the backdrop', (tester) async {
        final ThemeData theme = AppTheme.build(AppThemeRequest.identity(variant: variant, language: AppLanguage.arabic, reduceTransparency: reduceTransparency));
        final MuseumColors museum = theme.extension<MuseumColors>()!;
        final GlassTheme glass = theme.extension<GlassTheme>()!;
        final Color fill = glass.fillFor(GlassLevel.regular);
        final Color sheened = Color.alphaBlend(glass.sheen, fill);
        final Map<String, Color> texts = {
          'onSurface': theme.colorScheme.onSurface,
          'mutedText': museum.mutedText,
          'accentGold': museum.accentGold,
        };

        final Map<String, double> lowest = {};
        final Map<String, String> where = {};
        await tester.runAsync(() async {
          for (final Size size in sizes) {
            for (final TextDirection direction in TextDirection.values) {
              final ui.PictureRecorder recorder = ui.PictureRecorder();
              MuseumBackdropPainter(colors: glass.backdrop, textDirection: direction).paint(Canvas(recorder), size);
              final ui.Picture picture = recorder.endRecording();
              final ui.Image image = await picture.toImage(size.width.toInt(), size.height.toInt());
              final ByteData bytes = (await image.toByteData())!;
              image.dispose();
              picture.dispose();

              for (int y = 0; y < size.height; y += step) {
                for (int x = 0; x < size.width; x += step) {
                  final int i = (y * size.width.toInt() + x) * 4;
                  final Color pixel =
                      Color.fromARGB(255, bytes.getUint8(i), bytes.getUint8(i + 1), bytes.getUint8(i + 2));
                  final Map<String, Color> backgrounds = {
                    'page': pixel,
                    'glass': compositeOver(fill, pixel),
                    'glass sheen': compositeOver(sheened, pixel),
                  };
                  for (final MapEntry<String, Color> text in texts.entries) {
                    for (final MapEntry<String, Color> background in backgrounds.entries) {
                      final double ratio =
                          contrastRatio(compositeOver(text.value, background.value), background.value);
                      final String key = '${text.key} on ${background.key}';
                      if (ratio < (lowest[key] ?? double.infinity)) {
                        lowest[key] = ratio;
                        where[key] = '${size.width.toInt()}x${size.height.toInt()} ${direction.name} at ($x, $y)';
                      }
                    }
                  }
                }
              }
            }
          }
        });

        expect(lowest, hasLength(9));
        for (final MapEntry<String, double> entry in lowest.entries) {
          expect(
            entry.value,
            greaterThanOrEqualTo(WcagContrast.aa),
            reason: '$name: ${entry.key} is ${formatContrastRatio(entry.value)} (${where[entry.key]})',
          );
        }
      });
    }
  }
}
