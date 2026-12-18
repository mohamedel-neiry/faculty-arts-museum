import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../theme/glass_theme.dart';
import 'liquid_glass_painter.dart';

/// The base glass surface of the design system (DESIGN_SYSTEM.md §6).
///
/// It draws one [GlassMaterial] (spec Part 3.3): a translucent fill with a
/// faint sheen from above, an optional backdrop blur (low or none with the
/// default "clear" glass), the liquid-glass optics of [LiquidGlassPainter]
/// (rim light, specular highlight, internal reflection) and a warm shadow
/// painted *outside* the surface only (so the glass itself never looks muddy).
///
/// Choose the material with [material]; the older [level] API keeps working
/// and maps subtle -> crystal, regular -> liquid, elevated -> floating.
///
/// Performance rules built in:
/// * glass nested inside another glass surface does not blur again (one
///   blur per stack);
/// * under a [BackdropGroup] the blur shares one backdrop capture;
/// * a blur below half a pixel is skipped entirely (no BackdropFilter);
/// * with "reduce transparency" there is no blur, no optics and the fill is
///   near-opaque;
/// * the optics are static (no animation, no shaders);
/// * a surface that repaints every frame over the static museum wall can
///   turn its blur off with [blurBackdrop] (see that field).
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    this.level = GlassLevel.regular,
    this.material,
    this.emphasis = 0,
    this.borderRadius,
    this.padding,
    this.width,
    this.height,
    this.constraints,
    this.fill,
    this.edgeColor,
    this.showEdge = true,
    this.showShadow = true,
    this.blurBackdrop = true,
    this.showOptics = true,
    this.child,
  });

  /// Prominence (older API). Ignored when [material] is given.
  final GlassLevel level;

  /// The glass material; defaults to [level]'s material.
  final GlassMaterial? material;

  /// 0..1: moves fill and shadow towards the next material up
  /// (crystal -> liquid -> floating; frosted -> floating; edge -> crystal).
  /// Used for hover and focus feedback without changing the surface's identity.
  final double emphasis;

  /// Defaults to [GlassContainer.defaultRadius] for [level].
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final BoxConstraints? constraints;

  /// Overrides the theme's fill (e.g. a tinted selected state).
  final Color? fill;

  /// Overrides the hairline colour (e.g. focus or error).
  final Color? edgeColor;
  final bool showEdge;
  final bool showShadow;

  /// Whether to draw the liquid-glass optics (specular highlight, internal
  /// reflection, light streak). The rim is drawn whenever [showEdge] is on.
  final bool showOptics;

  /// Whether to blur what lies behind the surface. Fill, sheen, edge and
  /// shadow are drawn either way.
  ///
  /// On the web the whole scene is rasterised again on every frame, so a
  /// backdrop blur costs a full blur pass per frame for as long as anything
  /// on the page moves. The 3D stage, which repaints continuously and has
  /// only the smooth museum wall behind it (where a blur is nearly
  /// invisible), turns it off. In repeated Chrome runs on an integrated GPU
  /// with a 4x CPU slowdown the measured gain was within run-to-run noise
  /// (about 30 fps either way), so this is a precaution for weaker GPUs, not
  /// a measured speed-up (PHASE_2_REPORT.md section 4).
  final bool blurBackdrop;
  final Widget? child;

  static double defaultRadius(GlassLevel level) => switch (level) {
        GlassLevel.subtle => AppRadii.md,
        GlassLevel.regular || GlassLevel.elevated => AppRadii.lg,
      };

  /// The default corner radius of [material].
  static double defaultMaterialRadius(GlassMaterial material) => switch (material) {
        GlassMaterial.crystal || GlassMaterial.edge => AppRadii.md,
        GlassMaterial.liquid || GlassMaterial.frosted || GlassMaterial.floating => AppRadii.lg,
      };

  /// The material [emphasis] moves towards.
  static GlassMaterial? emphasisTarget(GlassMaterial material) => switch (material) {
        GlassMaterial.crystal => GlassMaterial.liquid,
        GlassMaterial.liquid || GlassMaterial.frosted => GlassMaterial.floating,
        GlassMaterial.edge => GlassMaterial.crystal,
        GlassMaterial.floating => null,
      };

  @override
  Widget build(BuildContext context) {
    final GlassTheme glass = GlassTheme.of(context);
    final TextDirection direction = Directionality.of(context);
    final GlassMaterial resolved = material ?? level.material;
    final BorderRadius radius = (borderRadius ??
            BorderRadius.circular(material == null ? defaultRadius(level) : defaultMaterialRadius(resolved)))
        .resolve(direction);

    GlassLayerStyle style = glass.materialStyle(resolved);
    final GlassMaterial? next = emphasisTarget(resolved);
    if (emphasis > 0 && next != null) {
      style = GlassLayerStyle.lerp(style, glass.materialStyle(next), emphasis.clamp(0.0, 1.0));
    }
    final Color fillColor = fill ?? (glass.reduceTransparency ? style.fallbackFill : style.fill);
    final bool nested = _GlassDepth.isInsideGlass(context);
    final double sigma = glass.reduceTransparency || nested || !blurBackdrop ? 0 : style.blurSigma;
    final LiquidGlassOptics optics = showOptics ? glass.activeOptics : LiquidGlassOptics.none;

    final Widget content = _GlassDepth(
      child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
    );
    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.55],
          colors: [Color.alphaBlend(glass.sheen, fillColor), fillColor],
        ),
      ),
      // The optics sit under the content (so highlights never wash over
      // text), in their own layer: content that animates never repaints them.
      child: optics.isVisible
          ? Stack(
              fit: StackFit.passthrough,
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: LiquidGlassPainter(
                          borderRadius: radius,
                          optics: optics,
                          edge: const Color(0x00000000),
                          edgeHighlight: const Color(0x00000000),
                          showStreak: resolved != GlassMaterial.edge,
                          parts: LiquidGlassParts.body,
                        ),
                      ),
                    ),
                  ),
                ),
                content,
              ],
            )
          : content,
    );

    if (sigma >= 0.5) {
      final ui.ImageFilter filter = ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma);
      surface = BackdropGroup.of(context) != null
          ? BackdropFilter.grouped(filter: filter, child: surface)
          : BackdropFilter(filter: filter, child: surface);
    }
    surface = ClipRRect(borderRadius: radius, child: surface);

    final Color edge = edgeColor ?? glass.edge;
    final Color highlight = edgeColor ?? glass.edgeHighlight;
    final CustomPainter? rim = !showEdge
        ? null
        : optics.isVisible && edgeColor == null
            ? LiquidGlassPainter(
                borderRadius: radius,
                optics: optics,
                edge: edge,
                edgeHighlight: highlight,
                parts: LiquidGlassParts.rim,
              )
            : GlassEdgePainter(borderRadius: radius, edge: edge, highlight: highlight);

    Widget result = CustomPaint(
      painter: showShadow && style.shadows.isNotEmpty
          ? GlassShadowPainter(borderRadius: radius, shadows: style.shadows)
          : null,
      // The rim is drawn over the content (a full-bleed image must not hide
      // it), in its own layer like the body optics.
      child: rim == null
          ? surface
          : Stack(
              fit: StackFit.passthrough,
              children: [
                surface,
                Positioned.fill(
                  child: IgnorePointer(child: RepaintBoundary(child: CustomPaint(painter: rim))),
                ),
              ],
            ),
    );

    if (width != null || height != null || constraints != null) {
      result = ConstrainedBox(
        constraints: (constraints ?? const BoxConstraints()).tighten(width: width, height: height),
        child: result,
      );
    }
    return result;
  }
}

/// Marks a subtree as being inside a glass surface.
class _GlassDepth extends InheritedWidget {
  const _GlassDepth({required super.child});

  static bool isInsideGlass(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_GlassDepth>() != null;

  @override
  bool updateShouldNotify(_GlassDepth oldWidget) => false;
}

/// Paints shadows outside a rounded rectangle only.
///
/// A plain [BoxShadow] would also be visible *through* a translucent
/// surface; clipping it to the outside keeps glass clean.
class GlassShadowPainter extends CustomPainter {
  const GlassShadowPainter({required this.borderRadius, required this.shadows});

  final BorderRadius borderRadius;
  final List<BoxShadow> shadows;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final RRect surface = borderRadius.toRRect(Offset.zero & size);
    double reach = 0;
    for (final BoxShadow shadow in shadows) {
      final double r = shadow.blurRadius * 2 + shadow.spreadRadius.abs() + shadow.offset.distance;
      if (r > reach) reach = r;
    }
    canvas.save();
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect((Offset.zero & size).inflate(reach))
        ..addRRect(surface),
    );
    for (final BoxShadow shadow in shadows) {
      canvas.drawRRect(
        surface.shift(shadow.offset).inflate(shadow.spreadRadius),
        shadow.toPaint(),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(GlassShadowPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius || !listEquals(oldDelegate.shadows, shadows);
}

/// The hairline edge: brighter where the light from above catches it.
class GlassEdgePainter extends CustomPainter {
  const GlassEdgePainter({required this.borderRadius, required this.edge, required this.highlight});

  final BorderRadius borderRadius;
  final Color edge;
  final Color highlight;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final Rect rect = Offset.zero & size;
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0, 0.35, 1],
        colors: [highlight, edge, edge],
      ).createShader(rect);
    canvas.drawRRect(borderRadius.toRRect(rect).deflate(0.5), paint);
  }

  @override
  bool shouldRepaint(GlassEdgePainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.edge != edge ||
      oldDelegate.highlight != highlight;
}
