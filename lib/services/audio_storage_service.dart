import 'dart:typed_data';

/// Where a newly uploaded/recorded audio recording ends up. Never fabricate
/// one of these — only a real [AudioStorageService] implementation may
/// construct it, after the bytes are actually durably stored somewhere a
/// URL can later fetch them back.
class AudioUploadResult {
  const AudioUploadResult({required this.url, required this.durationSeconds, required this.sizeBytes});

  final String url;
  final double durationSeconds;
  final int sizeBytes;
}

/// Thrown by [NotConfiguredAudioStorageService] and any other
/// not-yet-usable implementation. The UI must show this message to the
/// admin, never crash or silently invent a fake URL.
class AudioStorageUnavailableException implements Exception {
  const AudioStorageUnavailableException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Uploads/deletes audio guide recordings for artifacts. Implementations
/// are swappable: Firebase Storage needs the paid Blaze plan, so a
/// Spark-only deployment needs a different provider (Supabase Storage is
/// under evaluation as of Phase 4 — see the project conversation; nothing
/// is wired up yet). `firestore.rules`'s admin-only artifact write rule is
/// unaffected by this service: Firestore still decides who may attach a
/// URL to an artifact, this service only ever produces the URL.
abstract interface class AudioStorageService {
  /// Uploads [bytes] (already known to be a valid, size-checked audio file)
  /// for [artifactId]'s [language] (`'ar'` or `'en'`) recording, returning
  /// its durable URL. Throws [AudioStorageUnavailableException] when no
  /// provider is configured yet.
  Future<AudioUploadResult> upload({
    required String artifactId,
    required String language,
    required Uint8List bytes,
    required String fileExtension,
  });

  /// Deletes a previously uploaded recording by its [url]. Throws
  /// [AudioStorageUnavailableException] when no provider is configured yet.
  Future<void> delete(String url);
}

/// The only [AudioStorageService] that exists until the user approves a
/// real storage provider. Every call fails clearly; it never uploads
/// anywhere and never fabricates a URL. Swapping in a real implementation
/// later is the one-line change in `lib/providers/audio_providers.dart`.
class NotConfiguredAudioStorageService implements AudioStorageService {
  const NotConfiguredAudioStorageService();

  static const String _message =
      'Audio storage is not configured yet — pending the user\'s approval of a storage provider.';

  @override
  Future<AudioUploadResult> upload({
    required String artifactId,
    required String language,
    required Uint8List bytes,
    required String fileExtension,
  }) async {
    throw const AudioStorageUnavailableException(_message);
  }

  @override
  Future<void> delete(String url) async {
    throw const AudioStorageUnavailableException(_message);
  }
}
