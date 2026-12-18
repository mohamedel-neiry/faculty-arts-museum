import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/localization/preference_labels.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/providers/settings_provider.dart';
import 'package:kfs_digital_museum/screens/appearance/appearance_studio_screen.dart';
import 'package:kfs_digital_museum/screens/public/widgets/public_page.dart';
import 'package:kfs_digital_museum/screens/settings/settings_screen.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_segmented_control.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_settings_tile.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

/// The unified Settings page: every preference group is present and really
/// changes (and persists) its own preference without touching the others,
/// the saved values come back after a reload, and the credit stays last.

const Size tallDesktop = Size(1440, 3200);
const Size phone = Size(390, 844);

final AppLocalizations ar = lookupAppLocalizations(const Locale('ar'));
final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

const List<String> groupKeys = [
  'settings-experience',
  'settings-appearance',
  'settings-theme',
  'settings-language',
  'settings-images',
  'settings-text-size',
  'settings-reading',
  'settings-accessibility',
];

Future<void> settle(WidgetTester tester, {int frames = 10}) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  for (int i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<PreferencesService> openSettings(
  WidgetTester tester, {
  Size size = tallDesktop,
  bool english = true,
  Map<String, Object> prefs = const {},
}) async {
  useLargeViewport(tester, size: size);
  useInMemoryPreferences({'onboarding.completed': true, if (english) 'settings.language': 'en', ...prefs});
  final PreferencesService service = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(buildTestApp(service, initialLocation: '/settings'));
  await settle(tester);
  return service;
}

Future<PreferencesService> reload(WidgetTester tester) async => (await tester.runAsync(PreferencesService.create))!;

AppSettings settingsOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(SettingsScreen))).read(settingsProvider);

Future<void> tapIn(WidgetTester tester, String groupKey, Finder target) async {
  final Finder finder = find.descendant(of: find.byKey(ValueKey(groupKey)), matching: target).first;
  await reveal(tester, finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester, frames: 5);
}

T selectedOf<T>(WidgetTester tester, String key) =>
    tester.widget<GlassSegmentedControl<T>>(find.byKey(ValueKey(key))).selected;

void main() {
  testWidgets('every preference group is present, titled and ordered, with the credit last', (tester) async {
    await openSettings(tester);
    for (final String key in groupKeys) {
      expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);
    }
    expect(find.text(en.appearanceTitle), findsWidgets);
    expect(find.text(en.stgReadingTitle), findsOneWidget);
    expect(find.byKey(const ValueKey('settings-experience')).evaluate().isNotEmpty, isTrue);
    // Experience mode is the first group, appearance the second.
    final double experienceTop = tester.getTopLeft(find.byKey(const ValueKey('settings-experience'))).dy;
    final double appearanceTop = tester.getTopLeft(find.byKey(const ValueKey('settings-appearance'))).dy;
    expect(experienceTop, lessThan(appearanceTop));

    final ScrollableState state = tester.state<ScrollableState>(
      find.descendant(of: find.byType(PublicPage), matching: find.byType(Scrollable)).first,
    );
    for (int i = 0; i < 6; i++) {
      state.position.jumpTo(state.position.maxScrollExtent);
      await tester.pump(const Duration(milliseconds: 100));
    }
    final Finder credit = find.byKey(const ValueKey('developer-credit'));
    expect(credit, findsOneWidget);
    final double creditTop = tester.getTopLeft(credit).dy;
    for (final String key in [...groupKeys, 'settings-review-tools', 'footer-settings']) {
      final Finder group = find.byKey(ValueKey(key));
      if (group.evaluate().isEmpty) continue; // scrolled out of the built range: above
      expect(creditTop, greaterThan(tester.getBottomLeft(group).dy), reason: key);
    }
    // Nothing is painted below the credit.
    final Rect creditRect = tester.getRect(credit);
    final Iterable<RenderParagraph> paragraphs = tester.renderObjectList<RenderParagraph>(
      find.descendant(of: find.byType(PublicPage), matching: find.byType(RichText)),
    );
    for (final RenderParagraph paragraph in paragraphs) {
      if (!paragraph.attached || !paragraph.hasSize) continue;
      final double top = paragraph.localToGlobal(Offset.zero).dy;
      expect(top, lessThanOrEqualTo(creditRect.bottom), reason: paragraph.text.toPlainText());
    }
  });

  testWidgets('experience mode is chosen here, applied at once and persisted', (tester) async {
    await openSettings(tester);
    await tapIn(tester, 'settings-experience', find.byKey(const ValueKey('mode-gallery')));
    expect(settingsOf(tester).experienceMode, ExperienceMode.gallery);
    expect((await reload(tester)).getString(PreferenceKeys.experienceMode), 'gallery');
    // No other preference was written.
    final PreferencesService stored = await reload(tester);
    expect(stored.getString(PreferenceKeys.appearanceStyle), isNull);
    expect(stored.getString(PreferenceKeys.themePreference), isNull);
  });

  testWidgets('the appearance summary shows the saved look and opens the studio', (tester) async {
    await openSettings(
      tester,
      prefs: {
        PreferenceKeys.appearanceStyle: 'botanical',
        PreferenceKeys.appearanceDirection: 'classic',
        PreferenceKeys.appearanceAccent: 'olive',
        PreferenceKeys.glassClarity: 'frosted',
      },
    );
    final Finder summary = find.byKey(const ValueKey('appearance-summary'));
    expect(
      find.descendant(of: summary, matching: find.text(en.appearanceStyleName(AppearanceStyle.botanical))),
      findsOneWidget,
    );
    expect(
      find.descendant(of: summary, matching: find.text(en.colorDirectionName(ColorDirection.classic))),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: summary,
        matching: find.text(en.stgAppearanceAccent(en.accentPresetName(AccentPreset.olive))),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: summary,
        matching: find.text(en.stgAppearanceGlass(en.glassClarityName(GlassClarity.frosted))),
      ),
      findsOneWidget,
    );

    final GoRouter router = GoRouter.of(tester.element(find.byType(SettingsScreen)));
    await tapIn(tester, 'settings-appearance', find.byKey(const ValueKey('open-appearance-studio')));
    await settle(tester, frames: 6);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/settings/appearance');
    expect(find.byType(AppearanceStudioScreen), findsOneWidget);
  });

  testWidgets('theme, image presentation, text size and reading preferences each persist alone', (tester) async {
    await openSettings(tester);
    await tapIn(tester, 'settings-theme', find.text(en.themeShortMidnight));
    expect(settingsOf(tester).themePreference, AppThemePreference.midnight);
    expect(Theme.of(tester.element(find.byType(SettingsScreen))).brightness, Brightness.dark);

    await tapIn(tester, 'settings-images', find.text(en.imagePresentationName(ImagePresentation.dominant)));
    expect(settingsOf(tester).imagePresentation, ImagePresentation.dominant);
    expect(find.text(en.stgImagesHintDominant), findsOneWidget);

    await tapIn(tester, 'settings-text-size', find.text(en.textSizeName(TextSizePreference.large)));
    expect(settingsOf(tester).textSize, TextSizePreference.large);
    // The app-wide text scale follows.
    expect(MediaQuery.textScalerOf(tester.element(find.byType(SettingsScreen))).scale(10), closeTo(11.5, 0.01));

    await tapIn(tester, 'settings-reading', find.byKey(const ValueKey('reading-scale-larger')));
    await tapIn(tester, 'settings-reading', find.byKey(const ValueKey('reading-scale-larger')));
    expect(settingsOf(tester).readingTextScale, closeTo(1.1, 1e-9));
    expect(find.text(en.stgReadingScaleValue(110)), findsOneWidget);
    await tapIn(tester, 'settings-reading', find.text(en.readingLineSpacingName(ReadingLineSpacing.airy)));
    expect(settingsOf(tester).readingLineSpacing, ReadingLineSpacing.airy);
    final Text sample = tester.widget<Text>(find.byKey(const ValueKey('reading-sample')));
    expect(sample.style!.height, ReadingLineSpacing.airy.height);

    final PreferencesService stored = await reload(tester);
    expect(stored.getString(PreferenceKeys.themePreference), 'midnight');
    expect(stored.getString(PreferenceKeys.imagePresentation), 'dominant');
    expect(stored.getString(PreferenceKeys.textSize), 'large');
    expect(stored.getDouble(PreferenceKeys.readingTextScale), closeTo(1.1, 1e-9));
    expect(stored.getString(PreferenceKeys.readingLineSpacing), 'airy');
    // None of them touched the appearance, the mode or the language.
    expect(stored.getString(PreferenceKeys.appearanceStyle), isNull);
    expect(stored.getString(PreferenceKeys.experienceMode), isNull);
    expect(stored.getString(PreferenceKeys.language), 'en');
  });

  testWidgets('accessibility: reduce motion, reduce transparency and high-contrast text', (tester) async {
    await openSettings(
      tester,
      prefs: {PreferenceKeys.appearanceStyle: 'warmHeritage', PreferenceKeys.appearanceAccent: 'gold'},
    );
    await tapIn(tester, 'settings-accessibility', find.byKey(const ValueKey('toggle-reduce-motion')));
    await tapIn(tester, 'settings-accessibility', find.byKey(const ValueKey('toggle-reduce-transparency')));
    await tapIn(tester, 'settings-accessibility', find.byKey(const ValueKey('toggle-high-contrast')));
    final AppSettings settings = settingsOf(tester);
    expect(settings.reduceMotion, isTrue);
    expect(settings.reduceTransparency, isTrue);
    expect(settings.appearance.highContrastText, isTrue);
    // The rest of the appearance is kept.
    expect(settings.appearance.style, AppearanceStyle.warmHeritage);
    expect(settings.appearance.accent, AccentPreset.gold);
    expect(tester.widget<GlassSettingsTile>(find.byKey(const ValueKey('toggle-high-contrast'))).toggled, isTrue);

    final PreferencesService stored = await reload(tester);
    expect(stored.getBool(PreferenceKeys.reduceMotion), isTrue);
    expect(stored.getBool(PreferenceKeys.reduceTransparency), isTrue);
    expect(stored.getBool(PreferenceKeys.highContrastText), isTrue);
    expect(stored.getString(PreferenceKeys.appearanceStyle), 'warmHeritage');
  });

  testWidgets('saved preferences come back in a rebuilt app (page reload)', (tester) async {
    await openSettings(
      tester,
      english: false,
      prefs: {
        PreferenceKeys.experienceMode: 'explore',
        PreferenceKeys.themePreference: 'dark',
        PreferenceKeys.imagePresentation: 'dominant',
        PreferenceKeys.textSize: 'small',
        PreferenceKeys.readingTextScale: 1.3,
        PreferenceKeys.readingLineSpacing: 'compact',
        PreferenceKeys.appearanceStyle: 'softMinimal',
        PreferenceKeys.reduceTransparency: true,
      },
    );
    // Change one thing, then rebuild the whole app on the same storage.
    await tapIn(tester, 'settings-images', find.text(ar.imagePresentationName(ImagePresentation.editorial)));
    final PreferencesService stored = await reload(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(buildTestApp(stored, initialLocation: '/settings'));
    await settle(tester);

    final AppSettings settings = settingsOf(tester);
    expect(settings.experienceMode, ExperienceMode.explore);
    expect(settings.themePreference, AppThemePreference.dark);
    expect(settings.imagePresentation, ImagePresentation.editorial);
    expect(settings.textSize, TextSizePreference.small);
    expect(settings.readingTextScale, closeTo(1.3, 1e-9));
    expect(settings.readingLineSpacing, ReadingLineSpacing.compact);
    expect(settings.appearance.style, AppearanceStyle.softMinimal);
    expect(settings.reduceTransparency, isTrue);
    expect(settings.language, AppLanguage.arabic);
    // The controls show them.
    expect(selectedOf<AppThemePreference>(tester, 'theme-segmented'), AppThemePreference.dark);
    expect(selectedOf<ImagePresentation>(tester, 'image-presentation-segmented'), ImagePresentation.editorial);
    expect(selectedOf<TextSizePreference>(tester, 'text-size-segmented'), TextSizePreference.small);
    expect(selectedOf<ReadingLineSpacing>(tester, 'reading-spacing-segmented'), ReadingLineSpacing.compact);
    expect(find.text(ar.stgReadingScaleValue(130)), findsOneWidget);
  });

  testWidgets('restore default preferences (confirmed) resets everything but the language', (tester) async {
    await openSettings(
      tester,
      prefs: {
        PreferenceKeys.experienceMode: 'cinematic',
        PreferenceKeys.themePreference: 'light',
        PreferenceKeys.textSize: 'large',
        PreferenceKeys.appearanceStyle: 'midnightCalm',
        PreferenceKeys.reduceMotion: true,
      },
    );
    expect(find.byKey(const ValueKey('settings-forced-dark')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('restore-default-preferences')));
    await settle(tester, frames: 6);
    await tester.tap(find.text(en.stgRestoreDefaultsConfirm).last);
    await settle(tester, frames: 8);

    final AppSettings settings = settingsOf(tester);
    expect(settings, const AppSettings(language: AppLanguage.english));
    expect(find.byKey(const ValueKey('settings-forced-dark')), findsNothing);
    final PreferencesService stored = await reload(tester);
    expect(stored.getString(PreferenceKeys.experienceMode), ExperienceMode.defaultMode.name);
    expect(stored.getString(PreferenceKeys.appearanceStyle), 'naturalCalm');
    expect(stored.getString(PreferenceKeys.language), 'en');
  });

  testWidgets('phone layout in both languages has no overflow and every group', (tester) async {
    for (final bool english in [false, true]) {
      await openSettings(tester, size: phone, english: english);
      final ScrollableState state = tester.state<ScrollableState>(
        find.descendant(of: find.byType(PublicPage), matching: find.byType(Scrollable)).first,
      );
      for (final String key in groupKeys) {
        await tester.scrollUntilVisible(find.byKey(ValueKey(key)), 300, scrollable: find.byWidget(state.widget));
        expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);
      }
      expect(tester.takeException(), isNull);
    }
  });
}

/// Scrolls [finder] to the middle of the page (clear of the floating top
/// bar and bottom navigation, which overlay the page edges).
Future<void> reveal(WidgetTester tester, Finder finder) async {
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pump();
}
