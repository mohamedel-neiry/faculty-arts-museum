import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../services/collection_search.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/collection/source_text.dart';
import 'choice_pill.dart';
import 'collection_facets.dart';

/// The row of proposed categories with their counts ("All" first).
/// Scrolls sideways on mobile; wraps on larger windows.
class CategoryChipsRow extends StatelessWidget {
  const CategoryChipsRow({super.key, required this.facets, required this.selected, required this.onSelected});

  final CollectionFacets facets;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final bool mobile = WindowClass.of(context).isMobile;
    final List<Widget> chips = [
      ChoicePill(
        key: const ValueKey('category-chip-all'),
        label: l10n.collectionFilterAll,
        count: facets.total,
        selected: selected == null,
        onTap: () => onSelected(null),
      ),
      for (final FacetOption option in facets.categories)
        ChoicePill(
          key: ValueKey('category-chip-${option.value}'),
          label: option.label,
          count: option.count,
          selected: selected == option.value,
          onTap: () => onSelected(selected == option.value ? null : option.value),
        ),
    ];

    final Widget label = Tooltip(
      message: l10n.categoriesProposedNote,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(l10n.collectionCategoriesLabel, style: AppTypography.eyebrow(context))),
          const SizedBox(width: AppSpacing.xs),
          Icon(Icons.info_outline, size: 14, color: colors.accentGold),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        label,
        const SizedBox(height: AppSpacing.smd),
        if (mobile)
          SizedBox(
            height: AppTargets.minTouch,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: chips.length,
              separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) => chips[index],
            ),
          )
        else
          Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: chips),
      ],
    );
  }
}

/// One active filter shown as a removable chip.
class ActiveFilter {
  const ActiveFilter({required this.id, required this.label, required this.onRemove, this.source = false});

  final String id;
  final String label;
  final bool source;
  final VoidCallback onRemove;
}

/// The active filters with a remove button each, and "Clear all".
class ActiveFiltersBar extends StatelessWidget {
  const ActiveFiltersBar({super.key, required this.filters, required this.onClearAll});

  final List<ActiveFilter> filters;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: l10n.collectionActiveFilters,
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final ActiveFilter filter in filters)
            Container(
              key: ValueKey('active-filter-${filter.id}'),
              constraints: const BoxConstraints(minHeight: AppTargets.minTouch),
              padding: const EdgeInsetsDirectional.only(start: AppSpacing.md),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(AppRadii.pill),
                border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.35)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: filter.source
                        ? SourceText(
                            filter.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge,
                          )
                        : Text(
                            filter.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge,
                          ),
                  ),
                  IconButton(
                    key: ValueKey('remove-filter-${filter.id}'),
                    icon: const Icon(Icons.close, size: 16),
                    tooltip: l10n.collectionRemoveFilter(filter.label),
                    onPressed: filter.onRemove,
                  ),
                ],
              ),
            ),
          TextButton.icon(
            key: const ValueKey('clear-all-filters'),
            style: TextButton.styleFrom(minimumSize: const Size(0, AppTargets.minTouch)),
            onPressed: onClearAll,
            icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
            label: Text(l10n.collectionClearAll),
          ),
        ],
      ),
    );
  }
}

/// Builds the [ActiveFilter]s of [query].
List<ActiveFilter> activeFiltersOf({
  required AppLocalizations l10n,
  required CollectionFacets facets,
  required CollectionQuery query,
  required ValueChanged<CollectionQuery> onChanged,
}) {
  String labelOf(List<FacetOption> options, String value) => CollectionFacets.find(options, value)?.label ?? value;
  bool sourceOf(List<FacetOption> options, String value) => CollectionFacets.find(options, value)?.source ?? false;
  return [
    if (query.hasText)
      ActiveFilter(
        id: 'text',
        label: query.scope == SearchScope.all
            ? l10n.collectionSearchChip(query.text.trim())
            : l10n.srchChipInScope(query.text.trim(), CollectionFacets.scopeLabel(l10n, query.scope)),
        onRemove: () => onChanged(query.copyWith(text: '')),
      ),
    if (query.categoryKey case final String key)
      ActiveFilter(
        id: 'category',
        label: labelOf(facets.categories, key),
        onRemove: () => onChanged(query.copyWith(categoryKey: () => null)),
      ),
    if (query.museumId case final String id)
      ActiveFilter(
        id: 'museum',
        label: labelOf(facets.museums, id),
        source: sourceOf(facets.museums, id),
        onRemove: () => onChanged(query.copyWith(museumId: () => null)),
      ),
    if (query.cityId case final String id)
      ActiveFilter(
        id: 'city',
        label: labelOf(facets.cities, id),
        source: sourceOf(facets.cities, id),
        onRemove: () => onChanged(query.copyWith(cityId: () => null)),
      ),
    if (query.periodKey case final String key)
      ActiveFilter(
        id: 'period',
        label: labelOf(facets.periods, key),
        onRemove: () => onChanged(query.copyWith(periodKey: () => null)),
      ),
    if (query.dynasty case final int dynasty)
      ActiveFilter(
        id: 'dynasty',
        label: l10n.srchDynastyLabel(dynasty),
        onRemove: () => onChanged(query.copyWith(dynasty: () => null)),
      ),
  ];
}
