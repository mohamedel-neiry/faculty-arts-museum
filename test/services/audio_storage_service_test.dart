import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/services/audio_storage_service.dart';

void main() {
  group('NotConfiguredAudioStorageService', () {
    const NotConfiguredAudioStorageService service = NotConfiguredAudioStorageService();

    test('upload throws AudioStorageUnavailableException without producing a URL', () {
      expect(
        () => service.upload(artifactId: 'ART-0001', language: 'ar', bytes: Uint8List(0), fileExtension: 'mp3'),
        throwsA(isA<AudioStorageUnavailableException>()),
      );
    });

    test('delete throws AudioStorageUnavailableException', () {
      expect(() => service.delete('https://example.com/audio.mp3'), throwsA(isA<AudioStorageUnavailableException>()));
    });
  });
}
