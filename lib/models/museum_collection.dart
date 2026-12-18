import 'package:flutter/foundation.dart';

import 'artifact.dart';

/// A proposed category (spec R3: an editable initial classification, not an
/// authoritative historical one). The Arabic name is the analyst's proposal;
/// the English label comes from the app's localisation, keyed by [key].
@immutable
class MuseumCategory {
  const MuseumCategory({required this.id, required this.key, required this.nameAr});

  factory MuseumCategory.fromJson(Map<String, dynamic> json) => MuseumCategory(
        id: json['id'] as String,
        key: json['key'] as String,
        nameAr: json['name_ar_proposed'] as String,
      );

  final String id;

  /// Stable slug used in URLs (`/collection?category=deities`).
  final String key;
  final String nameAr;

  Map<String, dynamic> toJson() => {'id': id, 'key': key, 'name_ar_proposed': nameAr};
}

/// A holding museum. Spelling variants in the PDF are merged for filtering
/// (spec A2); [nameAr] is the most frequent spelling, and every variant is
/// kept in [variantsAr].
@immutable
class Museum {
  const Museum({required this.id, required this.nameAr, this.variantsAr = const [], this.cityId});

  factory Museum.fromJson(Map<String, dynamic> json) => Museum(
        id: json['id'] as String,
        nameAr: json['canonical_ar_proposed'] as String,
        variantsAr: [for (final Object? v in (json['name_ar_variants'] as List?) ?? const []) (v as Map)['text'] as String],
        cityId: json['city_id'] as String?,
      );

  final String id;
  final String nameAr;
  final List<String> variantsAr;
  final String? cityId;
}

/// A current city, as written in the PDF (variants merged for filtering).
@immutable
class City {
  const City({required this.id, required this.nameAr, this.variantsAr = const []});

  factory City.fromJson(Map<String, dynamic> json) {
    final List<Map<String, dynamic>> variants = [
      for (final Object? v in (json['name_ar_variants'] as List?) ?? const []) (v as Map).cast<String, dynamic>(),
    ]..sort((a, b) => ((b['count'] as num?) ?? 0).compareTo((a['count'] as num?) ?? 0));
    return City(
      id: json['id'] as String,
      nameAr: variants.isEmpty ? json['id'] as String : variants.first['text'] as String,
      variantsAr: [for (final Map<String, dynamic> v in variants) v['text'] as String],
    );
  }

  final String id;
  final String nameAr;
  final List<String> variantsAr;
}

/// The whole public collection, loaded once.
@immutable
class MuseumCollection {
  MuseumCollection({
    required List<Artifact> artifacts,
    required List<MuseumCategory> categories,
    required List<Museum> museums,
    required List<City> cities,
  })  : artifacts = List.unmodifiable(artifacts),
        categories = List.unmodifiable(categories),
        museums = List.unmodifiable(museums),
        cities = List.unmodifiable(cities),
        _byId = {for (final Artifact a in artifacts) a.id: a};

  final List<Artifact> artifacts;
  final List<MuseumCategory> categories;
  final List<Museum> museums;
  final List<City> cities;
  final Map<String, Artifact> _byId;

  Artifact? artifactById(String id) => _byId[id];

  MuseumCategory? categoryById(String? id) => _firstWhere(categories, (c) => c.id == id);
  MuseumCategory? categoryByKey(String? key) => _firstWhere(categories, (c) => c.key == key);
  Museum? museumById(String? id) => _firstWhere(museums, (m) => m.id == id);
  City? cityById(String? id) => _firstWhere(cities, (c) => c.id == id);

  /// Artifacts in the category with [categoryId], in catalogue order.
  List<Artifact> artifactsInCategory(String categoryId) =>
      [for (final Artifact a in artifacts) if (a.categoryId == categoryId) a];

  int countInCategory(String categoryId) => artifacts.where((a) => a.categoryId == categoryId).length;

  /// Up to [limit] artifacts related to [artifact]: same category first,
  /// then same museum, then same period; never the artifact itself.
  List<Artifact> relatedTo(Artifact artifact, {int limit = 4}) {
    int score(Artifact other) =>
        (other.categoryId != null && other.categoryId == artifact.categoryId ? 4 : 0) +
        (other.museumId != null && other.museumId == artifact.museumId ? 2 : 0) +
        (other.derived.periodKey != null && other.derived.periodKey == artifact.derived.periodKey ? 1 : 0);
    final List<Artifact> candidates = [
      for (final Artifact a in artifacts) if (a.id != artifact.id && score(a) > 0) a,
    ]..sort((a, b) {
        final int byScore = score(b).compareTo(score(a));
        return byScore != 0 ? byScore : a.sequence.compareTo(b.sequence);
      });
    return candidates.take(limit).toList();
  }

  static T? _firstWhere<T>(List<T> items, bool Function(T) test) {
    for (final T item in items) {
      if (test(item)) return item;
    }
    return null;
  }
}
