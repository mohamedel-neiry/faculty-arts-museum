import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/models/artifact.dart';
import 'package:kfs_digital_museum/providers/collection_providers.dart';
import 'package:kfs_digital_museum/screens/artifact/artifact_details_screen.dart';
import 'package:kfs_digital_museum/screens/gallery/fullscreen_gallery_screen.dart';
import 'package:kfs_digital_museum/screens/not_found/not_found_screen.dart';
import 'package:kfs_digital_museum/widgets/collection/artifact_placeholder.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_icon_button.dart';
import 'package:material_ui/material_ui.dart';

import 'artifact_test_support.dart';

List<Override> photographed() => [
  artifactRepositoryProvider.overrideWithValue(FakeRepository([photographedArtifact()])),
  testImageResolver(),
];

Future<void> openGallery(
  WidgetTester tester, {
  int image = 1,
  String language = 'en',
  Size size = desktop,
  bool reduceMotion = true,
}) async {
  await openApp(
    tester,
    '/artifacts/ART-0001/gallery?image=$image',
    language: language,
    size: size,
    prefs: {'settings.reduceMotion': reduceMotion},
    overrides: photographed(),
  );
  for (int i = 0; i < 100 && find.byKey(const ValueKey('gallery-counter')).evaluate().isEmpty; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  await settleFrames(tester);
}

String counter(WidgetTester tester) => tester.widget<Text>(find.byKey(const ValueKey('gallery-counter'))).data!;

double currentScale(WidgetTester tester) {
  final InteractiveViewer viewer = tester.widget(find.byType(InteractiveViewer));
  return viewer.transformationController!.value.getMaxScaleOnAxis();
}

void main() {
  testWidgets('shows the counter, thumbnails and the requested photograph whole', (tester) async {
    await openGallery(tester, image: 2);
    expect(counter(tester), 'Image 2 of 3');
    expect(find.byKey(const ValueKey('gallery-thumbnails')), findsOneWidget);
    for (int i = 0; i < 3; i++) {
      expect(find.byKey(ValueKey('gallery-thumb-$i')), findsOneWidget);
    }
    final Image photo = tester.widget(
      find.descendant(of: find.byKey(const ValueKey('gallery-image-1')), matching: find.byType(Image)),
    );
    expect(photo.fit, BoxFit.contain);
    expect(find.byKey(const ValueKey('gallery-loading')), findsNothing);
    expect(find.byType(ArtifactImagePlaceholder), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('out-of-range ?image= is clamped', (tester) async {
    await openGallery(tester, image: 9);
    expect(counter(tester), 'Image 3 of 3');
  });

  testWidgets('previous / next buttons move through the photographs and stop at the ends', (tester) async {
    await openGallery(tester);
    expect(tester.widget<GlassIconButton>(find.byKey(const ValueKey('gallery-previous'))).onPressed, isNull);
    expect(tester.widget<GlassIconButton>(find.byKey(const ValueKey('gallery-next'))).onPressed, isNotNull);
    await tester.tap(find.byKey(const ValueKey('gallery-next')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(counter(tester), 'Image 2 of 3');
    await tester.tap(find.byKey(const ValueKey('gallery-next')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(counter(tester), 'Image 3 of 3');
    await tester.tap(find.byKey(const ValueKey('gallery-next')), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 300));
    expect(counter(tester), 'Image 3 of 3');
    await tester.tap(find.byKey(const ValueKey('gallery-previous')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(counter(tester), 'Image 2 of 3');
    // Thumbnails jump directly.
    await tester.tap(find.byKey(const ValueKey('gallery-thumb-0')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(counter(tester), 'Image 1 of 3');
  });

  testWidgets('arrow keys follow the reading direction (LTR)', (tester) async {
    await openGallery(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump(const Duration(milliseconds: 300));
    expect(counter(tester), 'Image 2 of 3');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump(const Duration(milliseconds: 300));
    expect(counter(tester), 'Image 1 of 3');
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump(const Duration(milliseconds: 300));
    expect(counter(tester), 'Image 3 of 3');
  });

  testWidgets('arrow keys follow the reading direction (RTL): left is next', (tester) async {
    await openGallery(tester, language: 'ar');
    expect(Directionality.of(tester.element(find.byKey(const ValueKey('gallery-counter')))), TextDirection.rtl);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump(const Duration(milliseconds: 300));
    expect(counter(tester), contains('2'));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump(const Duration(milliseconds: 300));
    expect(counter(tester), contains('3'));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump(const Duration(milliseconds: 300));
    expect(counter(tester), contains('2'));
  });

  testWidgets('swipe: left goes forward in LTR', (tester) async {
    await openGallery(tester);
    await tester.drag(find.byType(InteractiveViewer), const Offset(-300, 0));
    await tester.pump(const Duration(milliseconds: 300));
    expect(counter(tester), 'Image 2 of 3');
    await tester.drag(find.byType(InteractiveViewer), const Offset(300, 0));
    await tester.pump(const Duration(milliseconds: 300));
    expect(counter(tester), 'Image 1 of 3');
  });

  testWidgets('swipe: right goes forward in RTL', (tester) async {
    await openGallery(tester, language: 'ar', size: phone);
    await tester.drag(find.byType(InteractiveViewer), const Offset(250, 0));
    await tester.pump(const Duration(milliseconds: 300));
    expect(counter(tester), contains('2'));
  });

  testWidgets('zoom buttons and keys change the scale; zoomed views do not swipe', (tester) async {
    await openGallery(tester);
    expect(currentScale(tester), closeTo(1, 0.001));
    await tester.tap(find.byKey(const ValueKey('gallery-zoom-in')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(currentScale(tester), closeTo(1.5, 0.01));
    expect(tester.widget<Text>(find.byKey(const ValueKey('gallery-zoom-level'))).data, '150%');

    // Zoomed: a drag pans instead of changing the photograph.
    await tester.drag(find.byType(InteractiveViewer), const Offset(-300, 0));
    await tester.pump(const Duration(milliseconds: 300));
    expect(counter(tester), 'Image 1 of 3');

    await tester.sendKeyEvent(LogicalKeyboardKey.equal);
    await tester.pump(const Duration(milliseconds: 400));
    expect(currentScale(tester), closeTo(2.25, 0.01));
    await tester.tap(find.byKey(const ValueKey('gallery-zoom-out')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(currentScale(tester), closeTo(1.5, 0.01));
    await tester.tap(find.byKey(const ValueKey('gallery-zoom-reset')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(currentScale(tester), closeTo(1, 0.001));

    // Changing photograph resets the zoom.
    await tester.sendKeyEvent(LogicalKeyboardKey.minus);
    await tester.sendKeyEvent(LogicalKeyboardKey.equal);
    await tester.pump(const Duration(milliseconds: 400));
    expect(currentScale(tester), greaterThan(1.1));
    await tester.tap(find.byKey(const ValueKey('gallery-next')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(currentScale(tester), closeTo(1, 0.001));
  });

  testWidgets('double-tap zooms in and out', (tester) async {
    await openGallery(tester);
    final Offset center = tester.getCenter(find.byType(InteractiveViewer));
    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 400));
    expect(currentScale(tester), closeTo(2.5, 0.01));
    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 400));
    expect(currentScale(tester), closeTo(1, 0.001));
  });

  testWidgets('a photograph that fails to load shows the error state with retry', (tester) async {
    await openApp(
      tester,
      '/artifacts/ART-0001/gallery',
      language: 'en',
      overrides: [
        artifactRepositoryProvider.overrideWithValue(
          FakeRepository([
            testArtifact(media: const ArtifactMedia(images: ['test://missing'])),
          ]),
        ),
        testImageResolver(),
      ],
    );
    for (int i = 0; i < 100 && find.byKey(const ValueKey('gallery-error')).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const ValueKey('gallery-error')), findsOneWidget);
    expect(find.byKey(const ValueKey('gallery-retry')), findsOneWidget);
    // One photograph: no thumbnail strip.
    expect(find.byKey(const ValueKey('gallery-thumbnails')), findsNothing);
    expect(counter(tester), 'Image 1 of 1');
    tester.takeException();
  });

  testWidgets('no photographs: honest empty state with the labelled niche and no picture', (tester) async {
    // ART-0001 now has real photographs (data/artifact_media.json), so the
    // empty state this test covers is exercised with a fake artifact that
    // has none, not with the real one.
    await openApp(
      tester,
      '/artifacts/ART-0001/gallery',
      language: 'en',
      overrides: [
        artifactRepositoryProvider.overrideWithValue(FakeRepository([testArtifact()])),
      ],
    );
    for (int i = 0; i < 100 && find.byKey(const ValueKey('gallery-empty')).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const ValueKey('gallery-empty')), findsOneWidget);
    expect(find.byKey(const ValueKey('gallery-placeholder')), findsOneWidget);
    expect(find.byType(ArtifactImagePlaceholder), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    expect(find.byKey(const ValueKey('gallery-counter')), findsNothing);
    expect(find.byKey(const ValueKey('gallery-zoom-in')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('gallery-back')));
    await settleFrames(tester);
    expect(find.byType(FullscreenGalleryScreen), findsNothing);
    expect(find.byType(ArtifactDetailsScreen), findsOneWidget);
  });

  testWidgets('Escape closes the gallery and focus returns to the button that opened it', (tester) async {
    await openApp(tester, '/artifacts/ART-0001', language: 'en', overrides: photographed());
    for (int i = 0; i < 100 && find.byKey(const ValueKey('artifact-open-gallery')).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await settleFrames(tester);
    final Finder open = find.byKey(const ValueKey('artifact-open-gallery'));
    await tester.ensureVisible(open);
    await tester.tap(open);
    await settleFrames(tester);
    expect(find.byType(FullscreenGalleryScreen), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleFrames(tester);
    expect(find.byType(FullscreenGalleryScreen), findsNothing);
    expect(find.byType(ArtifactDetailsScreen), findsOneWidget);
    final BuildContext? focused = FocusManager.instance.primaryFocus?.context;
    expect(focused, isNotNull);
    expect(find.ancestor(of: find.byElementPredicate((e) => identical(e, focused)), matching: open), findsOneWidget);
  });

  testWidgets('the close button of a deep-linked gallery leads to the artifact page', (tester) async {
    await openGallery(tester);
    await tester.tap(find.byKey(const ValueKey('gallery-close')));
    await settleFrames(tester);
    expect(find.byType(FullscreenGalleryScreen), findsNothing);
    expect(routerPath(tester), '/artifacts/ART-0001');
  });

  testWidgets('an unknown but well-formed ID shows the artifact not-found state, never a picture', (tester) async {
    await openApp(tester, '/artifacts/ART-0999/gallery', language: 'en');
    for (int i = 0; i < 100 && find.byKey(const ValueKey('artifact-not-found')).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const ValueKey('artifact-not-found')), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('a malformed ID in the gallery route shows the not-found page', (tester) async {
    await openApp(tester, '/artifacts/nope/gallery', language: 'en');
    await settleFrames(tester);
    expect(find.byType(NotFoundScreen), findsOneWidget);
  });

  for (final Size size in const [desktop, phone]) {
    for (final String language in const ['ar', 'en']) {
      testWidgets('renders with photographs at ${size.width.toInt()} px in $language without layout errors', (
        tester,
      ) async {
        await openGallery(tester, language: language, size: size, reduceMotion: false);
        await tester.tap(find.byKey(const ValueKey('gallery-zoom-in')));
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
