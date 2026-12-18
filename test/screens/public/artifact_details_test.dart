import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kfs_digital_museum/app/museum_app.dart';
import 'package:kfs_digital_museum/core/platform/audio_playback.dart';
import 'package:kfs_digital_museum/core/platform/share_link.dart';
import 'package:kfs_digital_museum/localization/collection_labels.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/models/artifact.dart';
import 'package:kfs_digital_museum/models/museum_collection.dart';
import 'package:kfs_digital_museum/providers/collection_providers.dart';
import 'package:kfs_digital_museum/providers/core_providers.dart';
import 'package:kfs_digital_museum/repositories/artifact_repository.dart';
import 'package:kfs_digital_museum/routing/app_router.dart';
import 'package:kfs_digital_museum/screens/artifact/artifact_details_screen.dart';
import 'package:kfs_digital_museum/screens/artifact/artifact_providers.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/widgets/collection/artifact_placeholder.dart';
import 'package:kfs_digital_museum/widgets/collection/artifact_qr_code.dart';
import 'package:kfs_digital_museum/widgets/collection/collection_view.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_audio_player.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

const String origin = 'https://museum.example';
const Size desktop = Size(1440, 900);
const Size mobile = Size(390, 844);

class FakePlayback extends AudioPlayback {
  FakePlayback(this.url);

  final String url;

  @override
  Future<void> play() async => value = value.copyWith(status: AudioStatus.playing);

  @override
  void pause() => value = value.copyWith(status: AudioStatus.paused);

  @override
  void seek(Duration position) => value = value.copyWith(position: position);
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

class FakeShareService extends ShareLinkService {
  final List<(String, String)> calls = [];

  @override
  Future<ShareOutcome> share({required String url, required String title}) async {
    calls.add((url, title));
    return ShareOutcome.copied;
  }
}

/// Serves a fixed collection (artifacts built in the test).
class FakeRepository implements ArtifactRepository {
  FakeRepository(this.artifacts);

  final List<Artifact> artifacts;

  @override
  Future<MuseumCollection> loadCollection() async =>
      MuseumCollection(artifacts: artifacts, categories: const [], museums: const [], cities: const []);
}

class FailingRepository implements ArtifactRepository {
  int attempts = 0;

  @override
  Future<MuseumCollection> loadCollection() async {
    attempts++;
    throw Exception('offline');
  }
}

Artifact testArtifact({ArtifactMedia media = const ArtifactMedia()}) => Artifact(
  id: 'ART-0001',
  workingId: 'a01',
  sequence: 1,
  pdfPage: 2,
  source: const ArtifactText({ArtifactField.name: 'قطعة للاختبار'}),
  media: media,
);

/// The seed file read directly (independent of the app's parser).
Map<String, dynamic> rawSeedArtifact(int sequence) {
  final Map<String, dynamic> seed =
      jsonDecode(File('data/artifacts.draft.json').readAsStringSync()) as Map<String, dynamic>;
  final Map<String, dynamic> artifact = (seed['artifacts'] as List).cast<Map<String, dynamic>>().firstWhere(
    (a) => ((a['source'] as Map)['sequence'] as num).toInt() == sequence,
  );
  return (artifact['ar'] as Map).cast<String, dynamic>();
}

late FakeAudioService audio;
late FakeShareService share;

Future<void> openPage(
  WidgetTester tester,
  String id, {
  Size size = desktop,
  String language = 'ar',
  List<Override> overrides = const [],
  Map<String, Object> prefs = const {},
}) async {
  useInMemoryPreferences({PreferenceKeys.onboardingCompleted: true, PreferenceKeys.language: language, ...prefs});
  final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
  useLargeViewport(tester, size: size);
  audio = FakeAudioService();
  share = FakeShareService();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        preferencesServiceProvider.overrideWithValue(preferences),
        initialLocationProvider.overrideWithValue('/artifacts/$id'),
        audioPlaybackServiceProvider.overrideWithValue(audio),
        shareLinkServiceProvider.overrideWithValue(share),
        siteOriginProvider.overrideWithValue(origin),
        ...overrides,
      ],
      child: const MuseumApp(),
    ),
  );
  await pumpUntil(
    tester,
    () =>
        find.byKey(const ValueKey('artifact-name')).evaluate().isNotEmpty ||
        find.byKey(const ValueKey('artifact-not-found')).evaluate().isNotEmpty ||
        find.byType(CollectionError).evaluate().isNotEmpty,
  );
  // Let the entrances play.
  for (int i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> pumpUntil(WidgetTester tester, bool Function() condition, {String reason = 'timed out'}) async {
  for (int i = 0; i < 100 && !condition(); i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(condition(), isTrue, reason: reason);
}

AppLocalizations l10n(WidgetTester tester) => AppLocalizations.of(tester.element(find.byType(ArtifactDetailsScreen)));

Finder pageScrollable() => find.byType(Scrollable).first;

Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 300, scrollable: pageScrollable());
  await tester.pump(const Duration(milliseconds: 600));
}

String currentPath(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first)).routerDelegate.currentConfiguration.uri.path;

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  // Centred: the top of the window is under the shell's glass top bar.
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(finder);
}

/// Runs [body]. It once ignored the shared top bar's phone overflow; that
/// was fixed in public_shell.dart, so every error now fails the test.
Future<void> ignoringShellErrors(Future<void> Function() body) => body();

/// The artifact page on screen for [id] (onstage only).
Finder screenFor(String id) => find.byWidgetPredicate((w) => w is ArtifactDetailsScreen && w.artifactId == id);

void main() {
  testWidgets('deep link to ART-0001 shows the name and all eight catalogue fields verbatim', (tester) async {
    await openPage(tester, 'ART-0001');
    final Map<String, dynamic> raw = rawSeedArtifact(1);

    expect(
      find.descendant(of: find.byKey(const ValueKey('artifact-name')), matching: find.text('كاعبر (شيخ البلد)')),
      findsOneWidget,
    );
    expect(raw['name'], 'كاعبر (شيخ البلد)');
    final AppLocalizations strings = l10n(tester);
    for (final ArtifactField field in ArtifactField.detailFields) {
      final Finder row = find.byKey(ValueKey('artifact-field-${field.key}'));
      expect(row, findsOneWidget, reason: field.key);
      expect(
        find.descendant(of: row, matching: find.text(strings.fieldLabel(field))),
        findsOneWidget,
        reason: field.key,
      );
      expect(
        find.descendant(of: row, matching: find.text(raw[field.key] as String)),
        findsOneWidget,
        reason: field.key,
      );
    }
    // The Arabic labels are exactly the PDF's.
    expect(find.text('المتحف الذي يحوي القطعة'), findsOneWidget);
    expect(find.text('الرقم المتحفي للقطعة'), findsOneWidget);

    // Real photographs are bundled for every artifact now.
    expect(find.byType(ArtifactImagePlaceholder), findsNothing);
    expect(find.text(strings.photoPending), findsNothing);
    expect(find.byType(Image), findsWidgets);
    // The category is labelled as a proposal.
    expect(find.text(strings.proposedCategory), findsOneWidget);

    // Catalogue reference: permanent ID and PDF page from the data.
    final String reference = tester.widget<Text>(find.byKey(const ValueKey('artifact-catalogue-reference'))).data!;
    expect(reference, contains('ART-0001'));
    expect(reference, contains(' 2 '));

    await scrollTo(tester, find.byKey(const ValueKey('artifact-description')));
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('artifact-description')),
        matching: find.text(raw['description'] as String),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('ART-0020 shows "Not provided" for its missing provenance and description', (tester) async {
    await openPage(tester, 'ART-0020');
    final Map<String, dynamic> raw = rawSeedArtifact(20);
    expect(find.text(raw['name'] as String), findsWidgets);
    expect(
      find.descendant(of: find.byKey(const ValueKey('artifact-field-provenance')), matching: find.text('غير متوفر')),
      findsOneWidget,
    );
    await scrollTo(tester, find.byKey(const ValueKey('artifact-description')));
    expect(
      find.descendant(of: find.byKey(const ValueKey('artifact-description')), matching: find.text('غير متوفر')),
      findsOneWidget,
    );
  });

  testWidgets('English interface shows the English notice and keeps the Arabic values', (tester) async {
    await openPage(tester, 'ART-0001', language: 'en');
    final Map<String, dynamic> raw = rawSeedArtifact(1);
    expect(Directionality.of(tester.element(find.byType(ArtifactDetailsScreen))), TextDirection.ltr);
    expect(find.byType(EnglishNotice), findsOneWidget);
    expect(find.text('English translation not yet available'), findsOneWidget);
    expect(find.text('Museum holding the artifact'), findsOneWidget);
    expect(find.text(raw['museum'] as String), findsOneWidget);
    expect(find.text('كاعبر (شيخ البلد)'), findsWidgets);
    expect(find.text('Proposed category'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the favorite button toggles and persists', (tester) async {
    await openPage(tester, 'ART-0001');
    final Finder button = find.byKey(const ValueKey('favorite-ART-0001'));
    expect(find.descendant(of: button, matching: find.text(l10n(tester).addToFavorites)), findsOneWidget);

    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.descendant(of: button, matching: find.text(l10n(tester).removeFromFavorites)), findsOneWidget);
    final PreferencesService reloaded = (await tester.runAsync(PreferencesService.create))!;
    expect(reloaded.getStringList(PreferenceKeys.favorites), ['ART-0001']);

    await tester.tap(button);
    await tester.pump(const Duration(milliseconds: 300));
    final PreferencesService again = (await tester.runAsync(PreferencesService.create))!;
    expect(again.getStringList(PreferenceKeys.favorites), isEmpty);
  });

  testWidgets('share hands the permanent URL to the share service and confirms', (tester) async {
    await openPage(tester, 'ART-0005');
    await tester.tap(find.byKey(const ValueKey('artifact-share')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(share.calls, hasLength(1));
    expect(share.calls.single.$1, '$origin/artifacts/ART-0005');
    expect(find.text('نُسخ الرابط'), findsOneWidget);
  });

  testWidgets('the QR panel encodes the permanent URL and says it is a preview address', (tester) async {
    await openPage(tester, 'ART-0001');
    final Finder panel = find.byKey(const ValueKey('artifact-qr-panel'));
    await scrollTo(tester, panel);
    // The address shown, encoded and announced is the permanent one.
    expect(find.text('$origin/artifacts/ART-0001'), findsOneWidget);
    final ArtifactQrCode code = tester.widget(find.byKey(const ValueKey('artifact-qr-code')));
    expect(code.data, '$origin/artifacts/ART-0001');
    expect(code.semanticLabel, l10n(tester).artifactQrSemantics('$origin/artifacts/ART-0001'));
    expect(find.byKey(const ValueKey('artifact-qr-preview-note')), findsOneWidget);
  });

  testWidgets('audio rows say the recordings are not available, with no play control', (tester) async {
    // A synthetic artifact with no media (not the real seed's ART-0001,
    // which — like most of the catalogue — now has real audio guides).
    await openPage(
      tester,
      'ART-0001',
      overrides: [artifactRepositoryProvider.overrideWithValue(FakeRepository([testArtifact()]))],
    );
    await scrollTo(tester, find.byKey(const ValueKey('audio-unavailable-en')));
    expect(find.byKey(const ValueKey('audio-unavailable-ar')), findsOneWidget);
    expect(find.byKey(const ValueKey('audio-unavailable-en')), findsOneWidget);
    expect(find.text(l10n(tester).artifactAudioUnavailable), findsNWidgets(2));
    expect(find.byType(GlassAudioPlayer), findsNothing);
    expect(find.byKey(const ValueKey('audio-play-pause')), findsNothing);
    expect(find.byIcon(Icons.play_arrow), findsNothing);
    expect(audio.opened, isEmpty);
    // The lead never claims recordings exist when there are none.
    expect(find.text(l10n(tester).artifactAudioLeadPending), findsOneWidget);
    expect(find.text(l10n(tester).artifactAudioLead), findsNothing);
  });

  testWidgets('an existing recording gets a player in both interface languages', (tester) async {
    await openPage(
      tester,
      'ART-0001',
      language: 'en',
      overrides: [
        artifactRepositoryProvider.overrideWithValue(
          FakeRepository([testArtifact(media: const ArtifactMedia(audioAr: 'https://cdn.example/a.mp3'))]),
        ),
      ],
    );
    await scrollTo(tester, find.byKey(const ValueKey('audio-unavailable-en')));
    expect(find.byKey(const ValueKey('audio-player-ar')), findsOneWidget);
    expect(find.byKey(const ValueKey('audio-unavailable-en')), findsOneWidget);
    expect(audio.opened.single.url, 'https://cdn.example/a.mp3');
    expect(find.byTooltip('Play Arabic recording'), findsOneWidget);
    expect(find.text(l10n(tester).artifactAudioLead), findsOneWidget);
    expect(find.text(l10n(tester).artifactAudioLeadPending), findsNothing);
  });

  testWidgets('an unknown ID shows not-found with a link to the collection', (tester) async {
    await openPage(tester, 'ART-0999');
    expect(find.byKey(const ValueKey('artifact-not-found')), findsOneWidget);
    expect(find.text(l10n(tester).artifactNotFoundTitle), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('artifact-browse-collection')));
    await tester.pump(const Duration(milliseconds: 600));
    expect(currentPath(tester), '/collection');
  });

  testWidgets('a failed collection load shows the error with retry', (tester) async {
    final FailingRepository repository = FailingRepository();
    await openPage(tester, 'ART-0001', overrides: [artifactRepositoryProvider.overrideWithValue(repository)]);
    expect(find.byType(CollectionError), findsOneWidget);
    final int before = repository.attempts;
    await tester.tap(find.text(l10n(tester).retry));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 200));
    expect(repository.attempts, greaterThan(before));
  });

  testWidgets('related artifacts are listed and open their page; next goes on in catalogue order', (tester) async {
    await openPage(tester, 'ART-0001');
    final MuseumCollection collection = ProviderScope.containerOf(tester.element(find.byType(ArtifactDetailsScreen)))
        .read(collectionProvider)
        .requireValue;
    final Artifact artifact = collection.artifactById('ART-0001')!;
    final List<Artifact> related = collection.relatedTo(artifact);
    expect(related, isNotEmpty);
    expect(related.length, lessThanOrEqualTo(4));

    await scrollTo(tester, find.byKey(ValueKey('related-${related.first.id}')));
    for (final Artifact r in related) {
      expect(find.byKey(ValueKey('related-${r.id}')), findsOneWidget);
    }
    await tapVisible(tester, find.byKey(ValueKey('artifact-card-${related.first.id}')));
    await pumpUntil(tester, () => screenFor(related.first.id).evaluate().isNotEmpty);
    await tester.pump(const Duration(milliseconds: 800));
    expect(
      find.descendant(of: find.byKey(const ValueKey('artifact-name')).last, matching: find.text(related.first.nameAr)),
      findsOneWidget,
    );

    // Back on ART-0001: the next artifact in catalogue order is ART-0002.
    await tester.tap(find.byKey(const ValueKey('artifact-back')).last);
    await tester.pump(const Duration(milliseconds: 800));
    await pumpUntil(tester, () => screenFor(related.first.id).evaluate().isEmpty);
    expect(screenFor('ART-0001'), findsOneWidget);
    await scrollTo(tester, find.byKey(const ValueKey('artifact-next')));
    expect(find.byKey(const ValueKey('artifact-previous')), findsNothing);
    await tapVisible(tester, find.byKey(const ValueKey('artifact-next')));
    await pumpUntil(tester, () => screenFor('ART-0002').evaluate().isNotEmpty);
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text(collection.artifactById('ART-0002')!.nameAr), findsWidgets);
  });

  for (final Size size in const [Size(360, 740), mobile, Size(768, 1024), Size(1024, 768), Size(1280, 800), desktop]) {
    for (final String language in const ['ar', 'en']) {
      testWidgets('renders the whole page at ${size.width.toInt()} px in $language without layout errors', (
        tester,
      ) async {
        await ignoringShellErrors(() async {
          await openPage(tester, 'ART-0001', size: size, language: language);
          await scrollTo(tester, find.byKey(const ValueKey('artifact-next')));
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox());
        });
      });
    }
  }

  testWidgets('mobile: the long ART-0020 page renders', (tester) async {
    await ignoringShellErrors(() async {
      await openPage(tester, 'ART-0020', size: mobile);
      await scrollTo(tester, find.byKey(const ValueKey('artifact-previous')));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  });

  for (final String theme in const ['light', 'dark', 'midnight']) {
    testWidgets('renders in the $theme theme with reduced motion', (tester) async {
      await openPage(
        tester,
        'ART-0001',
        prefs: {PreferenceKeys.themePreference: theme, PreferenceKeys.reduceMotion: true},
      );
      expect(find.byKey(const ValueKey('artifact-name')), findsOneWidget);
      await scrollTo(tester, find.byKey(const ValueKey('artifact-next')));
      expect(tester.takeException(), isNull);
    });
  }
}
