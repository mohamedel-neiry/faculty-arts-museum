import 'package:material_ui/material_ui.dart';

import '../../../core/utils/arabic_normalizer.dart';
import '../../../localization/collection_labels.dart';
import '../../../localization/generated/app_localizations.dart';
import '../../../models/artifact.dart';
import '../../../models/museum_collection.dart';
import '../../../services/collection_search.dart';

/// One search result and, when a single field explains the match, that
/// field's label (computed, never guessed).
class SearchHit {
  const SearchHit({required this.artifact, required this.nameMatch, this.matchedField});

  final Artifact artifact;
  final bool nameMatch;
  final String? matchedField;
}

/// Results of the search page: name matches first, then description
/// matches, then the rest, each in catalogue order. Matching is
/// [CollectionSearch] (Arabic-insensitive), limited to [scope].
class SearchResults {
  const SearchResults({this.nameHits = const [], this.descriptionHits = const [], this.otherHits = const []});

  factory SearchResults.of(
    MuseumCollection collection,
    String text,
    AppLocalizations l10n, {
    SearchScope scope = SearchScope.all,
  }) {
    if (text.trim().isEmpty) return const SearchResults();
    final List<SearchHit> names = [];
    final List<SearchHit> descriptions = [];
    final List<SearchHit> others = [];
    for (final Artifact a in CollectionSearch.apply(collection, CollectionQuery(text: text, scope: scope))) {
      switch (CollectionSearch.matchTier(a, text)) {
        case 0:
          names.add(SearchHit(artifact: a, nameMatch: true));
        case 1:
          descriptions.add(SearchHit(artifact: a, nameMatch: false));
        default:
          others.add(SearchHit(artifact: a, nameMatch: false, matchedField: _matchedField(collection, a, text, l10n)));
      }
    }
    return SearchResults(nameHits: names, descriptionHits: descriptions, otherHits: others);
  }

  static const List<ArtifactField> _fields = [
    ArtifactField.museum,
    ArtifactField.museumNumber,
    ArtifactField.currentCity,
    ArtifactField.periodDynasty,
    ArtifactField.date,
    ArtifactField.materialsTechniques,
    ArtifactField.provenance,
  ];

  static String? _matchedField(MuseumCollection collection, Artifact a, String text, AppLocalizations l10n) {
    for (final ArtifactField field in _fields) {
      final String? value = a.source[field];
      if (value != null && ArabicNormalizer.matches(value, text)) return l10n.fieldLabel(field);
    }
    if (ArabicNormalizer.matches(a.id, text)) return l10n.searchPermanentId;
    final Museum? museum = collection.museumById(a.museumId);
    if (museum != null && ArabicNormalizer.matches(museum.variantsAr.join(' '), text)) {
      return l10n.fieldLabel(ArtifactField.museum);
    }
    final City? city = collection.cityById(a.cityId);
    if (city != null && ArabicNormalizer.matches(city.variantsAr.join(' '), text)) {
      return l10n.fieldLabel(ArtifactField.currentCity);
    }
    final SearchVocabulary vocabulary = SearchVocabulary.bilingual(collection);
    if (ArabicNormalizer.matches((vocabulary.categories[a.categoryId] ?? const []).join(' '), text)) {
      return l10n.srchFieldCategory;
    }
    if (ArabicNormalizer.matches((vocabulary.periods[a.derived.periodKey] ?? const []).join(' '), text)) {
      return l10n.srchFieldPeriod;
    }
    final String dynasties = [for (final int d in a.derived.dynasties) ...?vocabulary.dynasties[d]].join(' ');
    if (ArabicNormalizer.matches(dynasties, text)) return l10n.srchFilterDynasty;
    // The words matched across several fields.
    return null;
  }

  final List<SearchHit> nameHits;
  final List<SearchHit> descriptionHits;
  final List<SearchHit> otherHits;

  int get total => nameHits.length + descriptionHits.length + otherHits.length;
}

/// A suggestion chip: text that fills the search field, and the number of
/// artifacts it finds (only suggestions that find something are offered).
class SearchSuggestion {
  const SearchSuggestion({required this.text, required this.count});

  final String text;
  final int count;
}

/// Suggestions computed from the collection.
class SearchSuggestions {
  const SearchSuggestions({required this.museums, required this.periods, required this.names});

  factory SearchSuggestions.of(MuseumCollection collection) {
    int count(String text) => CollectionSearch.apply(collection, CollectionQuery(text: text)).length;
    List<SearchSuggestion> keep(Iterable<String> texts, int limit) {
      final List<SearchSuggestion> out = [];
      final Set<String> seen = {};
      for (final String text in texts) {
        if (out.length >= limit) break;
        if (!seen.add(ArabicNormalizer.normalize(text))) continue;
        final int n = count(text);
        if (n > 0) out.add(SearchSuggestion(text: text, count: n));
      }
      return out;
    }

    // Museums holding the most artifacts first.
    final List<Museum> museums = List.of(collection.museums)
      ..sort((a, b) {
        int held(Museum m) => collection.artifacts.where((x) => x.museumId == m.id).length;
        return held(b).compareTo(held(a));
      });

    // The Arabic period labels, matching the Arabic catalogue text.
    final AppLocalizations arabic = lookupAppLocalizations(const Locale('ar'));
    final List<String> periods = [
      for (final String key in CollectionLabels.periodKeys)
        if (collection.artifacts.any((a) => a.derived.periodKey == key)) ?arabic.periodLabel(key),
    ];

    // A few short names, in catalogue order.
    final List<String> names = [
      for (final Artifact a in collection.artifacts)
        if (a.nameAr.trim().split(RegExp(r'\s+')).length <= 2) a.nameAr,
    ];

    return SearchSuggestions(
      museums: keep(museums.map((m) => m.nameAr), 4),
      periods: keep(periods, 5),
      names: keep(names, 4),
    );
  }

  final List<SearchSuggestion> museums;
  final List<SearchSuggestion> periods;
  final List<SearchSuggestion> names;
}
