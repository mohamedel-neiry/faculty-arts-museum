import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../theme/app_motion.dart';
import '../../../theme/glass_theme.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/brand/museum_backdrop.dart';
import '../../../widgets/motion/parallax.dart';

/// Colours of the heritage scene, all taken from the active theme.
typedef _ScenePalette = ({
  Color outline,
  Color ring,
  Color structure,
  Color sun,
  Color opening,
  Color plinth,
});

/// Step 1 illustration: an abstract gallery doorway at sunrise over the
/// desert horizon. A sun disk, an arched portal, two slim reed columns, a
/// stepped plinth and dune hairlines, behind the brand's [ArchOrnament].
/// Purely architectural: no artifact is depicted, and it is decorative for
/// assistive technology.
///
/// Inside a [PointerParallax] (laptop and desktop) the layers drift at
/// different depths. The strokes draw in once; with reduced motion the scene
/// appears complete.
class HeritageScene extends StatelessWidget {
  const HeritageScene({super.key});

  static const Duration _drawIn = Duration(milliseconds: 1400);

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors museum = MuseumColors.of(context);
    final GlassTheme glass = GlassTheme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final _ScenePalette palette = (
      outline: museum.accentGold.withValues(alpha: 0.55),
      ring: museum.accentGold.withValues(alpha: 0.32),
      structure: scheme.onSurface.withValues(alpha: 0.20),
      sun: glass.backdrop.lightPool,
      opening: scheme.surface.withValues(alpha: 0.30),
      plinth: scheme.primary.withValues(alpha: 0.07),
    );
    final TextDirection direction = Directionality.of(context);
    final bool reduced = AppMotion.reduced(context);

    return ExcludeSemantics(
      child: RepaintBoundary(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: reduced ? 1 : 0, end: 1),
          duration: reduced ? Duration.zero : _drawIn,
          curve: AppMotion.emphasizedDecelerate,
          builder: (context, progress, _) => Stack(
            fit: StackFit.expand,
            children: [
              ParallaxLayer(
                depth: -0.6,
                child: CustomPaint(painter: _SunPainter(palette: palette, progress: progress)),
              ),
              ParallaxLayer(depth: 0.2, child: ArchOrnament(progress: progress)),
              ParallaxLayer(
                depth: 0.4,
                child: CustomPaint(
                  painter: _PortalPainter(palette: palette, progress: progress, direction: direction),
                ),
              ),
              ParallaxLayer(
                depth: 0.9,
                child: CustomPaint(
                  painter: _GroundPainter(palette: palette, progress: progress, direction: direction),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The square the composition is drawn in, centred in the available area.
class _SceneFrame {
  _SceneFrame(Size size)
      : side = math.min(size.width, size.height),
        centreX = size.width / 2,
        top = (size.height - math.min(size.width, size.height)) / 2;

  final double side;
  final double centreX;
  final double top;

  /// y of a fraction of the square's height.
  double y(double fraction) => top + side * fraction;

  double get ground => y(0.84);
}

Paint _stroke(Color color, [double width = 1]) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..color = color;

Paint _fill(Color color, double opacity) => Paint()..color = color.withValues(alpha: color.a * opacity);

/// Draws the first [progress] (0..1) of every contour of [path].
void _drawPartial(Canvas canvas, Path path, Paint paint, double progress) {
  if (progress <= 0) return;
  if (progress >= 1) {
    canvas.drawPath(path, paint);
    return;
  }
  for (final ui.PathMetric metric in path.computeMetrics()) {
    canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
  }
}

/// Mirrors the canvas in right-to-left layouts, so asymmetric details
/// follow the reading direction.
void _mirrorFor(Canvas canvas, Size size, TextDirection direction) {
  if (direction == TextDirection.ltr) return;
  canvas
    ..translate(size.width, 0)
    ..scale(-1, 1);
}

class _SunPainter extends CustomPainter {
  const _SunPainter({required this.palette, required this.progress});

  final _ScenePalette palette;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final _SceneFrame f = _SceneFrame(size);
    final Offset centre = Offset(f.centreX, f.y(0.40));
    final double radius = f.side * 0.27;
    final Rect disk = Rect.fromCircle(center: centre, radius: radius);

    canvas.drawCircle(
      centre,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            palette.sun.withValues(alpha: palette.sun.a * progress),
            palette.sun.withValues(alpha: palette.sun.a * 0.35 * progress),
          ],
        ).createShader(disk),
    );
    // The rim rises from the horizon side, like the sun itself.
    canvas.drawArc(disk, math.pi / 2, math.pi * 2 * progress, false, _stroke(palette.ring));
    canvas.drawCircle(centre, radius * 0.80, _stroke(palette.ring.withValues(alpha: palette.ring.a * 0.5 * progress)));
  }

  @override
  bool shouldRepaint(_SunPainter oldDelegate) =>
      oldDelegate.palette != palette || oldDelegate.progress != progress;
}

class _PortalPainter extends CustomPainter {
  const _PortalPainter({required this.palette, required this.progress, required this.direction});

  final _ScenePalette palette;
  final double progress;
  final TextDirection direction;

  Path _arch(double left, double width, double top, double bottom) {
    final double radius = width / 2;
    return Path()
      ..moveTo(left, bottom)
      ..lineTo(left, top + radius)
      ..arcToPoint(Offset(left + width, top + radius), radius: Radius.circular(radius))
      ..lineTo(left + width, bottom);
  }

  /// A slim reed column topped by a small open umbel.
  Path _reed(double x, double top, double bottom, double umbel) {
    return Path()
      ..moveTo(x, bottom)
      ..lineTo(x, top)
      ..moveTo(x - umbel, top - umbel)
      ..quadraticBezierTo(x - umbel * 0.1, top - umbel * 0.2, x, top)
      ..quadraticBezierTo(x + umbel * 0.1, top - umbel * 0.2, x + umbel, top - umbel);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    _mirrorFor(canvas, size, direction);
    final _SceneFrame f = _SceneFrame(size);
    final double s = f.side;
    final double ground = f.ground;
    final double width = s * 0.36;
    final double left = f.centreX - width / 2;
    final double top = f.y(0.20);
    final double inset = s * 0.045;

    final Path portal = _arch(left, width, top, ground);
    canvas.drawPath(portal, _fill(palette.opening, progress));
    _drawPartial(canvas, portal, _stroke(palette.outline, 1.2), progress);
    _drawPartial(canvas, _arch(left + inset, width - inset * 2, top + inset, ground), _stroke(palette.structure), progress);

    // The axis of the doorway.
    _drawPartial(
      canvas,
      Path()
        ..moveTo(f.centreX, ground)
        ..lineTo(f.centreX, top + width * 0.62),
      _stroke(palette.structure),
      progress,
    );

    // Two reed columns of different heights flank the portal.
    final double umbel = s * 0.045;
    _drawPartial(canvas, _reed(f.centreX - s * 0.31, f.y(0.40), ground, umbel), _stroke(palette.structure), progress);
    _drawPartial(canvas, _reed(f.centreX + s * 0.31, f.y(0.47), ground, umbel * 0.85), _stroke(palette.structure), progress);

    // The plinth the portal stands on.
    final RRect plinth = RRect.fromRectAndRadius(
      Rect.fromLTRB(f.centreX - s * 0.27, ground - s * 0.035, f.centreX + s * 0.27, ground),
      const Radius.circular(3),
    );
    canvas
      ..drawRRect(plinth, _fill(palette.plinth, progress))
      ..drawRRect(plinth, _stroke(palette.structure.withValues(alpha: palette.structure.a * progress)))
      ..restore();
  }

  @override
  bool shouldRepaint(_PortalPainter oldDelegate) =>
      oldDelegate.palette != palette || oldDelegate.progress != progress || oldDelegate.direction != direction;
}

class _GroundPainter extends CustomPainter {
  const _GroundPainter({required this.palette, required this.progress, required this.direction});

  final _ScenePalette palette;
  final double progress;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    _mirrorFor(canvas, size, direction);
    final _SceneFrame f = _SceneFrame(size);
    final double s = f.side;
    final double ground = f.ground;
    final double w = size.width;

    // The horizon spreads out from the centre and fades towards the edges.
    final double reach = w / 2 * progress;
    final Rect horizon = Rect.fromLTRB(0, ground - 1, w, ground + 1);
    canvas.drawLine(
      Offset(f.centreX - reach, ground),
      Offset(f.centreX + reach, ground),
      Paint()
        ..strokeWidth = 1
        ..shader = LinearGradient(
          colors: [
            palette.structure.withValues(alpha: 0),
            palette.structure,
            palette.structure,
            palette.structure.withValues(alpha: 0),
          ],
          stops: const [0, 0.25, 0.75, 1],
        ).createShader(horizon),
    );

    // A wide, low step below the plinth.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(f.centreX - s * 0.36, ground, f.centreX + s * 0.36, ground + s * 0.04),
        const Radius.circular(2),
      ),
      _fill(palette.plinth, 0.7 * progress),
    );

    // Two dune lines, one on each side, lower towards the start.
    final Path dunes = Path()
      ..moveTo(0, ground + s * 0.13)
      ..quadraticBezierTo(w * 0.22, ground + s * 0.05, w * 0.46, ground + s * 0.12)
      ..moveTo(w * 0.54, ground + s * 0.10)
      ..quadraticBezierTo(w * 0.78, ground + s * 0.03, w, ground + s * 0.08);
    _drawPartial(canvas, dunes, _stroke(palette.structure), progress);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GroundPainter oldDelegate) =>
      oldDelegate.palette != palette || oldDelegate.progress != progress || oldDelegate.direction != direction;
}
