import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/core/network/api_failure.dart';
import 'package:kfs_digital_museum/models/met_artwork.dart';
import 'package:kfs_digital_museum/providers/explore_providers.dart';
import 'package:kfs_digital_museum/repositories/met_collection_repository.dart';
import 'package:kfs_digital_museum/services/met_museum_api_service.dart';

import '../helpers/fake_met_api.dart';

/// Local fake adapter only; no request leaves the machine.
void main() {
  final List<int> thirty = [for (int i = 1; i <= 30; i++) 1000 + i];

  ProviderContainer containerFor(FakeMetAdapter adapter) {
    final ProviderContainer container = ProviderContainer(
      overrides: [metDioProvider.overrideWithValue(fakeMetDio(adapter))],
    );
    addTearDown(container.dispose);
    return container;
  }

  /// Waits until the Explore state has no page loading (its first load
  /// starts from build), failing after a few seconds.
  Future<void> settle(ProviderContainer container) async {
    for (int i = 0; i < 250; i++) {
      final ExploreState state = container.read(exploreProvider);
      if (!state.isLoading && !state.isLoadingMore) return;
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    fail('the Explore state never settled');
  }

  /// A container whose Explore state is watched, as the Explore screen does.
  ProviderContainer watched(FakeMetAdapter adapter) {
    final ProviderContainer container = containerFor(adapter);
    container.listen(exploreProvider, (previous, next) {});
    return container;
  }

  group('MetCollectionRepository', () {
    test('a page fetches its objects and reports what is left', () async {
      final FakeMetAdapter adapter = FakeMetAdapter({
        '/v1.1/search': searchServing(thirty),
        '/v1/objects/': objectServing,
      });
      final MetCollectionRepository repository = MetCollectionRepository(MetMuseumApiService(fakeMetDio(adapter)));
      final MetArtworkPage first = await repository.loadPage(query: '', offset: 0);
      expect(first.artworks.map((a) => a.id), thirty.take(12));
      expect(first.total, 30);
      expect(first.nextOffset, 12);
      expect(first.hasMore, isTrue);
      final MetArtworkPage last = await repository.loadPage(query: '', offset: 24);
      expect(last.artworks, hasLength(6));
      expect(last.hasMore, isFalse);
    });

    test('an ID the API no longer resolves (404) is skipped, not fatal', () async {
      final FakeMetAdapter adapter = FakeMetAdapter({
        '/v1.1/search': searchServing([1, 2, 3]),
        '/v1/objects/2': (request) => const FakeResponse({'message': 'ObjectID not found'}, status: 404),
        '/v1/objects/': objectServing,
      });
      final MetArtworkPage page = await MetCollectionRepository(
        MetMuseumApiService(fakeMetDio(adapter)),
      ).loadPage(query: '', offset: 0);
      expect(page.artworks.map((a) => a.id), [1, 3]);
    });

    test('an object already loaded is never requested again', () async {
      final FakeMetAdapter adapter = FakeMetAdapter({
        '/v1.1/search': searchServing([7]),
        '/v1/objects/': objectServing,
      });
      final MetCollectionRepository repository = MetCollectionRepository(MetMuseumApiService(fakeMetDio(adapter)));
      await repository.loadPage(query: '', offset: 0);
      final MetArtwork again = await repository.artwork(7);
      expect(again.id, 7);
      expect(adapter.countOf('/v1/objects/'), 1);
    });
  });

  group('exploreProvider', () {
    test('starts loading, then shows the first page', () async {
      final FakeMetAdapter adapter = FakeMetAdapter({
        '/v1.1/search': searchServing(thirty),
        '/v1/objects/': objectServing,
      });
      final ProviderContainer container = watched(adapter);
      expect(container.read(exploreProvider).isLoading, isTrue);
      await settle(container);
      final ExploreState state = container.read(exploreProvider);
      expect(state.isLoading, isFalse);
      expect(state.artworks, hasLength(12));
      expect(state.total, 30);
      expect(state.hasMore, isTrue);
      expect(state.failure, isNull);
    });

    test('no match is the empty state, not an error', () async {
      final FakeMetAdapter adapter = FakeMetAdapter({
        '/v1.1/search': (request) => const FakeResponse({'total': 0, 'objectIDs': null}),
      });
      final ProviderContainer container = watched(adapter);
      await settle(container);
      final ExploreState state = container.read(exploreProvider);
      expect(state.isEmpty, isTrue);
      expect(state.failure, isNull);
    });

    test('a failed first page keeps its reason; Retry loads it', () async {
      bool online = false;
      final FakeMetAdapter adapter = FakeMetAdapter({
        '/v1.1/search': (request) => online
            ? searchServing(thirty)(request)
            : const FakeResponse.error(DioExceptionType.connectionError),
        '/v1/objects/': objectServing,
      });
      final ProviderContainer container = watched(adapter);
      await settle(container);
      expect(container.read(exploreProvider).failure?.kind, ApiFailureKind.noConnection);
      expect(container.read(exploreProvider).isEmpty, isFalse);

      online = true;
      await container.read(exploreProvider.notifier).retry();
      expect(container.read(exploreProvider).failure, isNull);
      expect(container.read(exploreProvider).artworks, hasLength(12));
    });

    test('load more appends the next page; calls while loading send nothing', () async {
      final FakeMetAdapter adapter = FakeMetAdapter({
        '/v1.1/search': searchServing(thirty),
        '/v1/objects/': objectServing,
      });
      final ProviderContainer container = watched(adapter);
      await settle(container);
      final ExploreNotifier notifier = container.read(exploreProvider.notifier);
      await Future.wait([notifier.loadMore(), notifier.loadMore(), notifier.loadMore()]);
      expect(adapter.countOf('/v1.1/search'), 2, reason: 'first page + one further page');
      expect(container.read(exploreProvider).artworks, hasLength(24));

      await notifier.loadMore();
      await notifier.loadMore();
      final ExploreState state = container.read(exploreProvider);
      expect(state.artworks.map((a) => a.id), thirty, reason: 'every object once, in order');
      expect(state.hasMore, isFalse);
      expect(adapter.countOf('/v1.1/search'), 3, reason: 'nothing is asked for past the end');
    });

    test('a failed further page keeps the objects shown; Retry continues', () async {
      int searches = 0;
      final FakeMetAdapter adapter = FakeMetAdapter({
        '/v1.1/search': (request) => ++searches == 2
            ? const FakeResponse({'message': 'unavailable'}, status: 503)
            : searchServing(thirty)(request),
        '/v1/objects/': objectServing,
      });
      final ProviderContainer container = watched(adapter);
      await settle(container);
      final ExploreNotifier notifier = container.read(exploreProvider.notifier);
      await notifier.loadMore();
      ExploreState state = container.read(exploreProvider);
      expect(state.loadMoreFailure?.statusCode, 503);
      expect(state.artworks, hasLength(12));

      await notifier.retry();
      state = container.read(exploreProvider);
      expect(state.loadMoreFailure, isNull);
      expect(state.artworks, hasLength(24));
    });

    test('a new search replaces a slower one; the same search is not repeated', () async {
      final Completer<void> slow = Completer<void>();
      final FakeMetAdapter adapter = FakeMetAdapter({
        '/v1.1/search': (request) async {
          if (request.queryParameters['q'] == 'statue') await slow.future;
          final List<int> ids = request.queryParameters['q'] == 'amulet' ? [5, 6] : [1, 2, 3];
          return searchServing(ids)(request);
        },
        '/v1/objects/': objectServing,
      });
      final ProviderContainer container = watched(adapter);
      await settle(container);
      final ExploreNotifier notifier = container.read(exploreProvider.notifier);

      final Future<void> statue = notifier.search('statue');
      await notifier.search(' amulet ');
      slow.complete();
      await statue;
      final ExploreState state = container.read(exploreProvider);
      expect(state.query, 'amulet');
      expect(state.artworks.map((a) => a.id), [5, 6], reason: 'the cancelled search never shows');

      final int before = adapter.requests.length;
      await notifier.search('amulet');
      expect(adapter.requests.length, before, reason: 'same search, no new request');
    });

    test('nothing is requested before the Explore page is first read', () async {
      final FakeMetAdapter adapter = FakeMetAdapter({'/v1.1/search': searchServing(thirty)});
      containerFor(adapter);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(adapter.requests, isEmpty);
    });

    test('an object details deep link fetches it once', () async {
      final FakeMetAdapter adapter = FakeMetAdapter({'/v1/objects/': objectServing});
      final ProviderContainer container = containerFor(adapter);
      final MetArtwork artwork = await container.read(metArtworkProvider(545821).future);
      expect(artwork.id, 545821);
      await container.read(metArtworkProvider(545821).future);
      expect(adapter.countOf('/v1/objects/'), 1);
    });
  });
}
