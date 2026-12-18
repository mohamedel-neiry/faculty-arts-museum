import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart' show AssetBundle, ByteData, rootBundle;

import '../models/artifact.dart';
import '../models/museum_collection.dart';

/// Source of the public collection. The bundled seed implements it now;
/// a Firestore implementation replaces it in Phase 5 (published only).
abstract interface class ArtifactRepository {
  Future<MuseumCollection> loadCollection();
}

/// Thrown when the bundled seed does not match its recorded hash: the app
/// then refuses to show possibly altered source text.
class SeedIntegrityException implements Exception {
  const SeedIntegrityException(this.expected, this.actual);

  final String expected;
  final String actual;

  @override
  String toString() => 'SeedIntegrityException: expected $expected, found $actual';
}

/// Reads `data/artifacts.draft.json` (bundled unchanged as an asset) and
/// verifies its SHA-256 before parsing it.
class SeedArtifactRepository implements ArtifactRepository {
  SeedArtifactRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  /// The bundled seed, byte-identical to the analysed data file.
  static const String assetPath = 'data/artifacts.draft.json';

  /// SHA-256 of [assetPath] as analysed in Phase 0 (never edited since).
  static const String expectedSha256 = '61cd91a7450af07b73b77fd31949fc9611e07784d3349cae72c541f3914ded5e';

  /// Real photographs, extracted from صور قطع متحف الكليه.pdf (kept
  /// unmodified) and matched to each artifact by its `source.sequence`.
  /// Loaded separately so the protected seed file above never needs to be
  /// touched to attach media to it. Not hash-checked: unlike the seed text,
  /// this file holds no source-of-truth catalogue data, only asset paths.
  static const String mediaManifestAssetPath = 'data/artifact_media.json';

  /// Arabic/English audio guide recordings, matched to each artifact by
  /// name review (see data/artifact_audio.json for the mapping basis) and
  /// bundled under stable per-artifact asset paths. Not every artifact has
  /// one; loaded the same optional way as [mediaManifestAssetPath].
  static const String audioManifestAssetPath = 'data/artifact_audio.json';

  final AssetBundle _bundle;
  Future<MuseumCollection>? _cache;

  /// The first successful load is kept; a failed one is forgotten, so a
  /// retry (after a dropped connection, say) really loads the file again.
  @override
  Future<MuseumCollection> loadCollection() {
    final Future<MuseumCollection>? cached = _cache;
    if (cached != null) return cached;
    final Future<MuseumCollection> loading = _load();
    _cache = loading;
    loading.then<void>(
      (_) {},
      onError: (Object _) {
        if (identical(_cache, loading)) _cache = null;
      },
    );
    return loading;
  }

  Future<MuseumCollection> _load() async {
    final ByteData data = await _bundle.load(assetPath);
    final List<int> bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    final String actual = sha256.convert(bytes).toString();
    if (actual != expectedSha256) throw SeedIntegrityException(expectedSha256, actual);
    final String? mediaJsonText = await _loadOptionalManifest(mediaManifestAssetPath);
    final String? audioJsonText = await _loadOptionalManifest(audioManifestAssetPath);
    return parseSeed(utf8.decode(bytes), mediaJsonText: mediaJsonText, audioJsonText: audioJsonText);
  }

  /// Reads an optional overlay manifest; null when it is not bundled (a
  /// missing file, a read error, or — only ever observed in `flutter_test`,
  /// never in a real app — a bundle that never calls back at all for a key
  /// loaded in an earlier test). The timeout turns that last case into the
  /// same "not bundled yet" outcome instead of hanging the whole collection.
  Future<String?> _loadOptionalManifest(String path) async {
    try {
      return await _bundle.loadString(path).timeout(const Duration(seconds: 5));
    } catch (_) {
      return null;
    }
  }

  /// Parses seed JSON text into a [MuseumCollection] (artifacts in PDF
  /// order). [mediaJsonText], when given, is `data/artifact_media.json`:
  /// `{"images": {"ART-0001": ["assets/images/artifacts/ART-0001-1.jpg", ...], ...}}`,
  /// and [audioJsonText], when given, is `data/artifact_audio.json`:
  /// `{"audio": {"ART-0001": {"ar": "assets/audio/artifacts/ART-0001-ar.mp3", "en": "..."}, ...}}`,
  /// both overlaid onto the matching artifact by permanent id. The protected
  /// seed text itself is never changed to carry either.
  static MuseumCollection parseSeed(String jsonText, {String? mediaJsonText, String? audioJsonText}) {
    final Map<String, dynamic> json = (jsonDecode(jsonText) as Map).cast<String, dynamic>();
    List<Map<String, dynamic>> list(String key) => [
      for (final Object? e in (json[key] as List?) ?? const []) (e as Map).cast<String, dynamic>(),
    ];
    Map<String, dynamic> mediaById = const {};
    if (mediaJsonText != null) {
      final Map<String, dynamic> mediaJson = (jsonDecode(mediaJsonText) as Map).cast<String, dynamic>();
      mediaById = (mediaJson['images'] as Map?)?.cast<String, dynamic>() ?? const {};
    }
    Map<String, dynamic> audioById = const {};
    if (audioJsonText != null) {
      final Map<String, dynamic> audioJson = (jsonDecode(audioJsonText) as Map).cast<String, dynamic>();
      audioById = (audioJson['audio'] as Map?)?.cast<String, dynamic>() ?? const {};
    }
    final List<Artifact> artifacts = [
      for (final Map<String, dynamic> a in list('artifacts'))
        Artifact.fromSeedJson(_withMediaOverlay(a, mediaById, audioById)),
    ]..sort((a, b) => a.sequence.compareTo(b.sequence));
    return MuseumCollection(
      artifacts: artifacts,
      categories: [for (final Map<String, dynamic> c in list('categories_proposed')) MuseumCategory.fromJson(c)],
      museums: [for (final Map<String, dynamic> m in list('museums')) Museum.fromJson(m)],
      cities: [for (final Map<String, dynamic> c in list('cities')) City.fromJson(c)],
    );
  }

  /// Returns [seedArtifact] with a `media.images` list and/or `media.audio_ar`
  /// / `media.audio_en` added, when [mediaById] / [audioById] have one for
  /// this artifact's permanent id. Never mutates [seedArtifact]; the seed
  /// map parsed from the protected file is only read, and this returns a
  /// shallow copy with one extra key.
  static Map<String, dynamic> _withMediaOverlay(
    Map<String, dynamic> seedArtifact,
    Map<String, dynamic> mediaById,
    Map<String, dynamic> audioById,
  ) {
    final int sequence = ((seedArtifact['source'] as Map)['sequence'] as num).toInt();
    final String permanentId = Artifact.permanentIdFor(sequence);
    final Object? images = mediaById[permanentId];
    final Object? audio = audioById[permanentId];
    final Map<String, dynamic>? audioEntry = audio is Map ? audio.cast<String, dynamic>() : null;
    if ((images is! List || images.isEmpty) && audioEntry == null) return seedArtifact;
    return {
      ...seedArtifact,
      'media': {
        if (images is List && images.isNotEmpty) 'images': images,
        if (audioEntry != null) ...{
          'audio_ar': audioEntry['ar'],
          'audio_en': audioEntry['en'],
        },
      },
    };
  }
}
