import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/models/met_artwork.dart';
import 'package:kfs_digital_museum/models/met_search_result.dart';

import '../helpers/fake_met_api.dart';

void main() {
  group('MetSearchResult.fromJson', () {
    test('reads the total and the page of IDs', () {
      final MetSearchResult result = MetSearchResult.fromJson(const {
        'total': 1146,
        'objectIDs': [543998, 556794],
      });
      expect(result.total, 1146);
      expect(result.objectIds, [543998, 556794]);
    });

    test('"objectIDs": null (no match, or past the end) is an empty page', () {
      final MetSearchResult result = MetSearchResult.fromJson(const {'total': 0, 'objectIDs': null});
      expect(result.total, 0);
      expect(result.objectIds, isEmpty);
    });

    test('missing or wrongly typed fields are read safely', () {
      final MetSearchResult result = MetSearchResult.fromJson(const {
        'total': '12',
        'objectIDs': [1, 'two', null, 3.0],
      });
      expect(result.total, 0);
      expect(result.objectIds, [1, 3]);
    });
  });

  group('MetArtwork.fromJson', () {
    test('reads every field of a real-shaped object', () {
      final MetArtwork artwork = MetArtwork.fromJson({
        ...metObjectJson(543998, title: 'Statue of Kaipunesut'),
        'primaryImage': 'https://images.example/original.jpg',
        'primaryImageSmall': 'https://images.example/small.jpg',
        'additionalImages': const ['https://images.example/2.jpg', '', 7],
      });
      expect(artwork.id, 543998);
      expect(artwork.title, 'Statue of Kaipunesut');
      expect(artwork.objectName, 'Statue');
      expect(artwork.date, 'ca. 2528–2520 BCE');
      expect(artwork.dynasty, 'Dynasty 4');
      expect(artwork.findspot, 'Saqqara, Memphite Region, Egypt');
      expect(artwork.imageUrl, 'https://images.example/original.jpg');
      expect(artwork.thumbnailUrl, 'https://images.example/small.jpg');
      expect(artwork.additionalImageUrls, ['https://images.example/2.jpg']);
      expect(artwork.allImageUrls, hasLength(2));
      expect(artwork.isPublicDomain, isTrue);
    });

    test('null, missing and wrongly typed fields become empty, never a crash', () {
      final MetArtwork artwork = MetArtwork.fromJson(const {
        'objectID': 42,
        'title': null,
        'objectName': 7,
        'primaryImage': '',
        'additionalImages': null,
        'isPublicDomain': 'yes',
      });
      expect(artwork.title, isEmpty);
      expect(artwork.objectName, isEmpty);
      expect(artwork.displayTitle, isEmpty);
      expect(artwork.imageUrl, isEmpty);
      expect(artwork.thumbnailUrl, isEmpty);
      expect(artwork.allImageUrls, isEmpty);
      expect(artwork.isPublicDomain, isFalse);
    });

    test('the object type stands in for an empty title; one image size fills the other', () {
      final MetArtwork artwork = MetArtwork.fromJson(const {
        'objectID': 1,
        'title': '  ',
        'objectName': 'Amulet',
        'primaryImageSmall': 'https://images.example/s.jpg',
      });
      expect(artwork.displayTitle, 'Amulet');
      expect(artwork.imageUrl, 'https://images.example/s.jpg');
    });

    test('an object without an objectID is refused', () {
      expect(() => MetArtwork.fromJson(const {'title': 'No ID'}), throwsFormatException);
    });
  });
}
