import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../theme/app_typography.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import 'glass_card.dart';

/// A metric card for the dashboard (Phase 5): an icon, a large value and
/// its label. Values are always computed from real data by the caller;
/// the card never invents figures.
class GlassDashboardCard extends StatelessWidget {
  const GlassDashboardCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.caption,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? caption;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final GlassTheme glass = GlassTheme.of(context);
    return GlassCard(
      onTap: onTap,
      semanticLabel: '$label: $value',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: glass.fillFor(GlassLevel.subtle),
              borderRadius: BorderRadius.circular(AppRadii.smd),
              border: Border.all(color: glass.edge),
            ),
            child: SizedBox.square(
              dimension: 40,
              child: ExcludeSemantics(child: Icon(icon, size: 20, color: colors.accentGold)),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ExcludeSemantics(
            child: Text(
              value,
              style: AppTypography.tabular(
                AppTypography.withWeight(theme.textTheme.displaySmall!, FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          ExcludeSemantics(child: Text(label, style: theme.textTheme.titleSmall)),
          if (caption != null)
            Text(caption!, style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText)),
        ],
      ),
    );
  }
}
