import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../theme/app_motion.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/collection/source_text.dart';

/// A selectable pill (category chips, filter options, search suggestions).
///
/// [source] lays the label out as verbatim Arabic catalogue text
/// ([SourceText]); [count] is a number computed from the collection.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.count,
    this.source = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onTap;
  final bool selected;
  final int? count;
  final bool source;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Color foreground = selected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface;
    final TextStyle style = AppTypography.withWeight(
      theme.textTheme.labelLarge!,
      selected ? FontWeight.w600 : FontWeight.w500,
    ).copyWith(color: foreground);
    final BorderRadius radius = BorderRadius.circular(AppRadii.pill);
    final String semantic = count == null ? label : l10n.collectionOptionWithCount(label, l10n.artifactCount(count!));

    return Semantics(
      button: true,
      selected: selected,
      label: semantic,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: AnimatedContainer(
            duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.fast,
            curve: AppMotion.standard,
            constraints: const BoxConstraints(minHeight: AppTargets.minTouch),
            padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.md),
            decoration: BoxDecoration(
              color: selected ? theme.colorScheme.primary : theme.colorScheme.onSurface.withValues(alpha: 0.03),
              borderRadius: radius,
              border: Border.all(
                color: selected ? theme.colorScheme.primary : colors.mutedText.withValues(alpha: 0.28),
              ),
            ),
            // The label above already names this control; its visible content is
            // hidden from screen readers here, inside the InkWell, so the tap and focus
            // actions stay on the node.
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: selected ? foreground : colors.accentGold),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Flexible(
                    child: source
                        ? SourceText(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: style)
                        : Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
                  ),
                  if (count != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '$count',
                      style: AppTypography.tabular(theme.textTheme.labelMedium!)
                          .copyWith(color: selected ? foreground.withValues(alpha: 0.8) : colors.accentGold),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
