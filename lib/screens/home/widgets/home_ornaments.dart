import 'package:material_ui/material_ui.dart';

import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/museum_colors.dart';

/// A small hairline arched niche (one or more stepped outlines), used as a
/// quiet architectural mark on tiles and panels. Decorative only.
class ArchOutline extends StatelessWidget {
  const ArchOutline({super.key, required this.width, required this.height, required this.color, this.steps = 1});

  final double width;
  final double height;
  final Color color;
  final int steps;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: CustomPaint(
          painter: _ArchOutlinePainter(color: color, steps: steps),
        ),
      ),
    );
  }
}

class _ArchOutlinePainter extends CustomPainter {
  const _ArchOutlinePainter({required this.color, required this.steps});

  final Color color;
  final int steps;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final double inset = size.width * 0.14;
    for (int i = 0; i < steps; i++) {
      final Rect r = Rect.fromLTRB(i * inset, i * inset, size.width - i * inset, size.height);
      if (r.width <= 0) break;
      final double radius = r.width / 2;
      canvas.drawPath(
        Path()
          ..moveTo(r.left, r.bottom)
          ..lineTo(r.left, r.top + radius)
          ..arcToPoint(Offset(r.right, r.top + radius), radius: Radius.circular(radius))
          ..lineTo(r.right, r.bottom),
        stroke,
      );
    }
  }

  @override
  bool shouldRepaint(_ArchOutlinePainter old) => old.color != color || old.steps != steps;
}

/// A small pill label in hairline gold: marks proposed data or placeholder
/// content so it is never mistaken for approved material. Needs a bounded
/// width (wrap it in [Flexible] inside a row).
class ProposedTag extends StatelessWidget {
  const ProposedTag({super.key, required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final MuseumColors colors = MuseumColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.smd, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: colors.accentGold.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: colors.accentGold), const SizedBox(width: AppSpacing.xs)],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.eyebrow(context).copyWith(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}
