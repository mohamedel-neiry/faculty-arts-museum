import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/glass_theme.dart';

/// A cheap, static optical approximation of liquid glass, painted over a
/// glass surface (spec Part 3.2).
///
/// What it draws, all inside the rounded rectangle:
/// * a rim gradient: brighter along the lit top edge, a faint darker line
///   along the bottom edge ([LiquidGlassParts.rim]);
/// * a second, fainter line just inside the rim, lit only along the top and
///   fading down the sides. Together with the rim it suggests the thickness
///   of a polished pane where light bends at the edge. It is *not* real
///   refraction: nothing behind the glass is displaced or magnified;
/// * a delicate specular highlight just inside the top edge, kept clear of
///   the corners so it reads as a reflection on a curved surface rather than
///   a painted band;
/// * a faint internal reflection just inside the bottom edge;
/// * an optional, very soft diagonal light streak across the upper part.
///
/// Cost: a handful of gradient fills and two strokes, with no shaders, no
/// backdrop reads, no save layers and no animation. It only repaints when its
/// inputs change, and [GlassContainer] isolates it in a [RepaintBoundary] so
/// animated content inside or around the glass never repaints it.
class LiquidGlassPainter extends CustomPainter {
  const LiquidGlassPainter({
    required this.borderRadius,
    required this.optics,
    required this.edge,
    required this.edgeHighlight,
    this.showStreak = true,
    this.parts = LiquidGlassParts.all,
  });

  final BorderRadius borderRadius;
  final LiquidGlassOptics optics;

  /// Which passes to draw. [GlassContainer] paints the body *under* its
  /// content (so highlights never wash over text) and the rim over it.
  final LiquidGlassParts parts;

  /// Hairline rim colour (the theme's glass edge, or an override).
  final Color edge;

  /// The rim where the light catches it (top).
  final Color edgeHighlight;

  /// Whether to draw the diagonal light streak (off for small controls).
  final bool showStreak;

  /// The colour of the lit top of the rim: the brighter of the optics' rim
  /// light and the theme's edge highlight. Glass intensity scales both, so
  /// "rich" glass has a brighter rim and "soft" glass a quieter one.
  static Color topRimColor(LiquidGlassOptics optics, Color edgeHighlight) =>
      optics.rimLight.a > edgeHighlight.a ? optics.rimLight : edgeHighlight;

  /// [optics] for a small, strongly tinted pane (a filled primary button, a
  /// selected indicator): on a saturated colour the same highlight reads
  /// much brighter than on clear glass, so the specular band and the
  /// internal reflection are softened and the streak is left out. The rim
  /// stays as it is, so glass intensity still changes it.
  static LiquidGlassOptics tinted(LiquidGlassOptics optics) {
    if (!optics.isVisible) return optics;
    return LiquidGlassOptics(
      rimLight: optics.rimLight,
      rimShade: optics.rimShade,
      specular: optics.specular.withValues(alpha: optics.specular.a * 0.4),
      reflection: optics.reflection.withValues(alpha: optics.reflection.a * 0.5),
      streak: const Color(0x00000000),
    );
  }

  /// The colour of the bottom of the rim (the refracted, slightly darker line).
  static Color bottomRimColor(LiquidGlassOptics optics, Color edge) =>
      optics.rimShade.a > 0 ? Color.alphaBlend(optics.rimShade, edge) : edge;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final Rect rect = Offset.zero & size;
    final RRect outer = borderRadius.toRRect(rect);
    if (parts != LiquidGlassParts.rim) _paintBody(canvas, size, outer);
    if (parts != LiquidGlassParts.body) _paintRim(canvas, rect, outer);
  }

  void _paintBody(Canvas canvas, Size size, RRect outer) {
    canvas.save();
    canvas.clipRRect(outer);

    // Specular highlight: the top ~14 px (at most a quarter of the height),
    // inset from the corners by part of their radius.
    if (optics.specular.a > 0) {
      final double band = (size.height * 0.25).clamp(4.0, 14.0);
      final double corner = math.max(outer.tlRadiusX, outer.trRadiusX);
      final double inset = math.min(corner * 0.55, size.width * 0.18);
      final Rect top = Rect.fromLTWH(inset, 0, size.width - inset * 2, band);
      if (top.width > 0) {
        canvas.drawRRect(
          RRect.fromRectAndCorners(top, bottomLeft: Radius.circular(band), bottomRight: Radius.circular(band)),
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [optics.specular, optics.specular.withValues(alpha: 0)],
            ).createShader(top),
        );
      }
    }

    // Internal reflection: the bottom ~10 px.
    if (optics.reflection.a > 0) {
      final double band = (size.height * 0.18).clamp(3.0, 10.0);
      final Rect bottom = Rect.fromLTWH(0, size.height - band, size.width, band);
      canvas.drawRect(
        bottom,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [optics.reflection, optics.reflection.withValues(alpha: 0)],
          ).createShader(bottom),
      );
    }

    // Soft diagonal streak across the upper part (wide surfaces only).
    if (showStreak && optics.streak.a > 0 && size.width >= 120 && size.height >= 48) {
      final Rect streak = Rect.fromLTWH(0, 0, size.width, size.height * 0.45);
      canvas.drawRect(
        streak,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: const Alignment(1, 0.4),
            stops: const [0.18, 0.32, 0.46],
            colors: [optics.streak.withValues(alpha: 0), optics.streak, optics.streak.withValues(alpha: 0)],
          ).createShader(streak),
      );
    }
    canvas.restore();
  }

  void _paintRim(Canvas canvas, Rect rect, RRect outer) {
    // Rim: lit at the top, the edge colour through the middle, a slightly
    // darker refracted line at the bottom.
    final Color topRim = topRimColor(optics, edgeHighlight);
    canvas.drawRRect(
      outer.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.35, 0.8, 1],
          colors: [topRim, edge, edge, bottomRimColor(optics, edge)],
        ).createShader(rect),
    );

    // Inner edge line: the far face of the pane, lit along the top only.
    if (optics.rimLight.a > 0 && rect.height >= 20 && rect.width >= 20) {
      final Color inner = optics.rimLight.withValues(alpha: optics.rimLight.a * 0.32);
      canvas.drawRRect(
        outer.deflate(2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0, 0.3],
            colors: [inner, inner.withValues(alpha: 0)],
          ).createShader(rect),
      );
    }
  }

  @override
  bool shouldRepaint(LiquidGlassPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.optics != optics ||
      oldDelegate.edge != edge ||
      oldDelegate.edgeHighlight != edgeHighlight ||
      oldDelegate.showStreak != showStreak ||
      oldDelegate.parts != parts;
}

/// The passes of [LiquidGlassPainter].
enum LiquidGlassParts {
  /// Specular highlight, internal reflection and light streak.
  body,

  /// The rim gradient and the inner edge line.
  rim,

  /// Both.
  all,
}

/// Paints [LiquidGlassPainter] over [child] in its own [RepaintBoundary]
/// (for surfaces that are not a [GlassContainer], e.g. a filled button).
class LiquidGlassOverlay extends StatelessWidget {
  const LiquidGlassOverlay({
    super.key,
    required this.borderRadius,
    required this.optics,
    required this.edge,
    required this.edgeHighlight,
    this.showStreak = true,
    this.parts = LiquidGlassParts.all,
    this.child,
  });

  final BorderRadius borderRadius;
  final LiquidGlassOptics optics;
  final Color edge;
  final Color edgeHighlight;
  final bool showStreak;
  final LiquidGlassParts parts;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    if (!optics.isVisible) return child ?? const SizedBox.shrink();
    return Stack(
      fit: StackFit.passthrough,
      children: [
        ?child,
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: LiquidGlassPainter(
                  borderRadius: borderRadius,
                  optics: optics,
                  edge: edge,
                  edgeHighlight: edgeHighlight,
                  showStreak: showStreak,
                  parts: parts,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
