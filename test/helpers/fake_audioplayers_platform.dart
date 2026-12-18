// Adapted from audioplayers' own test fixtures (test/fake_audioplayers_platform.dart,
// test/fake_global_audioplayers_platform.dart in the audioplayers package, trimmed to
// what this project's VM tests need): a no-op platform implementation so widget tests
// that render a real (non-placeholder) audio guide never touch a real platform channel.
//
// Without this, `AudioplayersPlatformInterface`/`GlobalAudioplayersPlatformInterface`
// default to the real channel-backed implementations, which — correctly — are not
// registered in a plain VM test; `EventChannel.receiveBroadcastStream` then reports a
// `MissingPluginException` straight to `FlutterError.onError` (not through the stream's
// own `onError`, so no amount of try/catch in `audio_playback_stub.dart` can catch it),
// failing any test that asserts no `FlutterError` occurred.
import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers_platform_interface/audioplayers_platform_interface.dart';

class FakeAudioplayersPlatform extends AudioplayersPlatformInterface {
  final Map<String, StreamController<AudioEvent>> _eventStreamControllers = {};

  @override
  Future<void> create(String playerId) async {
    _eventStreamControllers[playerId] = StreamController<AudioEvent>.broadcast();
  }

  @override
  Future<void> dispose(String playerId) async {
    await _eventStreamControllers.remove(playerId)?.close();
  }

  @override
  Future<void> emitError(String playerId, String code, String message) async {}

  @override
  Future<void> emitLog(String playerId, String message) async {}

  @override
  Future<int?> getCurrentPosition(String playerId) async => 0;

  @override
  Future<int?> getDuration(String playerId) async => 0;

  @override
  Future<void> pause(String playerId) async {}

  @override
  Future<void> release(String playerId) async {}

  @override
  Future<void> resume(String playerId) async {}

  @override
  Future<void> seek(String playerId, Duration position) async {}

  @override
  Future<void> setAudioContext(String playerId, AudioContext audioContext) async {}

  @override
  Future<void> setBalance(String playerId, double balance) async {}

  @override
  Future<void> setPlaybackRate(String playerId, double playbackRate) async {}

  @override
  Future<void> setPlayerMode(String playerId, PlayerMode playerMode) async {}

  @override
  Future<void> setReleaseMode(String playerId, ReleaseMode releaseMode) async {}

  @override
  Future<void> setSourceBytes(String playerId, Uint8List bytes, {String? mimeType}) async {
    _eventStreamControllers[playerId]?.add(const AudioEvent(eventType: AudioEventType.prepared, isPrepared: true));
  }

  @override
  Future<void> setSourceUrl(String playerId, String url, {bool? isLocal, String? mimeType}) async {
    _eventStreamControllers[playerId]?.add(const AudioEvent(eventType: AudioEventType.prepared, isPrepared: true));
  }

  @override
  Future<void> setVolume(String playerId, double volume) async {}

  @override
  Future<void> stop(String playerId) async {}

  @override
  Stream<AudioEvent> getEventStream(String playerId) => _eventStreamControllers[playerId]!.stream;
}

class FakeGlobalAudioplayersPlatform extends GlobalAudioplayersPlatformInterface {
  // Lives for the whole test process (installed once in flutter_test_config.dart);
  // nothing ever needs to close it.
  // ignore: close_sinks
  final StreamController<GlobalAudioEvent> _eventStreamController = StreamController<GlobalAudioEvent>.broadcast();

  @override
  Future<void> init() async {}

  @override
  Future<void> setGlobalAudioContext(AudioContext ctx) async {}

  @override
  Future<void> emitGlobalLog(String message) async {}

  @override
  Future<void> emitGlobalError(String code, String message) async {}

  @override
  Stream<GlobalAudioEvent> getGlobalEventStream() => _eventStreamController.stream;
}

/// Installs both fakes as the active platform implementation for the whole
/// test process. Call once, before any test runs (see `flutter_test_config.dart`).
void installFakeAudioplayersPlatform() {
  AudioplayersPlatformInterface.instance = FakeAudioplayersPlatform();
  GlobalAudioplayersPlatformInterface.instance = FakeGlobalAudioplayersPlatform();
}
