import 'dart:async';

import 'package:audioplayers/audioplayers.dart';

import 'audio_playback.dart';

/// Non-web platforms (Android today): a real player backed by the
/// `audioplayers` package, matching [AudioPlayback]'s contract exactly like
/// `audio_playback_web.dart`'s browser-element implementation does.
AudioPlayback createPlatformAudioPlayback(
  String url, {
  required void Function() onStartPlaying,
  required void Function() onDisposed,
}) => _AudioplayersPlayback(url, onStartPlaying: onStartPlaying, onDisposed: onDisposed);

class _AudioplayersPlayback extends AudioPlayback {
  _AudioplayersPlayback(this._url, {required this.onStartPlaying, required this.onDisposed}) {
    // `audioplayers` initializes its platform channel through a chain of
    // unawaited Futures/completers of its own; on a platform or test
    // environment where that channel isn't registered (e.g. a plain VM
    // test), the resulting error can otherwise surface well after this
    // constructor returns, as an uncaught zone error instead of
    // [AudioStatus.error]. Everything that touches the player is run
    // inside its own guarded zone so that failure is always caught here.
    runZonedGuarded(_init, (Object _, StackTrace _) => _reportError());
  }

  final String _url;
  final void Function() onStartPlaying;
  final void Function() onDisposed;
  late final AudioPlayer _player;
  bool _ready = false;
  bool _prepared = false;

  void _init() {
    _player = AudioPlayer();
    _player.onPlayerStateChanged.listen(_onStateChanged, onError: (Object _) => _reportError());
    _player.onDurationChanged.listen(
      (duration) => value = value.copyWith(duration: duration),
      onError: (Object _) {},
    );
    _player.onPositionChanged.listen(
      (position) => value = value.copyWith(position: position),
      onError: (Object _) {},
    );
    _player.onPlayerComplete.listen(
      (_) => value = value.copyWith(status: AudioStatus.ended, position: Duration.zero),
      onError: (Object _) {},
    );
    _ready = true;
  }

  void _reportError() => value = value.copyWith(status: AudioStatus.error);

  /// A bundled recording is an asset key (`assets/audio/...`), not a URL:
  /// it must be read from the app bundle, which [AssetSource] does (its
  /// keys are relative to `assets/`). Anything with a scheme is a real URL.
  Source get _source {
    const String assetPrefix = 'assets/';
    if (!_url.contains('://') && _url.startsWith(assetPrefix)) {
      return AssetSource(_url.substring(assetPrefix.length));
    }
    return UrlSource(_url);
  }

  void _onStateChanged(PlayerState state) {
    switch (state) {
      case PlayerState.playing:
        value = value.copyWith(status: AudioStatus.playing);
        onStartPlaying();
      case PlayerState.paused:
        value = value.copyWith(status: AudioStatus.paused);
      case PlayerState.completed:
        value = value.copyWith(status: AudioStatus.ended, position: Duration.zero);
      case PlayerState.stopped:
      case PlayerState.disposed:
        break;
    }
  }

  /// A platform channel call that never replies (e.g. the plugin failed to
  /// register) must not leave the control stuck on a spinner forever.
  static const Duration _channelTimeout = Duration(seconds: 8);

  @override
  Future<void> play() async {
    if (!_ready) {
      _reportError();
      return;
    }
    value = value.copyWith(status: AudioStatus.loading);
    try {
      if (!_prepared) {
        await _player.setSource(_source).timeout(_channelTimeout);
        _prepared = true;
      }
      await _player.resume().timeout(_channelTimeout);
    } catch (_) {
      _reportError();
    }
  }

  @override
  void pause() {
    if (_ready) _player.pause();
  }

  @override
  void seek(Duration position) {
    if (_ready) _player.seek(position);
  }

  @override
  void dispose() {
    if (_ready) _player.dispose();
    onDisposed();
    super.dispose();
  }
}
