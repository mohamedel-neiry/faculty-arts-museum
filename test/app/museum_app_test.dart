import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/providers/collection_providers.dart';
import 'package:kfs_digital_museum/screens/home/home_screen.dart';
import 'package:kfs_digital_museum/screens/settings/settings_screen.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/theme/app_palette.dart';
import 'package:kfs_digital_museum/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

/// App-level behaviour: start-up language and direction, switching language
/// and theme (persisted), and a phone-sized layout.
///
/// Phase 3: the start page is the public home page; the language and theme
/// controls the Phase 1 start page carried now live on the Settings page, so
/// these tests open it the way a visitor does (the top bar's settings button).
void main() {
  late PreferencesService preferences;

  setUp(() async {
    useInMemoryPreferences();
    preferences = await PreferencesService.create();
  });

  // The brand link is part of every public page's top bar.
  TextDirection directionOf(WidgetTester tester) =>
      Directionality.of(tester.element(find.byKey(const ValueKey('brand-home'))));

  ThemeData themeOf(WidgetTester tester) => Theme.of(tester.element(find.byKey(const ValueKey('brand-home'))));

  Future<void> pumpFrames(WidgetTester tester, [int frames = 12]) async {
    for (int i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// A segment of one of the Settings page's segmented controls.
  Finder segment(String control, String label) =>
      find.descendant(of: find.byKey(ValueKey(control)), matching: find.text(label));

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('open-settings')));
    await pumpFrames(tester);
    expect(find.byType(SettingsScreen), findsOneWidget);
  }

  testWidgets('starts in Arabic, right-to-left', (tester) async {
    useLargeViewport(tester);
    await tester.pumpWidget(buildTestApp(preferences));
    await pumpFrames(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(directionOf(tester), TextDirection.rtl);
    expect(find.text('المتحف التعليمي لقسم الآثار'), findsWidgets);

    // Firebase is configured now (Phase 4): the app says so honestly.
    await openSettings(tester);
    expect(find.text('معاينة محلية — Firebase غير مُهيَّأ'), findsNothing);
    expect(find.text('متصل — مشروع Firebase مُهيَّأ'), findsOneWidget);
  });

  testWidgets('switches to English, left-to-right, and persists it', (tester) async {
    useLargeViewport(tester);
    await tester.pumpWidget(buildTestApp(preferences));
    await pumpFrames(tester);
    await openSettings(tester);

    await tester.tap(segment('language-segmented', 'English'));
    await pumpFrames(tester);

    expect(directionOf(tester), TextDirection.ltr);
    expect(find.text('Archaeology Educational Museum'), findsWidgets);
    expect(find.text('Connected — Firebase project configured'), findsOneWidget);

    final reloaded = await tester.runAsync(PreferencesService.create);
    expect(reloaded!.getString('settings.language'), 'en');
  });

  testWidgets('switches between the three museum themes (Phase 2 identity appearance)', (tester) async {
    // The exact Phase 2 palette belongs to the Warm Heritage + classic
    // appearance (the default appearance is now Natural Calm, tested below).
    useInMemoryPreferences({
      PreferenceKeys.appearanceStyle: 'warmHeritage',
      PreferenceKeys.appearanceDirection: 'classic',
      PreferenceKeys.glassClarity: 'balanced',
    });
    preferences = (await tester.runAsync(PreferencesService.create))!;
    useLargeViewport(tester);
    await tester.pumpWidget(buildTestApp(preferences));
    await pumpFrames(tester);
    await openSettings(tester);

    await tester.tap(segment('theme-segmented', 'فاتح'));
    await pumpFrames(tester);
    expect(themeOf(tester).colorScheme.surface, AppPalette.museumIvory);

    await tester.tap(segment('theme-segmented', 'داكن'));
    await pumpFrames(tester);
    expect(themeOf(tester).colorScheme.brightness, Brightness.dark);
    expect(themeOf(tester).colorScheme.surface, AppPalette.darkGreen);

    await tester.tap(segment('theme-segmented', 'منتصف الليل'));
    await pumpFrames(tester);
    expect(themeOf(tester).colorScheme.surface, AppPalette.midnightGreen);

    final reloaded = await tester.runAsync(PreferencesService.create);
    expect(reloaded!.getString('settings.themePreference'), 'midnight');
  });

  testWidgets('switches between the three themes in the default Natural Calm appearance', (tester) async {
    useLargeViewport(tester);
    await tester.pumpWidget(buildTestApp(preferences));
    await pumpFrames(tester);
    await openSettings(tester);
    ColorScheme expected(AppThemeVariant variant) =>
        AppTheme.build(AppThemeRequest(variant: variant, appearance: AppearanceSettings.recommended)).colorScheme;

    await tester.tap(segment('theme-segmented', 'فاتح'));
    await pumpFrames(tester);
    expect(themeOf(tester).colorScheme.brightness, Brightness.light);
    expect(themeOf(tester).colorScheme.surface, expected(AppThemeVariant.light).surface);
    expect(themeOf(tester).colorScheme.primary, expected(AppThemeVariant.light).primary);

    await tester.tap(segment('theme-segmented', 'داكن'));
    await pumpFrames(tester);
    expect(themeOf(tester).colorScheme.brightness, Brightness.dark);
    expect(themeOf(tester).colorScheme.surface, expected(AppThemeVariant.dark).surface);

    await tester.tap(segment('theme-segmented', 'منتصف الليل'));
    await pumpFrames(tester);
    expect(themeOf(tester).colorScheme.brightness, Brightness.dark);
    expect(themeOf(tester).colorScheme.surface, expected(AppThemeVariant.midnight).surface);
    expect(expected(AppThemeVariant.midnight).surface, isNot(expected(AppThemeVariant.dark).surface));

    final reloaded = await tester.runAsync(PreferencesService.create);
    expect(reloaded!.getString('settings.themePreference'), 'midnight');
    expect(reloaded.getString('appearance.style'), isNull);
  });

  testWidgets('lays out without overflow on a phone-sized screen', (tester) async {
    useLargeViewport(tester, size: const Size(360, 780));
    await tester.pumpWidget(buildTestApp(preferences, initialLocation: '/settings'));
    await pumpFrames(tester);
    expect(find.byType(SettingsScreen), findsOneWidget);

    final Finder list = find.byType(Scrollable).first;
    final Finder englishChip = segment('language-segmented', 'English');
    final Finder lastEntry = find.byKey(const ValueKey('footer-settings'));

    // Scroll through the whole page in Arabic so every section is laid out.
    await tester.scrollUntilVisible(lastEntry, 200, scrollable: list);
    expect(tester.takeException(), isNull);

    // Back up to the language chips, switch to English, scroll through again.
    await tester.scrollUntilVisible(englishChip, -200, scrollable: list);
    // Centre the chip: at the very top it would sit under the glass top bar.
    await Scrollable.ensureVisible(tester.element(englishChip), alignment: 0.5);
    await pumpFrames(tester, 4);
    await tester.tap(englishChip);
    await pumpFrames(tester);
    expect(directionOf(tester), TextDirection.ltr);
    await tester.scrollUntilVisible(lastEntry, 200, scrollable: list);
    expect(tester.takeException(), isNull);
    // Let the scroll fully settle before navigating away: a route change
    // started while the Scrollable's own semantics update is still in
    // flight can race Flutter's semantics-tree build for the new page.
    await tester.pumpAndSettle();

    // The home page, at the same size, in English: scrolled to the footer.
    await tester.tap(find.byKey(const ValueKey('brand-home')));
    await pumpFrames(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    // Wait for the verified catalogue (sections below the hero are built
    // lazily, so they are scrolled into view after it has loaded).
    await pumpUntilCondition(
      tester,
      () => ProviderScope.containerOf(tester.element(find.byType(HomeScreen))).read(collectionProvider).hasValue,
      reason: 'the catalogue did not load',
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('footer-about')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });
}
