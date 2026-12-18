import 'package:material_ui/material_ui.dart';

import '../../theme/app_motion.dart';
import '../../theme/app_tokens.dart';
import '../../theme/museum_colors.dart';
import '../motion/tick_while_painted.dart';

/// Keeps every [GlassSkeleton] below it in step, so a loading card shows one
/// slow sheen instead of many unsynchronised ones.
///
/// The sheen is still when motion is reduced, and pauses while the group is
/// not painted (for example in a kept-alive list item scrolled out of view,
/// see [TickWhilePainted]).
class GlassSkeletonGroup extends StatelessWidget {
  const GlassSkeletonGroup({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TickWhilePainted(child: _SkeletonGroupClock(child: child));
}

class _SkeletonGroupClock extends StatefulWidget {
  const _SkeletonGroupClock({required this.child});

  final Widget child;

  @override
  State<_SkeletonGroupClock> createState() => _SkeletonGroupClockState();
}

class _SkeletonGroupClockState extends State<_SkeletonGroupClock> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));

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
    return Semantics(
      container: true,
      child: _SkeletonClock(animation: _controller, child: widget.child),
    );
  }
}

class _SkeletonClock extends InheritedWidget {
  const _SkeletonClock({required this.animation, required super.child});

  final Animation<double> animation;

  static Animation<double>? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SkeletonClock>()?.animation;

  @override
  bool updateShouldNotify(_SkeletonClock oldWidget) => animation != oldWidget.animation;
}

/// A placeholder block shown while content loads: a low-contrast shape with
/// a slow sheen moving in the reading direction. Purely decorative for
/// assistive technology; announce loading with a label on the container.
///
/// Place skeletons inside a [GlassSkeletonGroup].
class GlassSkeleton extends StatelessWidget {
  const GlassSkeleton({
    super.key,
    this.width,
    this.height = 14,
    this.radius = AppRadii.sm,
  }) : circle = false;

  const GlassSkeleton.circle({super.key, required double size})
      : width = size,
        height = size,
        radius = AppRadii.pill,
        circle = true;

  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final MuseumColors colors = MuseumColors.of(context);
    final Animation<double>? clock = _SkeletonClock.maybeOf(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final BorderRadius borderRadius = BorderRadius.circular(radius);

    Widget block(double t) => DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            color: colors.skeletonBase,
            gradient: clock == null || AppMotion.reduced(context)
                ? null
                : LinearGradient(
                    begin: rtl ? Alignment.centerRight : Alignment.centerLeft,
                    end: rtl ? Alignment.centerLeft : Alignment.centerRight,
                    colors: [colors.skeletonBase, colors.skeletonHighlight, colors.skeletonBase],
                    stops: const [0.35, 0.5, 0.65],
                    transform: _SlideGradient(t * 2 - 1, rtl: rtl),
                  ),
          ),
          child: SizedBox(width: width, height: height),
        );

    return ExcludeSemantics(
      child: clock == null
          ? block(0)
          : AnimatedBuilder(animation: clock, builder: (context, _) => block(clock.value)),
    );
  }
}

class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.shift, {required this.rtl});

  /// -1 .. 1: from before the start edge to past the end edge.
  final double shift;
  final bool rtl;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * shift * (rtl ? -1 : 1), 0, 0);
}
