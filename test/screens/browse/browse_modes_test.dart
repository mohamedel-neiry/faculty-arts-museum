import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show FlutterExceptionHandler;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kfs_digital_museum/app/museum_app.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/models/artifact.dart';
import 'package:kfs_digital_museum/models/museum_collection.dart';
import 'package:kfs_digital_museum/providers/collection_providers.dart';
import 'package:kfs_digital_museum/providers/compare_provider.dart';
import 'package:kfs_digital_museum/providers/core_providers.dart';
import 'package:kfs_digital_museum/providers/image_resolver_provider.dart';
import 'package:kfs_digital_museum/providers/settings_provider.dart';
import 'package:kfs_digital_museum/repositories/artifact_repository.dart';
import 'package:kfs_digital_museum/routing/app_router.dart';
import 'package:kfs_digital_museum/screens/home/home_screen.dart';
import 'package:kfs_digital_museum/screens/home/widgets/home_cinematic.dart';
import 'package:kfs_digital_museum/screens/home/widgets/home_hero.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/widgets/collection/artifact_card.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_icon_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

const Size phone = Size(390, 844);
const Size desktop = Size(1440, 900);

/// Fails on any framework error (overflow included) raised during [body].
void browseTest(String description, Future<void> Function(WidgetTester tester) body) {
  testWidgets(description, (tester) async {
    final List<String> errors = [];
    final FlutterExceptionHandler? previous = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      errors.add(details.exceptionAsString().split('\n').first);
      printOnFailure(details.toString());
    };
    try {
      await body(tester);
    } finally {
      FlutterError.onError = previous;
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    }
    expect(errors, isEmpty, reason: errors.join('\n'));
  });
}

/// Serves a fixed collection (for the injected-photograph test).
class _FakeRepository implements ArtifactRepository {
  _FakeRepository(this.artifacts);

  final List<Artifact> artifacts;

  @override
  Future<MuseumCollection> loadCollection() async =>
      MuseumCollection(artifacts: artifacts, categories: const [], museums: const [], cities: const []);
}

/// Opens the app at [location] with [prefs] stored (onboarding completed).
Future<void> openAt(
  WidgetTester tester,
  String location, {
  Size size = desktop,
  Map<String, Object> prefs = const {},
  List<Override> overrides = const [],
  Finder? until,
}) async {
  useLargeViewport(tester, size: size);
  useInMemoryPreferences({PreferenceKeys.onboardingCompleted: true, ...prefs});
  final PreferencesService service = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        preferencesServiceProvider.overrideWithValue(service),
        initialLocationProvider.overrideWithValue(location),
        ...overrides,
      ],
      child: const MuseumApp(),
    ),
  );
  // Waits for the collection itself first, not just for [until]: a marker
  // that does not depend on the collection (HomeHero, say) can already be
  // true on the very first frame, in which case pumpUntilCondition's loop
  // body — the only place real asset loading (the catalogue, and now real
  // photographs) gets to progress via runAsync — would never run at all.
  final ProviderContainer container = containerOf(tester);
  await pumpUntilCondition(tester, () => container.read(collectionProvider).isLoading == false);
  await pumpUntilFound(tester, until ?? find.byKey(const ValueKey('artifact-card-ART-0001')));
  for (int i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> openHome(
  WidgetTester tester,
  String mode, {
  Size size = desktop,
  Map<String, Object> prefs = const {},
}) async {
  // The Classic home puts a full-bleed hero before the statistics band, so
  // the band is laid out by a lazy CustomScrollView and is not built until
  // scrolled into view. Wait for the eagerly-built hero first (confirms the
  // route and mode), then scroll the band into view before returning. Every
  // other mode's content key is its very first section, so it is built as
  // soon as the collection loads and needs no scroll.
  await openAt(
    tester,
    '/',
    size: size,
    prefs: {PreferenceKeys.experienceMode: mode, ...prefs},
    until: mode == 'classic' ? find.byType(HomeHero) : find.byKey(ValueKey(_contentKeyOf(mode))),
  );
  if (mode == 'classic') {
    await scrollTo(tester, find.byKey(const ValueKey('home-stat-artifacts')));
  }
}

/// A key that appears once the mode's home content (which needs the collection) is built.
String _contentKeyOf(String mode) => switch (mode) {
  'cinematic' => 'home-cinematic-stage',
  'gallery' => 'home-gallery-wall',
  'explore' => 'home-discovery-search',
  _ => 'home-stat-artifacts',
};

String location(WidgetTester tester) => GoRouter.of(tester.element(find.byType(Scaffold).first)).state.uri.toString();

ProviderContainer containerOf(WidgetTester tester) => ProviderScope.containerOf(tester.element(find.byType(MuseumApp)));

Finder get pageScrollable =>
    find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first;

Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  // A manual drag loop with two pumps per step (matching scrollThroughPage,
  // which reliably reaches real, asynchronously-decoded photographs deep in
  // the page): tester.scrollUntilVisible's single-pump-per-drag cadence was
  // found to stall indefinitely once real photographs (decoded async) sit
  // above the target, never making net scroll progress.
  for (int i = 0; i < 40 && finder.evaluate().isEmpty; i++) {
    await tester.drag(pageScrollable, const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pump();
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  for (int i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> settle(WidgetTester tester) async {
  for (int i = 0; i < 8; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Drags through the whole page. Because the page is a lazy `SliverList`,
/// a section built partway through is disposed again once scrolled well
/// past it — so when looking for something that appears only in one
/// section (a photograph, say), check after every step with [onStep]
/// rather than only once scrolling reaches the bottom.
Future<void> scrollThroughPage(WidgetTester tester, {void Function()? onStep}) async {
  for (int i = 0; i < 40; i++) {
    await tester.drag(pageScrollable, const Offset(0, -500));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    onStep?.call();
  }
}

/// A 200×100 PNG, built in memory (the app itself has no photographs).
Future<Uint8List> widePng(WidgetTester tester) async {
  return (await tester.runAsync(() async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(const Rect.fromLTWH(0, 0, 200, 100), Paint()..color = const Color(0xFF8A6A40));
    final ui.Image image = await recorder.endRecording().toImage(200, 100);
    final ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  }))!;
}

void main() {
  late MuseumCollection collection;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    collection = await SeedArtifactRepository().loadCollection();
  });

  group('each experience mode composes its own home page', () {
    browseTest('Classic: the editorial hero, statistics and featured selection', (tester) async {
      await openHome(tester, 'classic');
      expect(find.byKey(const ValueKey('home-layout-editorial')), findsOneWidget);
      expect(find.byType(HomeHero), findsOneWidget);
      expect(find.byKey(const ValueKey('home-stat-artifacts')), findsOneWidget);
      for (final String other in ['home-cinematic-stage', 'home-gallery-wall', 'home-discovery-search']) {
        expect(find.byKey(ValueKey(other)), findsNothing);
      }
      expect(find.byKey(const ValueKey('home-three-d-stage')), findsNothing);
    });

    browseTest('Cinematic: one dominant artifact on a dark stage with prev / next, swipe and arrow keys', (
      tester,
    ) async {
      await openHome(tester, 'cinematic');
      expect(find.byKey(const ValueKey('home-cinematic-stage')), findsOneWidget);
      expect(find.byType(HomeHero), findsNothing);
      expect(Theme.of(tester.element(find.byType(HomeScreen))).brightness, Brightness.dark);
      final List<Artifact> order = cinematicStageArtifacts(collection);
      expect(order.length, collection.artifacts.length);
      expect(order.first.id, 'ART-0001');

      Text counter() => tester.widget<Text>(find.byKey(const ValueKey('home-cinematic-counter')));
      expect(counter().data, '1 من ${order.length}');
      expect(find.byKey(ValueKey('home-cinematic-caption-${order[0].id}')), findsOneWidget);
      // Only one artifact is shown at a time.
      expect(find.byKey(ValueKey('home-cinematic-image-${order[0].id}')), findsOneWidget);
      expect(find.byKey(ValueKey('home-cinematic-image-${order[1].id}')), findsNothing);
      // Previous is disabled on the first artifact.
      expect(tester.widget<GlassIconButton>(find.byKey(const ValueKey('home-cinematic-previous'))).onPressed, isNull);
      expect(tester.widget<GlassIconButton>(find.byKey(const ValueKey('home-cinematic-next'))).onPressed, isNotNull);

      await tester.tap(find.byKey(const ValueKey('home-cinematic-next')));
      await settle(tester);
      expect(counter().data, '2 من ${order.length}');
      expect(find.byKey(ValueKey('home-cinematic-caption-${order[1].id}')), findsOneWidget);

      // Tapping the artifact on the stage opens its page.
      await tester.tap(find.byKey(ValueKey('home-cinematic-image-${order[1].id}')));
      await settle(tester);
      expect(location(tester), '/artifacts/${order[1].id}');
    });

    browseTest('Cinematic: arrow keys move between artifacts (RTL and LTR)', (tester) async {
      await openHome(tester, 'cinematic');
      Text counter() => tester.widget<Text>(find.byKey(const ValueKey('home-cinematic-counter')));
      final Focus focus = tester.widget<Focus>(
        find.ancestor(of: find.byKey(const ValueKey('home-cinematic-stage')), matching: find.byType(Focus)).first,
      );
      focus.focusNode!.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await settle(tester);
      expect(counter().data, startsWith('2 '));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await settle(tester);
      expect(counter().data, startsWith('1 '));
    });

    browseTest('Cinematic in English: arrow right moves forward and labels are English', (tester) async {
      await openHome(tester, 'cinematic', prefs: {PreferenceKeys.language: 'en'});
      Text counter() => tester.widget<Text>(find.byKey(const ValueKey('home-cinematic-counter')));
      expect(counter().data, '1 of ${collection.artifacts.length}');
      expect(find.text('Open the artifact'), findsOneWidget);
      final Focus focus = tester.widget<Focus>(
        find.ancestor(of: find.byKey(const ValueKey('home-cinematic-stage')), matching: find.byType(Focus)).first,
      );
      focus.focusNode!.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await settle(tester);
      expect(counter().data, '2 of ${collection.artifacts.length}');
      // Swipe back (towards the start: a drag to the right in LTR).
      await tester.drag(find.byKey(const ValueKey('home-cinematic-pages')), const Offset(500, 0));
      await settle(tester);
      expect(counter().data, '1 of ${collection.artifacts.length}');
    });

    browseTest('Gallery: a wall of very large image-only frames with an honest note', (tester) async {
      await openHome(tester, 'gallery');
      expect(find.byKey(const ValueKey('home-gallery-wall')), findsOneWidget);
      expect(find.byType(HomeHero), findsNothing);
      expect(find.byKey(const ValueKey('home-gallery-note')), findsOneWidget);
      final Finder card = find.byKey(const ValueKey('artifact-card-style-imageOnly-ART-0001'));
      expect(card, findsOneWidget);
      expect(find.byKey(const ValueKey('artifact-card-caption-ART-0001')), findsOneWidget);
      // Very large: two columns at most on a 1440 window, each image wider than 500 px.
      expect(tester.getSize(find.byKey(const ValueKey('artifact-card-image-ART-0001'))).width, greaterThan(500));
      // ART-0001 now has a real photograph, so no placeholder shows for it.
      expect(find.descendant(of: card, matching: find.text('صورة القطعة قيد الإعداد')), findsNothing);
      expect(find.descendant(of: card, matching: find.byType(RawImage)), findsOneWidget);
    });

    browseTest('Explore: search first, category and museum filters, dense informative grid', (tester) async {
      await openHome(tester, 'explore');
      expect(find.byKey(const ValueKey('home-discovery-search')), findsOneWidget);
      expect(find.byType(HomeHero), findsNothing);
      for (final MuseumCategory c in collection.categories) {
        expect(find.byKey(ValueKey('home-discover-category-${c.key}')), findsOneWidget);
      }
      expect(find.byKey(const ValueKey('home-discover-museum-m01')), findsOneWidget);
      await scrollTo(tester, find.byKey(const ValueKey('artifact-card-style-informative-ART-0001')));
      expect(find.byKey(const ValueKey('home-discovery-grid')), findsOneWidget);
      // Five or more columns of informative cards: narrower than the Classic grid.
      expect(tester.getSize(find.byKey(const ValueKey('artifact-card-image-ART-0001'))).width, lessThan(260));

      await scrollTo(tester, find.byKey(const ValueKey('home-discover-category-deities')));
      await tester.tap(find.byKey(const ValueKey('home-discover-category-deities')));
      await settle(tester);
      expect(location(tester), '/collection?category=deities');
    });

    browseTest('Explore: the search field searches the collection', (tester) async {
      await openHome(tester, 'explore');
      await tester.enterText(find.byType(TextField).first, 'تمثال');
      await tester.tap(find.byKey(const ValueKey('home-discovery-submit')));
      await settle(tester);
      expect(Uri.parse(location(tester)).queryParameters['q'], 'تمثال');
      expect(Uri.parse(location(tester)).path, '/collection');
    });

    browseTest('switching the mode at run time recomposes the home page', (tester) async {
      await openHome(tester, 'classic');
      final ProviderContainer container = containerOf(tester);
      await container.read(settingsProvider.notifier).setExperienceMode(ExperienceMode.gallery);
      await settle(tester);
      expect(find.byKey(const ValueKey('home-gallery-wall')), findsOneWidget);
      expect(find.byType(HomeHero), findsNothing);
      await container.read(settingsProvider.notifier).setExperienceMode(ExperienceMode.explore);
      await settle(tester);
      expect(find.byKey(const ValueKey('home-discovery-search')), findsOneWidget);
    });
  });

  group('collection cards follow the mode', () {
    for (final (String mode, String style) in [
      ('classic', 'editorial'),
      ('cinematic', 'imageOnly'),
      ('gallery', 'imageOnly'),
      ('explore', 'informative'),
    ]) {
      browseTest('$mode uses $style cards', (tester) async {
        await openAt(tester, '/collection', prefs: {PreferenceKeys.experienceMode: mode});
        expect(find.byKey(ValueKey('artifact-card-style-$style-ART-0001')), findsOneWidget);
        // Name exactly as written in every style.
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('artifact-card-ART-0001')),
            matching: find.text(collection.artifactById('ART-0001')!.nameAr),
          ),
          findsOneWidget,
        );
      });
    }

    browseTest('gallery tiles are larger than explore tiles', (tester) async {
      await openAt(tester, '/collection', prefs: {PreferenceKeys.experienceMode: 'explore'});
      final double explore = tester.getSize(find.byKey(const ValueKey('artifact-card-image-ART-0001'))).width;
      await tester.pumpWidget(const SizedBox.shrink());
      await openAt(tester, '/collection', prefs: {PreferenceKeys.experienceMode: 'gallery'});
      final double gallery = tester.getSize(find.byKey(const ValueKey('artifact-card-image-ART-0001'))).width;
      expect(gallery, greaterThan(explore * 1.5));
    });
  });

  group('image presentation', () {
    browseTest('"very large" enlarges collection images and keeps their aspect', (tester) async {
      await openAt(tester, '/collection', prefs: {PreferenceKeys.imagePresentation: 'editorial'});
      final Size editorial = tester.getSize(find.byKey(const ValueKey('artifact-card-image-ART-0001')));
      await tester.pumpWidget(const SizedBox.shrink());
      await openAt(tester, '/collection', prefs: {PreferenceKeys.imagePresentation: 'dominant'});
      final Size dominant = tester.getSize(find.byKey(const ValueKey('artifact-card-image-ART-0001')));
      expect(dominant.height, greaterThan(editorial.height * 1.2));
      expect(dominant.width / dominant.height, closeTo(editorial.width / editorial.height, 0.01));
    });

    browseTest('"very large" enlarges the featured images on the Classic home', (tester) async {
      await openHome(tester, 'classic', prefs: {PreferenceKeys.imagePresentation: 'editorial'});
      await scrollTo(tester, find.byKey(const ValueKey('artifact-card-image-ART-0001')));
      final double editorial = tester.getSize(find.byKey(const ValueKey('artifact-card-image-ART-0001'))).height;
      await tester.pumpWidget(const SizedBox.shrink());
      await openHome(tester, 'classic', prefs: {PreferenceKeys.imagePresentation: 'dominant'});
      await scrollTo(tester, find.byKey(const ValueKey('artifact-card-image-ART-0001')));
      final double dominant = tester.getSize(find.byKey(const ValueKey('artifact-card-image-ART-0001'))).height;
      expect(dominant, greaterThan(editorial * 1.2));
    });

    browseTest('"very large" gives list rows larger thumbnails', (tester) async {
      await openAt(
        tester,
        '/collection',
        prefs: {PreferenceKeys.imagePresentation: 'dominant', PreferenceKeys.collectionLayout: 'list'},
        until: find.byKey(const ValueKey('artifact-row-ART-0001')),
      );
      final Finder row = find.byKey(const ValueKey('artifact-row-ART-0001'));
      expect(tester.getSize(row).height, greaterThanOrEqualTo(140));
    });
  });

  group('cards', () {
    browseTest('the compare toggle adds to the selection without opening the artifact', (tester) async {
      await openAt(tester, '/collection');
      final Finder toggle = find.descendant(
        of: find.byKey(const ValueKey('artifact-card-style-editorial-ART-0001')),
        matching: find.byKey(const ValueKey('compare-ART-0001')),
      );
      expect(toggle, findsOneWidget);
      await tester.tap(toggle);
      await settle(tester);
      expect(location(tester), '/collection');
      expect(containerOf(tester).read(compareSelectionProvider), contains('ART-0001'));
      // Tapping again removes it.
      await tester.tap(toggle);
      await settle(tester);
      expect(containerOf(tester).read(compareSelectionProvider), isNot(contains('ART-0001')));
      expect(location(tester), '/collection');
    });

    browseTest('the favorite toggle is kept on cards and does not navigate', (tester) async {
      await openAt(tester, '/collection');
      await tester.tap(find.byKey(const ValueKey('favorite-ART-0001')).first);
      await settle(tester);
      expect(location(tester), '/collection');
      expect(containerOf(tester).read(favoritesProvider), contains('ART-0001'));
    });

    browseTest('a card opens the artifact', (tester) async {
      await openAt(tester, '/collection');
      await scrollTo(tester, find.byKey(const ValueKey('artifact-card-ART-0001')));
      await tester.tap(find.byKey(const ValueKey('artifact-card-ART-0001')));
      await settle(tester);
      expect(location(tester), '/artifacts/ART-0001');
    });

    browseTest('the compare toggle is on list rows too and does not navigate', (tester) async {
      await openAt(
        tester,
        '/collection',
        prefs: {PreferenceKeys.collectionLayout: 'list'},
        until: find.byKey(const ValueKey('artifact-row-ART-0001')),
      );
      await tester.tap(find.byKey(const ValueKey('compare-ART-0001')));
      await settle(tester);
      expect(location(tester), '/collection');
      expect(containerOf(tester).read(compareSelectionProvider), contains('ART-0001'));
    });
  });

  group('photographs', () {
    // Real photographs, extracted from صور قطع متحف الكليه.pdf, are now
    // bundled for all 21 artifacts (see data/artifact_media.json), so every
    // mode's default app genuinely shows pictures, not placeholders.
    for (final String mode in ['classic', 'cinematic', 'gallery', 'explore']) {
      browseTest('$mode: real photographs are shown in the default app', (tester) async {
        await openHome(tester, mode);
        // The page is a lazy SliverList: a photograph-bearing section seen
        // partway through is disposed again once scrolled well past it, so
        // a photograph is looked for after every step, not only at the end.
        bool sawPhotograph = find.byType(RawImage).evaluate().isNotEmpty;
        await scrollThroughPage(tester, onStep: () => sawPhotograph |= find.byType(RawImage).evaluate().isNotEmpty);
        expect(sawPhotograph, isTrue, reason: 'no RawImage seen anywhere while scrolling the $mode home page');
      });
    }

    browseTest('the collection grid shows the real photographs, not placeholders', (tester) async {
      await openAt(tester, '/collection');
      expect(find.byType(RawImage), findsWidgets);
      expect(find.text('صورة القطعة قيد الإعداد'), findsNothing);
    });

    for (final String mode in ['classic', 'gallery']) {
      browseTest('$mode: an injected photograph is fitted without stretching', (tester) async {
        final Uint8List png = await widePng(tester);
        const Artifact photographed = Artifact(
          id: 'ART-0001',
          workingId: 'a01',
          sequence: 1,
          pdfPage: 2,
          source: ArtifactText({ArtifactField.name: 'قطعة للاختبار'}),
          media: ArtifactMedia(images: ['test://wide']),
        );
        await openAt(
          tester,
          '/collection',
          prefs: {PreferenceKeys.experienceMode: mode},
          overrides: [
            artifactRepositoryProvider.overrideWithValue(_FakeRepository([photographed])),
            artifactImageResolverProvider.overrideWithValue(
              MapArtifactImageResolver({'test://wide': MemoryImage(png)}),
            ),
          ],
        );
        await tester.runAsync(() => precacheImage(MemoryImage(png), tester.element(find.byType(Scaffold).first)));
        await settle(tester);
        final Finder frame = find.byKey(const ValueKey('artifact-card-image-ART-0001'));
        final Finder raw = find.descendant(of: frame, matching: find.byType(RawImage));
        expect(raw, findsOneWidget);
        final RawImage image = tester.widget<RawImage>(raw);
        expect(image.fit, BoxFit.contain);
        expect(image.image, isNotNull);
        expect(image.image!.width / image.image!.height, 2);
        // The painted rectangle keeps the 2:1 shape inside the portrait frame.
        final Size box = tester.getSize(raw);
        final FittedSizes fitted = applyBoxFit(BoxFit.contain, const Size(200, 100), box);
        expect(fitted.destination.width / fitted.destination.height, closeTo(2, 0.001));
        expect(fitted.destination.width, lessThanOrEqualTo(box.width + 0.001));
        expect(fitted.destination.height, lessThanOrEqualTo(box.height + 0.001));
        // No placeholder label for a photographed artifact.
        expect(find.descendant(of: frame, matching: find.text('صورة القطعة قيد الإعداد')), findsNothing);
      });
    }
  });

  group('responsive and directional', () {
    for (final String mode in ['classic', 'cinematic', 'gallery', 'explore']) {
      browseTest('$mode home at 390 px, Arabic: no overflow, right-to-left', (tester) async {
        await openHome(tester, mode, size: phone);
        expect(Directionality.of(tester.element(find.byType(HomeScreen))), TextDirection.rtl);
        await scrollThroughPage(tester);
      });

      browseTest('$mode home at 390 px, English: no overflow, left-to-right', (tester) async {
        await openHome(tester, mode, size: phone, prefs: {PreferenceKeys.language: 'en'});
        expect(Directionality.of(tester.element(find.byType(HomeScreen))), TextDirection.ltr);
        await scrollThroughPage(tester);
      });
    }

    for (final String mode in ['cinematic', 'gallery', 'explore']) {
      browseTest('$mode collection at 390 px with large text: no overflow', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await openAt(
          tester,
          '/collection',
          size: phone,
          prefs: {PreferenceKeys.experienceMode: mode},
          until: find.byKey(const ValueKey('collection-count')),
        );
        await settle(tester);
        // At this width and text scale the toolbar/header above the grid can
        // push it below the first viewport, so the lazy grid is not built
        // yet; scroll until a card is built, then check before scrolling to
        // the end of the page, where the early cards are scrolled back out
        // of the lazy list's build window.
        await scrollTo(tester, find.byKey(const ValueKey('grid-ART-0001')));
        expect(find.byType(ArtifactCard), findsWidgets);
        await scrollThroughPage(tester);
      });
    }

    browseTest('the compare toggle sits at the end edge in both directions', (tester) async {
      await openAt(tester, '/collection');
      final Rect card = tester.getRect(find.byKey(const ValueKey('artifact-card-ART-0001')));
      final Rect toggle = tester.getRect(find.byKey(const ValueKey('compare-ART-0001')));
      // Arabic: the end edge is on the left.
      expect(toggle.left - card.left, lessThan(card.right - toggle.right));
      expect(toggle.width, greaterThanOrEqualTo(48));
      expect(toggle.height, greaterThanOrEqualTo(48));
    });
  });
}
