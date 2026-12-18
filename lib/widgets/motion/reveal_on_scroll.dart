import 'package:material_ui/material_ui.dart';

import 'entrance.dart';

/// Plays an [Entrance] the first time its child scrolls into view.
///
/// Outside a scrollable it plays immediately. The content is laid out and
/// readable by assistive technology before it is revealed.
class RevealOnScroll extends StatefulWidget {
  const RevealOnScroll({super.key, required this.child, this.index = 0, this.threshold = 0.9});

  final Widget child;

  /// Stagger index passed to [Entrance].
  final int index;

  /// Fraction of the viewport height the top of the child must pass.
  final double threshold;

  @override
  State<RevealOnScroll> createState() => _RevealOnScrollState();
}

class _RevealOnScrollState extends State<RevealOnScroll> {
  ScrollPosition? _position;
  bool _revealed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ScrollPosition? position = Scrollable.maybeOf(context)?.position;
    if (position != _position) {
      _position?.removeListener(_scheduleCheck);
      _position = position;
      _position?.addListener(_scheduleCheck);
    }
    _scheduleCheck();
  }

  bool _checkScheduled = false;

  /// The scroll position notifies before the new layout, when this widget
  /// still reports its old place: measure after the frame instead (once per
  /// frame however many scroll updates arrive). A frame is requested so the
  /// check also runs after a single jump.
  void _scheduleCheck() {
    if (_revealed || _checkScheduled) return;
    _checkScheduled = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _checkScheduled = false;
        _check();
      })
      ..ensureVisualUpdate();
  }

  void _check() {
    if (_revealed || !mounted) return;
    final RenderObject? box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return;
    final double top = box.localToGlobal(Offset.zero).dy;
    final double viewport = MediaQuery.sizeOf(context).height;
    if (_position == null || top < viewport * widget.threshold) {
      setState(() => _revealed = true);
      _position?.removeListener(_scheduleCheck);
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_scheduleCheck);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Entrance(play: _revealed, index: widget.index, child: widget.child);
  }
}
