import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../theme/app_motion.dart';

/// Fades its child in while it rises a few pixels (DESIGN_SYSTEM.md §9).
///
/// Use [index] for staggered groups: each index waits one
/// [AppMotion.staggerStep] more, up to [AppMotion.staggerMax].
/// With reduced motion the child appears with a short fade and no movement.
/// The child stays in the semantics tree while invisible.
class Entrance extends StatefulWidget {
  const Entrance({
    super.key,
    required this.child,
    this.index = 0,
    this.delay = Duration.zero,
    this.duration = AppMotion.emphasis,
    this.rise = AppMotion.entranceRise,
    this.play = true,
  });

  final Widget child;
  final int index;
  final Duration delay;
  final Duration duration;

  /// Vertical distance travelled (logical pixels).
  final double rise;

  /// The entrance starts the first time this is true.
  final bool play;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  late final Animation<double> _curve =
      CurvedAnimation(parent: _controller, curve: AppMotion.emphasizedDecelerate);
  Timer? _delay;
  bool _started = false;
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = AppMotion.reduced(context);
    _maybeStart();
  }

  @override
  void didUpdateWidget(Entrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeStart();
  }

  void _maybeStart() {
    if (_started || !widget.play) return;
    _started = true;
    _controller.duration = _reduced ? AppMotion.reducedFade : widget.duration;
    final Duration wait = _reduced ? Duration.zero : widget.delay + AppMotion.staggerDelay(widget.index);
    if (wait == Duration.zero) {
      _controller.forward();
    } else {
      _delay = Timer(wait, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _controller.dispose();
    (_curve as CurvedAnimation).dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      child: widget.child,
      builder: (context, child) {
        final double t = _curve.value;
        final double dy = _reduced ? 0 : (1 - t) * widget.rise;
        return Opacity(
          opacity: t,
          alwaysIncludeSemantics: true,
          child: Transform.translate(offset: Offset(0, dy), child: child),
        );
      },
    );
  }
}
