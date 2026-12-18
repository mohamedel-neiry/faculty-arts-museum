import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import '../models/artifact.dart';
import '../models/museum_collection.dart';
import '../repositories/artifact_repository.dart';
import '../services/collection_search.dart';
import '../services/preferences_service.dart';
import 'core_providers.dart';

/// Where the public collection comes from (the verified seed until the
/// Firestore repository replaces it in Phase 5). Tests override it.
final artifactRepositoryProvider = Provider<ArtifactRepository>((ref) => SeedArtifactRepository());

/// The whole collection, loaded once and kept for the session.
final collectionProvider = FutureProvider<MuseumCollection>((ref) {
  return ref.watch(artifactRepositoryProvider).loadCollection();
});

/// One artifact by permanent ID; null when the ID is unknown.
final artifactProvider = FutureProvider.family<Artifact?, String>((ref, id) async {
  if (!AppConstants.isValidArtifactId(id)) return null;
  final MuseumCollection collection = await ref.watch(collectionProvider.future);
  return collection.artifactById(id);
});

/// Search, filters and sort of the collection page. The page keeps it in
/// step with the URL query (shareable views); the sort order is also
/// remembered between visits.
class CollectionQueryNotifier extends Notifier<CollectionQuery> {
  @override
  CollectionQuery build() {
    final String? sort = ref.read(preferencesServiceProvider).getString(PreferenceKeys.collectionSort);
    return CollectionQuery(sort: CollectionSort.fromName(sort));
  }

  void set(CollectionQuery query) {
    if (query.sort != state.sort) {
      ref.read(preferencesServiceProvider).setString(PreferenceKeys.collectionSort, query.sort.name);
    }
    state = query;
  }

  void setText(String text) => set(state.copyWith(text: text));
  void setSort(CollectionSort sort) => set(state.copyWith(sort: sort));
  void clear() => set(state.cleared());
}

final collectionQueryProvider =
    NotifierProvider<CollectionQueryNotifier, CollectionQuery>(CollectionQueryNotifier.new);

/// The artifacts matching [collectionQueryProvider], or the loading/error
/// state of the collection.
final filteredArtifactsProvider = Provider<AsyncValue<List<Artifact>>>((ref) {
  final CollectionQuery query = ref.watch(collectionQueryProvider);
  return ref.watch(collectionProvider).whenData((collection) => CollectionSearch.apply(collection, query));
});

/// Grid or list layout of the collection page (remembered).
enum CollectionLayout { grid, list }

class CollectionLayoutNotifier extends Notifier<CollectionLayout> {
  @override
  CollectionLayout build() {
    final String? saved = ref.read(preferencesServiceProvider).getString(PreferenceKeys.collectionLayout);
    return saved == CollectionLayout.list.name ? CollectionLayout.list : CollectionLayout.grid;
  }

  void set(CollectionLayout layout) {
    state = layout;
    ref.read(preferencesServiceProvider).setString(PreferenceKeys.collectionLayout, layout.name);
  }
}

final collectionLayoutProvider =
    NotifierProvider<CollectionLayoutNotifier, CollectionLayout>(CollectionLayoutNotifier.new);

/// Saved artifacts (permanent IDs, most recently added last), persisted in
/// the browser (spec §14, A12: per browser, not synced to an account).
class FavoritesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() {
    final List<String> saved =
        ref.read(preferencesServiceProvider).getStringList(PreferenceKeys.favorites) ?? const [];
    // Ignore anything that is not a permanent ID (hand-edited storage).
    return List.unmodifiable({for (final String id in saved) if (AppConstants.isValidArtifactId(id)) id});
  }

  bool contains(String id) => state.contains(id);

  void toggle(String id) => contains(id) ? remove(id) : add(id);

  void add(String id) {
    if (!AppConstants.isValidArtifactId(id) || state.contains(id)) return;
    _save([...state, id]);
  }

  void remove(String id) {
    if (!state.contains(id)) return;
    _save([for (final String f in state) if (f != id) f]);
  }

  void clear() => _save(const []);

  void _save(List<String> ids) {
    state = List.unmodifiable(ids);
    ref.read(preferencesServiceProvider).setStringList(PreferenceKeys.favorites, ids);
  }
}

final favoritesProvider = NotifierProvider<FavoritesNotifier, List<String>>(FavoritesNotifier.new);

/// Whether one artifact is saved (rebuilds only when that changes).
final isFavoriteProvider = Provider.family<bool, String>((ref, id) => ref.watch(favoritesProvider).contains(id));
