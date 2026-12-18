import 'package:material_ui/material_ui.dart';

import '../../theme/museum_colors.dart';

/// A visible keyboard-focus ring drawn just outside [child]
/// (2 px, in the theme's focus colour, with a small gap).
///
/// It is shown only while keyboard navigation is in use, so mouse and
/// touch users never see it, and keyboard users always do. It follows
/// [FocusManager.highlightMode] live: pressing Tab after using the mouse
/// shows the ring on the focused control at once.
class FocusRing extends StatefulWidget {
  const FocusRing({
    super.key,
    required this.focused,
    required this.borderRadius,
    required this.child,
    this.gap = 3,
  });

  final bool focused;
  final BorderRadiusGeometry borderRadius;
  final double gap;
  final Widget child;

  @override
  State<FocusRing> createState() => _FocusRingState();
}

class _FocusRingState extends State<FocusRing> {
  FocusHighlightMode _mode = FocusManager.instance.highlightMode;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightModeChanged);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightModeChanged);
    super.dispose();
  }

  void _onHighlightModeChanged(FocusHighlightMode mode) {
    if (mounted && mode != _mode) setState(() => _mode = mode);
  }

  @override
  Widget build(BuildContext context) {
    final bool keyboard = _mode == FocusHighlightMode.traditional;
    return CustomPaint(
      foregroundPainter: widget.focused && keyboard
          ? _FocusRingPainter(
              color: MuseumColors.of(context).focusRing,
              borderRadius: widget.borderRadius.resolve(Directionality.of(context)),
              gap: widget.gap,
            )
          : null,
      child: widget.child,
    );
  }
}

class _FocusRingPainter extends CustomPainter {
  const _FocusRingPainter({required this.color, required this.borderRadius, required this.gap});

  final Color color;
  final BorderRadius borderRadius;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect rrect = borderRadius.toRRect(Offset.zero & size).inflate(gap + 1);
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_FocusRingPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.borderRadius != borderRadius || oldDelegate.gap != gap;
}
