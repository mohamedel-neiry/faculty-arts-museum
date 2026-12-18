import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'audio_playback.dart';

/// The browser's `HTMLAudioElement`, created with `new Audio(url)`.
@JS('Audio')
extension type _HtmlAudio._(JSObject _) implements JSObject {
  external factory _HtmlAudio(String src);

  external JSPromise<JSAny?> play();
  external void pause();
  external void load();
  external void removeAttribute(String name);

  external double get currentTime;
  external set currentTime(double value);

  /// NaN until the metadata is loaded; Infinity for live streams.
  external double get duration;
  external bool get paused;
  external set preload(String value);

  external void addEventListener(String type, JSFunction listener);
  external void removeEventListener(String type, JSFunction listener);
}

AudioPlayback createPlatformAudioPlayback(
  String url, {
  required void Function() onStartPlaying,
  required void Function() onDisposed,
}) => _WebAudioPlayback(url, onStartPlaying: onStartPlaying, onDisposed: onDisposed);

/// A bundled recording arrives as its asset key (`assets/audio/...`), but
/// the web build serves assets under their own directory
/// (`assets/assets/audio/...`), and a bare relative path would resolve
/// against the current route (`/artifacts/ART-0001/...`), not the site
/// root. Flutter's asset manager gives the real served URL (it already
/// leaves full URLs untouched).
String _servedUrl(String url) => ui_web.assetManager.getAssetUrl(url);

class _WebAudioPlayback extends AudioPlayback {
  _WebAudioPlayback(String url, {required this.onStartPlaying, required this.onDisposed})
    // 'none': nothing is downloaded until the visitor presses Play (the
    // duration appears once playback starts).
    : _audio = _HtmlAudio(_servedUrl(url))..preload = 'none' {
    _listen('loadedmetadata', _updateDuration);
    _listen('durationchange', _updateDuration);
    _listen('timeupdate', _updatePosition);
    _listen('playing', () => _set(AudioStatus.playing));
    _listen('waiting', () => _set(AudioStatus.loading));
    _listen('pause', () {
      if (value.status != AudioStatus.ended && value.status != AudioStatus.error) _set(AudioStatus.paused);
    });
    _listen('ended', () => _set(AudioStatus.ended));
    _listen('error', () => _set(AudioStatus.error));
  }

  final _HtmlAudio _audio;
  final void Function() onStartPlaying;
  final void Function() onDisposed;
  final Map<String, JSFunction> _listeners = {};
  bool _disposed = false;

  /// Set by [pause]: a pending play() then rejects with an AbortError,
  /// which is the visitor stopping it, not a failure.
  bool _pauseRequested = false;

  void _listen(String type, void Function() handler) {
    final JSFunction listener = ((JSAny? _) {
      if (!_disposed) handler();
    }).toJS;
    _listeners[type] = listener;
    _audio.addEventListener(type, listener);
  }

  void _set(AudioStatus status) {
    if (_disposed) return;
    value = value.copyWith(status: status);
  }

  static Duration? _toDuration(double seconds) {
    if (seconds.isNaN || seconds.isInfinite || seconds < 0) return null;
    return Duration(milliseconds: (seconds * 1000).round());
  }

  void _updateDuration() {
    final Duration? duration = _toDuration(_audio.duration);
    if (duration == null) return;
    value = AudioPlaybackState(
      status: value.status == AudioStatus.idle ? AudioStatus.paused : value.status,
      position: value.position,
      duration: duration,
    );
  }

  void _updatePosition() {
    if (_disposed) return;
    value = value.copyWith(position: _toDuration(_audio.currentTime) ?? Duration.zero);
  }

  @override
  Future<void> play() async {
    if (_disposed) return;
    if (value.status == AudioStatus.error) _audio.load();
    if (value.status == AudioStatus.ended) _audio.currentTime = 0;
    onStartPlaying();
    _pauseRequested = false;
    _set(AudioStatus.loading);
    try {
      await _audio.play().toDart;
    } on Object {
      if (_disposed || !_audio.paused) return;
      // Stopped while loading (pause() or the other recording starting):
      // paused. Otherwise a refused autoplay, an unsupported format or a
      // network failure.
      _set(_pauseRequested ? AudioStatus.paused : AudioStatus.error);
    }
  }

  @override
  void pause() {
    if (_disposed) return;
    _pauseRequested = true;
    _audio.pause();
    if (value.status == AudioStatus.loading) _set(AudioStatus.paused);
  }

  @override
  void seek(Duration position) {
    if (_disposed) return;
    _audio.currentTime = position.inMilliseconds / 1000;
    value = value.copyWith(
      position: position,
      status: value.status == AudioStatus.ended ? AudioStatus.paused : value.status,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _audio.pause();
    // A lambda, not a tear-off: dart2js forbids tear-offs of external
    // interop members.
    // ignore: unnecessary_lambdas
    _listeners.forEach((type, listener) => _audio.removeEventListener(type, listener));
    _listeners.clear();
    // Releases the network connection and the decoded audio.
    _audio
      ..removeAttribute('src')
      ..load();
    onDisposed();
    super.dispose();
  }
}
