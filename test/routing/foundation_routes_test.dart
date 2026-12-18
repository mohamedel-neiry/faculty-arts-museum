import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kfs_digital_museum/app/museum_app.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/providers/collection_providers.dart';
import 'package:kfs_digital_museum/providers/compare_provider.dart';
import 'package:kfs_digital_museum/providers/core_providers.dart';
import 'package:kfs_digital_museum/providers/settings_provider.dart';
import 'package:kfs_digital_museum/routing/app_router.dart';
import 'package:kfs_digital_museum/screens/appearance/appearance_studio_screen.dart';
import 'package:kfs_digital_museum/screens/compare/compare_screen.dart';
import 'package:kfs_digital_museum/screens/gallery/fullscreen_gallery_screen.dart';
import 'package:kfs_digital_museum/screens/home/home_screen.dart';
import 'package:kfs_digital_museum/screens/not_found/not_found_screen.dart';
import 'package:kfs_digital_museum/screens/public/public_shell.dart';
import 'package:kfs_digital_museum/screens/reading/reading_mode_screen.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';
import '../screens/artifact/artifact_test_support.dart' show FakeRepository, testArtifact;

void main() {
  late PreferencesService preferences;

  setUp(() async {
    useInMemoryPreferences();
    preferences = await PreferencesService.create();
  });

  Future<(GoRouter, ProviderContainer)> pumpApp(WidgetTester tester, {List<Override> overrides = const []}) async {
    useLargeViewport(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesServiceProvider.overrideWithValue(preferences),
          initialLocationProvider.overrideWithValue('/'),
          ...overrides,
        ],
        child: const MuseumApp(),
      ),
    );
    // The bundled catalogue (and now the real photographs) is read and
    // hashed off the fake clock: pumpAndSettle alone never resolves that
    // real asynchronous work, so the collection is awaited explicitly first.
    final ProviderContainer container = ProviderScope.containerOf(tester.element(find.byType(HomeScreen)));
    await pumpUntilCondition(tester, () => container.read(collectionProvider).isLoading == false);
    await tester.pumpAndSettle();
    return (container.read(appRouterProvider), container);
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('compare deep link adopts the IDs and shows the artifacts inside the shell', (tester) async {
    final (GoRouter router, ProviderContainer container) = await pumpApp(tester);
    router.go('/compare?ids=ART-0001,ART-0003');
    await settle(tester);
    expect(find.byType(CompareScreen), findsOneWidget);
    expect(find.byType(PublicShell), findsOneWidget);
    await pumpUntilFound(tester, find.byKey(const ValueKey('compare-column-ART-0003')));
    expect(find.byKey(const ValueKey('compare-column-ART-0001')), findsOneWidget);
    expect(container.read(compareSelectionProvider), ['ART-0001', 'ART-0003']);

    router.go('/compare?ids=');
    await settle(tester);
    expect(find.byKey(const ValueKey('compare-empty')), findsOneWidget);
  });

  testWidgets('gallery of an artifact without photographs is honest: placeholder, no picture', (tester) async {
    // Real photographs are now bundled for all 21 artifacts (see
    // data/artifact_media.json), so a repository fake stands in for the
    // honest no-photographs case this test is about.
    final (GoRouter router, _) = await pumpApp(
      tester,
      overrides: [
        artifactRepositoryProvider.overrideWithValue(FakeRepository([testArtifact()])),
      ],
    );
    router.go('/artifacts/ART-0001/gallery?image=2');
    await settle(tester);
    expect(
      find.byWidgetPredicate((w) => w is FullscreenGalleryScreen && w.artifactId == 'ART-0001' && w.initialImage == 2),
      findsOneWidget,
    );
    // Outside the public shell.
    expect(find.byType(PublicShell), findsNothing);
    await pumpUntilFound(tester, find.byKey(const ValueKey('gallery-empty')));
    expect(find.byType(Image), findsNothing);
    expect(find.text('لا توجد صور بعد'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settle(tester);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/artifacts/ART-0001');
  });

  testWidgets('reading mode shows the catalogue text and remembers line spacing and size', (tester) async {
    final (GoRouter router, ProviderContainer container) = await pumpApp(tester);
    router.go('/artifacts/ART-0001/read');
    await settle(tester);
    expect(find.byType(ReadingModeScreen), findsOneWidget);
    expect(find.byType(PublicShell), findsNothing);
    await pumpUntilFound(tester, find.byKey(const ValueKey('reading-name')));
    expect(
      find.byKey(const ValueKey('reading-description')).evaluate().length +
          find.byKey(const ValueKey('reading-no-description')).evaluate().length,
      1,
    );

    await tester.tap(find.byKey(const ValueKey('reading-larger')));
    await tester.pump();
    expect(container.read(settingsProvider).readingTextScale, closeTo(1.1, 1e-9));
    await tester.tap(find.text('متباعد'));
    await tester.pump();
    expect(container.read(settingsProvider).readingLineSpacing, ReadingLineSpacing.airy);
  });

  testWidgets('appearance page applies a style in one commit and restores the recommended look', (tester) async {
    final (GoRouter router, ProviderContainer container) = await pumpApp(tester);
    router.go('/settings/appearance');
    await settle(tester);
    expect(find.byType(AppearanceStudioScreen), findsOneWidget);
    expect(find.byType(PublicShell), findsOneWidget);

    final Finder botanical = find.byKey(const ValueKey('appearance-style-botanical'));
    await tester.ensureVisible(botanical);
    await tester.tap(botanical);
    await settle(tester);
    // Phase 3 (expanded): the studio edits a draft; nothing is saved until
    // Apply, which then commits the whole draft at once.
    expect(container.read(settingsProvider).appearance, AppearanceSettings.recommended);
    final Finder apply = find.byKey(const ValueKey('appearance-apply'));
    await tester.ensureVisible(apply);
    await tester.tap(apply);
    await settle(tester);
    expect(container.read(settingsProvider).appearance.style, AppearanceStyle.botanical);

    final Finder midnight = find.byKey(const ValueKey('appearance-style-midnightCalm'));
    await tester.ensureVisible(midnight);
    await tester.tap(midnight);
    await settle(tester);
    await tester.ensureVisible(apply);
    await tester.tap(apply);
    await settle(tester);
    expect(container.read(settingsProvider).appearance.style, AppearanceStyle.midnightCalm);
    expect(container.read(settingsProvider).themePreference, AppThemePreference.system);

    final Finder restore = find.byKey(const ValueKey('appearance-restore'));
    await tester.ensureVisible(restore);
    await tester.tap(restore);
    await settle(tester);
    expect(container.read(settingsProvider).appearance, AppearanceSettings.recommended);
  });

  testWidgets('invalid artifact IDs in the new routes are not found', (tester) async {
    final (GoRouter router, _) = await pumpApp(tester);
    for (final String path in ['/artifacts/ART-5/gallery', '/artifacts/JE30346/read']) {
      router.go(path);
      await tester.pumpAndSettle();
      expect(find.byType(NotFoundScreen), findsOneWidget, reason: path);
    }
  });
}
