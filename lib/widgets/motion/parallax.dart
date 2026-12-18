import 'package:flutter/gestures.dart' show PointerHoverEvent;
import 'package:material_ui/material_ui.dart';

import '../../theme/app_motion.dart';

/// Tracks the mouse over its area and lets [ParallaxLayer] descendants
/// drift with it, giving illustrations a subtle sense of depth.
///
/// Mouse only (touch has no hover), never more than [AppMotion.parallaxMax]
/// pixels, and switched off when motion is reduced. Switching it off keeps
/// the widget tree the same shape, so toggling reduced motion never rebuilds
/// [child] from scratch (it keeps its state and focus).
class PointerParallax extends StatefulWidget {
  const PointerParallax({super.key, required this.child});

  final Widget child;

  @override
  State<PointerParallax> createState() => _PointerParallaxState();
}

class _PointerParallaxState extends State<PointerParallax> {
  final ValueNotifier<Offset> _pointer = ValueNotifier(Offset.zero);

  @override
  void dispose() {
    _pointer.dispose();
    super.dispose();
  }

  void _onHover(PointerHoverEvent event) {
    if (AppMotion.reduced(context)) return;
    final RenderObject? box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || box.size.isEmpty) return;
    final Offset local = event.localPosition;
    _pointer.value = Offset(
      (local.dx / box.size.width - 0.5) * 2,
      (local.dy / box.size.height - 0.5) * 2,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) _pointer.value = Offset.zero;
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: _onHover,
      onExit: (_) => _pointer.value = Offset.zero,
      child: _ParallaxScope(notifier: _pointer, child: widget.child),
    );
  }
}

class _ParallaxScope extends InheritedNotifier<ValueNotifier<Offset>> {
  const _ParallaxScope({required super.notifier, required super.child});

  static ValueNotifier<Offset>? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_ParallaxScope>()?.notifier;
}

/// A layer that drifts with the pointer inside a [PointerParallax].
///
/// [depth] 0 stays still; 1 moves the full [AppMotion.parallaxMax].
/// Negative depths move against the pointer (background layers). With
/// reduced motion the layer rests in place without animating.
class ParallaxLayer extends StatelessWidget {
  const ParallaxLayer({super.key, required this.depth, required this.child});

  final double depth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ValueNotifier<Offset>? pointer = _ParallaxScope.maybeOf(context);
    if (pointer == null || depth == 0) return child;
    final bool reduced = AppMotion.reduced(context);
    return ValueListenableBuilder<Offset>(
      valueListenable: pointer,
      child: child,
      builder: (context, offset, child) => TweenAnimationBuilder<Offset>(
        tween: Tween<Offset>(end: reduced ? Offset.zero : offset * (depth * AppMotion.parallaxMax)),
        duration: reduced ? Duration.zero : AppMotion.emphasis,
        curve: AppMotion.standard,
        child: child,
        builder: (context, value, child) => Transform.translate(offset: value, child: child),
      ),
    );
  }
}

/// Scroll-linked parallax for a bounded window: the child (usually a
/// background pattern) is laid out [travel] pixels taller than the window
/// and shifted so that it moves at (1 − [lag]) of the page's speed while the
/// window crosses the viewport. The window clips it.
///
/// [travel] defaults to [lag] × the window height, enough for the child to
/// lag across the whole viewport. Off (the child fills the window, still)
/// when motion is reduced or outside a scrollable. Reduced motion keeps the
/// same widget tree, so toggling it does not rebuild [child] from scratch.
class ScrollParallax extends StatelessWidget {
  const ScrollParallax({super.key, required this.child, this.lag = 0.3, this.travel});

  final Widget child;

  /// The share of the page's movement the child lags behind (0..1).
  final double lag;

  /// Extra height of the child; see the class documentation.
  final double? travel;

  @override
  Widget build(BuildContext context) {
    final ScrollableState? scrollable = Scrollable.maybeOf(context);
    if (scrollable == null) return child;
    final bool still = AppMotion.reduced(context);
    final double lag = still ? 0.0 : this.lag.clamp(0.0, 1.0);
    return ClipRect(
      child: Flow(
        delegate: _ScrollParallaxDelegate(
          scrollable: scrollable,
          window: context,
          lag: lag,
          travel: still ? 0 : travel ?? MediaQuery.sizeOf(context).height * lag,
          still: still,
        ),
        children: [child],
      ),
    );
  }
}

class _ScrollParallaxDelegate extends FlowDelegate {
  _ScrollParallaxDelegate({
    required this.scrollable,
    required this.window,
    required this.lag,
    required this.travel,
    required this.still,
  }) : super(repaint: still ? null : scrollable.position);

  final ScrollableState scrollable;
  final BuildContext window;
  final double lag;
  final double travel;

  /// Reduced motion: no travel, and no repainting while the page scrolls.
  final bool still;

  // Taller than the window, so the child has room to travel. (The previous
  // version allowed it no more than the window's height: it never moved.)
  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      BoxConstraints.tightFor(width: constraints.maxWidth, height: constraints.maxHeight + travel);

  @override
  void paintChildren(FlowPaintingContext context) {
    final RenderObject? box = window.findRenderObject();
    final RenderObject? viewport = scrollable.context.findRenderObject();
    double dy = -travel / 2;
    if (!still && box is RenderBox && viewport is RenderBox && box.attached && viewport.attached && box.hasSize) {
      final double centre = box.localToGlobal(box.size.center(Offset.zero), ancestor: viewport).dy;
      // Positive below the middle of the viewport, negative above it.
      final double fromMiddle = centre - viewport.size.height / 2;
      dy = (-travel / 2 - lag * fromMiddle).clamp(-travel, 0.0);
    }
    context.paintChild(0, transform: Matrix4.translationValues(0, dy, 0));
  }

  // The child's height depends on [travel], which changes when reduced
  // motion is toggled while the window stays mounted.
  @override
  bool shouldRelayout(_ScrollParallaxDelegate oldDelegate) => travel != oldDelegate.travel;

  @override
  bool shouldRepaint(_ScrollParallaxDelegate oldDelegate) =>
      scrollable != oldDelegate.scrollable ||
      lag != oldDelegate.lag ||
      travel != oldDelegate.travel ||
      still != oldDelegate.still;
}
