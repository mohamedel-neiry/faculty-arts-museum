import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../models/museum_collection.dart';
import '../../../providers/collection_providers.dart';
import '../../../services/collection_search.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/glass_theme.dart';
import '../../../widgets/glass/glass_button.dart';
import '../../../widgets/glass/glass_container.dart';
import '../../../widgets/glass/glass_icon_button.dart';
import '../../../widgets/glass/glass_search_field.dart';
import 'collection_facets.dart';
import 'filter_menu.dart';
import 'filter_sheet.dart';

/// The glass toolbar of the collection: search, filters, sort and layout.
///
/// Laptop and desktop show every control inline (search scope and sort
/// beside the field, the filters below it); mobile and tablet show the
/// search field, a "Filter and sort" button opening a sheet, and the layout
/// toggle. When the page shows a filter sidebar ([showFilters] false), only
/// the search field and the layout toggle remain.
class CollectionToolbar extends StatelessWidget {
  const CollectionToolbar({
    super.key,
    required this.collection,
    required this.facets,
    required this.query,
    required this.searchController,
    required this.onSearchChanged,
    required this.onQueryChanged,
    this.showFilters = true,
  });

  final MuseumCollection collection;
  final CollectionFacets facets;
  final CollectionQuery query;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<CollectionQuery> onQueryChanged;

  /// False when a filter sidebar beside the results holds the filters and sort.
  final bool showFilters;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WindowClass window = WindowClass.of(context);
    final Widget search = GlassSearchField(
      key: const ValueKey('collection-search'),
      controller: searchController,
      hintText: l10n.srchHint,
      onChanged: onSearchChanged,
      onSubmitted: onSearchChanged,
    );

    final Widget content;
    if (window.isWide && !showFilters) {
      content = Row(
        children: [
          Expanded(child: search),
          const SizedBox(width: AppSpacing.md),
          const CollectionLayoutToggle(),
        ],
      );
    } else if (window.isWide) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _WideSearchRow(search: search, query: query, onQueryChanged: onQueryChanged),
          const SizedBox(height: AppSpacing.smd),
          _WideFacetRow(facets: facets, query: query, onQueryChanged: onQueryChanged),
        ],
      );
    } else {
      content = _CompactToolbar(
        search: search,
        collection: collection,
        query: query,
        onQueryChanged: onQueryChanged,
      );
    }

    return GlassContainer(
      material: GlassMaterial.liquid,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      padding: EdgeInsets.all(window.isMobile ? AppSpacing.smd : AppSpacing.md),
      child: content,
    );
  }
}

/// Wide layout, first row: search field, search scope, sort and layout toggle.
class _WideSearchRow extends StatelessWidget {
  const _WideSearchRow({required this.search, required this.query, required this.onQueryChanged});

  final Widget search;
  final CollectionQuery query;
  final ValueChanged<CollectionQuery> onQueryChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Widget scope = FilterMenu(
      id: 'scope',
      label: l10n.srchScopeLabel,
      value: query.scope.name,
      entries: [
        for (final SearchScope s in SearchScope.values)
          FilterMenuEntry(value: s.name, label: CollectionFacets.scopeLabel(l10n, s)),
      ],
      onChanged: (value) => onQueryChanged(query.copyWith(scope: SearchScope.fromName(value))),
    );
    final Widget sort = FilterMenu(
      id: 'sort',
      label: l10n.collectionFilterSort,
      value: query.sort.name,
      entries: [
        for (final CollectionSort s in CollectionSort.values)
          FilterMenuEntry(value: s.name, label: CollectionFacets.sortLabel(l10n, s)),
      ],
      onChanged: (value) => onQueryChanged(query.copyWith(sort: CollectionSort.fromName(value))),
    );
    return Row(
      children: [
        Expanded(child: search),
        const SizedBox(width: AppSpacing.md),
        SizedBox(width: 180, child: scope),
        const SizedBox(width: AppSpacing.md),
        SizedBox(width: 200, child: sort),
        const SizedBox(width: AppSpacing.md),
        const CollectionLayoutToggle(),
      ],
    );
  }
}

/// Wide layout, second row: one menu per facet (category, museum, city, period, dynasty).
class _WideFacetRow extends StatelessWidget {
  const _WideFacetRow({required this.facets, required this.query, required this.onQueryChanged});

  final CollectionFacets facets;
  final CollectionQuery query;
  final ValueChanged<CollectionQuery> onQueryChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    List<FilterMenuEntry> entries(List<FacetOption> options) => [
      FilterMenuEntry(value: null, label: l10n.collectionFilterAll),
      for (final FacetOption o in options)
        FilterMenuEntry(value: o.value, label: o.label, count: o.count, source: o.source),
    ];

    return Row(
      children: [
        Expanded(
          child: FilterMenu(
            id: 'category',
            label: l10n.collectionFilterCategory,
            value: query.categoryKey,
            entries: entries(facets.categories),
            onChanged: (v) => onQueryChanged(query.copyWith(categoryKey: () => v)),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: FilterMenu(
            id: 'museum',
            label: l10n.collectionFilterMuseum,
            value: query.museumId,
            entries: entries(facets.museums),
            onChanged: (v) => onQueryChanged(query.copyWith(museumId: () => v)),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: FilterMenu(
            id: 'city',
            label: l10n.collectionFilterCity,
            value: query.cityId,
            entries: entries(facets.cities),
            onChanged: (v) => onQueryChanged(query.copyWith(cityId: () => v)),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: FilterMenu(
            id: 'period',
            label: l10n.collectionFilterPeriod,
            value: query.periodKey,
            entries: entries(facets.periods),
            onChanged: (v) => onQueryChanged(query.copyWith(periodKey: () => v)),
          ),
        ),
        if (facets.dynasties.isNotEmpty) ...[
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: FilterMenu(
              id: 'dynasty',
              label: l10n.srchFilterDynasty,
              value: query.dynasty?.toString(),
              entries: entries(facets.dynasties),
              onChanged: (v) => onQueryChanged(query.copyWith(dynasty: () => int.tryParse(v ?? ''))),
            ),
          ),
        ],
      ],
    );
  }
}

/// Mobile and tablet layout: search field, then the "Filter and sort" button and layout toggle.
class _CompactToolbar extends StatelessWidget {
  const _CompactToolbar({
    required this.search,
    required this.collection,
    required this.query,
    required this.onQueryChanged,
  });

  final Widget search;
  final MuseumCollection collection;
  final CollectionQuery query;
  final ValueChanged<CollectionQuery> onQueryChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int active = CollectionFacets.activeCount(query) - (query.hasText ? 1 : 0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        search,
        const SizedBox(height: AppSpacing.smd),
        Row(
          children: [
            Expanded(
              child: GlassButton(
                key: const ValueKey('open-filters'),
                label: l10n.collectionFiltersButton(active),
                icon: Icons.tune,
                variant: GlassButtonVariant.secondary,
                expand: true,
                onPressed: () async {
                  final CollectionQuery? result = await showCollectionFilterSheet(
                    context,
                    collection: collection,
                    query: query,
                  );
                  if (result != null) onQueryChanged(result.copyWith(text: query.text));
                },
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            const CollectionLayoutToggle(),
          ],
        ),
      ],
    );
  }
}

/// Grid / list switch (remembered in the browser).
class CollectionLayoutToggle extends ConsumerWidget {
  const CollectionLayoutToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CollectionLayout layout = ref.watch(collectionLayoutProvider);
    return Semantics(
      container: true,
      label: l10n.collectionLayoutLabel,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlassIconButton(
            key: const ValueKey('layout-grid'),
            icon: Icons.grid_view_outlined,
            selectedIcon: Icons.grid_view_rounded,
            selected: layout == CollectionLayout.grid,
            tooltip: l10n.collectionLayoutGrid,
            onPressed: () => ref.read(collectionLayoutProvider.notifier).set(CollectionLayout.grid),
          ),
          const SizedBox(width: AppSpacing.xs),
          GlassIconButton(
            key: const ValueKey('layout-list'),
            icon: Icons.view_agenda_outlined,
            selectedIcon: Icons.view_agenda,
            selected: layout == CollectionLayout.list,
            tooltip: l10n.collectionLayoutList,
            onPressed: () => ref.read(collectionLayoutProvider.notifier).set(CollectionLayout.list),
          ),
        ],
      ),
    );
  }
}
