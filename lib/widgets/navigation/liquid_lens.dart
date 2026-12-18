import 'package:material_ui/material_ui.dart';

import '../../theme/appearance/museum_tokens.dart';
import '../../theme/glass_theme.dart';
import '../glass/liquid_glass_painter.dart';

/// The selection lens of the navigation: a small crystal capsule of liquid
/// glass that sits under the selected item (spec Part 9.1/9.2).
///
/// It is built from the same materials as every other glass surface: a
/// clear tinted fill (the theme's primary at low alpha over a faint white
/// body), the [LiquidGlassPainter] optics (lit rim, specular band near the
/// top, faint internal reflection near the bottom) and a soft shadow painted
/// outside the capsule only. Like the rest of the optics this is a static
/// approximation, not real refraction.
///
/// It paints once into its own [RepaintBoundary]; moving it (the tab bar
/// translates it every frame of the spring) only re-composites the cached
/// layer. With "reduce transparency" the fill becomes the near-opaque
/// selected tone and the optics disappear.
class LiquidLens extends StatelessWidget {
  const LiquidLens({super.key, required this.borderRadius});

  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final GlassTheme glass = GlassTheme.of(context);
    final MuseumTokens? tokens = theme.extension<MuseumTokens>();
    final bool dark = theme.brightness == Brightness.dark;
    final Color primary = theme.colorScheme.primary;
    final Color fill = glass.reduceTransparency
        ? (tokens?.selected ?? primary.withValues(alpha: 0.18)).withValues(alpha: 1)
        : Color.alphaBlend(
            primary.withValues(alpha: dark ? 0.22 : 0.12),
            Colors.white.withValues(alpha: dark ? 0.07 : 0.42),
          );
    final Color edge = Color.alphaBlend(primary.withValues(alpha: dark ? 0.30 : 0.20), glass.edge);
    return RepaintBoundary(
      child: CustomPaint(
        painter: LiquidLensPainter(
          borderRadius: borderRadius,
          fill: fill,
          edge: edge,
          edgeHighlight: glass.edgeHighlight,
          optics: glass.activeOptics,
          shadow: (tokens?.shadow ?? Colors.black).withValues(alpha: dark ? 0.32 : 0.12),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

/// Paints [LiquidLens]: shadow outside the capsule, translucent fill, then
/// the liquid-glass optics and rim of [LiquidGlassPainter].
class LiquidLensPainter extends CustomPainter {
  const LiquidLensPainter({
    required this.borderRadius,
    required this.fill,
    required this.edge,
    required this.edgeHighlight,
    required this.optics,
    required this.shadow,
  });

  final BorderRadius borderRadius;
  final Color fill;
  final Color edge;
  final Color edgeHighlight;
  final LiquidGlassOptics optics;
  final Color shadow;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final Rect rect = Offset.zero & size;
    final RRect capsule = borderRadius.toRRect(rect);

    // Soft shadow, outside the capsule only (it must not show through it).
    if (shadow.a > 0) {
      canvas.save();
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(rect.inflate(16))
          ..addRRect(capsule),
      );
      canvas.drawRRect(
        capsule.shift(const Offset(0, 2)),
        Paint()
          ..color = shadow
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      canvas.restore();
    }

    canvas.drawRRect(capsule, Paint()..color = fill);

    LiquidGlassPainter(
      borderRadius: borderRadius,
      optics: optics,
      edge: edge,
      edgeHighlight: edgeHighlight,
      showStreak: false,
    ).paint(canvas, size);
  }

  @override
  bool shouldRepaint(LiquidLensPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.fill != fill ||
      oldDelegate.edge != edge ||
      oldDelegate.edgeHighlight != edgeHighlight ||
      oldDelegate.optics != optics ||
      oldDelegate.shadow != shadow;
}
