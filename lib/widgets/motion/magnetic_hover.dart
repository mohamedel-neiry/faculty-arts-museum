import 'package:flutter/gestures.dart' show PointerHoverEvent;
import 'package:material_ui/material_ui.dart';

import '../../theme/app_motion.dart';

/// Desktop-only micro-interaction: the child leans a few pixels towards the
/// mouse pointer while hovered, then settles back.
///
/// Mouse only (touch has no hover), at most [strength] pixels, so it never
/// moves a target away from the pointer; off when motion is reduced. Being
/// off keeps the widget tree the same shape, so toggling reduced motion never
/// rebuilds [child] from scratch (it keeps its state and focus).
class MagneticHover extends StatefulWidget {
  const MagneticHover({super.key, required this.child, this.strength = 4});

  final Widget child;
  final double strength;

  @override
  State<MagneticHover> createState() => _MagneticHoverState();
}

class _MagneticHoverState extends State<MagneticHover> {
  Offset _offset = Offset.zero;

  void _onHover(PointerHoverEvent event) {
    if (AppMotion.reduced(context)) return;
    final RenderObject? box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || box.size.isEmpty) return;
    final Offset local = event.localPosition;
    final Offset next = Offset(
      (local.dx / box.size.width - 0.5) * 2 * widget.strength,
      (local.dy / box.size.height - 0.5) * 2 * widget.strength,
    );
    if ((next - _offset).distance > 0.5) setState(() => _offset = next);
  }

  @override
  Widget build(BuildContext context) {
    final bool reduced = AppMotion.reduced(context);
    return MouseRegion(
      onHover: _onHover,
      onExit: (_) => setState(() => _offset = Offset.zero),
      child: TweenAnimationBuilder<Offset>(
        tween: Tween<Offset>(end: reduced ? Offset.zero : _offset),
        duration: reduced ? Duration.zero : AppMotion.medium,
        curve: AppMotion.standard,
        child: widget.child,
        builder: (context, value, child) => Transform.translate(offset: value, child: child),
      ),
    );
  }
}
