import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/models/artifact.dart';
import 'package:kfs_digital_museum/models/museum_collection.dart';
import 'package:kfs_digital_museum/providers/collection_providers.dart';
import 'package:kfs_digital_museum/providers/core_providers.dart';
import 'package:kfs_digital_museum/services/collection_search.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';

import '../helpers/test_app.dart';

Future<(ProviderContainer, PreferencesService)> _createContainer() async {
  final PreferencesService preferences = await PreferencesService.create();
  final ProviderContainer container = ProviderContainer(
    overrides: [preferencesServiceProvider.overrideWithValue(preferences)],
  );
  addTearDown(container.dispose);
  return (container, preferences);
}

/// Lets the asynchronous writes to the in-memory store complete.
Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(useInMemoryPreferences);

  group('collection and artifact providers', () {
    test('collectionProvider loads the verified seed', () async {
      final (ProviderContainer container, _) = await _createContainer();
      final MuseumCollection collection = await container.read(collectionProvider.future);
      expect(collection.artifacts, hasLength(21));
    });

    test('artifactProvider finds a known ID', () async {
      final (ProviderContainer container, _) = await _createContainer();
      final Artifact? artifact = await container.read(artifactProvider('ART-0001').future);
      expect(artifact?.id, 'ART-0001');
    });

    test('artifactProvider returns null for an unknown or invalid ID', () async {
      final (ProviderContainer container, _) = await _createContainer();
      expect(await container.read(artifactProvider('ART-0999').future), isNull);
      expect(await container.read(artifactProvider('art-0001').future), isNull);
      expect(await container.read(artifactProvider('ART-1').future), isNull);
      expect(await container.read(artifactProvider('').future), isNull);
      expect(await container.read(artifactProvider('../ART-0001').future), isNull);
    });

    test('filteredArtifactsProvider follows the query', () async {
      final (ProviderContainer container, _) = await _createContainer();
      await container.read(collectionProvider.future);
      expect(container.read(filteredArtifactsProvider).value, hasLength(21));
      container.read(collectionQueryProvider.notifier).set(const CollectionQuery(categoryKey: 'deities'));
      expect(container.read(filteredArtifactsProvider).value, hasLength(8));
      container.read(collectionQueryProvider.notifier).clear();
      expect(container.read(filteredArtifactsProvider).value, hasLength(21));
    });
  });

  group('favoritesProvider', () {
    test('starts empty', () async {
      final (ProviderContainer container, _) = await _createContainer();
      expect(container.read(favoritesProvider), isEmpty);
    });

    test('add, remove, toggle and clear persist to favorites.artifactIds', () async {
      final (ProviderContainer container, PreferencesService preferences) = await _createContainer();
      final FavoritesNotifier favorites = container.read(favoritesProvider.notifier);

      favorites.add('ART-0003');
      favorites.add('ART-0001');
      favorites.add('ART-0003');
      expect(container.read(favoritesProvider), ['ART-0003', 'ART-0001']);
      expect(preferences.getStringList(PreferenceKeys.favorites), ['ART-0003', 'ART-0001']);
      expect(container.read(isFavoriteProvider('ART-0001')), isTrue);
      expect(container.read(isFavoriteProvider('ART-0002')), isFalse);

      favorites.remove('ART-0003');
      expect(container.read(favoritesProvider), ['ART-0001']);
      expect(preferences.getStringList(PreferenceKeys.favorites), ['ART-0001']);

      favorites.toggle('ART-0005');
      expect(container.read(favoritesProvider), ['ART-0001', 'ART-0005']);
      favorites.toggle('ART-0001');
      expect(container.read(favoritesProvider), ['ART-0005']);
      expect(preferences.getStringList(PreferenceKeys.favorites), ['ART-0005']);

      favorites.clear();
      expect(container.read(favoritesProvider), isEmpty);
      expect(preferences.getStringList(PreferenceKeys.favorites), isEmpty);
    });

    test('favorites survive a new container on the same store', () async {
      final (ProviderContainer first, _) = await _createContainer();
      first.read(favoritesProvider.notifier)
        ..add('ART-0010')
        ..add('ART-0021');
      await _flush();

      final (ProviderContainer reloaded, _) = await _createContainer();
      expect(reloaded.read(favoritesProvider), ['ART-0010', 'ART-0021']);
    });

    test('invalid IDs are ignored when added', () async {
      final (ProviderContainer container, PreferencesService preferences) = await _createContainer();
      container.read(favoritesProvider.notifier)
        ..add('bogus')
        ..add('ART-01')
        ..add('art-0001')
        ..remove('ART-0001');
      expect(container.read(favoritesProvider), isEmpty);
      expect(preferences.getStringList(PreferenceKeys.favorites), isNull);
    });

    test('invalid and duplicate stored IDs are dropped on load', () async {
      useInMemoryPreferences({
        PreferenceKeys.favorites: ['ART-0002', 'junk', 'ART-0002', '<script>', 'ART-0007'],
      });
      final (ProviderContainer container, _) = await _createContainer();
      expect(container.read(favoritesProvider), ['ART-0002', 'ART-0007']);
    });

    test('a stored value of the wrong type counts as empty', () async {
      useInMemoryPreferences({PreferenceKeys.favorites: 'ART-0001'});
      final (ProviderContainer container, _) = await _createContainer();
      expect(container.read(favoritesProvider), isEmpty);
    });

    test('the state list cannot be modified from outside', () async {
      final (ProviderContainer container, _) = await _createContainer();
      container.read(favoritesProvider.notifier).add('ART-0001');
      expect(() => container.read(favoritesProvider).add('ART-0002'), throwsUnsupportedError);
    });
  });

  group('collectionQueryProvider', () {
    test('starts with the default query', () async {
      final (ProviderContainer container, _) = await _createContainer();
      expect(container.read(collectionQueryProvider), const CollectionQuery());
    });

    test('remembers the sort in collection.sort across containers', () async {
      final (ProviderContainer first, PreferencesService preferences) = await _createContainer();
      first.read(collectionQueryProvider.notifier).setSort(CollectionSort.newest);
      expect(first.read(collectionQueryProvider).sort, CollectionSort.newest);
      expect(preferences.getString(PreferenceKeys.collectionSort), 'newest');
      await _flush();

      final (ProviderContainer reloaded, _) = await _createContainer();
      expect(reloaded.read(collectionQueryProvider), const CollectionQuery(sort: CollectionSort.newest));
    });

    test('search text and filters are not remembered', () async {
      final (ProviderContainer first, _) = await _createContainer();
      first.read(collectionQueryProvider.notifier)
        ..setText('ايزيس')
        ..set(const CollectionQuery(text: 'ايزيس', museumId: 'm01', sort: CollectionSort.name));
      await _flush();

      final (ProviderContainer reloaded, _) = await _createContainer();
      expect(reloaded.read(collectionQueryProvider), const CollectionQuery(sort: CollectionSort.name));
    });

    test('clear keeps the sort', () async {
      final (ProviderContainer container, _) = await _createContainer();
      final CollectionQueryNotifier notifier = container.read(collectionQueryProvider.notifier)
        ..set(const CollectionQuery(text: 'x', categoryKey: 'stelae', sort: CollectionSort.oldest))
        ..clear();
      expect(container.read(collectionQueryProvider), const CollectionQuery(sort: CollectionSort.oldest));
      notifier.setText('حورس');
      expect(container.read(collectionQueryProvider).text, 'حورس');
    });

    test('an unknown stored sort falls back to catalogue', () async {
      useInMemoryPreferences({PreferenceKeys.collectionSort: 'sideways'});
      final (ProviderContainer container, _) = await _createContainer();
      expect(container.read(collectionQueryProvider).sort, CollectionSort.catalogue);
    });
  });

  group('collectionLayoutProvider', () {
    test('defaults to grid and persists the choice', () async {
      final (ProviderContainer first, PreferencesService preferences) = await _createContainer();
      expect(first.read(collectionLayoutProvider), CollectionLayout.grid);
      first.read(collectionLayoutProvider.notifier).set(CollectionLayout.list);
      expect(first.read(collectionLayoutProvider), CollectionLayout.list);
      expect(preferences.getString(PreferenceKeys.collectionLayout), 'list');
      await _flush();

      final (ProviderContainer reloaded, _) = await _createContainer();
      expect(reloaded.read(collectionLayoutProvider), CollectionLayout.list);

      reloaded.read(collectionLayoutProvider.notifier).set(CollectionLayout.grid);
      await _flush();
      final (ProviderContainer again, _) = await _createContainer();
      expect(again.read(collectionLayoutProvider), CollectionLayout.grid);
    });

    test('an unknown stored layout falls back to grid', () async {
      useInMemoryPreferences({PreferenceKeys.collectionLayout: 'carousel'});
      final (ProviderContainer container, _) = await _createContainer();
      expect(container.read(collectionLayoutProvider), CollectionLayout.grid);
    });
  });
}
