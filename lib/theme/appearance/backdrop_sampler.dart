import 'dart:math' as math;
import 'dart:ui' show Color, Size;

import '../../core/utils/contrast.dart';
import '../glass_theme.dart';

/// An analytic model of `MuseumBackdropPainter` (same geometry: a vertical
/// wall gradient, two radial pools of light and a radial vignette), used to
/// find the lightest and darkest pixels the backdrop can show without
/// rasterising it. The contrast enforcement of `AppearanceTokenBuilder`
/// checks text against these extremes; test/theme/appearance_backdrop_raster_test.dart
/// checks the real painter's pixels.
abstract final class BackdropSampler {
  /// Window sizes sampled (phone to ultra-wide), as in the raster tests.
  static const List<Size> sizes = [
    Size(360, 640),
    Size(390, 844),
    Size(768, 1024),
    Size(1024, 768),
    Size(1000, 1000),
    Size(1440, 900),
    Size(1920, 1080),
    Size(2560, 700),
  ];

  static const int _steps = 24;
  static const int _keep = 3;

  static final Map<MuseumBackdropColors, List<Color>> _cache = {};

  /// The [_keep] darkest and [_keep] lightest sampled pixels (opaque).
  static List<Color> extremes(MuseumBackdropColors colors) {
    return _cache.putIfAbsent(colors, () {
      if (_cache.length > 64) _cache.clear();
      final List<(double, Color)> samples = [];
      for (final Size size in sizes) {
        for (final bool rtl in const [false, true]) {
          final double startX = rtl ? 0.62 : 0.38;
          // The peaks of both pools of light, exactly.
          for (final (double, double) point in [(startX, 0.02), (1 - startX, 1.0)]) {
            final Color pixel = pixelAt(colors, size, size.width * point.$1, size.height * point.$2, rtl: rtl);
            samples.add((relativeLuminance(pixel), pixel));
          }
          for (int iy = 0; iy <= _steps; iy++) {
            for (int ix = 0; ix <= _steps; ix++) {
              final Color pixel = pixelAt(colors, size, size.width * ix / _steps, size.height * iy / _steps, rtl: rtl);
              samples.add((relativeLuminance(pixel), pixel));
            }
          }
        }
      }
      samples.sort((a, b) => a.$1.compareTo(b.$1));
      return List.unmodifiable([
        for (int i = 0; i < _keep; i++) samples[i].$2,
        for (int i = 0; i < _keep; i++) samples[samples.length - 1 - i].$2,
      ]);
    });
  }

  /// The colour the backdrop painter gives at ([x], [y]) in a window of [size].
  static Color pixelAt(MuseumBackdropColors colors, Size size, double x, double y, {required bool rtl}) {
    final double extent = math.max(size.width, size.height);
    final double cx = size.width / 2;
    final double cy = size.height / 2;
    final double startX = rtl ? 0.62 : 0.38;

    Color pixel = Color.lerp(colors.top, colors.bottom, size.height == 0 ? 0 : (y / size.height).clamp(0.0, 1.0))!;

    double distance(double ax, double ay) {
      final double px = cx + ax * extent / 2;
      final double py = cy + ay * extent / 2;
      return math.sqrt((x - px) * (x - px) + (y - py) * (y - py));
    }

    Color pool(Color pool, double centreX, double centreY, double radius) {
      final double d = distance(centreX * 2 - 1, centreY * 2 - 1) / (radius * extent);
      final double alpha = pool.a * (1 - d).clamp(0.0, 1.0);
      return pool.withValues(alpha: alpha);
    }

    pixel = compositeOver(pool(colors.lightPool, startX, 0.02, 0.62), pixel);
    pixel = compositeOver(pool(colors.secondaryPool, 1 - startX, 1.0, 0.55), pixel);

    final double dv = distance(0, -0.1) / (0.85 * extent);
    final double vignette = colors.vignette.a * ((dv - 0.55) / 0.45).clamp(0.0, 1.0);
    pixel = compositeOver(colors.vignette.withValues(alpha: vignette), pixel);
    return pixel;
  }
}
