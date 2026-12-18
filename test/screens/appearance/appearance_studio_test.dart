import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kfs_digital_museum/core/utils/contrast.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/localization/preference_labels.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/providers/settings_provider.dart';
import 'package:kfs_digital_museum/screens/appearance/appearance_studio_screen.dart';
import 'package:kfs_digital_museum/screens/public/widgets/public_page.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/theme/app_theme.dart';
import 'package:kfs_digital_museum/theme/appearance/museum_tokens.dart';
import 'package:kfs_digital_museum/theme/glass_theme.dart';
import 'package:kfs_digital_museum/widgets/collection/artifact_card.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_button.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_navigation.dart';
import 'package:kfs_digital_museum/widgets/settings/appearance_preview.dart';
import 'package:kfs_digital_museum/widgets/settings/appearance_swatches.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

/// The Appearance Studio (`/settings/appearance`): draft editing with a live
/// preview of real components, Apply / Discard / Restore recommended,
/// forced-dark explanation, persistence, layout and preview contrast.

const Size tallDesktop = Size(1440, 2600);
const Size desktop = Size(1440, 900);
const Size phone = Size(390, 844);

final AppLocalizations ar = lookupAppLocalizations(const Locale('ar'));
final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

Future<void> settle(WidgetTester tester, {int frames = 12}) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  for (int i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> openStudio(
  WidgetTester tester, {
  Size size = tallDesktop,
  bool english = false,
  Map<String, Object> prefs = const {},
}) async {
  useLargeViewport(tester, size: size);
  useInMemoryPreferences({'onboarding.completed': true, if (english) 'settings.language': 'en', ...prefs});
  final PreferencesService service = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(buildTestApp(service, initialLocation: '/settings/appearance'));
  await settle(tester);
  // The preview's artifact card needs the catalogue.
  await pumpUntilFound(tester, find.byKey(const ValueKey('appearance-preview-card')));
  await settle(tester, frames: 4);
}

Future<PreferencesService> reload(WidgetTester tester) async => (await tester.runAsync(PreferencesService.create))!;

ProviderContainer containerOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(AppearanceStudioScreen)));

AppSettings settingsOf(WidgetTester tester) => containerOf(tester).read(settingsProvider);

/// The theme the museum itself uses (outside the preview).
ThemeData appTheme(WidgetTester tester) => Theme.of(tester.element(find.byType(AppearanceStudioScreen)));

/// The theme the live preview is drawn with.
ThemeData previewTheme(WidgetTester tester) =>
    tester.widget<AnimatedTheme>(find.byKey(const ValueKey('appearance-preview-theme'))).data;

Future<void> tapKey(WidgetTester tester, String key, {int frames = 6}) async {
  final Finder finder = find.byKey(ValueKey(key)).first;
  await reveal(tester, finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester, frames: frames);
}

Future<void> tapSegment(WidgetTester tester, String controlKey, String label) async {
  final Finder finder = find.descendant(of: find.byKey(ValueKey(controlKey)), matching: find.text(label));
  await reveal(tester, finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester, frames: 6);
}

bool tileSelected(WidgetTester tester, String key) =>
    tester.widget<SelectableGlassTile>(find.byKey(ValueKey(key))).selected;

bool buttonEnabled(WidgetTester tester, String key) =>
    tester.widget<GlassButton>(find.byKey(ValueKey(key)).first).onPressed != null;

Color textColor(WidgetTester tester, String key) {
  final RenderParagraph paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(RichText)).first,
  );
  return paragraph.text.style!.color!;
}

const AppearanceSettings custom = AppearanceSettings(
  style: AppearanceStyle.botanical,
  direction: ColorDirection.classic,
  accent: AccentPreset.terracotta,
  background: BackgroundTone.warm,
  surface: SurfaceTone.pearl,
  clarity: GlassClarity.frosted,
  intensity: GlassIntensity.rich,
  highContrastText: true,
);

void main() {
  testWidgets('the preview is built from real components under the draft theme', (tester) async {
    await openStudio(tester);
    final Finder preview = find.byType(AppearancePreview);
    expect(preview, findsOneWidget);
    for (final Type type in [ArtifactCard, GlassButton, GlassNavigationBar]) {
      expect(
        find.descendant(of: preview, matching: find.byType(type)),
        findsWidgets,
        reason: '$type',
      );
    }
    // Real photographs are bundled for every artifact now, so the preview's
    // card shows ART-0001's actual photograph, not its placeholder niche.
    expect(find.descendant(of: preview, matching: find.byType(Image)), findsWidgets);
    // The preview theme is exactly what Apply would give the museum.
    final AppSettings settings = settingsOf(tester);
    expect(
      previewTheme(tester),
      same(AppTheme.build(previewThemeRequest(settings, settings.appearance, AppThemeVariant.light))),
    );
    // Screen readers hear one label naming style and direction.
    expect(
      find.bySemanticsLabel(
        ar.apStudioPreviewSemantics(
          ar.appearanceStyleName(AppearanceStyle.naturalCalm),
          ar.colorDirectionName(ColorDirection.natural),
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('editing the draft changes the preview only; the museum waits for Apply', (tester) async {
    await openStudio(tester);
    final ThemeData before = appTheme(tester);
    final ThemeData previewBefore = previewTheme(tester);
    expect(buttonEnabled(tester, 'appearance-apply'), isFalse);
    expect(buttonEnabled(tester, 'appearance-discard'), isFalse);

    await tapKey(tester, 'appearance-style-warmHeritage');
    await tapKey(tester, 'appearance-direction-classic');

    // The preview follows the draft...
    final AppearanceSettings draft = settingsOf(tester).appearance
        .copyWith(style: AppearanceStyle.warmHeritage, direction: ColorDirection.classic);
    expect(previewTheme(tester), isNot(same(previewBefore)));
    expect(
      previewTheme(tester),
      same(AppTheme.build(previewThemeRequest(settingsOf(tester), draft, AppThemeVariant.light))),
    );
    expect(tileSelected(tester, 'appearance-style-warmHeritage'), isTrue);
    expect(tileSelected(tester, 'appearance-style-naturalCalm'), isFalse);
    // ...the museum does not, and nothing is stored.
    expect(settingsOf(tester).appearance, AppearanceSettings.recommended);
    expect(appTheme(tester).colorScheme, before.colorScheme);
    expect(appTheme(tester).extension<MuseumTokens>(), before.extension<MuseumTokens>());
    final PreferencesService stored = await reload(tester);
    expect(stored.getString(PreferenceKeys.appearanceStyle), isNull);
    expect(stored.getString(PreferenceKeys.appearanceDirection), isNull);
    expect(find.text(ar.apStudioUnsaved), findsWidgets);
    expect(buttonEnabled(tester, 'appearance-apply'), isTrue);

    await tapKey(tester, 'appearance-apply');
    expect(settingsOf(tester).appearance, draft);
    expect(appTheme(tester).colorScheme, isNot(before.colorScheme));
    expect(appTheme(tester).extension<MuseumTokens>(), previewTheme(tester).extension<MuseumTokens>());
    expect(find.text(ar.apStudioSaved), findsWidgets);
    expect(buttonEnabled(tester, 'appearance-apply'), isFalse);
  });

  testWidgets('Apply saves every appearance field in one commit and it survives a reload', (tester) async {
    await openStudio(tester, english: true);
    final ProviderContainer container = containerOf(tester);
    final List<AppearanceSettings> commits = [];
    final ProviderSubscription<AppearanceSettings> subscription = container.listen<AppearanceSettings>(
      settingsProvider.select((s) => s.appearance),
      (_, next) => commits.add(next),
    );
    addTearDown(subscription.close);

    await tapKey(tester, 'appearance-style-botanical');
    await tapKey(tester, 'appearance-direction-classic');
    await tapKey(tester, 'appearance-accent-terracotta');
    await tapSegment(tester, 'appearance-background', en.backgroundToneName(BackgroundTone.warm));
    await tapSegment(tester, 'appearance-surface', en.surfaceToneName(SurfaceTone.pearl));
    await tapKey(tester, 'appearance-high-contrast');
    await tapSegment(tester, 'appearance-clarity', en.glassClarityName(GlassClarity.frosted));
    await tapSegment(tester, 'appearance-intensity', en.glassIntensityName(GlassIntensity.rich));
    expect(commits, isEmpty, reason: 'nothing is committed while editing');

    await tapKey(tester, 'appearance-apply');
    expect(commits, [custom], reason: 'one commit with the whole draft');
    expect(settingsOf(tester).appearance, custom);

    final PreferencesService stored = await reload(tester);
    expect(stored.getString(PreferenceKeys.appearanceStyle), 'botanical');
    expect(stored.getString(PreferenceKeys.appearanceDirection), 'classic');
    expect(stored.getString(PreferenceKeys.appearanceAccent), 'terracotta');
    expect(stored.getString(PreferenceKeys.appearanceBackground), 'warm');
    expect(stored.getString(PreferenceKeys.appearanceSurface), 'pearl');
    expect(stored.getString(PreferenceKeys.glassClarity), 'frosted');
    expect(stored.getString(PreferenceKeys.glassIntensity), 'rich');
    expect(stored.getBool(PreferenceKeys.highContrastText), isTrue);
    // Other preferences are untouched.
    expect(stored.getString(PreferenceKeys.themePreference), isNull);
    expect(stored.getString(PreferenceKeys.experienceMode), isNull);
    expect(stored.getString(PreferenceKeys.language), 'en');

    // A rebuilt app on the same storage (a page reload) shows the same look.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(buildTestApp(stored, initialLocation: '/settings/appearance'));
    await settle(tester);
    expect(settingsOf(tester).appearance, custom);
    expect(tileSelected(tester, 'appearance-style-botanical'), isTrue);
    expect(tileSelected(tester, 'appearance-direction-classic'), isTrue);
    expect(buttonEnabled(tester, 'appearance-apply'), isFalse);
  });

  testWidgets('Discard returns the draft and the preview to the saved appearance', (tester) async {
    await openStudio(tester);
    final ThemeData saved = previewTheme(tester);
    await tapKey(tester, 'appearance-style-softMinimal');
    await tapKey(tester, 'appearance-accent-slate');
    expect(previewTheme(tester), isNot(same(saved)));
    expect(buttonEnabled(tester, 'appearance-discard'), isTrue);

    await tapKey(tester, 'appearance-discard');
    expect(previewTheme(tester), same(saved));
    expect(tileSelected(tester, 'appearance-style-naturalCalm'), isTrue);
    expect(tileSelected(tester, 'appearance-style-softMinimal'), isFalse);
    expect(settingsOf(tester).appearance, AppearanceSettings.recommended);
    expect(buttonEnabled(tester, 'appearance-discard'), isFalse);
    expect(find.text(ar.apStudioSaved), findsWidgets);
    expect((await reload(tester)).getString(PreferenceKeys.appearanceStyle), isNull);
  });

  testWidgets('Restore recommended applies the recommended appearance at once and keeps the theme', (tester) async {
    await openStudio(
      tester,
      prefs: {
        PreferenceKeys.appearanceStyle: 'warmHeritage',
        PreferenceKeys.appearanceDirection: 'classic',
        PreferenceKeys.appearanceAccent: 'gold',
        PreferenceKeys.glassClarity: 'frosted',
        PreferenceKeys.highContrastText: true,
        PreferenceKeys.themePreference: 'dark',
        PreferenceKeys.experienceMode: 'gallery',
      },
    );
    expect(settingsOf(tester).appearance.style, AppearanceStyle.warmHeritage);
    expect(tileSelected(tester, 'appearance-style-warmHeritage'), isTrue);
    // An unapplied edit is dropped as well.
    await tapKey(tester, 'appearance-style-botanical');
    expect(buttonEnabled(tester, 'appearance-restore'), isTrue);

    await tapKey(tester, 'appearance-restore');
    expect(settingsOf(tester).appearance, AppearanceSettings.recommended);
    expect(tileSelected(tester, 'appearance-style-naturalCalm'), isTrue);
    expect(buttonEnabled(tester, 'appearance-apply'), isFalse);
    expect(buttonEnabled(tester, 'appearance-restore'), isFalse);
    final PreferencesService stored = await reload(tester);
    expect(stored.getString(PreferenceKeys.appearanceStyle), 'naturalCalm');
    expect(stored.getString(PreferenceKeys.glassClarity), 'clear');
    expect(stored.getBool(PreferenceKeys.highContrastText), isFalse);
    expect(stored.getString(PreferenceKeys.themePreference), 'dark');
    expect(stored.getString(PreferenceKeys.experienceMode), 'gallery');
  });

  testWidgets('each of the five styles and both colour directions can be chosen and applied', (tester) async {
    await openStudio(tester, english: true);
    for (final AppearanceStyle style in AppearanceStyle.values.reversed) {
      for (final ColorDirection direction in ColorDirection.values) {
        await tapKey(tester, 'appearance-style-${style.name}', frames: 3);
        await tapKey(tester, 'appearance-direction-${direction.name}', frames: 3);
        expect(tileSelected(tester, 'appearance-style-${style.name}'), isTrue);
        expect(tileSelected(tester, 'appearance-direction-${direction.name}'), isTrue);
        for (final AppearanceStyle other in AppearanceStyle.values.where((s) => s != style)) {
          expect(tileSelected(tester, 'appearance-style-${other.name}'), isFalse);
        }
        final AppearanceSettings expected = AppearanceSettings(style: style, direction: direction);
        if (settingsOf(tester).appearance != expected) {
          await tapKey(tester, 'appearance-apply', frames: 3);
        }
        expect(settingsOf(tester).appearance, expected, reason: '$style $direction');
        expect((await reload(tester)).getString(PreferenceKeys.appearanceStyle), style.name);
        expect((await reload(tester)).getString(PreferenceKeys.appearanceDirection), direction.name);
      }
    }
    // Styles and directions give different palettes (not just labels).
    final Set<Color> backgrounds = {
      for (final AppearanceStyle style in AppearanceStyle.values)
        for (final ColorDirection direction in ColorDirection.values)
          swatchTokens(AppThemeVariant.light, AppearanceSettings(style: style, direction: direction)).background,
    };
    expect(backgrounds.length, greaterThanOrEqualTo(9));
  });

  testWidgets('style tiles are reachable and selectable with the keyboard', (tester) async {
    await openStudio(tester);
    final Finder tile = find.byKey(const ValueKey('appearance-style-botanical'));
    await tester.ensureVisible(tile);
    final Element inner = tester.element(find.descendant(of: tile, matching: find.byType(GestureDetector)).first);
    Focus.of(inner).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester, frames: 4);
    expect(tileSelected(tester, 'appearance-style-botanical'), isTrue);
    expect(Focus.of(inner).hasPrimaryFocus, isTrue);
    // Tab moves on; Space activates a focused tile as well.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(Focus.of(inner).hasPrimaryFocus, isFalse);
    final Finder next = find.byKey(const ValueKey('appearance-style-warmHeritage'));
    Focus.of(tester.element(find.descendant(of: next, matching: find.byType(GestureDetector)).first)).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await settle(tester, frames: 4);
    expect(tileSelected(tester, 'appearance-style-warmHeritage'), isTrue);
    // Touch targets are at least 48 px.
    for (final AppearanceStyle style in AppearanceStyle.values) {
      final Size size = tester.getSize(find.byKey(ValueKey('appearance-style-${style.name}')));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(size.width, greaterThanOrEqualTo(48));
    }
    for (final AccentPreset preset in AccentPreset.values) {
      final Size size = tester.getSize(find.byKey(ValueKey('appearance-accent-${preset.name}')));
      expect(size.shortestSide, greaterThanOrEqualTo(48), reason: preset.name);
    }
  });

  testWidgets('Midnight Calm explains that it is dark without changing the stored theme', (tester) async {
    await openStudio(tester, english: true, prefs: {PreferenceKeys.themePreference: 'light'});
    expect(find.byKey(const ValueKey('appearance-forced-dark')), findsNothing);
    await tapKey(tester, 'appearance-style-midnightCalm');
    expect(find.byKey(const ValueKey('appearance-forced-dark')), findsOneWidget);
    expect(find.text(en.appearanceForcedDarkStyle), findsOneWidget);
    // The preview is dark (Light is not offered for a dark-only style).
    expect(previewTheme(tester).brightness, Brightness.dark);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('appearance-preview-variant')),
        matching: find.text(en.themeShortLight),
      ),
      findsNothing,
    );
    // Still a draft: the museum stays light.
    expect(appTheme(tester).brightness, Brightness.light);

    await tapKey(tester, 'appearance-apply');
    expect(appTheme(tester).brightness, Brightness.dark);
    expect(settingsOf(tester).themePreference, AppThemePreference.light);
    expect((await reload(tester)).getString(PreferenceKeys.themePreference), 'light');
    expect(find.text(en.appearanceForcedDarkStyle), findsOneWidget);
  });

  testWidgets('the Cinematic mode explains its dark presentation', (tester) async {
    await openStudio(
      tester,
      english: true,
      prefs: {PreferenceKeys.themePreference: 'light', PreferenceKeys.experienceMode: 'cinematic'},
    );
    expect(find.byKey(const ValueKey('appearance-forced-dark')), findsOneWidget);
    expect(find.text(en.appearanceForcedDarkMode), findsOneWidget);
    expect(appTheme(tester).brightness, Brightness.dark);
    expect(settingsOf(tester).themePreference, AppThemePreference.light);
  });

  testWidgets('the preview can be shown in dark and midnight without touching the theme', (tester) async {
    await openStudio(tester, english: true);
    await tapSegment(tester, 'appearance-preview-variant', en.themeShortMidnight);
    expect(previewTheme(tester).brightness, Brightness.dark);
    expect(
      previewTheme(tester),
      same(
        AppTheme.build(
          previewThemeRequest(settingsOf(tester), AppearanceSettings.recommended, AppThemeVariant.midnight),
        ),
      ),
    );
    expect(appTheme(tester).brightness, Brightness.light);
    expect(settingsOf(tester).themePreference, AppThemePreference.system);
    expect(buttonEnabled(tester, 'appearance-apply'), isFalse);
  });

  testWidgets('reduce transparency is explained next to the glass controls', (tester) async {
    await openStudio(tester, english: true, prefs: {PreferenceKeys.reduceTransparency: true});
    expect(find.byKey(const ValueKey('appearance-reduce-transparency-note')), findsOneWidget);
    expect(find.text(en.apStudioReduceTransparencyNote), findsOneWidget);
  });

  testWidgets('preview text keeps readable contrast in every style and direction', (tester) async {
    await openStudio(tester, english: true);
    for (final AppearanceStyle style in AppearanceStyle.values) {
      for (final ColorDirection direction in ColorDirection.values) {
        await tapKey(tester, 'appearance-style-${style.name}', frames: 2);
        await tapKey(tester, 'appearance-direction-${direction.name}', frames: 10);
        final ThemeData theme = previewTheme(tester);
        final MuseumTokens tokens = theme.extension<MuseumTokens>()!;
        final GlassTheme glass = theme.extension<GlassTheme>()!;
        final Color panel = Color.alphaBlend(glass.fillForMaterial(GlassMaterial.crystal), tokens.background);
        for (final String key in ['appearance-preview-title', 'appearance-preview-body', 'appearance-preview-muted']) {
          final Color text = textColor(tester, key);
          for (final (String name, Color background) in [
            ('background', tokens.background),
            ('surface', tokens.surface),
            ('crystal panel', panel),
          ]) {
            expect(
              contrastRatio(text, background),
              greaterThanOrEqualTo(4.5),
              reason: '$style $direction $key on $name',
            );
          }
        }
      }
    }
  });

  testWidgets('desktop: controls and a sticky preview side by side (RTL and LTR)', (tester) async {
    for (final bool english in [false, true]) {
      await openStudio(tester, size: desktop, english: english);
      final Rect controls = tester.getRect(find.byKey(const ValueKey('appearance-style-panel')));
      final Rect preview = tester.getRect(find.byKey(const ValueKey('appearance-preview-panel')));
      expect(preview.top, lessThan(controls.bottom));
      if (english) {
        expect(preview.left, greaterThan(controls.right));
      } else {
        expect(preview.right, lessThan(controls.left));
      }
      expect(find.byKey(const ValueKey('appearance-preview-toggle')), findsNothing);

      // Scrolled down to the glass controls, the preview is still in view.
      final ScrollableState scrollable = tester.state<ScrollableState>(
        find.descendant(of: find.byType(PublicPage), matching: find.byType(Scrollable)).first,
      );
      scrollable.position.jumpTo(300);
      await settle(tester, frames: 3);
      final Rect after = tester.getRect(find.byKey(const ValueKey('appearance-preview-panel')));
      expect(after.top, greaterThanOrEqualTo(0));
      expect(after.top, lessThan(desktop.height / 2));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('phone: the preview comes first, collapses, and the actions repeat below', (tester) async {
    await openStudio(tester, size: phone);
    final Rect preview = tester.getRect(find.byKey(const ValueKey('appearance-preview-panel')));
    final Rect controls = tester.getRect(find.byKey(const ValueKey('appearance-style-panel')));
    expect(preview.bottom, lessThanOrEqualTo(controls.top));
    expect(find.byType(AppearancePreview), findsOneWidget);

    await tapKey(tester, 'appearance-preview-toggle');
    expect(find.byType(AppearancePreview), findsNothing);
    await tapKey(tester, 'appearance-preview-toggle');
    expect(find.byType(AppearancePreview), findsOneWidget);

    await tapKey(tester, 'appearance-style-botanical');
    expect(buttonEnabled(tester, 'appearance-apply-end'), isTrue);
    await tapKey(tester, 'appearance-apply-end');
    expect(settingsOf(tester).appearance.style, AppearanceStyle.botanical);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the back button returns to Settings and the developer credit is not shown here', (tester) async {
    await openStudio(tester);
    final ScrollableState scrollable = tester.state<ScrollableState>(
      find.descendant(of: find.byType(PublicPage), matching: find.byType(Scrollable)).first,
    );
    for (int i = 0; i < 6; i++) {
      scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const ValueKey('footer-home')), findsOneWidget, reason: 'the page end is built');
    expect(find.byKey(const ValueKey('developer-credit')), findsNothing);
    scrollable.position.jumpTo(0);
    await settle(tester, frames: 3);
    final GoRouter router = GoRouter.of(tester.element(find.byType(AppearanceStudioScreen)));
    await tapKey(tester, 'appearance-back-settings', frames: 10);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/settings');
  });
}

/// Scrolls [finder] to the middle of the page (clear of the floating top
/// bar and bottom navigation, which overlay the page edges).
Future<void> reveal(WidgetTester tester, Finder finder) async {
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pump();
}
