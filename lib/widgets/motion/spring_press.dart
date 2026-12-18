import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_motion.dart';

/// Spring parameters of the design system's touch feedback (iOS-like: a
/// quick, slightly under-damped settle without visible wobble).
abstract final class GlassSprings {
  /// Press-down and release of buttons, chips and cards.
  static const SpringDescription press = SpringDescription(mass: 1, stiffness: 520, damping: 34);

  /// Indicators that glide between positions (segmented controls).
  static const SpringDescription glide = SpringDescription(mass: 1, stiffness: 300, damping: 28);

  /// The scale a pressed control shrinks to.
  static const double pressedScale = 0.96;
}

/// A [Curve] that follows a spring from 0 to 1 (normalised so that it ends
/// exactly at 1), for implicit animations that only accept a curve.
///
/// With [GlassSprings.glide] the spring overshoots by about 1 % and settles,
/// which reads as physical movement rather than an easing.
class SpringCurve extends Curve {
  const SpringCurve([this.spring = GlassSprings.glide, this.springSeconds = 0.5]);

  final SpringDescription spring;

  /// How many seconds of spring time the curve covers (from 0 to 1). Pair it
  /// with an animation of about that duration so the motion runs in real time.
  final double springSeconds;

  @override
  double transformInternal(double t) {
    // At t = 1 the value is snapped to 1 so the animation always lands on its target.
    if (t >= 1) return 1;
    return SpringSimulation(spring, 0, 1, 0).x(t * springSeconds);
  }
}

/// Scales [child] down while [pressed] and springs it back on release.
///
/// Driven by a real [SpringSimulation], so a quick tap that releases while
/// the press-down is still moving reverses smoothly from where it is (no
/// jump). With reduced motion the scale stays at 1 (no movement at all);
/// the control's other press feedback (fill, ripple) still shows.
class SpringPress extends StatefulWidget {
  const SpringPress({
    super.key,
    required this.pressed,
    required this.child,
    this.pressedScale = GlassSprings.pressedScale,
  });

  final bool pressed;
  final double pressedScale;
  final Widget child;

  @override
  State<SpringPress> createState() => _SpringPressState();
}

class _SpringPressState extends State<SpringPress> with SingleTickerProviderStateMixin {
  late final AnimationController _scale = AnimationController.unbounded(vsync: this, value: 1);

  @override
  void didUpdateWidget(SpringPress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pressed != widget.pressed) _run();
  }

  void _run() {
    final double target = widget.pressed && !AppMotion.reduced(context) ? widget.pressedScale : 1;
    if (AppMotion.reduced(context)) {
      _scale.value = target;
      return;
    }
    _scale.animateWith(SpringSimulation(GlassSprings.press, _scale.value, target, _scale.velocity));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context) && _scale.value != 1) {
      _scale
        ..stop()
        ..value = 1;
    }
  }

  @override
  void dispose() {
    _scale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scale,
      builder: (context, child) => Transform.scale(scale: _scale.value, child: child),
      child: widget.child,
    );
  }
}
