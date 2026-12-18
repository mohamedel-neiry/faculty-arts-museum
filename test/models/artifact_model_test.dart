import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/models/artifact.dart';
import 'package:kfs_digital_museum/models/museum_collection.dart';
import 'package:kfs_digital_museum/repositories/artifact_repository.dart';

Artifact _roundTrip(Artifact artifact) =>
    Artifact.fromJson((jsonDecode(jsonEncode(artifact.toJson())) as Map).cast<String, dynamic>());

void _expectSameArtifact(Artifact actual, Artifact expected) {
  expect(actual.id, expected.id);
  expect(actual.workingId, expected.workingId);
  expect(actual.sequence, expected.sequence);
  expect(actual.pdfPage, expected.pdfPage);
  for (final ArtifactField field in ArtifactField.values) {
    expect(actual.source[field], expected.source[field], reason: '${expected.id} source ${field.key}');
    expect(actual.english[field], expected.english[field], reason: '${expected.id} en ${field.key}');
  }
  expect(actual.derived.periodKey, expected.derived.periodKey);
  expect(actual.derived.dynasties, expected.derived.dynasties);
  expect(actual.derived.dateRangeMin, expected.derived.dateRangeMin);
  expect(actual.derived.dateRangeMax, expected.derived.dateRangeMax);
  expect(actual.derived.era, expected.derived.era);
  expect(actual.derived.heightCm, expected.derived.heightCm);
  expect(actual.derived.sortYear, expected.derived.sortYear);
  expect(actual.media.images, expected.media.images);
  expect(actual.media.audioAr, expected.media.audioAr);
  expect(actual.media.audioEn, expected.media.audioEn);
  expect(actual.media.model3d, expected.media.model3d);
  expect(actual.museumId, expected.museumId);
  expect(actual.cityId, expected.cityId);
  expect(actual.categoryId, expected.categoryId);
  expect(actual.objectType, expected.objectType);
  expect(actual.issueCount, expected.issueCount);
  expect(actual.toJson(), expected.toJson());
}

void main() {
  late MuseumCollection collection;

  setUpAll(() {
    collection = SeedArtifactRepository.parseSeed(File(SeedArtifactRepository.assetPath).readAsStringSync());
  });

  group('Artifact JSON', () {
    test('toJson -> fromJson round trip keeps every field of all 21 seed artifacts', () {
      for (final Artifact artifact in collection.artifacts) {
        _expectSameArtifact(_roundTrip(artifact), artifact);
      }
    });

    test('round trip keeps English text and media when present', () {
      const Artifact artifact = Artifact(
        id: 'ART-0100',
        workingId: 'x100',
        sequence: 100,
        pdfPage: 101,
        source: ArtifactText({ArtifactField.name: 'تمثال تجريبي', ArtifactField.date: '1345 قبل الميلاد'}),
        english: ArtifactText({ArtifactField.name: 'Test statue'}),
        derived: ArtifactDerived(
          periodKey: 'new_kingdom',
          dynasties: [18, 19],
          dateRangeMin: 1300,
          dateRangeMax: 1345,
          era: 'BCE',
          heightCm: 48.5,
        ),
        media: ArtifactMedia(
          images: ['a.jpg', 'b.jpg'],
          audioAr: 'ar.mp3',
          audioEn: 'en.mp3',
          model3d: 'scan.glb',
        ),
        museumId: 'm01',
        cityId: 'c01',
        categoryId: 'cat01',
        objectType: 'statue',
        issueCount: 3,
      );
      final Artifact copy = _roundTrip(artifact);
      _expectSameArtifact(copy, artifact);
      expect(copy.hasEnglish(ArtifactField.name), isTrue);
      expect(copy.hasEnglish(ArtifactField.description), isFalse);
      expect(copy.media.hasImages, isTrue);
      expect(copy.derived.sortYear, -1345);
    });

    test('missing values stay null after a round trip (ART-0020)', () {
      final Artifact artifact = collection.artifactById('ART-0020')!;
      final Artifact copy = _roundTrip(artifact);
      expect(copy.source[ArtifactField.provenance], isNull);
      expect(copy.source[ArtifactField.description], isNull);
      expect(copy.toJson()['source'], containsPair('provenance', null));
    });

    test('equality is by permanent ID', () {
      final Artifact artifact = collection.artifacts.first;
      expect(_roundTrip(artifact), artifact);
      expect(_roundTrip(artifact).hashCode, artifact.hashCode);
      expect(artifact, isNot(collection.artifacts[1]));
    });
  });

  group('ArtifactText', () {
    test('blank values count as not provided; stored values are not trimmed', () {
      final ArtifactText text = ArtifactText.fromJson(const {'name': '  تمثال  ', 'museum': '   ', 'date': null});
      expect(text[ArtifactField.name], '  تمثال  ');
      expect(text.has(ArtifactField.museum), isFalse);
      expect(text[ArtifactField.date], isNull);
      expect(text.isEmpty, isFalse);
      expect(ArtifactText.fromJson(const {}).isEmpty, isTrue);
    });
  });

  group('ArtifactDerived.sortYear', () {
    test('BCE years are negative, CE positive, missing era or year gives null', () {
      expect(const ArtifactDerived(dateRangeMin: 100, dateRangeMax: 200, era: 'BCE').sortYear, -200);
      expect(const ArtifactDerived(dateRangeMin: 100, era: 'CE').sortYear, 100);
      expect(const ArtifactDerived(dateRangeMin: 100, dateRangeMax: 200).sortYear, isNull);
      expect(const ArtifactDerived(era: 'CE').sortYear, isNull);
    });
  });

  test('permanentIdFor pads to four digits', () {
    expect(Artifact.permanentIdFor(1), 'ART-0001');
    expect(Artifact.permanentIdFor(21), 'ART-0021');
    expect(Artifact.permanentIdFor(1234), 'ART-1234');
  });
}
