import 'package:flutter/foundation.dart' show FlutterExceptionHandler;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/screens/onboarding/onboarding_screen.dart';
import 'package:kfs_digital_museum/screens/public/widgets/public_page.dart';
import 'package:kfs_digital_museum/screens/settings/settings_screen.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

const Size phone = Size(390, 844);
const Size desktop = Size(1440, 900);
const Size tallDesktop = Size(1440, 2600);

final AppLocalizations ar = lookupAppLocalizations(const Locale('ar'));
final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

const Key creditKey = ValueKey('developer-credit');
// Phase 3 (expanded): the former "Display" and "Comfort" panels became the
// unified preference groups below (experience mode, appearance, theme,
// language, image presentation, text size, reading, accessibility); every
// group must be present and above the developer credit.
const List<String> sectionKeys = [
  'settings-experience',
  'settings-appearance',
  'settings-theme',
  'settings-language',
  'settings-images',
  'settings-text-size',
  'settings-reading',
  'settings-accessibility',
  'settings-account',
  'settings-app-info',
  'settings-review-tools',
];

Future<void> settle(WidgetTester tester, {int frames = 12}) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  for (int i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> openSettings(WidgetTester tester, {Size size = tallDesktop, bool english = false, String? theme}) async {
  useLargeViewport(tester, size: size);
  useInMemoryPreferences({
    'onboarding.completed': true,
    if (english) 'settings.language': 'en',
    'settings.themePreference': ?theme,
  });
  final PreferencesService service = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(buildTestApp(service, initialLocation: '/settings'));
  await settle(tester);
}

/// A fresh service on the same in-memory store: what a page reload reads.
Future<PreferencesService> reload(WidgetTester tester) async => (await tester.runAsync(PreferencesService.create))!;

Finder pageScrollable() => find.descendant(of: find.byType(PublicPage), matching: find.byType(Scrollable)).first;

Future<void> scrollToEnd(WidgetTester tester) async {
  for (int i = 0; i < 8; i++) {
    final ScrollableState state = tester.state<ScrollableState>(pageScrollable());
    state.position.jumpTo(state.position.maxScrollExtent);
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Runs [body] and returns the layout errors it caused on this page.
///
/// Every error counts, the shared public shell's included.
Future<List<String>> pageErrors(Future<void> Function() body) async {
  final List<String> errors = [];
  final FlutterExceptionHandler? previous = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    final String text = details.toString();
    printOnFailure(text);
    errors.add(details.exceptionAsString().split('\n').first);
  };
  try {
    await body();
  } finally {
    FlutterError.onError = previous;
  }
  return errors;
}

GoRouter routerOf(WidgetTester tester) => GoRouter.of(tester.element(find.byType(SettingsScreen)));

void main() {
  testWidgets('all sections render, with the developer credit last (Arabic, desktop)', (tester) async {
    await openSettings(tester);
    expect(tester.takeException(), isNull);
    expect(Directionality.of(tester.element(find.byType(SettingsScreen))), TextDirection.rtl);
    for (final String key in sectionKeys) {
      expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);
    }
    expect(find.text(ar.settingsAccountTitle), findsOneWidget);
    expect(find.text(ar.settingsModeValueConnected), findsOneWidget);
    expect(find.text(ar.settingsDataSourceValue), findsOneWidget);
    expect(find.textContaining('1.0.0'), findsOneWidget);
    expect(find.text(ar.artifactCount(21)), findsOneWidget);

    // The page is now longer than the viewport: the credit closes it.
    await scrollToEnd(tester);

    // The credit: exactly two lines, as specified, in muted gold.
    final Finder credit = find.byKey(creditKey);
    expect(credit, findsOneWidget);
    final List<Text> lines = tester.widgetList<Text>(find.descendant(of: credit, matching: find.byType(Text))).toList();
    expect(lines.map((t) => t.data), ['برمجة و تطوير', 'م. محمد النعيري']);
    final double creditTop = tester.getTopLeft(credit).dy;
    for (final String key in sectionKeys) {
      expect(creditTop, greaterThan(tester.getBottomLeft(find.byKey(ValueKey(key))).dy), reason: key);
    }
    // The very bottom of the page: below the site footer's links as well.
    for (final String link in const ['footer-home', 'footer-search', 'footer-settings']) {
      expect(creditTop, greaterThan(tester.getBottomLeft(find.byKey(ValueKey(link))).dy), reason: link);
    }
    // Centred on the page.
    final double pageCentre = tester.getCenter(find.byType(SettingsScreen)).dx;
    expect((tester.getCenter(credit).dx - pageCentre).abs(), lessThan(1));
    // No sign-in button is offered.
    expect(find.textContaining('Sign in'), findsNothing);
  });

  testWidgets('the credit is shown unchanged in the English interface', (tester) async {
    await openSettings(tester, english: true);
    expect(Directionality.of(tester.element(find.byType(SettingsScreen))), TextDirection.ltr);
    expect(find.text(en.settingsAccountTitle), findsOneWidget);
    expect(find.text(en.settingsAppInfoSection), findsOneWidget);
    // The page is now longer than the viewport: the credit closes it.
    await scrollToEnd(tester);
    expect(find.descendant(of: find.byKey(creditKey), matching: find.text('برمجة و تطوير')), findsOneWidget);
    expect(find.descendant(of: find.byKey(creditKey), matching: find.text('م. محمد النعيري')), findsOneWidget);
  });

  testWidgets('switching the language changes the direction and persists', (tester) async {
    await openSettings(tester);
    final Finder english = find.descendant(
      of: find.byKey(const ValueKey('language-segmented')),
      matching: find.text('English'),
    );
    await tester.tap(english);
    await settle(tester, frames: 6);
    expect(Directionality.of(tester.element(find.byType(SettingsScreen))), TextDirection.ltr);
    // The former "Display" heading is now the Theme and Language groups: their
    // headings switch language with the interface.
    expect(
      find.descendant(of: find.byKey(const ValueKey('settings-theme')), matching: find.text(en.themeLabel)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byKey(const ValueKey('settings-language')), matching: find.text(en.languageLabel)),
      findsOneWidget,
    );
    expect((await reload(tester)).getString(PreferenceKeys.language), 'en');

    final Finder arabic = find.descendant(
      of: find.byKey(const ValueKey('language-segmented')),
      matching: find.text('العربية'),
    );
    await tester.tap(arabic);
    await settle(tester, frames: 6);
    expect(Directionality.of(tester.element(find.byType(SettingsScreen))), TextDirection.rtl);
    expect((await reload(tester)).getString(PreferenceKeys.language), 'ar');
  });

  testWidgets('switching the theme applies it and persists', (tester) async {
    await openSettings(tester, english: true, theme: 'light');
    expect(Theme.of(tester.element(find.byType(SettingsScreen))).brightness, Brightness.light);
    await tester.tap(
      find.descendant(of: find.byKey(const ValueKey('theme-segmented')), matching: find.text('Midnight')),
    );
    await settle(tester, frames: 8);
    expect(Theme.of(tester.element(find.byType(SettingsScreen))).brightness, Brightness.dark);
    expect((await reload(tester)).getString(PreferenceKeys.themePreference), 'midnight');

    await tester.tap(find.descendant(of: find.byKey(const ValueKey('theme-segmented')), matching: find.text('Dark')));
    await settle(tester, frames: 8);
    expect((await reload(tester)).getString(PreferenceKeys.themePreference), 'dark');
  });

  testWidgets('reduce motion and reduce transparency toggles persist', (tester) async {
    await openSettings(tester);
    await tester.tap(find.byKey(const ValueKey('toggle-reduce-motion')));
    await settle(tester, frames: 3);
    await tester.tap(find.byKey(const ValueKey('toggle-reduce-transparency')));
    await settle(tester, frames: 3);
    final PreferencesService reloaded = await reload(tester);
    expect(reloaded.getBool(PreferenceKeys.reduceMotion), isTrue);
    expect(reloaded.getBool(PreferenceKeys.reduceTransparency), isTrue);
  });

  testWidgets('review tools open the design system', (tester) async {
    await openSettings(tester);
    final GoRouter router = routerOf(tester);
    await tester.tap(find.byKey(const ValueKey('open-design-system')));
    await settle(tester, frames: 10);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/design-system/foundations');
  });

  testWidgets('review tools replay the introduction', (tester) async {
    await openSettings(tester);
    final GoRouter router = routerOf(tester);
    await tester.tap(find.byKey(const ValueKey('replay-introduction')));
    for (int i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(router.routerDelegate.currentConfiguration.uri.path, '/welcome');
    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  for (final Size size in [
    const Size(360, 640),
    phone,
    const Size(768, 1024),
    const Size(1024, 768),
    const Size(1280, 800),
    desktop,
  ]) {
    for (final bool english in [false, true]) {
      testWidgets('lays out without exceptions at ${size.width.toInt()} px (${english ? 'en' : 'ar'})', (tester) async {
        final List<String> errors = await pageErrors(() async {
          await openSettings(tester, size: size, english: english);
          await scrollToEnd(tester);
          await tester.scrollUntilVisible(find.byKey(creditKey), -200, scrollable: pageScrollable());
        });
        expect(errors, isEmpty);
        expect(find.byKey(creditKey), findsOneWidget);
      });
    }
  }

  for (final String theme in ['dark', 'midnight']) {
    testWidgets('lays out in the $theme theme on a phone', (tester) async {
      final List<String> errors = await pageErrors(() async {
        await openSettings(tester, size: phone, theme: theme);
        await scrollToEnd(tester);
      });
      expect(errors, isEmpty);
      expect(find.byKey(creditKey), findsOneWidget);
    });
  }
}
