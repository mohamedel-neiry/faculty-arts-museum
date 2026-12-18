import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale;

import '../core/utils/arabic_normalizer.dart';
import '../localization/collection_labels.dart';
import '../localization/generated/app_localizations.dart';
import '../models/artifact.dart';
import '../models/museum_collection.dart';

/// Sort orders of the collection.
enum CollectionSort {
  /// PDF order (ART-0001 first).
  catalogue,

  /// Best match first: the name matches, then the description, then any
  /// other field; ties in catalogue order. Without search text this is
  /// catalogue order.
  relevance,

  /// By name (Arabic collation of the source name).
  name,

  /// Oldest first, from the derived date (undated artifacts last).
  oldest,

  /// Newest first (undated artifacts last).
  newest;

  static CollectionSort fromName(String? name) =>
      values.firstWhere((s) => s.name == name, orElse: () => CollectionSort.catalogue);
}

/// Which fields the search text is matched against.
enum SearchScope {
  /// Every searchable field (see [CollectionSearch.searchableText]).
  all,

  /// The artifact name only.
  name,

  /// The description only.
  description,

  /// The materials and techniques field only.
  materials;

  static SearchScope fromName(String? name) => values.firstWhere((s) => s.name == name, orElse: () => SearchScope.all);
}

/// The visitor's collection view: search text and scope, filters and sort.
/// Serialised to URL query parameters so filtered views can be shared.
@immutable
class CollectionQuery {
  const CollectionQuery({
    this.text = '',
    this.scope = SearchScope.all,
    this.categoryKey,
    this.museumId,
    this.cityId,
    this.periodKey,
    this.dynasty,
    this.sort = CollectionSort.catalogue,
  });

  factory CollectionQuery.fromQueryParameters(Map<String, String> params) => CollectionQuery(
    text: params[textParam] ?? '',
    scope: SearchScope.fromName(params[scopeParam]),
    categoryKey: _blankToNull(params[categoryParam]),
    museumId: _blankToNull(params[museumParam]),
    cityId: _blankToNull(params[cityParam]),
    periodKey: _blankToNull(params[periodParam]),
    dynasty: _positiveInt(params[dynastyParam]),
    sort: CollectionSort.fromName(params[sortParam]),
  );

  static const String textParam = 'q';
  static const String scopeParam = 'in';
  static const String categoryParam = 'category';
  static const String museumParam = 'museum';
  static const String cityParam = 'city';
  static const String periodParam = 'period';
  static const String dynastyParam = 'dynasty';
  static const String sortParam = 'sort';

  final String text;

  /// Fields the [text] is matched against.
  final SearchScope scope;
  final String? categoryKey;
  final String? museumId;
  final String? cityId;
  final String? periodKey;

  /// A dynasty number parsed from the catalogue's period/dynasty field.
  final int? dynasty;
  final CollectionSort sort;

  bool get hasText => text.trim().isNotEmpty;

  bool get hasFilters => hasText || hasFacets;

  /// A category, museum, city, period or dynasty is chosen (the search text aside).
  bool get hasFacets =>
      categoryKey != null || museumId != null || cityId != null || periodKey != null || dynasty != null;

  Map<String, String> toQueryParameters() => {
    if (hasText) textParam: text.trim(),
    if (scope != SearchScope.all) scopeParam: scope.name,
    categoryParam: ?categoryKey,
    museumParam: ?museumId,
    cityParam: ?cityId,
    periodParam: ?periodKey,
    if (dynasty case final int d) dynastyParam: '$d',
    if (sort != CollectionSort.catalogue) sortParam: sort.name,
  };

  CollectionQuery copyWith({
    String? text,
    SearchScope? scope,
    ValueGetter<String?>? categoryKey,
    ValueGetter<String?>? museumId,
    ValueGetter<String?>? cityId,
    ValueGetter<String?>? periodKey,
    ValueGetter<int?>? dynasty,
    CollectionSort? sort,
  }) => CollectionQuery(
    text: text ?? this.text,
    scope: scope ?? this.scope,
    categoryKey: categoryKey != null ? categoryKey() : this.categoryKey,
    museumId: museumId != null ? museumId() : this.museumId,
    cityId: cityId != null ? cityId() : this.cityId,
    periodKey: periodKey != null ? periodKey() : this.periodKey,
    dynasty: dynasty != null ? dynasty() : this.dynasty,
    sort: sort ?? this.sort,
  );

  /// Clears search text, scope and filters, keeping the sort order.
  CollectionQuery cleared() => CollectionQuery(sort: sort);

  /// Clears the filters (category, museum, city, period, dynasty), keeping
  /// the search text, its scope and the sort order.
  CollectionQuery withoutFacets() => CollectionQuery(text: text, scope: scope, sort: sort);

  @override
  bool operator ==(Object other) =>
      other is CollectionQuery &&
      other.text == text &&
      other.scope == scope &&
      other.categoryKey == categoryKey &&
      other.museumId == museumId &&
      other.cityId == cityId &&
      other.periodKey == periodKey &&
      other.dynasty == dynasty &&
      other.sort == sort;

  @override
  int get hashCode => Object.hash(text, scope, categoryKey, museumId, cityId, periodKey, dynasty, sort);

  @override
  String toString() => 'CollectionQuery(${toQueryParameters()})';

  static String? _blankToNull(String? value) => value == null || value.trim().isEmpty ? null : value.trim();

  static int? _positiveInt(String? value) {
    final int? parsed = int.tryParse(value?.trim() ?? '');
    return parsed != null && parsed > 0 ? parsed : null;
  }
}

/// Interface labels that make the collection searchable in both languages:
/// the proposed category names and the derived period and dynasty labels,
/// in Arabic and English. They come from the app's own localisation (never
/// from translated catalogue text), so an English visitor can type
/// "Deities" or "New Kingdom" and an Arabic one "الدولة الحديثة".
@immutable
class SearchVocabulary {
  const SearchVocabulary({this.categories = const {}, this.periods = const {}, this.dynasties = const {}});

  /// Both interface languages, for [collection].
  factory SearchVocabulary.bilingual(MuseumCollection collection) => _cache[collection] ??= _build(collection);

  static final Expando<SearchVocabulary> _cache = Expando<SearchVocabulary>('SearchVocabulary');

  static SearchVocabulary _build(MuseumCollection collection) {
    final List<AppLocalizations> languages = [
      lookupAppLocalizations(const Locale('ar')),
      lookupAppLocalizations(const Locale('en')),
    ];
    final Set<int> dynasties = {for (final Artifact a in collection.artifacts) ...a.derived.dynasties};
    return SearchVocabulary(
      categories: {
        for (final MuseumCategory c in collection.categories)
          c.id: {for (final AppLocalizations l in languages) l.categoryName(c)}.toList(),
      },
      periods: {
        for (final String key in CollectionLabels.periodKeys)
          key: {for (final AppLocalizations l in languages) ?l.periodLabel(key)}.toList(),
      },
      dynasties: {
        for (final int d in dynasties) d: {for (final AppLocalizations l in languages) l.srchDynastyLabel(d)}.toList(),
      },
    );
  }

  /// Category ID → its names.
  final Map<String, List<String>> categories;

  /// Period key → its labels.
  final Map<String, List<String>> periods;

  /// Dynasty number → its labels.
  final Map<int, List<String>> dynasties;

  /// The labels that describe [artifact].
  List<String> termsFor(Artifact artifact) => [
    ...?categories[artifact.categoryId],
    ...?periods[artifact.derived.periodKey],
    for (final int d in artifact.derived.dynasties) ...?dynasties[d],
  ];
}

/// Search, filtering and sorting of the collection (pure functions).
///
/// Search covers the name and description, museum (every spelling), city,
/// museum number, period and dynasty, date, materials and provenance, the
/// permanent ID, and the Arabic and English names of the proposed category
/// and the derived period ([SearchVocabulary]). Arabic matching ignores
/// diacritics, tatweel and hamza / taa marbuta / alef maqsura variants
/// (spec §8). Nothing is searched that the catalogue does not hold.
abstract final class CollectionSearch {
  static List<Artifact> apply(MuseumCollection collection, CollectionQuery query) {
    final MuseumCategory? category = collection.categoryByKey(query.categoryKey);
    final List<Artifact> result = [
      for (final Artifact a in collection.artifacts)
        if ((query.categoryKey == null || a.categoryId == category?.id) &&
            (query.museumId == null || a.museumId == query.museumId) &&
            (query.cityId == null || a.cityId == query.cityId) &&
            (query.periodKey == null || a.derived.periodKey == query.periodKey) &&
            (query.dynasty == null || a.derived.dynasties.contains(query.dynasty)) &&
            matchesText(collection, a, query.text, scope: query.scope))
          a,
    ];
    if (query.sort == CollectionSort.relevance) return rank(collection, result, query.text);
    return sort(result, query.sort);
  }

  static bool matchesText(
    MuseumCollection collection,
    Artifact artifact,
    String text, {
    SearchScope scope = SearchScope.all,
  }) {
    if (text.trim().isEmpty) return true;
    return ArabicNormalizer.matches(scopedText(collection, artifact, scope), text);
  }

  /// The text of [artifact] that [scope] searches.
  static String scopedText(MuseumCollection collection, Artifact artifact, SearchScope scope) => switch (scope) {
    SearchScope.all => searchableText(collection, artifact),
    SearchScope.name => _fieldText(artifact, ArtifactField.name),
    SearchScope.description => _fieldText(artifact, ArtifactField.description),
    SearchScope.materials => _fieldText(artifact, ArtifactField.materialsTechniques),
  };

  static String _fieldText(Artifact artifact, ArtifactField field) =>
      [?artifact.source[field], ?artifact.english[field]].join(' ');

  /// Fields searched by [SearchScope.all], in the order used to explain a match.
  static const List<ArtifactField> searchedFields = [
    ArtifactField.name,
    ArtifactField.description,
    ArtifactField.museum,
    ArtifactField.currentCity,
    ArtifactField.museumNumber,
    ArtifactField.periodDynasty,
    ArtifactField.date,
    ArtifactField.materialsTechniques,
    ArtifactField.provenance,
  ];

  /// Everything a visitor can search for, joined.
  static String searchableText(MuseumCollection collection, Artifact artifact) {
    final Museum? museum = collection.museumById(artifact.museumId);
    final City? city = collection.cityById(artifact.cityId);
    return [
      artifact.id,
      for (final ArtifactField field in searchedFields) ...[?artifact.source[field], ?artifact.english[field]],
      ...?museum?.variantsAr,
      ...?city?.variantsAr,
      ...SearchVocabulary.bilingual(collection).termsFor(artifact),
    ].join(' ');
  }

  /// How well [artifact] matches [text]: 0 = the name, 1 = the description,
  /// 2 = another field (or several together).
  static int matchTier(Artifact artifact, String text) {
    if (ArabicNormalizer.matches(_fieldText(artifact, ArtifactField.name), text)) return 0;
    if (ArabicNormalizer.matches(_fieldText(artifact, ArtifactField.description), text)) return 1;
    return 2;
  }

  /// [artifacts] best match first (see [CollectionSort.relevance]).
  static List<Artifact> rank(MuseumCollection collection, List<Artifact> artifacts, String text) {
    if (text.trim().isEmpty) return sort(artifacts, CollectionSort.catalogue);
    final Map<Artifact, int> tiers = {for (final Artifact a in artifacts) a: matchTier(a, text)};
    return List.of(artifacts)..sort((a, b) {
      final int byTier = tiers[a]!.compareTo(tiers[b]!);
      return byTier != 0 ? byTier : a.sequence.compareTo(b.sequence);
    });
  }

  static List<Artifact> sort(List<Artifact> artifacts, CollectionSort sort) {
    final List<Artifact> sorted = List.of(artifacts);
    switch (sort) {
      case CollectionSort.catalogue:
      case CollectionSort.relevance:
        sorted.sort((a, b) => a.sequence.compareTo(b.sequence));
      case CollectionSort.name:
        sorted.sort((a, b) {
          final int byName = ArabicNormalizer.normalize(a.nameAr).compareTo(ArabicNormalizer.normalize(b.nameAr));
          return byName != 0 ? byName : a.sequence.compareTo(b.sequence);
        });
      case CollectionSort.oldest:
      case CollectionSort.newest:
        final int direction = sort == CollectionSort.oldest ? 1 : -1;
        sorted.sort((a, b) {
          final int? ya = a.derived.sortYear;
          final int? yb = b.derived.sortYear;
          if (ya == null && yb == null) return a.sequence.compareTo(b.sequence);
          if (ya == null) return 1;
          if (yb == null) return -1;
          final int byYear = direction * ya.compareTo(yb);
          return byYear != 0 ? byYear : a.sequence.compareTo(b.sequence);
        });
    }
    return sorted;
  }
}
