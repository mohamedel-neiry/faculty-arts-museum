import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/models/artifact.dart';
import 'package:kfs_digital_museum/models/museum_collection.dart';
import 'package:kfs_digital_museum/repositories/artifact_repository.dart';

/// The data file as it lies on disk, read independently of the app code.
final File _seedFile = File(SeedArtifactRepository.assetPath);

/// Serves the real seed with one character changed in the middle of the
/// Arabic text, so a single altered byte must be detected.
class _TamperedBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final Uint8List original = _seedFile.readAsBytesSync();
    final String text = utf8.decode(original).replaceFirst('شيخ البلد', 'شيخ البلدة');
    final Uint8List bytes = Uint8List.fromList(utf8.encode(text));
    return ByteData.sublistView(bytes);
  }
}

/// Serves the real, unchanged bytes and counts the loads.
///
/// Overrides [loadString] too (not just [load]) so that the repository's
/// separate, best-effort load of the media manifest never reaches [load]
/// and skews [loads]: these tests are about the seed asset's own retry and
/// caching behaviour, not about media.
class _CountingBundle extends CachingAssetBundle {
  int loads = 0;

  @override
  Future<ByteData> load(String key) async {
    loads++;
    return ByteData.sublistView(_seedFile.readAsBytesSync());
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async => '{}';
}

class _ConnectionDropped implements Exception {
  const _ConnectionDropped();
}

/// Fails the first load (like a dropped connection), then serves the real
/// bytes.
class _FlakyBundle extends CachingAssetBundle {
  _FlakyBundle({this.synchronous = false});

  final bool synchronous;
  int loads = 0;

  @override
  Future<ByteData> load(String key) {
    loads++;
    if (loads == 1) {
      if (synchronous) throw const _ConnectionDropped();
      return Future<ByteData>.error(const _ConnectionDropped());
    }
    return Future<ByteData>.value(ByteData.sublistView(_seedFile.readAsBytesSync()));
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async => '{}';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Map<String, dynamic> raw;
  late List<Map<String, dynamic>> rawArtifacts;
  late MuseumCollection collection;

  setUpAll(() async {
    raw = (jsonDecode(_seedFile.readAsStringSync()) as Map).cast<String, dynamic>();
    rawArtifacts = [for (final Object? a in raw['artifacts'] as List) (a as Map).cast<String, dynamic>()];
    collection = await SeedArtifactRepository().loadCollection();
  });

  group('integrity', () {
    test('the bundled asset hashes to the recorded SHA-256', () async {
      final ByteData data = await rootBundle.load(SeedArtifactRepository.assetPath);
      final String bundled = sha256.convert(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes)).toString();
      expect(bundled, SeedArtifactRepository.expectedSha256);
    });

    test('the data file on disk hashes to the same SHA-256', () {
      final String onDisk = sha256.convert(_seedFile.readAsBytesSync()).toString();
      expect(onDisk, SeedArtifactRepository.expectedSha256);
    });

    test('a tampered bundle is refused with SeedIntegrityException', () async {
      final SeedArtifactRepository repository = SeedArtifactRepository(bundle: _TamperedBundle());
      await expectLater(
        repository.loadCollection(),
        throwsA(
          isA<SeedIntegrityException>()
              .having((e) => e.expected, 'expected', SeedArtifactRepository.expectedSha256)
              .having((e) => e.actual, 'actual', isNot(SeedArtifactRepository.expectedSha256)),
        ),
      );
    });

    test('a failed load is not cached; a successful load is', () async {
      final _CountingBundle bundle = _CountingBundle();
      final SeedArtifactRepository repository = SeedArtifactRepository(bundle: bundle);
      final MuseumCollection first = await repository.loadCollection();
      final MuseumCollection second = await repository.loadCollection();
      expect(identical(first, second), isTrue);
      expect(bundle.loads, 1);

      final SeedArtifactRepository tampered = SeedArtifactRepository(bundle: _TamperedBundle());
      await expectLater(tampered.loadCollection(), throwsA(isA<SeedIntegrityException>()));
      await expectLater(tampered.loadCollection(), throwsA(isA<SeedIntegrityException>()));
    });

    test('a dropped connection is retried for real: the next load fetches again and succeeds', () async {
      final _FlakyBundle bundle = _FlakyBundle();
      final SeedArtifactRepository repository = SeedArtifactRepository(bundle: bundle);
      await expectLater(repository.loadCollection(), throwsA(isA<_ConnectionDropped>()));
      final MuseumCollection retried = await repository.loadCollection();
      expect(retried.artifacts, hasLength(21));
      expect(bundle.loads, 2);
      // Once loaded, the collection is kept.
      await repository.loadCollection();
      expect(bundle.loads, 2);
    });

    test('a bundle that throws synchronously is not cached either', () async {
      final _FlakyBundle bundle = _FlakyBundle(synchronous: true);
      final SeedArtifactRepository repository = SeedArtifactRepository(bundle: bundle);
      await expectLater(repository.loadCollection(), throwsA(isA<_ConnectionDropped>()));
      expect((await repository.loadCollection()).artifacts, hasLength(21));
    });
  });

  group('artifacts', () {
    test('21 artifacts ART-0001..ART-0021 in PDF order', () {
      expect(collection.artifacts, hasLength(21));
      for (int i = 0; i < 21; i++) {
        final Artifact artifact = collection.artifacts[i];
        final int sequence = i + 1;
        expect(artifact.id, 'ART-${sequence.toString().padLeft(4, '0')}');
        expect(artifact.sequence, sequence);
        expect(artifact.pdfPage, sequence + 1);
        expect(collection.artifactById(artifact.id), same(artifact));
      }
      expect(collection.artifactById('ART-0022'), isNull);
    });

    test('working IDs are kept for traceability', () {
      for (final Map<String, dynamic> record in rawArtifacts) {
        final int sequence = ((record['source'] as Map)['sequence'] as num).toInt();
        expect(collection.artifacts[sequence - 1].workingId, record['id']);
      }
    });

    test('seed fidelity: all 210 cells equal the raw Arabic character for character', () {
      int filled = 0;
      final List<String> empty = [];
      for (final Map<String, dynamic> record in rawArtifacts) {
        final Map<String, dynamic> source = (record['source'] as Map).cast<String, dynamic>();
        final Artifact artifact = collection.artifactById(
          Artifact.permanentIdFor((source['sequence'] as num).toInt()),
        )!;
        final Map<String, dynamic> ar = (record['ar'] as Map).cast<String, dynamic>();
        for (final ArtifactField field in ArtifactField.values) {
          final Object? rawValue = ar[field.key];
          final String? loaded = artifact.source[field];
          if (rawValue is String && rawValue.isNotEmpty) {
            filled++;
            expect(loaded, rawValue, reason: '${artifact.id} ${field.key}');
            expect(loaded!.codeUnits, rawValue.codeUnits, reason: '${artifact.id} ${field.key}');
            expect(artifact.source.has(field), isTrue);
          } else {
            empty.add('${artifact.id}.${field.key}');
            expect(loaded, isNull, reason: '${artifact.id} ${field.key}');
            expect(artifact.source.has(field), isFalse);
          }
        }
      }
      expect(filled + empty.length, 210);
      expect(filled, 208);
      expect(empty, ['ART-0020.provenance', 'ART-0020.description']);
    });

    test('the English layer is empty for every artifact', () {
      for (final Artifact artifact in collection.artifacts) {
        expect(artifact.english.isEmpty, isTrue, reason: artifact.id);
        for (final ArtifactField field in ArtifactField.values) {
          expect(artifact.hasEnglish(field), isFalse);
        }
      }
    });

    // Two of the 21 have no matching recording in museum_media/audio
    // (confirmed with the project owner before data/artifact_audio.json
    // was generated); every other artifact has both languages.
    const Set<String> artifactsWithoutAudio = {'ART-0013', 'ART-0020'};

    test('every artifact has at least one real photograph, no 3D scan; audio guides where recorded', () {
      // Real photographs were extracted from صور قطع متحف الكليه.pdf (kept
      // unmodified) and are overlaid from data/artifact_media.json; audio
      // guides are overlaid from data/artifact_audio.json the same way. The
      // protected seed file itself still carries no media.
      for (final Artifact artifact in collection.artifacts) {
        expect(artifact.media.hasImages, isTrue, reason: artifact.id);
        for (final String image in artifact.media.images) {
          expect(image, startsWith('assets/images/artifacts/${artifact.id}-'), reason: artifact.id);
        }
        if (artifactsWithoutAudio.contains(artifact.id)) {
          expect(artifact.media.audioAr, isNull, reason: artifact.id);
          expect(artifact.media.audioEn, isNull, reason: artifact.id);
        } else {
          expect(artifact.media.audioAr, 'assets/audio/artifacts/${artifact.id}-ar.mp3', reason: artifact.id);
          expect(artifact.media.audioEn, 'assets/audio/artifacts/${artifact.id}-en.mp3', reason: artifact.id);
        }
        expect(artifact.media.model3d, isNull, reason: artifact.id);
      }
    });

    test('the protected seed file itself still carries no media', () {
      for (final Map<String, dynamic> a in rawArtifacts) {
        expect(a.containsKey('media'), isFalse);
      }
    });

    test('nameAr is the source name exactly', () {
      for (final Artifact artifact in collection.artifacts) {
        expect(artifact.nameAr, artifact.source[ArtifactField.name]);
      }
    });
  });

  group('categories, museums and cities', () {
    test('5 proposed categories with counts 4/8/5/2/2', () {
      expect(
        [for (final MuseumCategory c in collection.categories) c.key],
        ['royal_sculpture', 'deities', 'private_individuals', 'funerary', 'stelae'],
      );
      final Map<String, int> counts = {
        for (final MuseumCategory c in collection.categories) c.key: collection.countInCategory(c.id),
      };
      expect(counts, {'royal_sculpture': 4, 'deities': 8, 'private_individuals': 5, 'funerary': 2, 'stelae': 2});
      expect(counts.values.fold<int>(0, (a, b) => a + b), 21);
      for (final MuseumCategory c in collection.categories) {
        expect(collection.artifactsInCategory(c.id), hasLength(counts[c.key]));
        expect(collection.categoryByKey(c.key), same(c));
        expect(collection.categoryById(c.id), same(c));
      }
    });

    test('category Arabic names come from the seed proposal unchanged', () {
      final List<Object?> rawNames = [
        for (final Object? c in raw['categories_proposed'] as List) (c as Map)['name_ar_proposed'],
      ];
      expect([for (final MuseumCategory c in collection.categories) c.nameAr], rawNames);
    });

    test('8 museums and 8 cities, every reference resolves', () {
      expect(collection.museums, hasLength(8));
      expect(collection.cities, hasLength(8));
      for (final Artifact artifact in collection.artifacts) {
        expect(collection.museumById(artifact.museumId), isNotNull, reason: artifact.id);
        expect(collection.cityById(artifact.cityId), isNotNull, reason: artifact.id);
        expect(collection.categoryById(artifact.categoryId), isNotNull, reason: artifact.id);
      }
      expect(collection.museumById('m99'), isNull);
      expect(collection.cityById(null), isNull);
    });

    test('relatedTo never returns the artifact itself and prefers the same category', () {
      for (final Artifact artifact in collection.artifacts) {
        final List<Artifact> related = collection.relatedTo(artifact);
        expect(related, isNot(contains(artifact)), reason: artifact.id);
        expect(related.length, lessThanOrEqualTo(4));
        expect(related.toSet(), hasLength(related.length));

        final int sameCategoryAvailable = collection.countInCategory(artifact.categoryId!) - 1;
        final int expectedLeading = sameCategoryAvailable < 4 ? sameCategoryAvailable : 4;
        for (int i = 0; i < expectedLeading; i++) {
          expect(related[i].categoryId, artifact.categoryId, reason: '${artifact.id} position $i');
        }
      }
    });

    test('relatedTo respects the limit', () {
      final Artifact first = collection.artifacts.first;
      expect(collection.relatedTo(first, limit: 2), hasLength(2));
      expect(collection.relatedTo(first, limit: 0), isEmpty);
    });

    test('the collection lists cannot be modified', () {
      expect(() => collection.artifacts.add(collection.artifacts.first), throwsUnsupportedError);
      expect(() => collection.categories.clear(), throwsUnsupportedError);
    });
  });
}
