import 'package:flutter/foundation.dart';

import '../../../models/artifact.dart';
import '../../../models/museum_collection.dart';

/// Permanent IDs of the artifacts shown in the home page's
/// "Selected from the collection" section, in display order.
///
/// EDITORIAL SELECTION PENDING THE MUSEUM'S OWN CHOICE: this list was picked
/// by the development team only to show a varied first view (different
/// proposed categories, museums and object types). It carries no judgement
/// of importance and must be replaced when the faculty supplies its own
/// selection. IDs missing from the loaded collection are skipped.
const List<String> homeFeaturedArtifactIds = ['ART-0001', 'ART-0011', 'ART-0019', 'ART-0006', 'ART-0004', 'ART-0009'];

/// The featured artifacts present in [collection], in [homeFeaturedArtifactIds] order.
List<Artifact> homeFeaturedArtifacts(MuseumCollection collection) => [
  for (final String id in homeFeaturedArtifactIds)
    if (collection.artifactById(id) case final Artifact artifact) artifact,
];

/// Figures of the home statistics band, all computed from the loaded
/// collection (nothing is typed in).
@immutable
class HomeStatistics {
  const HomeStatistics({
    required this.artifacts,
    required this.museums,
    required this.cities,
    required this.categories,
  });

  /// Museums, cities and categories are counted when at least one artifact
  /// refers to them.
  factory HomeStatistics.of(MuseumCollection collection) {
    final List<Artifact> artifacts = collection.artifacts;
    return HomeStatistics(
      artifacts: artifacts.length,
      museums: {for (final Artifact a in artifacts) ?a.museumId}.length,
      cities: {for (final Artifact a in artifacts) ?a.cityId}.length,
      categories: {for (final Artifact a in artifacts) ?a.categoryId}.length,
    );
  }

  final int artifacts;
  final int museums;
  final int cities;

  /// Proposed (not yet approved) categories.
  final int categories;
}

/// A holding museum with the number of artifacts that name it.
@immutable
class MuseumHolding {
  const MuseumHolding({required this.museum, required this.city, required this.count});

  final Museum museum;
  final City? city;
  final int count;
}

/// Museums holding at least one artifact, most artifacts first (ties keep
/// the catalogue order).
List<MuseumHolding> museumHoldings(MuseumCollection collection) {
  final Map<String, int> counts = {};
  for (final Artifact a in collection.artifacts) {
    final String? id = a.museumId;
    if (id != null) counts[id] = (counts[id] ?? 0) + 1;
  }
  final List<MuseumHolding> holdings = [
    for (final Museum m in collection.museums)
      if ((counts[m.id] ?? 0) > 0) MuseumHolding(museum: m, city: collection.cityById(m.cityId), count: counts[m.id]!),
  ];
  // List.sort is not stable; sort by count, then by catalogue position.
  final List<String> order = [for (final Museum m in collection.museums) m.id];
  holdings.sort((a, b) {
    final int byCount = b.count.compareTo(a.count);
    return byCount != 0 ? byCount : order.indexOf(a.museum.id).compareTo(order.indexOf(b.museum.id));
  });
  return holdings;
}
