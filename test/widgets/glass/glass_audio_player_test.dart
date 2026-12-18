import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/core/platform/audio_playback.dart';
import 'package:kfs_digital_museum/core/utils/bidi.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/theme/app_theme.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_audio_player.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_icon_button.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_loading_indicator.dart';
import 'package:material_ui/material_ui.dart';

/// Records every call; the test drives its state.
class FakePlayback extends AudioPlayback {
  FakePlayback(this.url);

  final String url;
  int playCalls = 0;
  int pauseCalls = 0;
  final List<Duration> seeks = [];
  bool disposed = false;

  @override
  Future<void> play() async {
    playCalls++;
    value = value.copyWith(status: AudioStatus.playing);
  }

  @override
  void pause() {
    pauseCalls++;
    value = value.copyWith(status: AudioStatus.paused);
  }

  @override
  void seek(Duration position) {
    seeks.add(position);
    value = value.copyWith(position: position);
  }

  @override
  void dispose() {
    disposed = true;
    super.dispose();
  }
}

class FakeAudioService extends AudioPlaybackService {
  final List<FakePlayback> opened = [];

  @override
  AudioPlayback open(String url) {
    final FakePlayback playback = FakePlayback(url);
    opened.add(playback);
    return playback;
  }
}

const String url = 'https://cdn.example/guide.mp3';

Future<FakePlayback> pumpPlayer(
  WidgetTester tester,
  FakeAudioService service, {
  AppLanguage language = AppLanguage.english,
  AppThemeVariant variant = AppThemeVariant.light,
  double width = 420,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.build(AppThemeRequest.identity(variant: variant, language: language)),
      locale: Locale(language.code),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: GlassAudioPlayer(url: url, service: service, title: 'Arabic recording', label: 'Arabic'),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return service.opened.single;
}

String timeText(WidgetTester tester) => tester.widget<Text>(find.byKey(const ValueKey('audio-time'))).data!;

void main() {
  testWidgets('opens the recording and shows label, play button and unknown length', (tester) async {
    final FakeAudioService service = FakeAudioService();
    final FakePlayback playback = await pumpPlayer(tester, service);
    expect(playback.url, url);
    expect(find.text('Arabic'), findsOneWidget);
    expect(find.byTooltip('Play Arabic recording'), findsOneWidget);
    expect(timeText(tester), Bidi.isolateLtr('0:00 / --:--'));
    // No length yet: the slider cannot seek.
    expect(tester.widget<Slider>(find.byKey(const ValueKey('audio-seek'))).onChanged, isNull);
  });

  testWidgets('play and pause call the playback and swap the button', (tester) async {
    final FakeAudioService service = FakeAudioService();
    final FakePlayback playback = await pumpPlayer(tester, service);

    await tester.tap(find.byKey(const ValueKey('audio-play-pause')));
    await tester.pump();
    expect(playback.playCalls, 1);
    expect(find.byTooltip('Pause Arabic recording'), findsOneWidget);
    expect(find.byIcon(Icons.pause), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('audio-play-pause')));
    await tester.pump();
    expect(playback.pauseCalls, 1);
    expect(find.byTooltip('Play Arabic recording'), findsOneWidget);
  });

  testWidgets('stop is disabled at rest, then stops and returns to the start without unloading', (tester) async {
    final FakeAudioService service = FakeAudioService();
    final FakePlayback playback = await pumpPlayer(tester, service);
    GlassIconButton stop() => tester.widget<GlassIconButton>(find.byKey(const ValueKey('audio-stop')));
    expect(find.byTooltip('Stop Arabic recording'), findsOneWidget);
    expect(stop().onPressed, isNull, reason: 'nothing to stop before playing');

    await tester.tap(find.byKey(const ValueKey('audio-play-pause')));
    await tester.pump();
    expect(stop().onPressed, isNotNull);

    await tester.tap(find.byKey(const ValueKey('audio-stop')));
    await tester.pump();
    expect(playback.pauseCalls, 1);
    expect(playback.seeks, [Duration.zero]);
    expect(playback.value.status, AudioStatus.paused);
    expect(playback.disposed, isFalse, reason: 'playing again must not download the recording again');
    expect(find.byTooltip('Play Arabic recording'), findsOneWidget);
    expect(stop().onPressed, isNull, reason: 'back at the start: nothing left to stop');
  });

  testWidgets('stop is also available when paused part-way through', (tester) async {
    final FakeAudioService service = FakeAudioService();
    final FakePlayback playback = await pumpPlayer(tester, service);
    playback.value = const AudioPlaybackState(
      status: AudioStatus.paused,
      position: Duration(seconds: 12),
      duration: Duration(seconds: 60),
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('audio-stop')));
    await tester.pump();
    expect(playback.seeks, [Duration.zero]);
  });

  testWidgets('keyboard: the play button is focusable and Space toggles playback', (tester) async {
    final FakeAudioService service = FakeAudioService();
    final FakePlayback playback = await pumpPlayer(tester, service);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(playback.playCalls, 1);
  });

  testWidgets('shows elapsed and total time and seeks with the slider', (tester) async {
    final FakeAudioService service = FakeAudioService();
    final FakePlayback playback = await pumpPlayer(tester, service);

    playback.value = const AudioPlaybackState(
      status: AudioStatus.paused,
      position: Duration(seconds: 42),
      duration: Duration(minutes: 2, seconds: 10),
    );
    await tester.pump();
    expect(timeText(tester), Bidi.isolateLtr('0:42 / 2:10'));
    expect(find.bySemanticsLabel('0:42 of 2:10'), findsOneWidget);

    // A tap in the middle of the track seeks to about half way.
    await tester.tap(find.byKey(const ValueKey('audio-seek')));
    await tester.pump();
    expect(playback.seeks, hasLength(1));
    expect(playback.seeks.single.inSeconds, inInclusiveRange(55, 75));
    expect(playback.value.position, playback.seeks.single);

    // A Material slider: focusable, and the arrow keys seek.
    final Slider slider = tester.widget(find.byKey(const ValueKey('audio-seek')));
    expect(slider.onChanged, isNotNull);
    expect(slider.max, 130);
  });

  testWidgets('loading shows an indicator and keeps a pause button: the visitor can always stop', (tester) async {
    final FakeAudioService service = FakeAudioService();
    final FakePlayback playback = await pumpPlayer(tester, service);
    playback.value = playback.value.copyWith(status: AudioStatus.loading);
    await tester.pump();
    expect(find.byType(GlassLoadingIndicator), findsOneWidget);
    expect(find.bySemanticsLabel('Loading recording'), findsOneWidget);
    final Finder button = find.byKey(const ValueKey('audio-play-pause'));
    expect(button, findsOneWidget);
    expect(find.descendant(of: button, matching: find.byIcon(Icons.pause)), findsOneWidget);

    // Buffering mid-playback: pressing it pauses instead of playing again.
    await tester.tap(button);
    await tester.pump();
    expect(playback.pauseCalls, 1);
    expect(playback.playCalls, 0);
    expect(find.byType(GlassLoadingIndicator), findsNothing);
    expect(find.descendant(of: button, matching: find.byIcon(Icons.play_arrow)), findsOneWidget);
  });

  testWidgets('an error is shown and retry plays again', (tester) async {
    final FakeAudioService service = FakeAudioService();
    final FakePlayback playback = await pumpPlayer(tester, service);
    playback.value = playback.value.copyWith(status: AudioStatus.error);
    await tester.pump();
    expect(find.textContaining('The recording could not be played'), findsOneWidget);
    expect(find.byKey(const ValueKey('audio-play-pause')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('audio-retry')));
    await tester.pump();
    expect(playback.playCalls, 1);
    expect(find.byKey(const ValueKey('audio-play-pause')), findsOneWidget);
  });

  testWidgets('disposes the recording when removed', (tester) async {
    final FakeAudioService service = FakeAudioService();
    final FakePlayback playback = await pumpPlayer(tester, service);
    await tester.pumpWidget(const SizedBox());
    expect(playback.disposed, isTrue);
  });

  testWidgets('Arabic, dark and narrow (320 px) without overflow', (tester) async {
    final FakeAudioService service = FakeAudioService();
    final FakePlayback playback = await pumpPlayer(
      tester,
      service,
      language: AppLanguage.arabic,
      variant: AppThemeVariant.dark,
      width: 300,
    );
    expect(find.byTooltip('تشغيل Arabic recording'), findsOneWidget);
    playback.value = playback.value.copyWith(status: AudioStatus.error);
    await tester.pump();
    expect(find.textContaining('تعذّر تشغيل التسجيل'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('formats durations', () {
    expect(GlassAudioPlayer.formatDuration(null), '--:--');
    expect(GlassAudioPlayer.formatDuration(const Duration(seconds: 5)), '0:05');
    expect(GlassAudioPlayer.formatDuration(const Duration(minutes: 12, seconds: 30)), '12:30');
    expect(GlassAudioPlayer.formatDuration(const Duration(hours: 1, minutes: 2, seconds: 3)), '1:02:03');
  });

  test('outside the browser, a real (audioplayers-backed) player reports playing, not an error', () async {
    // Backed by the fake audioplayers platform installed for the whole
    // suite (test/flutter_test_config.dart) — the real, non-web
    // implementation (audio_playback_stub.dart) now plays genuinely on
    // Android, so it is not an error path to exercise here, unlike before
    // that implementation existed.
    final AudioPlayback playback = PlatformAudioPlaybackService().open(url);
    await playback.play();
    // `AudioPlayer.resume()` sets its player-state stream one microtask after
    // it returns; let that turn of the event loop happen before reading it.
    await pumpEventQueue();
    expect(playback.value.status, AudioStatus.playing);
    playback.dispose();
  });
}
