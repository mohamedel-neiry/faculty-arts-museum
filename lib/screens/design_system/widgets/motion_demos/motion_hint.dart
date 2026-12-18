import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_tokens.dart';
import '../../../../theme/museum_colors.dart';

/// A short muted explanation under a motion sample, led by a small icon.
class MotionHint extends StatelessWidget {
  const MotionHint({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final MuseumColors colors = MuseumColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(top: AppSpacing.xxs),
          child: ExcludeSemantics(child: Icon(icon, size: 18, color: colors.mutedText)),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.mutedText)),
        ),
      ],
    );
  }
}
