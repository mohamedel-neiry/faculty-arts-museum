import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/motion/parallax.dart';

/// The home hero's architectural composition: a receding arcade, a stepped
/// arched niche with a soft shaft of light, two columns and an EMPTY
/// pedestal in a light pool. Architecture only; it never depicts an
/// artifact.
///
/// Three layers drift apart slightly with the mouse (and the arcade lags a
/// little behind scrolling) through [ParallaxLayer] / [ScrollParallax],
/// both of which stand still under reduced motion. Colours come from the
/// theme, so the scene suits the light, dark and midnight themes.
class GalleryArchitecture extends StatelessWidget {
  const GalleryArchitecture({super.key});

  @override
  Widget build(BuildContext context) {
    final GalleryPalette palette = GalleryPalette.of(context);
    return Semantics(
      image: true,
      label: AppLocalizations.of(context).homeHeroArtLabel,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: PointerParallax(
          child: LayoutBuilder(
            builder: (context, constraints) => Stack(
              fit: StackFit.expand,
              children: [
                // ScrollParallax lays its child out taller than the window;
                // the arcade keeps the window's size so it lines up with the
                // other layers when the hero sits in the middle of the screen.
                ScrollParallax(
                  lag: 0.08,
                  child: Center(
                    child: SizedBox.fromSize(
                      size: constraints.biggest,
                      child: ParallaxLayer(depth: -0.5, child: CustomPaint(painter: _ArcadePainter(palette))),
                    ),
                  ),
                ),
                ParallaxLayer(depth: 0.25, child: CustomPaint(painter: _NichePainter(palette))),
                ParallaxLayer(depth: 0.7, child: CustomPaint(painter: _FrontPainter(palette))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Theme-derived colours of the scene (palette colours only, through the
/// theme's roles, plus low-alpha overlays of them).
@immutable
class GalleryPalette {
  const GalleryPalette({
    required this.dark,
    required this.surface,
    required this.sand,
    required this.green,
    required this.gold,
    required this.ink,
    required this.shadow,
  });

  factory GalleryPalette.of(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool dark = theme.brightness == Brightness.dark;
    return GalleryPalette(
      dark: dark,
      surface: scheme.surface,
      // Warm sand in every theme (primaryContainer is sand on light,
      // secondary is sand on the dark themes).
      sand: dark ? scheme.secondary : scheme.primaryContainer,
      green: dark ? scheme.surfaceContainer : scheme.primary,
      gold: MuseumColors.of(context).accentGold,
      ink: scheme.onSurface,
      shadow: scheme.shadow,
    );
  }

  final bool dark;
  final Color surface;
  final Color sand;
  final Color green;
  final Color gold;
  final Color ink;
  final Color shadow;

  /// Picks the light or dark value of a tuned opacity.
  double a(double light, double dark) => this.dark ? dark : light;

  @override
  bool operator ==(Object other) =>
      other is GalleryPalette &&
      other.dark == dark &&
      other.surface == surface &&
      other.sand == sand &&
      other.green == green &&
      other.gold == gold &&
      other.ink == ink &&
      other.shadow == shadow;

  @override
  int get hashCode => Object.hash(dark, surface, sand, green, gold, ink, shadow);
}

/// Shared proportions so the three layers line up.
class _Geometry {
  _Geometry(Size size)
    : width = size.width,
      height = size.height,
      cx = size.width / 2,
      floorY = size.height * 0.8,
      nicheWidth = math.min(size.width * 0.5, size.height * 0.44) {
    nicheTop = height * 0.16;
  }

  final double width;
  final double height;
  final double cx;
  final double floorY;
  final double nicheWidth;
  late final double nicheTop;

  double get horizonY => floorY - height * 0.07;

  Rect niche([double inflate = 0]) =>
      Rect.fromLTRB(cx - nicheWidth / 2 - inflate, nicheTop - inflate, cx + nicheWidth / 2 + inflate, floorY);
}

Path _archPath(Rect r) {
  final double radius = r.width / 2;
  return Path()
    ..moveTo(r.left, r.bottom)
    ..lineTo(r.left, r.top + radius)
    ..arcToPoint(Offset(r.right, r.top + radius), radius: Radius.circular(radius))
    ..lineTo(r.right, r.bottom)
    ..close();
}

Paint _hairline(Color color, [double width = 1]) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width;

/// Back layer: wall wash, a receding arcade along the back wall, the
/// horizon and the floor's perspective lines.
class _ArcadePainter extends CustomPainter {
  _ArcadePainter(this.p);

  final GalleryPalette p;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final _Geometry g = _Geometry(size);

    // A large, very faint arch framing the whole scene.
    final Rect hall = Rect.fromLTRB(g.width * 0.04, g.height * 0.02, g.width * 0.96, g.horizonY);
    canvas.drawPath(
      _archPath(hall),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            p.sand.withValues(alpha: p.a(0.42, 0.06)),
            p.sand.withValues(alpha: p.a(0.12, 0.015)),
          ],
        ).createShader(hall),
    );
    canvas.drawPath(_archPath(hall), _hairline(p.gold.withValues(alpha: p.a(0.18, 0.14))));

    // Arcade: small arches along the back wall, symmetric about the centre.
    final double arcadeTop = g.height * 0.34;
    final double archWidth = g.nicheWidth * 0.34;
    final double gap = archWidth * 0.32;
    final Paint arcadeFill = Paint()..color = p.green.withValues(alpha: p.a(0.06, 0.35));
    final Paint arcadeLine = _hairline(p.gold.withValues(alpha: p.a(0.22, 0.18)));
    for (int i = 0; i < 6; i++) {
      final double offset = gap / 2 + i * (archWidth + gap);
      for (final double sign in const [-1.0, 1.0]) {
        final double left = sign < 0 ? g.cx - offset - archWidth : g.cx + offset;
        if (left < hall.left + 6 || left + archWidth > hall.right - 6) continue;
        final Rect arch = Rect.fromLTWH(left, arcadeTop, archWidth, g.horizonY - arcadeTop);
        canvas.drawPath(_archPath(arch), arcadeFill);
        canvas.drawPath(_archPath(arch), arcadeLine);
      }
    }

    // Horizon and floor.
    final Paint horizon = _hairline(p.gold.withValues(alpha: p.a(0.3, 0.22)));
    canvas.drawLine(Offset(hall.left, g.horizonY), Offset(hall.right, g.horizonY), horizon);
    // The floor fades out in every direction, so the scene has no hard edge.
    final Rect floor = Rect.fromLTRB(0, g.horizonY, g.width, g.height);
    final Rect floorGlow = Rect.fromCenter(
      center: Offset(g.cx, g.horizonY),
      width: g.width,
      height: (g.height - g.horizonY) * 2,
    );
    canvas.save();
    canvas.clipRect(floor);
    canvas.drawOval(
      floorGlow,
      Paint()
        ..shader = RadialGradient(
          colors: [
            p.sand.withValues(alpha: p.a(0.4, 0.06)),
            p.sand.withValues(alpha: 0),
          ],
        ).createShader(floorGlow),
    );
    final Offset vanishing = Offset(g.cx, g.height * 0.46);
    final Paint floorLine = _hairline(p.ink)
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          p.ink.withValues(alpha: p.a(0.07, 0.08)),
          p.ink.withValues(alpha: 0),
        ],
      ).createShader(floor);
    for (int i = -4; i <= 4; i++) {
      canvas.drawLine(vanishing, Offset(g.cx + i * g.width * 0.16, g.height * 1.4), floorLine);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ArcadePainter old) => old.p != p;
}

/// Middle layer: the stepped arched niche, its deep interior and the shaft
/// of light falling into it.
class _NichePainter extends CustomPainter {
  _NichePainter(this.p);

  final GalleryPalette p;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final _Geometry g = _Geometry(size);
    final double step = g.nicheWidth * 0.085;

    // Stepped frame: two receding reveals around the niche.
    final Rect outer = g.niche(step * 2);
    final Rect middle = g.niche(step);
    final Rect inner = g.niche();
    canvas.drawPath(_archPath(outer), Paint()..color = p.surface.withValues(alpha: p.a(0.55, 0.35)));
    canvas.drawPath(_archPath(outer), _hairline(p.gold.withValues(alpha: p.a(0.2, 0.16))));
    canvas.drawPath(_archPath(middle), Paint()..color = p.sand.withValues(alpha: p.a(0.35, 0.05)));
    canvas.drawPath(_archPath(middle), _hairline(p.gold.withValues(alpha: p.a(0.32, 0.26))));

    // Deep interior: green at the crown, warming towards the floor.
    canvas.drawPath(
      _archPath(inner),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            p.dark ? p.shadow.withValues(alpha: 0.32) : p.green.withValues(alpha: 0.12),
            p.sand.withValues(alpha: p.a(0.6, 0.08)),
          ],
        ).createShader(inner),
    );
    canvas.drawPath(_archPath(inner), _hairline(p.gold.withValues(alpha: p.a(0.5, 0.42))));

    // Keystone hairline at the crown.
    canvas.drawLine(
      Offset(g.cx, outer.top - step * 0.2),
      Offset(g.cx, middle.top + step * 0.2),
      _hairline(p.gold.withValues(alpha: p.a(0.35, 0.3))),
    );

    // Shaft of light from the crown down to the floor.
    final double shaftTop = inner.top + inner.width * 0.22;
    final Path shaft = Path()
      ..moveTo(g.cx - inner.width * 0.12, shaftTop)
      ..lineTo(g.cx + inner.width * 0.12, shaftTop)
      ..lineTo(g.cx + inner.width * 0.46, g.floorY)
      ..lineTo(g.cx - inner.width * 0.46, g.floorY)
      ..close();
    final Rect shaftBounds = shaft.getBounds();
    canvas.save();
    canvas.clipPath(_archPath(inner));
    canvas.drawPath(
      shaft,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            p.sand.withValues(alpha: p.a(0.05, 0.02)),
            p.sand.withValues(alpha: p.a(0.5, 0.12)),
          ],
        ).createShader(shaftBounds),
    );
    canvas.restore();

    // Light pool on the floor in front of the niche.
    final Rect pool = Rect.fromCenter(
      center: Offset(g.cx, g.floorY + g.height * 0.035),
      width: g.nicheWidth * 1.9,
      height: g.height * 0.11,
    );
    canvas.drawOval(
      pool,
      Paint()
        ..shader = RadialGradient(
          colors: [
            p.sand.withValues(alpha: p.a(0.75, 0.14)),
            p.sand.withValues(alpha: 0),
          ],
        ).createShader(pool),
    );
  }

  @override
  bool shouldRepaint(_NichePainter old) => old.p != p;
}

/// Front layer: two columns flanking the niche and the empty pedestal.
class _FrontPainter extends CustomPainter {
  _FrontPainter(this.p);

  final GalleryPalette p;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final _Geometry g = _Geometry(size);
    final Color stone = Color.lerp(p.surface, p.sand, p.a(0.5, 0.3))!;
    final Color stoneLight = Color.lerp(p.surface, p.sand, p.a(0.3, 0.18))!;
    final Paint edge = _hairline(p.gold.withValues(alpha: p.a(0.3, 0.24)));
    final Paint shade = Paint()..color = p.dark ? p.shadow.withValues(alpha: 0.2) : p.green.withValues(alpha: 0.07);

    // Columns.
    final double columnWidth = g.nicheWidth * 0.12;
    final double columnOffset = g.nicheWidth / 2 + g.nicheWidth * 0.42;
    final double columnTop = g.height * 0.2;
    for (final double sign in const [-1.0, 1.0]) {
      final double x = g.cx + sign * columnOffset;
      if (x - columnWidth < 0 || x + columnWidth > g.width) continue;
      final Rect shaftRect = Rect.fromLTRB(x - columnWidth / 2, columnTop, x + columnWidth / 2, g.floorY);
      canvas.drawRect(shaftRect, Paint()..color = stoneLight);
      // The side facing away from the niche's light is slightly shaded.
      final Rect shadeRect = sign < 0
          ? Rect.fromLTRB(shaftRect.left, shaftRect.top, shaftRect.left + columnWidth * 0.3, shaftRect.bottom)
          : Rect.fromLTRB(shaftRect.right - columnWidth * 0.3, shaftRect.top, shaftRect.right, shaftRect.bottom);
      canvas.drawRect(shadeRect, shade);
      final Paint flute = _hairline(p.ink.withValues(alpha: p.a(0.07, 0.08)));
      for (final double f in const [0.36, 0.64]) {
        final double fx = shaftRect.left + columnWidth * f;
        canvas.drawLine(Offset(fx, shaftRect.top + 6), Offset(fx, shaftRect.bottom - 6), flute);
      }
      canvas.drawRect(shaftRect, edge);
      final Rect capital = Rect.fromCenter(
        center: Offset(x, columnTop - columnWidth * 0.18),
        width: columnWidth * 1.5,
        height: columnWidth * 0.36,
      );
      final Rect base = Rect.fromLTRB(
        x - columnWidth * 0.72,
        g.floorY - columnWidth * 0.3,
        x + columnWidth * 0.72,
        g.floorY,
      );
      for (final Rect r in [capital, base]) {
        canvas.drawRect(r, Paint()..color = stone);
        canvas.drawRect(r, edge);
      }
    }

    // Pedestal: base, body and cap; nothing stands on it.
    final double bodyWidth = g.nicheWidth * 0.44;
    final double bottom = g.floorY + g.height * 0.035;
    final double bodyHeight = g.height * 0.16;
    final Rect baseSlab = Rect.fromCenter(
      center: Offset(g.cx, bottom - g.height * 0.011),
      width: bodyWidth * 1.22,
      height: g.height * 0.022,
    );
    final Rect body = Rect.fromLTRB(
      g.cx - bodyWidth / 2,
      baseSlab.top - bodyHeight,
      g.cx + bodyWidth / 2,
      baseSlab.top,
    );
    final Rect cap = Rect.fromCenter(
      center: Offset(g.cx, body.top - g.height * 0.011),
      width: bodyWidth * 1.16,
      height: g.height * 0.022,
    );

    // Soft contact shadow.
    final Rect contact = Rect.fromCenter(center: Offset(g.cx, bottom), width: bodyWidth * 1.6, height: g.height * 0.03);
    canvas.drawOval(
      contact,
      Paint()
        ..shader = RadialGradient(
          colors: [
            p.shadow.withValues(alpha: p.a(0.16, 0.4)),
            p.shadow.withValues(alpha: 0),
          ],
        ).createShader(contact),
    );

    canvas.drawRect(body, Paint()..color = stone);
    canvas.drawRect(Rect.fromLTRB(body.right - bodyWidth * 0.28, body.top, body.right, body.bottom), shade);
    canvas.drawRect(body, edge);
    for (final Rect r in [baseSlab, cap]) {
      canvas.drawRect(r, Paint()..color = stoneLight);
      canvas.drawRect(r, edge);
    }
    // The lit top edge of the cap.
    canvas.drawLine(cap.topLeft, cap.topRight, _hairline(p.gold.withValues(alpha: p.a(0.6, 0.55)), 1.2));
  }

  @override
  bool shouldRepaint(_FrontPainter old) => old.p != p;
}
