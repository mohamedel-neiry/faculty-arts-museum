import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../models/museum_collection.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/glass_theme.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/glass/glass_card.dart';
import 'home_data.dart';

/// A quiet glass band with four figures computed from the collection,
/// separated by hairlines (a row on wide windows, two rows on phones).
class HomeStatisticsBand extends StatelessWidget {
  const HomeStatisticsBand({super.key, required this.collection});

  final MuseumCollection collection;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final ThemeData theme = Theme.of(context);
    final bool mobile = WindowClass.of(context).isMobile;
    final HomeStatistics stats = HomeStatistics.of(collection);

    final List<Widget> figures = [
      _Figure(
        key: const ValueKey('home-stat-artifacts'),
        value: stats.artifacts,
        label: l10n.homeStatArtifacts(stats.artifacts),
      ),
      _Figure(
        key: const ValueKey('home-stat-museums'),
        value: stats.museums,
        label: l10n.homeStatMuseums(stats.museums),
      ),
      _Figure(key: const ValueKey('home-stat-cities'), value: stats.cities, label: l10n.homeStatCities(stats.cities)),
      _Figure(
        key: const ValueKey('home-stat-categories'),
        value: stats.categories,
        label: l10n.homeStatCategories(stats.categories),
      ),
    ];

    Widget vertical() => Container(width: 1, height: 64, color: colors.hairline);

    final Widget grid = mobile
        ? Column(
            children: [
              Row(
                children: [
                  Expanded(child: figures[0]),
                  vertical(),
                  Expanded(child: figures[1]),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Container(height: 1, color: colors.hairline),
              ),
              Row(
                children: [
                  Expanded(child: figures[2]),
                  vertical(),
                  Expanded(child: figures[3]),
                ],
              ),
            ],
          )
        : Row(
            children: [
              for (int i = 0; i < figures.length; i++) ...[if (i > 0) vertical(), Expanded(child: figures[i])],
            ],
          );

    return Semantics(
      container: true,
      label: l10n.homeStatsTitle,
      child: GlassCard(
        level: GlassLevel.subtle,
        padding: EdgeInsets.symmetric(
          horizontal: mobile ? AppSpacing.md : AppSpacing.xl,
          vertical: mobile ? AppSpacing.lg : AppSpacing.xl,
        ),
        child: Column(
          children: [
            grid,
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.homeStatsNote,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({super.key, required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final bool mobile = WindowClass.of(context).isMobile;
    final TextStyle numeral = AppTypography.tabular(
      AppTypography.withWeight(
        (mobile ? theme.textTheme.displaySmall : theme.textTheme.displayMedium)!,
        FontWeight.w300,
      ),
    ).copyWith(color: theme.colorScheme.onSurface, height: 1.1);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$value', style: numeral, textDirection: TextDirection.ltr),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: theme.textTheme.labelLarge?.copyWith(color: colors.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}
