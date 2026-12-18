import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Pauses the tickers of [child] (through [TickerMode]) while the child is not
/// painted, and resumes them as soon as it is painted again.
///
/// Perpetual loops (a loading arc, a skeleton sheen) keep ticking, and keep
/// the app producing frames, even when nothing shows them: for example in a
/// list item kept alive after it scrolled out of view, which stays mounted
/// but is no longer painted. Wrap such a loop in this widget, *above* the
/// state that owns the animation controller, so the controller's ticker is
/// muted while the loop is invisible.
///
/// How it knows: the wrapper is its own repaint boundary. After each frame it
/// checks whether its layer is still part of the painted layer tree; when it
/// is not, it pauses the subtree and marks itself dirty, so the next time an
/// ancestor paints it again (the item scrolls back into view) its paint
/// method runs and the subtree resumes. While paused it schedules no frames.
class TickWhilePainted extends StatefulWidget {
  const TickWhilePainted({super.key, required this.child});

  final Widget child;

  @override
  State<TickWhilePainted> createState() => _TickWhilePaintedState();
}

class _TickWhilePaintedState extends State<TickWhilePainted> {
  bool _painted = true;

  void _onPaintedChanged(bool painted) {
    if (!mounted || painted == _painted) return;
    setState(() => _painted = painted);
  }

  @override
  Widget build(BuildContext context) {
    return _PaintProbe(
      onPaintedChanged: _onPaintedChanged,
      child: TickerMode(enabled: _painted, child: widget.child),
    );
  }
}

class _PaintProbe extends SingleChildRenderObjectWidget {
  const _PaintProbe({required this.onPaintedChanged, required super.child});

  final ValueChanged<bool> onPaintedChanged;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPaintProbe(onPaintedChanged: onPaintedChanged);

  @override
  void updateRenderObject(BuildContext context, _RenderPaintProbe renderObject) {
    renderObject.onPaintedChanged = onPaintedChanged;
  }
}

class _RenderPaintProbe extends RenderProxyBox {
  _RenderPaintProbe({required this.onPaintedChanged});

  ValueChanged<bool> onPaintedChanged;

  /// Whether the subtree was part of the painted layer tree at the last check.
  bool _painted = true;
  bool _checkScheduled = false;

  @override
  bool get isRepaintBoundary => true;

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    if (!_painted) {
      _painted = true;
      _reportPainted();
    }
    _scheduleCheck();
  }

  // Kept-alive list items are detached and re-attached when they move out
  // of view: look again once the frame is done.
  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _scheduleCheck();
  }

  /// Checks after the current frame. Adding a post-frame callback does not
  /// request a frame: while the subtree animates, frames come anyway; when it
  /// is idle, the check simply waits for the next frame.
  void _scheduleCheck() {
    if (_checkScheduled) return;
    _checkScheduled = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      // Detached for good: nothing to watch (a later attach checks again).
      if (!attached) return;
      final bool painted = layer?.attached ?? false;
      if (painted) {
        _scheduleCheck();
        return;
      }
      if (!_painted) return;
      _painted = false;
      // Stay dirty, so that being painted again runs [paint] (instead of
      // the old layer being reused) and the subtree resumes.
      if (layer != null) markNeedsPaint();
      onPaintedChanged(false);
    }, debugLabel: 'TickWhilePainted.check');
  }

  /// Called from [paint], where rebuilding is not allowed: reports once the
  /// frame is done (the rebuild then schedules the next frame).
  void _reportPainted() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (attached && _painted) onPaintedChanged(true);
    }, debugLabel: 'TickWhilePainted.resume');
  }
}
