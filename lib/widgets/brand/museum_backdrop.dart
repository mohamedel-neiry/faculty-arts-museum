import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../theme/glass_theme.dart';

/// The gallery atmosphere behind every page (DESIGN_SYSTEM.md §6.4):
/// the wall colour, one warm pool of light, a fainter second pool and a
/// soft vignette.
///
/// It is painted once behind the navigator, so it stays still while pages
/// change and every glass surface blurs the same light. Its colours follow
/// the theme, so they cross-fade when the theme changes.
class MuseumBackdrop extends StatelessWidget {
  const MuseumBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: MuseumBackdropPainter(
          colors: GlassTheme.of(context).backdrop,
          textDirection: Directionality.of(context),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class MuseumBackdropPainter extends CustomPainter {
  const MuseumBackdropPainter({
    required this.colors,
    required this.textDirection,
  });

  final MuseumBackdropColors colors;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final Rect rect = Offset.zero & size;
    final double extent = math.max(size.width, size.height);
    // The main light falls from above, slightly towards the reading start.
    final double startX = textDirection == TextDirection.rtl ? 0.62 : 0.38;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colors.top, colors.bottom],
        ).createShader(rect),
    );

    void pool(Offset centre, double radius, Color color) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = RadialGradient(
            center: Alignment(centre.dx * 2 - 1, centre.dy * 2 - 1),
            radius: radius,
            colors: [color, color.withValues(alpha: 0)],
          ).createShader(Rect.fromCenter(center: rect.center, width: extent, height: extent)),
      );
    }

    pool(Offset(startX, 0.02), 0.62, colors.lightPool);
    pool(Offset(1 - startX, 1.0), 0.55, colors.secondaryPool);

    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.1),
          radius: 0.85,
          colors: [colors.vignette.withValues(alpha: 0), colors.vignette],
          stops: const [0.55, 1],
        ).createShader(Rect.fromCenter(center: rect.center, width: extent, height: extent)),
    );

  }

  @override
  bool shouldRepaint(MuseumBackdropPainter oldDelegate) =>
      oldDelegate.colors != colors || oldDelegate.textDirection != textDirection;
}

/// A tall hairline arch drawn behind the splash and onboarding content: the
/// silhouette of a gallery doorway. [progress] draws it in (0..1).
class ArchOrnament extends StatelessWidget {
  const ArchOrnament({super.key, this.progress = 1});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _ArchPainter(
            color: GlassTheme.of(context).backdrop.ornament,
            progress: progress.clamp(0.0, 1.0),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _ArchPainter extends CustomPainter {
  const _ArchPainter({required this.color, required this.progress});

  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || progress <= 0) return;
    final double width = math.min(size.width * 0.72, 520);
    final double height = math.min(size.height * 0.82, width * 1.55);
    final double left = (size.width - width) / 2;
    final double top = (size.height - height) / 2;
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color;
    for (final double inset in const [0.0, 14.0]) {
      final double w = width - inset * 2;
      final double l = left + inset;
      final double t = top + inset;
      final double radius = w / 2;
      // Drawn from both feet up to the keystone, so the arch rises evenly.
      final Path start = Path()
        ..moveTo(l, top + height)
        ..lineTo(l, t + radius)
        ..arcToPoint(Offset(l + radius, t), radius: Radius.circular(radius));
      final Path end = Path()
        ..moveTo(l + w, top + height)
        ..lineTo(l + w, t + radius)
        ..arcToPoint(Offset(l + radius, t), radius: Radius.circular(radius), clockwise: false);
      for (final Path half in [start, end]) {
        for (final ui.PathMetric metric in half.computeMetrics()) {
          canvas.drawPath(metric.extractPath(0, metric.length * progress), stroke);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_ArchPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.progress != progress;
}
