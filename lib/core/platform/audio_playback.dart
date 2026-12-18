/// Audio playback for the audio guide (GlassAudioPlayer).
///
/// On the web a recording plays through the browser's own `HTMLAudioElement`
/// (`new Audio(url)`), so no audio package is needed. On other platforms
/// (and in VM tests) playback is not available and every recording reports
/// an error instead of pretending to play.
library;

import 'package:flutter/foundation.dart';

import 'audio_playback_stub.dart' if (dart.library.js_interop) 'audio_playback_web.dart';

/// What a recording is doing.
enum AudioStatus {
  /// Created; nothing requested from the network yet beyond metadata.
  idle,

  /// Waiting for data (before the first play, or while buffering).
  loading,

  /// Paused (or loaded and ready to play).
  paused,
  playing,

  /// Played to the end.
  ended,

  /// The recording could not be loaded or played.
  error,
}

/// A snapshot of one recording's playback.
@immutable
class AudioPlaybackState {
  const AudioPlaybackState({this.status = AudioStatus.idle, this.position = Duration.zero, this.duration});

  final AudioStatus status;
  final Duration position;

  /// Null until the recording's length is known.
  final Duration? duration;

  bool get isPlaying => status == AudioStatus.playing;
  bool get isLoading => status == AudioStatus.loading;
  bool get hasError => status == AudioStatus.error;

  AudioPlaybackState copyWith({AudioStatus? status, Duration? position, Duration? duration}) => AudioPlaybackState(
    status: status ?? this.status,
    position: position ?? this.position,
    duration: duration ?? this.duration,
  );

  @override
  bool operator ==(Object other) =>
      other is AudioPlaybackState && other.status == status && other.position == position && other.duration == duration;

  @override
  int get hashCode => Object.hash(status, position, duration);

  @override
  String toString() => 'AudioPlaybackState($status, $position / $duration)';
}

/// One loaded recording. Listeners are notified when its state changes.
abstract class AudioPlayback extends ValueNotifier<AudioPlaybackState> {
  AudioPlayback() : super(const AudioPlaybackState());

  /// Starts or resumes playback (also retries after an error).
  Future<void> play();

  void pause();

  void seek(Duration position);

  /// Stops playback and returns to the start, keeping the recording loaded
  /// so playing it again does not download it again.
  void stop() {
    pause();
    seek(Duration.zero);
  }
}

/// Opens recordings. Tests replace it with a fake.
abstract class AudioPlaybackService {
  const AudioPlaybackService();

  AudioPlayback open(String url);
}

/// The browser's audio element on the web; unavailable elsewhere.
///
/// Only one recording plays at a time: starting one pauses the others
/// opened by this service, including one still loading or buffering (it
/// would otherwise start over the new one once its data arrives).
class PlatformAudioPlaybackService extends AudioPlaybackService {
  PlatformAudioPlaybackService();

  final Set<AudioPlayback> _open = {};

  @override
  AudioPlayback open(String url) {
    late final AudioPlayback playback;
    playback = createPlatformAudioPlayback(
      url,
      onStartPlaying: () {
        for (final AudioPlayback other in _open) {
          if (!identical(other, playback) && (other.value.isPlaying || other.value.isLoading)) other.pause();
        }
      },
      onDisposed: () => _open.remove(playback),
    );
    _open.add(playback);
    return playback;
  }
}
