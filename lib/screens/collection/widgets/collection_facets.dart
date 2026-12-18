import '../../../localization/collection_labels.dart';
import '../../../localization/generated/app_localizations.dart';
import '../../../models/artifact.dart';
import '../../../models/museum_collection.dart';
import '../../../services/collection_search.dart';

/// One choice of a filter, with the number of artifacts it holds in the
/// whole collection (computed, never typed in).
class FacetOption {
  const FacetOption({required this.value, required this.label, required this.count, this.source = false});

  /// The URL value (category key, museum ID, city ID, period key or dynasty number).
  final String value;
  final String label;
  final int count;

  /// Whether [label] is verbatim Arabic catalogue text (museum, city).
  final bool source;
}

/// The filter choices of the collection, computed from the loaded data.
///
/// Only metadata the catalogue actually holds is offered, and only values
/// that occur: the proposed category, the holding museum and current city
/// (references from the catalogue text), the derived period and the dynasty
/// numbers parsed from the "period / dynasty" field. Free-text fields
/// (materials, provenance, dimensions) are searchable but not turned into
/// filters, since grouping them would mean classifying the text.
class CollectionFacets {
  CollectionFacets._({
    required this.total,
    required this.categories,
    required this.museums,
    required this.cities,
    required this.periods,
    required this.dynasties,
  });

  factory CollectionFacets.of(MuseumCollection collection, AppLocalizations l10n) {
    int count(bool Function(Artifact) test) => collection.artifacts.where(test).length;
    final List<int> dynasties = {for (final Artifact a in collection.artifacts) ...a.derived.dynasties}.toList()
      ..sort();
    return CollectionFacets._(
      total: collection.artifacts.length,
      categories: [
        for (final MuseumCategory c in collection.categories)
          FacetOption(value: c.key, label: l10n.categoryName(c), count: collection.countInCategory(c.id)),
      ],
      museums: [
        for (final Museum m in collection.museums)
          if (count((a) => a.museumId == m.id) > 0)
            FacetOption(value: m.id, label: m.nameAr, count: count((a) => a.museumId == m.id), source: true),
      ],
      cities: [
        for (final City c in collection.cities)
          if (count((a) => a.cityId == c.id) > 0)
            FacetOption(value: c.id, label: c.nameAr, count: count((a) => a.cityId == c.id), source: true),
      ],
      // Only periods that occur in the collection, in chronological order.
      periods: [
        for (final String key in CollectionLabels.periodKeys)
          if (count((a) => a.derived.periodKey == key) > 0 && l10n.periodLabel(key) != null)
            FacetOption(value: key, label: l10n.periodLabel(key)!, count: count((a) => a.derived.periodKey == key)),
      ],
      // Dynasty numbers that occur, in ascending order.
      dynasties: [
        for (final int d in dynasties)
          FacetOption(
            value: '$d',
            label: l10n.srchDynastyLabel(d),
            count: count((a) => a.derived.dynasties.contains(d)),
          ),
      ],
    );
  }

  final int total;
  final List<FacetOption> categories;
  final List<FacetOption> museums;
  final List<FacetOption> cities;
  final List<FacetOption> periods;
  final List<FacetOption> dynasties;

  static String sortLabel(AppLocalizations l10n, CollectionSort sort) => switch (sort) {
    CollectionSort.catalogue => l10n.collectionSortCatalogue,
    CollectionSort.relevance => l10n.srchSortRelevance,
    CollectionSort.name => l10n.collectionSortName,
    CollectionSort.oldest => l10n.collectionSortOldest,
    CollectionSort.newest => l10n.collectionSortNewest,
  };

  static String scopeLabel(AppLocalizations l10n, SearchScope scope) => switch (scope) {
    SearchScope.all => l10n.srchScopeAll,
    SearchScope.name => l10n.srchScopeName,
    SearchScope.description => l10n.srchScopeDescription,
    SearchScope.materials => l10n.srchScopeMaterials,
  };

  /// Number of active filters (search text included).
  static int activeCount(CollectionQuery query) => [
    query.hasText,
    query.categoryKey != null,
    query.museumId != null,
    query.cityId != null,
    query.periodKey != null,
    query.dynasty != null,
  ].where((active) => active).length;

  static FacetOption? find(List<FacetOption> options, String? value) {
    for (final FacetOption option in options) {
      if (option.value == value) return option;
    }
    return null;
  }
}
