import 'package:material_ui/material_ui.dart';

import '../../../../localization/generated/app_localizations.dart';
import '../../../../theme/app_motion.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../theme/glass_theme.dart';
import '../../../../theme/museum_colors.dart';
import '../../../../widgets/brand/museum_backdrop.dart';
import '../../../../widgets/brand/museum_emblem.dart';
import '../../../../widgets/glass/glass_container.dart';
import '../../../../widgets/motion/parallax.dart';
import 'motion_hint.dart';

/// The two parallax techniques of the design system: a pointer-driven scene
/// of layers at different depths, and a band whose pattern drifts more
/// slowly than the page while it scrolls. Both stay still with reduced
/// motion, and the sample says so.
class ParallaxDemo extends StatelessWidget {
  const ParallaxDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool reduced = AppMotion.reduced(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PointerParallaxScene(),
        const SizedBox(height: AppSpacing.smd),
        MotionHint(icon: Icons.mouse_outlined, text: l10n.motionParallaxPointer),
        const SizedBox(height: AppSpacing.lg),
        const ScrollParallaxBand(),
        const SizedBox(height: AppSpacing.smd),
        MotionHint(icon: Icons.swap_vert, text: l10n.motionParallaxScroll),
        if (reduced) ...[
          const SizedBox(height: AppSpacing.smd),
          MotionHint(icon: Icons.motion_photos_off_outlined, text: l10n.motionDemoStill),
        ],
      ],
    );
  }
}

/// A framed gallery scene: wall seams far back, the doorway arch, the floor
/// line and the (placeholder) emblem in front. With a mouse over it, the
/// layers drift by different amounts ([ParallaxLayer.depth]).
class PointerParallaxScene extends StatelessWidget {
  const PointerParallaxScene({super.key});

  static const double height = 280;

  /// Height of the box the arch is drawn in; its base meets the floor line.
  static const Size _archBox = Size(190, 250);

  /// The floor line, as a fraction of the scene height (the arch's base).
  static const double _floor = 0.87;

  @override
  Widget build(BuildContext context) {
    final Color hairline = MuseumColors.of(context).hairline;
    return GlassContainer(
      key: const ValueKey('motion-parallax-scene'),
      level: GlassLevel.subtle,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: SizedBox(
        height: height,
        child: ExcludeSemantics(
          child: PointerParallax(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ParallaxLayer(
                  depth: -0.5,
                  child: CustomPaint(painter: _WallPainter(color: hairline, floor: _floor)),
                ),
                ParallaxLayer(
                  depth: 0.3,
                  child: Center(child: SizedBox.fromSize(size: _archBox, child: const ArchOrnament())),
                ),
                ParallaxLayer(
                  depth: 0.6,
                  child: CustomPaint(painter: _FloorPainter(color: hairline, floor: _floor)),
                ),
                const ParallaxLayer(depth: 1, child: Center(child: MuseumEmblem(size: 64))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A band whose colonnade pattern moves more slowly than the page while
/// the page scrolls, so the band reads as a window onto a deeper layer.
/// Uses the shared [ScrollParallax].
class ScrollParallaxBand extends StatelessWidget {
  const ScrollParallaxBand({super.key});

  static const double height = 200;

  /// The share of the page's movement the pattern lags behind (0.35: the
  /// pattern moves at 65 % of the page's speed).
  static const double lag = 0.35;

  static const ValueKey<String> patternKey = ValueKey('motion-scroll-parallax-pattern');

  @override
  Widget build(BuildContext context) {
    // Enough extra height for the pattern to lag across the whole viewport.
    final double travel = MediaQuery.sizeOf(context).height * lag;
    return GlassContainer(
      key: const ValueKey('motion-scroll-parallax'),
      level: GlassLevel.subtle,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: SizedBox(
        height: height,
        child: ExcludeSemantics(
          child: ScrollParallax(
            lag: lag,
            travel: travel,
            child: CustomPaint(
              key: patternKey,
              painter: _ColonnadePainter(
                arch: GlassTheme.of(context).backdrop.ornament,
                rule: MuseumColors.of(context).hairline,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Vertical wall seams down to the floor line, centred so the wall is the
/// same in both reading directions. Drawn past the edges so the layer can
/// drift without showing its border.
class _WallPainter extends CustomPainter {
  const _WallPainter({required this.color, required this.floor});

  final Color color;
  final double floor;

  static const double _seam = 64;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final Paint paint = Paint()
      ..strokeWidth = 1
      ..color = color;
    final double bottom = size.height * floor;
    for (double x = (size.width / 2) % _seam - _seam; x < size.width + _seam; x += _seam) {
      canvas.drawLine(Offset(x, -_seam), Offset(x, bottom), paint);
    }
  }

  @override
  bool shouldRepaint(_WallPainter oldDelegate) => oldDelegate.color != color || oldDelegate.floor != floor;
}

/// The floor line and a fainter step below it.
class _FloorPainter extends CustomPainter {
  const _FloorPainter({required this.color, required this.floor});

  final Color color;
  final double floor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final double y = size.height * floor;
    const double overscan = 32;
    canvas
      ..drawLine(
        Offset(-overscan, y),
        Offset(size.width + overscan, y),
        Paint()
          ..strokeWidth = 1
          ..color = color,
      )
      ..drawLine(
        Offset(-overscan, y + AppSpacing.smd),
        Offset(size.width + overscan, y + AppSpacing.smd),
        Paint()
          ..strokeWidth = 1
          ..color = color.withValues(alpha: color.a * 0.5),
      );
  }

  @override
  bool shouldRepaint(_FloorPainter oldDelegate) => oldDelegate.color != color || oldDelegate.floor != floor;
}

/// Rows of small hairline arches on ruled lines: a colonnade pattern with
/// enough detail to make the drift visible.
class _ColonnadePainter extends CustomPainter {
  const _ColonnadePainter({required this.arch, required this.rule});

  final Color arch;
  final Color rule;

  static const double _archWidth = 26;
  static const double _archHeight = 40;
  static const double _columnGap = 56;
  static const double _rowGap = 76;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = arch;
    final Paint line = Paint()
      ..strokeWidth = 1
      ..color = rule;
    const double radius = _archWidth / 2;
    int row = 0;
    for (double top = _rowGap / 2 - _archHeight / 2; top < size.height; top += _rowGap, row++) {
      final double base = top + _archHeight;
      canvas.drawLine(Offset(0, base), Offset(size.width, base), line);
      // Alternate rows are offset by half a bay; the pattern is centred.
      final double shift = (size.width / 2) % _columnGap + (row.isOdd ? _columnGap / 2 : 0) - _archWidth / 2;
      for (double x = shift - _columnGap; x < size.width + _columnGap; x += _columnGap) {
        final Path path = Path()
          ..moveTo(x, base)
          ..lineTo(x, top + radius)
          ..arcToPoint(Offset(x + _archWidth, top + radius), radius: const Radius.circular(radius))
          ..lineTo(x + _archWidth, base);
        canvas.drawPath(path, stroke);
      }
    }
  }

  @override
  bool shouldRepaint(_ColonnadePainter oldDelegate) => oldDelegate.arch != arch || oldDelegate.rule != rule;
}
