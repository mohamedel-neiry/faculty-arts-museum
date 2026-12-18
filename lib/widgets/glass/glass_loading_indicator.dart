import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../theme/app_motion.dart';
import '../../theme/museum_colors.dart';
import '../motion/tick_while_painted.dart';

/// A thin gold arc that turns slowly around a faint track.
///
/// With reduced motion it is drawn still (the label still announces
/// "loading"), which also keeps it from animating forever in tests that
/// disable animations. While it is not painted (for example in a kept-alive
/// list item scrolled out of view) the loop pauses ([TickWhilePainted]).
class GlassLoadingIndicator extends StatelessWidget {
  const GlassLoadingIndicator({
    super.key,
    this.size = 28,
    this.strokeWidth = 2,
    this.color,
    this.semanticsLabel,
  });

  final double size;
  final double strokeWidth;

  /// Defaults to the theme's gold accent.
  final Color? color;

  /// Defaults to the localised "Loading".
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => TickWhilePainted(child: _LoadingArc(indicator: this));
}

class _LoadingArc extends StatefulWidget {
  const _LoadingArc({required this.indicator});

  final GlassLoadingIndicator indicator;

  @override
  State<_LoadingArc> createState() => _LoadingArcState();
}

class _LoadingArcState extends State<_LoadingArc> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GlassLoadingIndicator indicator = widget.indicator;
    final Color color = indicator.color ?? MuseumColors.of(context).accentGold;
    return Semantics(
      label: indicator.semanticsLabel ?? AppLocalizations.of(context).loadingLabel,
      child: SizedBox.square(
        dimension: indicator.size,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _ArcPainter(
              progress: _controller,
              color: color,
              strokeWidth: indicator.strokeWidth,
            ),
          ),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  _ArcPainter({required this.progress, required this.color, required this.strokeWidth})
      : super(repaint: progress);

  final Animation<double> progress;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final Paint track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = color.withValues(alpha: color.a * 0.18);
    canvas.drawOval(rect, track);

    final double t = progress.value;
    // The arc breathes between 0.18 and 0.32 of a turn while it rotates.
    final double sweep = (0.25 + 0.07 * math.sin(t * 2 * math.pi)) * 2 * math.pi;
    final double start = t * 2 * math.pi - math.pi / 2;
    canvas.drawArc(
      rect,
      start,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}
