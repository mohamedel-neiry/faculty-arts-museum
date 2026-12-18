import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/core/utils/arabic_normalizer.dart';
import 'package:kfs_digital_museum/models/artifact.dart';
import 'package:kfs_digital_museum/models/museum_collection.dart';
import 'package:kfs_digital_museum/repositories/artifact_repository.dart';
import 'package:kfs_digital_museum/services/collection_search.dart';

/// Advanced search (spec §8.3): search scope (name / description /
/// materials), the dynasty filter parsed from the catalogue, bilingual
/// interface vocabulary, relevance sort and the URL form of all of it.
List<String> _ids(List<Artifact> artifacts) => [for (final Artifact a in artifacts) a.id];

void main() {
  late MuseumCollection collection;

  setUpAll(() {
    collection = SeedArtifactRepository.parseSeed(File(SeedArtifactRepository.assetPath).readAsStringSync());
  });

  List<Artifact> search(CollectionQuery query) => CollectionSearch.apply(collection, query);

  /// IDs whose [field] (Arabic source) matches [text], computed independently of the scope logic.
  List<String> idsWhereField(ArtifactField field, String text) => [
    for (final Artifact a in collection.artifacts)
      if (a.source[field] case final String value when ArabicNormalizer.matches(value, text)) a.id,
  ];

  group('search by name and by description', () {
    test('a word only in a description is found by "all" and "description", not by "name"', () {
      // "تمساحان" (two crocodiles) occurs only in the description of ART-0018.
      expect(idsWhereField(ArtifactField.name, 'تمساحان'), isEmpty);
      expect(idsWhereField(ArtifactField.description, 'تمساحان'), ['ART-0018']);
      expect(_ids(search(const CollectionQuery(text: 'تمساحان'))), ['ART-0018']);
      expect(_ids(search(const CollectionQuery(text: 'تمساحان', scope: SearchScope.description))), ['ART-0018']);
      expect(search(const CollectionQuery(text: 'تمساحان', scope: SearchScope.name)), isEmpty);
    });

    test('the name scope searches exactly the names', () {
      final List<String> byName = _ids(search(const CollectionQuery(text: 'حورس', scope: SearchScope.name)));
      expect(byName, idsWhereField(ArtifactField.name, 'حورس'));
      expect(byName, containsAll(['ART-0013', 'ART-0020']));
    });

    test('the description scope searches exactly the descriptions; a missing description never matches', () {
      final List<String> byDescription = _ids(
        search(const CollectionQuery(text: 'حورس', scope: SearchScope.description)),
      );
      expect(byDescription, idsWhereField(ArtifactField.description, 'حورس'));
      // ART-0020 has no description in the catalogue.
      expect(collection.artifactById('ART-0020')!.source[ArtifactField.description], isNull);
      expect(byDescription, isNot(contains('ART-0020')));
    });

    test('the materials scope searches exactly the materials field', () {
      final List<String> byMaterials = _ids(
        search(const CollectionQuery(text: 'الجرانيت', scope: SearchScope.materials)),
      );
      expect(byMaterials, idsWhereField(ArtifactField.materialsTechniques, 'الجرانيت'));
    });

    test('description search keeps the Arabic normalisation (hamza / taa marbuta variants)', () {
      final List<String> a = _ids(search(const CollectionQuery(text: 'مومياء لقطة', scope: SearchScope.description)));
      final List<String> b = _ids(search(const CollectionQuery(text: 'موميا لقطه', scope: SearchScope.description)));
      expect(a, contains('ART-0002'));
      expect(a, b);
    });
  });

  group('English interface vocabulary', () {
    test('an English category name finds that category', () {
      expect(
        _ids(search(const CollectionQuery(text: 'Deities'))),
        _ids(search(const CollectionQuery(categoryKey: 'deities'))),
      );
      expect(_ids(search(const CollectionQuery(text: 'deities'))), hasLength(8));
    });

    test('an English and an Arabic period name find the derived period', () {
      final List<String> newKingdom = _ids(search(const CollectionQuery(periodKey: 'new_kingdom')));
      expect(newKingdom, isNotEmpty);
      expect(_ids(search(const CollectionQuery(text: 'New Kingdom'))), containsAll(newKingdom));
      expect(_ids(search(const CollectionQuery(text: 'الدولة الحديثة'))), containsAll(newKingdom));
    });

    test('an English dynasty label finds the dynasty', () {
      expect(
        _ids(search(const CollectionQuery(text: 'Dynasty 26'))),
        containsAll(_ids(search(const CollectionQuery(dynasty: 26)))),
      );
    });

    test('the vocabulary is the interface wording only (never catalogue text) and is cached', () {
      final SearchVocabulary v = SearchVocabulary.bilingual(collection);
      expect(identical(v, SearchVocabulary.bilingual(collection)), isTrue);
      final Artifact first = collection.artifactById('ART-0001')!;
      expect(v.termsFor(first), containsAll(['Old Kingdom', 'الدولة القديمة', 'Dynasty 5']));
    });

    test('English nonsense still finds nothing', () {
      expect(search(const CollectionQuery(text: 'spaceship')), isEmpty);
    });
  });

  group('metadata filters', () {
    test('dynasty filter keeps exactly the artifacts whose period field names that dynasty', () {
      final List<String> d18 = _ids(search(const CollectionQuery(dynasty: 18)));
      expect(d18, [
        for (final Artifact a in collection.artifacts)
          if (a.derived.dynasties.contains(18)) a.id,
      ]);
      expect(d18, containsAll(['ART-0004', 'ART-0009', 'ART-0019']));
      // ART-0014 names dynasties 4 and 5: either filter finds it.
      expect(_ids(search(const CollectionQuery(dynasty: 4))), ['ART-0014']);
      expect(_ids(search(const CollectionQuery(dynasty: 5))), contains('ART-0014'));
    });

    test('category, museum, period, dynasty and text combine (AND)', () {
      const CollectionQuery query = CollectionQuery(categoryKey: 'deities', dynasty: 18);
      final List<String> both = _ids(search(query));
      expect(both, ['ART-0012', 'ART-0015']);
      for (final Artifact a in search(query)) {
        expect(a.categoryId, 'cat02');
        expect(a.derived.dynasties, contains(18));
      }
      expect(_ids(search(const CollectionQuery(categoryKey: 'deities', dynasty: 18, museumId: 'm04'))), [
        'ART-0012',
        'ART-0015',
      ]);
      expect(_ids(search(const CollectionQuery(categoryKey: 'deities', dynasty: 18, text: 'حتحور'))), ['ART-0012']);
      expect(search(const CollectionQuery(categoryKey: 'deities', dynasty: 18, museumId: 'm01')), isEmpty);
      expect(_ids(search(const CollectionQuery(periodKey: 'late_period', museumId: 'm01', dynasty: 26))), [
        'ART-0007',
        'ART-0008',
        'ART-0016',
      ]);
    });

    test('a dynasty that does not occur matches nothing', () {
      expect(search(const CollectionQuery(dynasty: 99)), isEmpty);
    });
  });

  group('relevance sort', () {
    test('name matches first, then description matches, then other fields; ties in catalogue order', () {
      const String text = 'حورس';
      final List<Artifact> ranked = search(const CollectionQuery(text: text, sort: CollectionSort.relevance));
      expect(_ids(ranked)..sort(), _ids(search(const CollectionQuery(text: text)))..sort());
      final List<int> tiers = [for (final Artifact a in ranked) CollectionSearch.matchTier(a, text)];
      expect(tiers, [...tiers]..sort());
      for (int i = 1; i < ranked.length; i++) {
        if (tiers[i] == tiers[i - 1]) expect(ranked[i].sequence, greaterThan(ranked[i - 1].sequence));
      }
      expect(tiers.first, 0);
    });

    test('a description-only match ranks after name matches', () {
      // "سيرابيس" is in the name of ART-0003.
      final List<Artifact> ranked = search(const CollectionQuery(text: 'سيرابيس', sort: CollectionSort.relevance));
      expect(ranked.first.id, 'ART-0003');
    });

    test('without text, relevance is catalogue order', () {
      expect(_ids(search(const CollectionQuery(sort: CollectionSort.relevance))), _ids(collection.artifacts));
    });
  });

  group('URL form', () {
    test('scope and dynasty round trip through query parameters', () {
      const CollectionQuery query = CollectionQuery(
        text: 'حورس',
        scope: SearchScope.description,
        categoryKey: 'deities',
        museumId: 'm06',
        cityId: 'c06',
        periodKey: 'ptolemaic',
        dynasty: 30,
        sort: CollectionSort.relevance,
      );
      final Map<String, String> params = query.toQueryParameters();
      expect(params[CollectionQuery.scopeParam], 'description');
      expect(params[CollectionQuery.dynastyParam], '30');
      expect(params[CollectionQuery.sortParam], 'relevance');
      expect(CollectionQuery.fromQueryParameters(params), query);
      // Through a real URI as well.
      final Uri uri = Uri(path: '/collection', queryParameters: params);
      expect(CollectionQuery.fromQueryParameters(Uri.parse(uri.toString()).queryParameters), query);
    });

    test('defaults are not written; unknown scope and bad dynasty fall back safely', () {
      expect(const CollectionQuery(text: 'x').toQueryParameters().containsKey(CollectionQuery.scopeParam), isFalse);
      final CollectionQuery parsed = CollectionQuery.fromQueryParameters(const {'in': 'everything', 'dynasty': 'abc'});
      expect(parsed.scope, SearchScope.all);
      expect(parsed.dynasty, isNull);
      expect(CollectionQuery.fromQueryParameters(const {'dynasty': '-3'}).dynasty, isNull);
      expect(CollectionQuery.fromQueryParameters(const {'dynasty': '0'}).dynasty, isNull);
    });

    test('withoutFacets keeps text, scope and sort; cleared keeps only the sort', () {
      const CollectionQuery query = CollectionQuery(
        text: 'حورس',
        scope: SearchScope.name,
        categoryKey: 'deities',
        dynasty: 30,
        sort: CollectionSort.name,
      );
      expect(query.hasFacets, isTrue);
      expect(
        query.withoutFacets(),
        const CollectionQuery(text: 'حورس', scope: SearchScope.name, sort: CollectionSort.name),
      );
      expect(query.cleared(), const CollectionQuery(sort: CollectionSort.name));
      expect(const CollectionQuery(dynasty: 5).hasFacets, isTrue);
      expect(query.copyWith(dynasty: () => null).dynasty, isNull);
    });
  });
}
