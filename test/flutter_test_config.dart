import 'dart:async';
import 'dart:convert';

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_audioplayers_platform.dart';

/// Decodes every bundled artifact photograph once, before any test in a
/// file runs, outside the fake-async test zone where real image decode
/// (unlike a [Timer]) never completes on its own. Flutter keeps the result
/// in the process-wide [PaintingBinding.imageCache], so every later
/// `AssetImage` lookup for the same path across that file's tests is a
/// cache hit resolved in the same frame — tests get the real photographs
/// without `pumpAndSettle` stalling on real decode time.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _precacheArtifactPhotographs();
  // Now that real artifacts carry real audio guide recordings, a VM test
  // that reaches `ArtifactDetailsScreen` constructs a real `AudioPlayer`
  // (`lib/core/platform/audio_playback_stub.dart`). Its per-player event
  // channel has a name unique to that instance, so no fixed platform-channel
  // mock could cover it; `EventChannel.receiveBroadcastStream` also reports a
  // failed 'listen'/'cancel' straight to `FlutterError.onError`, not through
  // the stream's own `onError`, so no try/catch in that file can catch it
  // either. Swapping in audioplayers' own (package-supported) fake platform
  // for the whole suite avoids touching a real channel at all.
  installFakeAudioplayersPlatform();
  await testMain();
}

Future<void> _precacheArtifactPhotographs() async {
  final String mediaJson = await rootBundle.loadString('data/artifact_media.json');
  final Map<String, dynamic> media = json.decode(mediaJson) as Map<String, dynamic>;
  final Map<String, dynamic> images = media['images'] as Map<String, dynamic>;
  for (final Object? paths in images.values) {
    for (final Object? path in paths! as List<Object?>) {
      final ImageProvider provider = AssetImage(path! as String);
      final Completer<void> done = Completer<void>();
      late final ImageStreamListener listener;
      listener = ImageStreamListener(
        (ImageInfo info, bool synchronousCall) {
          if (!done.isCompleted) done.complete();
        },
        onError: (Object error, StackTrace? stackTrace) {
          if (!done.isCompleted) done.complete();
        },
      );
      final ImageStream stream = provider.resolve(ImageConfiguration.empty);
      stream.addListener(listener);
      await done.future;
      stream.removeListener(listener);
    }
  }
}
