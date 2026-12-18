import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

import '../../theme/museum_colors.dart';

/// PLACEHOLDER emblem until the faculty supplies its official logo
/// (MASTER_PROJECT_SPECIFICATION.md §21): a sun-disk circle framing a
/// doorway — a neutral mark, not an official symbol.
///
/// [progress] draws the strokes in (0 = nothing, 1 = complete) for the
/// splash entrance. Decorative unless [semanticsLabel] is given.
class MuseumEmblem extends StatelessWidget {
  const MuseumEmblem({super.key, this.size = 48, this.progress = 1, this.color, this.semanticsLabel});

  final double size;
  final double progress;
  final Color? color;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final Widget emblem = CustomPaint(
      size: Size.square(size),
      painter: _EmblemPainter(
        progress: progress.clamp(0.0, 1.0),
        color: color ?? MuseumColors.of(context).accentGold,
      ),
    );
    if (semanticsLabel == null) return ExcludeSemantics(child: emblem);
    return Semantics(image: true, label: semanticsLabel, child: emblem);
  }
}

class _EmblemPainter extends CustomPainter {
  const _EmblemPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.shortestSide;
    final double stroke = math.max(1, s / 44);
    final Offset c = size.center(Offset.zero);
    final double r = s / 2 - stroke;

    // Doorway: proportions of a tall Egyptian portal with a rounded head.
    final double dw = s * 0.30;
    final double dh = s * 0.44;
    final double dl = c.dx - dw / 2;
    final double db = c.dy + dh * 0.52;
    final Path door = Path()
      ..moveTo(dl, db)
      ..lineTo(dl, db - dh + dw / 2)
      ..arcToPoint(Offset(dl + dw, db - dh + dw / 2), radius: Radius.circular(dw / 2))
      ..lineTo(dl + dw, db);
    final Path threshold = Path()
      ..moveTo(c.dx - dw * 0.85, db)
      ..lineTo(c.dx + dw * 0.85, db);
    // The circle starts at the top and is drawn clockwise.
    final Path disk = Path()..addArc(Rect.fromCircle(center: c, radius: r), -math.pi / 2, 2 * math.pi - 0.0001);

    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = color;

    // The disk draws first (0–60 %), then the doorway and threshold.
    _drawPartial(canvas, disk, (progress / 0.6).clamp(0.0, 1.0), paint);
    final double inner = ((progress - 0.45) / 0.55).clamp(0.0, 1.0);
    _drawPartial(canvas, door, inner, paint);
    _drawPartial(canvas, threshold, inner, paint);
  }

  void _drawPartial(Canvas canvas, Path path, double fraction, Paint paint) {
    if (fraction <= 0) return;
    if (fraction >= 1) {
      canvas.drawPath(path, paint);
      return;
    }
    for (final PathMetric metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * fraction), paint);
    }
  }

  @override
  bool shouldRepaint(_EmblemPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
