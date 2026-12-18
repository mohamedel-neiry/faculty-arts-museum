import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/core/utils/arabic_normalizer.dart';
import 'package:kfs_digital_museum/models/artifact.dart';
import 'package:kfs_digital_museum/models/museum_collection.dart';
import 'package:kfs_digital_museum/repositories/artifact_repository.dart';
import 'package:kfs_digital_museum/services/collection_search.dart';

List<String> _ids(List<Artifact> artifacts) => [for (final Artifact a in artifacts) a.id];

void main() {
  late MuseumCollection collection;
  late List<Map<String, dynamic>> rawArtifacts;

  setUpAll(() {
    final String text = File(SeedArtifactRepository.assetPath).readAsStringSync();
    collection = SeedArtifactRepository.parseSeed(text);
    rawArtifacts = [
      for (final Object? a in (jsonDecode(text) as Map)['artifacts'] as List) (a as Map).cast<String, dynamic>(),
    ];
  });

  List<Artifact> search(CollectionQuery query) => CollectionSearch.apply(collection, query);

  /// IDs of raw records whose [section].[key] equals [value] (independent of the app's parsing).
  List<String> rawIdsWhere(String section, String key, Object value) => [
        for (final Map<String, dynamic> r in rawArtifacts)
          if ((r[section] as Map?)?[key] == value)
            Artifact.permanentIdFor(((r['source'] as Map)['sequence'] as num).toInt()),
      ];

  group('text search', () {
    test('an empty query returns all 21 in catalogue order', () {
      final List<Artifact> all = search(const CollectionQuery());
      expect(all, hasLength(21));
      expect(_ids(all), _ids(collection.artifacts));
    });

    test('Akhenaten is found without the hamza or with another alef form', () {
      for (final String query in ['اخناتون', 'إخناتون', 'أخناتون', 'رأس اخناتون']) {
        final List<Artifact> result = search(CollectionQuery(text: query));
        expect(
          [for (final Artifact a in result) a.nameAr],
          contains('رأس تمثال للملك أخناتون'),
          reason: query,
        );
      }
    });

    test('the museum number JE30346 finds ART-0001 (case-insensitive)', () {
      expect(_ids(search(const CollectionQuery(text: 'JE30346'))), ['ART-0001']);
      expect(_ids(search(const CollectionQuery(text: 'je30346'))), ['ART-0001']);
    });

    test('the permanent ID is searchable', () {
      expect(_ids(search(const CollectionQuery(text: 'ART-0017'))), ['ART-0017']);
    });

    test('"المتروبوليتان" finds the 4 Metropolitan artifacts (every spelling)', () {
      final List<Artifact> result = search(const CollectionQuery(text: 'المتروبوليتان'));
      expect(result, hasLength(4));
      final Museum met = collection.museums.firstWhere((m) => m.variantsAr.contains('متحف المتروبوليتان'));
      expect(result.every((a) => a.museumId == met.id), isTrue);
    });

    test('a city spelling variant finds the same artifacts', () {
      final List<String> withTaaMarbuta = _ids(search(const CollectionQuery(text: 'القاهرة')));
      final List<String> withHaa = _ids(search(const CollectionQuery(text: 'القاهره')));
      expect(withTaaMarbuta, isNotEmpty);
      expect(withTaaMarbuta, withHaa);
    });

    test('nonsense finds nothing', () {
      expect(search(const CollectionQuery(text: 'zzzz')), isEmpty);
    });

    test('searchable text contains the source values verbatim', () {
      final Artifact first = collection.artifacts.first;
      final String text = CollectionSearch.searchableText(collection, first);
      expect(text, contains(first.source[ArtifactField.name]));
      expect(text, contains(first.id));
    });
  });

  group('filters', () {
    test('category deities gives 8', () {
      final List<Artifact> result = search(const CollectionQuery(categoryKey: 'deities'));
      expect(result, hasLength(8));
      final String deitiesId = collection.categoryByKey('deities')!.id;
      expect(result.every((a) => a.categoryId == deitiesId), isTrue);
    });

    test('each category filter returns its count', () {
      for (final MuseumCategory c in collection.categories) {
        expect(search(CollectionQuery(categoryKey: c.key)), hasLength(collection.countInCategory(c.id)));
      }
    });

    test('an unknown category key matches nothing', () {
      expect(search(const CollectionQuery(categoryKey: 'unknown')), isEmpty);
    });

    test('museum filter matches the raw references', () {
      for (final Museum museum in collection.museums) {
        final List<Artifact> result = search(CollectionQuery(museumId: museum.id));
        expect(_ids(result), rawIdsWhere('refs', 'museum_id', museum.id), reason: museum.id);
        expect(result, isNotEmpty);
      }
      expect(search(const CollectionQuery(museumId: 'm01')), hasLength(7));
    });

    test('city filter matches the raw references', () {
      for (final City city in collection.cities) {
        expect(_ids(search(CollectionQuery(cityId: city.id))), rawIdsWhere('refs', 'city_id', city.id));
      }
    });

    test('period filter matches the derived period', () {
      for (final String period in ['old_kingdom', 'new_kingdom', 'late_period', 'ptolemaic', 'roman']) {
        final List<Artifact> result = search(CollectionQuery(periodKey: period));
        expect(_ids(result), rawIdsWhere('derived', 'period_key_as_written', period), reason: period);
        expect(result, isNotEmpty, reason: period);
      }
      expect(search(const CollectionQuery(periodKey: 'new_kingdom')), hasLength(8));
    });

    test('filters and text combine', () {
      final List<Artifact> result = search(const CollectionQuery(categoryKey: 'deities', text: 'المتروبوليتان'));
      expect(_ids(result), ['ART-0013', 'ART-0021']);
    });
  });

  group('sorting', () {
    test('catalogue sort is PDF order', () {
      final List<Artifact> shuffled = collection.artifacts.reversed.toList();
      expect(_ids(CollectionSearch.sort(shuffled, CollectionSort.catalogue)), _ids(collection.artifacts));
    });

    test('name sort follows the normalised Arabic name', () {
      final List<Artifact> sorted = search(const CollectionQuery(sort: CollectionSort.name));
      expect(sorted, hasLength(21));
      for (int i = 1; i < sorted.length; i++) {
        final String previous = ArabicNormalizer.normalize(sorted[i - 1].nameAr);
        final String current = ArabicNormalizer.normalize(sorted[i].nameAr);
        expect(previous.compareTo(current), lessThanOrEqualTo(0), reason: '${sorted[i - 1].id} > ${sorted[i].id}');
      }
    });

    test('oldest and newest put dated artifacts in order and undated ones last', () {
      final List<String> undated = [
        for (final Artifact a in collection.artifacts)
          if (a.derived.sortYear == null) a.id,
      ];
      expect(undated, ['ART-0002', 'ART-0003', 'ART-0007']);

      for (final CollectionSort sort in [CollectionSort.oldest, CollectionSort.newest]) {
        final List<Artifact> sorted = search(CollectionQuery(sort: sort));
        expect(sorted, hasLength(21));
        expect(_ids(sorted.sublist(18)), undated, reason: sort.name);
        final List<int> years = [for (final Artifact a in sorted.take(18)) a.derived.sortYear!];
        for (int i = 1; i < years.length; i++) {
          if (sort == CollectionSort.oldest) {
            expect(years[i - 1], lessThanOrEqualTo(years[i]));
          } else {
            expect(years[i - 1], greaterThanOrEqualTo(years[i]));
          }
        }
      }
      expect(search(const CollectionQuery(sort: CollectionSort.oldest)).first.id, 'ART-0014');
      expect(search(const CollectionQuery(sort: CollectionSort.newest)).first.id, 'ART-0011');
    });

    test('sorting does not modify the input list', () {
      final List<Artifact> input = List.of(collection.artifacts);
      CollectionSearch.sort(input, CollectionSort.newest);
      expect(_ids(input), _ids(collection.artifacts));
    });

    test('CollectionSort.fromName falls back to catalogue', () {
      expect(CollectionSort.fromName('newest'), CollectionSort.newest);
      expect(CollectionSort.fromName('bogus'), CollectionSort.catalogue);
      expect(CollectionSort.fromName(null), CollectionSort.catalogue);
    });
  });

  group('CollectionQuery', () {
    test('defaults', () {
      const CollectionQuery query = CollectionQuery();
      expect(query.text, '');
      expect(query.categoryKey, isNull);
      expect(query.museumId, isNull);
      expect(query.cityId, isNull);
      expect(query.periodKey, isNull);
      expect(query.sort, CollectionSort.catalogue);
      expect(query.hasFilters, isFalse);
      expect(query.toQueryParameters(), isEmpty);
      expect(CollectionQuery.fromQueryParameters(const {}), query);
    });

    test('query parameters round trip', () {
      const CollectionQuery query = CollectionQuery(
        text: 'تمثال',
        categoryKey: 'deities',
        museumId: 'm01',
        cityId: 'c01',
        periodKey: 'late_period',
        sort: CollectionSort.newest,
      );
      final Map<String, String> params = query.toQueryParameters();
      expect(params, {
        'q': 'تمثال',
        'category': 'deities',
        'museum': 'm01',
        'city': 'c01',
        'period': 'late_period',
        'sort': 'newest',
      });
      expect(CollectionQuery.fromQueryParameters(params), query);
      expect(CollectionQuery.fromQueryParameters(params).hashCode, query.hashCode);
    });

    test('blank parameters become null and unknown sort becomes catalogue', () {
      final CollectionQuery query = CollectionQuery.fromQueryParameters(const {
        'category': '  ',
        'museum': '',
        'sort': 'sideways',
      });
      expect(query, const CollectionQuery());
    });

    test('blank text is not serialised; text is trimmed', () {
      expect(const CollectionQuery(text: '   ').toQueryParameters(), isEmpty);
      expect(const CollectionQuery(text: '  ايزيس ').toQueryParameters(), {'q': 'ايزيس'});
    });

    test('copyWith can clear a filter, cleared() keeps the sort', () {
      const CollectionQuery query = CollectionQuery(text: 'x', categoryKey: 'deities', sort: CollectionSort.name);
      expect(query.copyWith(categoryKey: () => null).categoryKey, isNull);
      expect(query.copyWith(text: 'y').categoryKey, 'deities');
      expect(query.cleared(), const CollectionQuery(sort: CollectionSort.name));
      expect(query.hasFilters, isTrue);
    });
  });
}
