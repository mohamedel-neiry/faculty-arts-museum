import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../services/collection_search.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import 'choice_pill.dart';
import 'collection_facets.dart';

/// Every filter of the collection as sections of pills: search scope,
/// category, museum, city, period, dynasty and sort.
///
/// Used by the mobile filter sheet (on a draft applied with "Show N
/// results") and by the persistent sidebar of wide Explore layouts (applied
/// at once). [keyPrefix] keeps widget keys distinct (`sheet-museum-m01`,
/// `sidebar-museum-m01`).
class CollectionFilterPanel extends StatelessWidget {
  const CollectionFilterPanel({
    super.key,
    required this.facets,
    required this.query,
    required this.onChanged,
    required this.keyPrefix,
    this.showScope = true,
  });

  final CollectionFacets facets;
  final CollectionQuery query;
  final ValueChanged<CollectionQuery> onChanged;
  final String keyPrefix;

  /// Whether the "Search in" section is shown.
  final bool showScope;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    Widget section(
      String id,
      String title,
      List<FacetOption> options,
      String? value,
      ValueChanged<ValueGetter<String?>> onPick,
    ) {
      if (options.isEmpty) return const SizedBox.shrink();
      return FilterPanelSection(
        key: ValueKey('$keyPrefix-section-$id'),
        title: title,
        children: [
          ChoicePill(
            key: ValueKey('$keyPrefix-$id-all'),
            label: l10n.collectionFilterAll,
            selected: value == null,
            onTap: () => onPick(() => null),
          ),
          for (final FacetOption option in options)
            ChoicePill(
              key: ValueKey('$keyPrefix-$id-${option.value}'),
              label: option.label,
              source: option.source,
              count: option.count,
              selected: value == option.value,
              // A second tap on the chosen option removes the filter.
              onTap: () => onPick(() => value == option.value ? null : option.value),
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showScope)
          FilterPanelSection(
            key: ValueKey('$keyPrefix-section-scope'),
            title: l10n.srchScopeLabel,
            children: [
              for (final SearchScope scope in SearchScope.values)
                ChoicePill(
                  key: ValueKey('$keyPrefix-scope-${scope.name}'),
                  label: CollectionFacets.scopeLabel(l10n, scope),
                  selected: query.scope == scope,
                  onTap: () => onChanged(query.copyWith(scope: scope)),
                ),
            ],
          ),
        section(
          'category',
          l10n.collectionFilterCategory,
          facets.categories,
          query.categoryKey,
          (v) => onChanged(query.copyWith(categoryKey: v)),
        ),
        section(
          'museum',
          l10n.collectionFilterMuseum,
          facets.museums,
          query.museumId,
          (v) => onChanged(query.copyWith(museumId: v)),
        ),
        section(
          'city',
          l10n.collectionFilterCity,
          facets.cities,
          query.cityId,
          (v) => onChanged(query.copyWith(cityId: v)),
        ),
        section(
          'period',
          l10n.collectionFilterPeriod,
          facets.periods,
          query.periodKey,
          (v) => onChanged(query.copyWith(periodKey: v)),
        ),
        section(
          'dynasty',
          l10n.srchFilterDynasty,
          facets.dynasties,
          query.dynasty?.toString(),
          (v) => onChanged(query.copyWith(dynasty: () => int.tryParse(v() ?? ''))),
        ),
        FilterPanelSection(
          key: ValueKey('$keyPrefix-section-sort'),
          title: l10n.collectionFilterSort,
          last: true,
          children: [
            for (final CollectionSort sort in CollectionSort.values)
              ChoicePill(
                key: ValueKey('$keyPrefix-sort-${sort.name}'),
                label: CollectionFacets.sortLabel(l10n, sort),
                selected: query.sort == sort,
                onTap: () => onChanged(query.copyWith(sort: sort)),
              ),
          ],
        ),
      ],
    );
  }
}

/// A titled group of pills in a filter panel.
class FilterPanelSection extends StatelessWidget {
  const FilterPanelSection({super.key, required this.title, required this.children, this.last = false});

  final String title;
  final List<Widget> children;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: last ? 0 : AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(header: true, child: Text(title, style: AppTypography.eyebrow(context))),
          const SizedBox(height: AppSpacing.smd),
          Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: children),
        ],
      ),
    );
  }
}
