import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../theme/app_typography.dart';
import '../../theme/museum_colors.dart';

/// Section heading: a gold eyebrow (optional number, hairline, label), the
/// title and an optional subtitle (DESIGN_SYSTEM.md §7.12).
class GlassSectionHeader extends StatelessWidget {
  const GlassSectionHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.index,
    this.subtitle,
    this.trailing,
    this.large = false,
  });

  final String title;
  final String? eyebrow;

  /// Section number shown before the hairline, e.g. "01".
  final String? index;
  final String? subtitle;

  /// An action aligned with the title on the end side.
  final Widget? trailing;

  /// Page-level heading (larger title).
  final bool large;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final MuseumColors colors = MuseumColors.of(context);
    final TextStyle eyebrowStyle = AppTypography.eyebrow(context);
    final bool compact = MediaQuery.sizeOf(context).width < AppBreakpoints.tablet;
    final TextStyle? titleStyle = large
        ? (compact ? textTheme.headlineMedium : textTheme.displaySmall)
        : (compact ? textTheme.headlineSmall : textTheme.headlineMedium);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (eyebrow != null || index != null) ...[
          Row(
            children: [
              if (index != null) Text(index!, style: AppTypography.tabular(eyebrowStyle)),
              if (index != null) ...[
                const SizedBox(width: AppSpacing.sm),
                SizedBox(
                  width: 28,
                  height: 1,
                  child: ColoredBox(color: colors.accentGold.withValues(alpha: 0.6)),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              if (eyebrow != null) Flexible(child: Text(eyebrow!, style: eyebrowStyle)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: Semantics(header: true, child: Text(title, style: titleStyle))),
            if (trailing != null) ...[const SizedBox(width: AppSpacing.md), trailing!],
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpacing.sm),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppBreakpoints.readableWidth),
            child: Text(subtitle!, style: textTheme.bodyLarge?.copyWith(color: colors.mutedText)),
          ),
        ],
      ],
    );
  }
}
