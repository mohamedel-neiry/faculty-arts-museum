import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/admin_artifact.dart';
import '../repositories/admin_artifact_repository.dart';
import 'firestore_providers.dart';

final adminArtifactRepositoryProvider = Provider<AdminArtifactRepository>((ref) {
  return FirestoreAdminArtifactRepository(ref.watch(firestoreProvider));
});

/// Every admin-managed artifact, live, most recently updated first.
final adminArtifactsProvider = StreamProvider<List<AdminArtifact>>((ref) {
  return ref.watch(adminArtifactRepositoryProvider).watchAll();
});

/// Dashboard counters, computed from [adminArtifactsProvider]. A pure
/// function of the list, so it is cheap to unit test without Firestore.
@immutable
class AdminDashboardStats {
  const AdminDashboardStats({
    required this.total,
    required this.published,
    required this.drafts,
    required this.needsAttention,
    required this.recentlyUpdated,
  });

  factory AdminDashboardStats.from(List<AdminArtifact> artifacts) {
    return AdminDashboardStats(
      total: artifacts.length,
      published: artifacts.where((a) => a.published).length,
      drafts: artifacts.where((a) => !a.published).length,
      needsAttention: artifacts.where((a) => a.needsAttention).length,
      // artifacts arrives already sorted by updated_at desc (the stream's
      // own query order); this just caps how many the dashboard shows.
      recentlyUpdated: artifacts.take(5).toList(growable: false),
    );
  }

  final int total;
  final int published;
  final int drafts;
  final int needsAttention;
  final List<AdminArtifact> recentlyUpdated;
}

final adminDashboardStatsProvider = Provider<AsyncValue<AdminDashboardStats>>((ref) {
  return ref.watch(adminArtifactsProvider).whenData(AdminDashboardStats.from);
});
