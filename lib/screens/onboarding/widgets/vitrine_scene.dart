import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../theme/app_tokens.dart';
import '../../../theme/glass_theme.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/brand/museum_backdrop.dart';
import '../../../widgets/glass/glass_container.dart';
import '../../../widgets/motion/entrance.dart';
import '../../../widgets/motion/parallax.dart';

/// Step 2 illustration: three real glass cards fanned out like catalogue
/// cards in a vitrine. Each carries one glyph for a way of browsing the
/// collection (category, museum, period) and blank hairline bars instead of
/// text, so it makes no claim about any object. Decorative for assistive
/// technology.
///
/// The fan opens towards the reading end and mirrors in Arabic.
class VitrineScene extends StatelessWidget {
  const VitrineScene({super.key});

  /// Back to front: the last card is drawn on top.
  static const List<_CardSpec> _cards = [
    _CardSpec(icon: Icons.hourglass_empty_rounded, x: 0.7, y: -0.30, angle: 0.16, depth: -0.5),
    _CardSpec(icon: Icons.account_balance_outlined, x: 0.0, y: -0.05, angle: 0.05, depth: 0.2),
    _CardSpec(icon: Icons.category_outlined, x: -0.7, y: 0.25, angle: -0.07, depth: 0.8, front: true),
  ];

  @override
  Widget build(BuildContext context) {
    final MuseumColors museum = MuseumColors.of(context);
    final double turn = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double side = math.min(constraints.maxWidth, constraints.maxHeight);
          final double width = (side * 0.40).clamp(84.0, 210.0);
          final double height = math.min(width * 1.32, constraints.maxHeight * 0.84);
          return Stack(
            fit: StackFit.expand,
            children: [
              const ArchOrnament(),
              Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  widthFactor: 0.72,
                  child: SizedBox(height: 1, child: ColoredBox(color: museum.hairline)),
                ),
              ),
              for (int i = 0; i < _cards.length; i++)
                Align(
                  alignment: AlignmentDirectional(_cards[i].x, _cards[i].y),
                  child: ParallaxLayer(
                    depth: _cards[i].depth,
                    child: Entrance(
                      index: i + 1,
                      child: Transform.rotate(
                        angle: _cards[i].angle * turn,
                        child: _VitrineCard(spec: _cards[i], width: width, height: height),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

@immutable
class _CardSpec {
  const _CardSpec({
    required this.icon,
    required this.x,
    required this.y,
    required this.angle,
    required this.depth,
    this.front = false,
  });

  final IconData icon;

  /// Directional alignment of the card in the scene.
  final double x;
  final double y;

  /// Rotation towards the reading end, in radians.
  final double angle;

  /// Pointer parallax depth.
  final double depth;
  final bool front;
}

class _VitrineCard extends StatelessWidget {
  const _VitrineCard({required this.spec, required this.width, required this.height});

  final _CardSpec spec;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final MuseumColors museum = MuseumColors.of(context);
    final double pad = width * 0.11;
    final double tile = (width * 0.32).clamp(28.0, 56.0);
    final Color bar = scheme.onSurface.withValues(alpha: 0.12);
    // Positioned children only, so a short card can never overflow.
    return GlassContainer(
      level: spec.front ? GlassLevel.elevated : GlassLevel.regular,
      width: width,
      height: height,
      borderRadius: BorderRadius.circular(width < 140 ? AppRadii.md : AppRadii.lg),
      child: Stack(
        children: [
          // At the top end: the part of each card the card in front leaves visible.
          PositionedDirectional(
            top: pad,
            end: pad,
            child: GlassContainer(
              level: GlassLevel.subtle,
              showShadow: false,
              width: tile,
              height: tile,
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: Icon(
                spec.icon,
                size: tile * 0.5,
                color: spec.front ? museum.accentGold : scheme.primary,
              ),
            ),
          ),
          PositionedDirectional(
            start: pad,
            end: pad,
            bottom: pad,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Bar(widthFactor: 0.78, color: bar),
                SizedBox(height: pad * 0.6),
                _Bar(widthFactor: 0.48, color: bar),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A blank rounded bar standing in for a line of text.
class _Bar extends StatelessWidget {
  const _Bar({required this.widthFactor, required this.color});

  final double widthFactor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: widthFactor,
      child: DecoratedBox(
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppRadii.pill)),
        child: const SizedBox(height: 6),
      ),
    );
  }
}
