import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/network/api_failure.dart';
import '../core/network/dio_client.dart';
import '../models/met_artwork.dart';
import '../repositories/met_collection_repository.dart';
import '../services/met_museum_api_service.dart';

/// The Dio client for The Met's API. Tests override it with a client whose
/// adapter answers locally.
final metDioProvider = Provider<Dio>((ref) {
  final Dio dio = createDioClient(baseUrl: MetMuseumApiService.baseUrl);
  ref.onDispose(dio.close);
  return dio;
});

final metMuseumApiServiceProvider = Provider<MetMuseumApiService>(
  (ref) => MetMuseumApiService(ref.watch(metDioProvider)),
);

final metCollectionRepositoryProvider = Provider<MetCollectionRepository>(
  (ref) => MetCollectionRepository(ref.watch(metMuseumApiServiceProvider)),
);

/// What the Explore page shows: the search, the objects loaded so far and
/// the state of the first page and of the next one.
@immutable
class ExploreState {
  const ExploreState({
    this.query = '',
    this.artworks = const [],
    this.total = 0,
    this.nextOffset = 0,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.failure,
    this.loadMoreFailure,
  });

  final String query;
  final List<MetArtwork> artworks;
  final int total;
  final int nextOffset;

  /// The first page of [query] is loading (nothing to show yet).
  final bool isLoading;

  /// A further page is loading below the objects already shown.
  final bool isLoadingMore;

  /// Why the first page failed; the page shows an error with Retry.
  final ApiFailure? failure;

  /// Why the last further page failed; the objects already loaded stay.
  final ApiFailure? loadMoreFailure;

  bool get hasMore => nextOffset < total;

  /// Loaded successfully, and nothing matches.
  bool get isEmpty => !isLoading && failure == null && artworks.isEmpty;

  ExploreState copyWith({
    List<MetArtwork>? artworks,
    int? total,
    int? nextOffset,
    bool? isLoadingMore,
    ApiFailure? Function()? loadMoreFailure,
  }) {
    return ExploreState(
      query: query,
      artworks: artworks ?? this.artworks,
      total: total ?? this.total,
      nextOffset: nextOffset ?? this.nextOffset,
      isLoading: isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      failure: failure,
      loadMoreFailure: loadMoreFailure == null ? this.loadMoreFailure : loadMoreFailure(),
    );
  }
}

/// Loads the Explore list page by page.
///
/// Nothing is requested until the Explore page is first opened. The state
/// is kept for the session, so leaving and returning shows the same results
/// without a new request. A new search cancels the one in flight, and the
/// answer of a cancelled or superseded search is ignored.
class ExploreNotifier extends Notifier<ExploreState> {
  CancelToken? _cancelToken;

  /// Increases with every new search; answers of older searches are dropped.
  int _generation = 0;

  /// IDs already in [ExploreState.artworks], kept incrementally so
  /// [loadMore] never has to rescan the whole accumulated list.
  final Set<int> _seenIds = {};

  MetCollectionRepository get _repository => ref.read(metCollectionRepositoryProvider);

  @override
  ExploreState build() {
    ref.onDispose(() => _cancelToken?.cancel());
    Future.microtask(() => _loadFirstPage(''));
    return const ExploreState(isLoading: true);
  }

  /// Shows the objects matching [text]; does nothing when it is already the
  /// current search, loaded or still loading (only Retry repeats a failure).
  Future<void> search(String text) {
    final String query = text.trim();
    if (query == state.query && state.failure == null) return Future.value();
    return _loadFirstPage(query);
  }

  /// Repeats whatever failed: the first page, or the next one.
  Future<void> retry() => state.failure != null ? _loadFirstPage(state.query) : loadMore();

  /// Appends the next page. Ignored while a page is loading, after a failed
  /// first page, and when every object is shown, so scrolling quickly never
  /// sends the same request twice.
  Future<void> loadMore() async {
    final ExploreState current = state;
    if (current.isLoading || current.isLoadingMore || current.failure != null || !current.hasMore) return;
    final int generation = _generation;
    state = current.copyWith(isLoadingMore: true, loadMoreFailure: () => null);
    try {
      final MetArtworkPage page = await _repository.loadPage(
        query: current.query,
        offset: current.nextOffset,
        cancelToken: _cancelToken,
      );
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(
        artworks: [
          ...state.artworks,
          for (final MetArtwork artwork in page.artworks)
            if (_seenIds.add(artwork.id)) artwork,
        ],
        total: page.total,
        nextOffset: page.nextOffset,
        isLoadingMore: false,
      );
    } on ApiFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(isLoadingMore: false, loadMoreFailure: () => failure);
    }
  }

  Future<void> _loadFirstPage(String query) async {
    if (!ref.mounted) return;
    _cancelToken?.cancel();
    final CancelToken token = _cancelToken = CancelToken();
    final int generation = ++_generation;
    state = ExploreState(query: query, isLoading: true);
    try {
      final MetArtworkPage page = await _repository.loadPage(query: query, offset: 0, cancelToken: token);
      if (!ref.mounted || generation != _generation) return;
      _seenIds
        ..clear()
        ..addAll(page.artworks.map((artwork) => artwork.id));
      state = ExploreState(
        query: query,
        artworks: page.artworks,
        total: page.total,
        nextOffset: page.nextOffset,
      );
    } on ApiFailure catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = ExploreState(query: query, failure: failure);
    }
  }
}

final exploreProvider = NotifierProvider<ExploreNotifier, ExploreState>(ExploreNotifier.new);

/// One Met object by ID, for its details page. Objects already loaded by the
/// list come from memory; a deep link (`/explore/545821`) fetches it once.
final metArtworkProvider = FutureProvider.family<MetArtwork, int>(
  (ref, id) => ref.watch(metCollectionRepositoryProvider).artwork(id),
  retry: (retryCount, error) => null,
);
