import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/core/utils/bidi.dart';
import 'package:kfs_digital_museum/core/utils/contrast.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/screens/design_system/sections/foundations_section.dart';
import 'package:kfs_digital_museum/screens/foundation/rendering_samples.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/theme/app_palette.dart';
import 'package:kfs_digital_museum/theme/app_tokens.dart';
import 'package:kfs_digital_museum/theme/glass_theme.dart';
import 'package:kfs_digital_museum/theme/museum_colors.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

const String _location = '/design-system/foundations';
const Size _desktop = Size(1440, 900);
const Size _phone = Size(390, 844);

/// Fresh preferences with the given saved settings (like a returning visitor).
Future<PreferencesService> _preferences(
  WidgetTester tester, {
  String language = 'ar',
  String theme = 'light',
  bool reduceTransparency = false,
  bool phase2Identity = false,
}) async {
  useInMemoryPreferences({
    PreferenceKeys.language: language,
    PreferenceKeys.themePreference: theme,
    if (reduceTransparency) PreferenceKeys.reduceTransparency: true,
    // The Phase 2 museum identity (Warm Heritage + classic, balanced glass),
    // for tests that check its exact palette colours. The default
    // appearance is now Natural Calm.
    if (phase2Identity) ...{
      PreferenceKeys.appearanceStyle: 'warmHeritage',
      PreferenceKeys.appearanceDirection: 'classic',
      PreferenceKeys.glassClarity: 'balanced',
    },
  });
  return (await tester.runAsync(PreferencesService.create))!;
}

Future<void> _pumpFoundations(WidgetTester tester, PreferencesService preferences, Size size) async {
  useLargeViewport(tester, size: size);
  await tester.pumpWidget(buildTestApp(preferences, initialLocation: _location));
  await tester.pumpAndSettle();
}

AppLocalizations _l10n(WidgetTester tester) => AppLocalizations.of(tester.element(find.byType(FoundationsSection)));

ThemeData _theme(WidgetTester tester) => Theme.of(tester.element(find.byType(FoundationsSection)));

Finder get _pageScrollable =>
    find.descendant(of: find.byType(FoundationsSection), matching: find.byType(Scrollable)).first;

/// Brings [finder] to the middle of the page (not under the glass bars).
///
/// The page is scrolled through its [ScrollPosition] rather than with
/// drags, so that the test does not depend on what lies at the centre of the
/// screen (see the note on the mobile navigation bar in the report).
Future<void> _reveal(WidgetTester tester, Finder finder) async {
  final ScrollPosition position = tester.state<ScrollableState>(_pageScrollable).position;
  if (finder.evaluate().isEmpty) {
    // Scan from the top in steps shorter than the viewport, so the target is
    // on screen at some step (the list builds its items lazily).
    position.jumpTo(0);
    await tester.pump();
    while (finder.evaluate().isEmpty && position.pixels < position.maxScrollExtent) {
      position.jumpTo((position.pixels + 300).clamp(0.0, position.maxScrollExtent));
      await tester.pump();
    }
  }
  expect(finder, findsWidgets);
  await Scrollable.ensureVisible(tester.element(finder.first), alignment: 0.5);
  await tester.pumpAndSettle();
}

/// Scrolls from the top of the page to its end, one screen at a time, so
/// that every block is built and laid out.
Future<void> _scrollThrough(WidgetTester tester) async {
  final ScrollPosition position = tester.state<ScrollableState>(_pageScrollable).position;
  position.jumpTo(0);
  await tester.pumpAndSettle();
  while (position.pixels < position.maxScrollExtent) {
    position.jumpTo((position.pixels + position.viewportDimension * 0.8).clamp(0.0, position.maxScrollExtent));
    await tester.pumpAndSettle();
  }
}

void main() {
  group('lays out without errors', () {
    for (final (String sizeName, Size size) in [('desktop', _desktop), ('phone', _phone)]) {
      for (final String language in ['ar', 'en']) {
        for (final String theme in ['light', 'dark', 'midnight']) {
          testWidgets('$sizeName · $language · $theme', (tester) async {
            final PreferencesService preferences = await _preferences(tester, language: language, theme: theme);
            await _pumpFoundations(tester, preferences, size);

            expect(
              Directionality.of(tester.element(find.byType(FoundationsSection))),
              language == 'ar' ? TextDirection.rtl : TextDirection.ltr,
            );
            final AppLocalizations l10n = _l10n(tester);
            expect(find.text(l10n.dsFoundationsTitle), findsOneWidget);

            // Scroll through the whole page so that every block is built and laid out.
            await _scrollThrough(tester);
            expect(tester.takeException(), isNull);
            for (final String block in ['palette', 'contrast', 'type', 'glass', 'layout']) {
              expect(find.byKey(ValueKey('foundations-$block'), skipOffstage: false), findsOneWidget);
            }
            await _reveal(tester, find.byKey(const ValueKey('current-window')));

            final String expectedWindow = size == _desktop
                ? l10n.currentWindow(l10n.windowDesktop, 1440)
                : l10n.currentWindow(l10n.windowMobile, 390);
            expect(find.text(expectedWindow), findsOneWidget);
          });
        }
      }
    }

    // The other reference windows of the design review, in the light theme.
    for (final Size size in const [Size(360, 640), Size(768, 1024), Size(1280, 800)]) {
      for (final String language in ['ar', 'en']) {
        testWidgets('${size.width.round()}×${size.height.round()} · $language', (tester) async {
          final SemanticsHandle semantics = tester.ensureSemantics();
          await _pumpFoundations(tester, await _preferences(tester, language: language), size);
          await _scrollThrough(tester);
          expect(tester.takeException(), isNull);
          final AppLocalizations l10n = _l10n(tester);
          final WindowClass window = WindowClass.fromWidth(size.width);
          final String name = switch (window) {
            WindowClass.mobile => l10n.windowMobile,
            WindowClass.tablet => l10n.windowTablet,
            WindowClass.laptop => l10n.windowLaptop,
            WindowClass.desktop => l10n.windowDesktop,
          };
          await _reveal(tester, find.byKey(const ValueKey('current-window')));
          expect(find.text(l10n.currentWindow(name, size.width.round())), findsOneWidget);
          // The tile of the current window class is marked as selected, the others are not.
          for (final WindowClass other in WindowClass.values) {
            expect(
              tester.getSemantics(find.byKey(ValueKey('breakpoint-${other.name}'))),
              isSemantics(isSelected: other == window),
              reason: other.name,
            );
          }
          semantics.dispose();
        });
      }
    }
  });

  group('palette', () {
    late List<String> clipboard;

    void mockClipboard(WidgetTester tester) {
      clipboard = [];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          final Map<Object?, Object?> arguments = call.arguments as Map<Object?, Object?>;
          clipboard.add(arguments['text']! as String);
        }
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    }

    Future<void> dismissSnackBar(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    }

    testWidgets('tapping a swatch copies its hex code and confirms it', (tester) async {
      mockClipboard(tester);
      await _pumpFoundations(tester, await _preferences(tester), _desktop);
      final AppLocalizations l10n = _l10n(tester);
      final Finder swatch = find.byKey(const ValueKey('swatch-0B302B'));
      await _reveal(tester, swatch);

      await tester.tap(swatch);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(clipboard, ['#0B302B']);
      expect(
        find.descendant(of: find.byType(SnackBar), matching: find.text(l10n.copiedValue(Bidi.isolateLtr('#0B302B')))),
        findsOneWidget,
      );
      await dismissSnackBar(tester);
    });

    // On a tablet: on phones the shared GlassNavigationBar currently fills the
    // whole screen, which pushes any SnackBar off screen (reported).
    testWidgets('Enter on a focused swatch copies too', (tester) async {
      mockClipboard(tester);
      await _pumpFoundations(tester, await _preferences(tester, language: 'en'), const Size(768, 1024));
      final Finder swatch = find.byKey(const ValueKey('swatch-C6A05E'));
      await _reveal(tester, swatch);

      final Finder inside = find.descendant(
        of: find.descendant(of: swatch, matching: find.byType(InkWell)),
        matching: find.byType(Padding),
      );
      Focus.of(tester.element(inside.first)).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(clipboard, ['#C6A05E']);
      expect(find.descendant(of: find.byType(SnackBar), matching: find.textContaining('#C6A05E')), findsOneWidget);
      await dismissSnackBar(tester);
    });

    testWidgets('each swatch is a button named by its colour and hex code', (tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await _pumpFoundations(tester, await _preferences(tester), _desktop);
      final AppLocalizations l10n = _l10n(tester);
      final Map<String, String> names = {
        '#0B302B': l10n.colorDeepGreen,
        '#09231F': l10n.colorDarkGreen,
        '#C6A05E': l10n.colorGold,
        '#EAD7B9': l10n.colorSand,
        '#FAF3E8': l10n.colorIvory,
        '#49352A': l10n.colorBrown,
      };
      for (final MapEntry<String, String> entry in names.entries) {
        final Finder swatch = find.byKey(ValueKey('swatch-${entry.key.substring(1)}'));
        await _reveal(tester, swatch);
        final Finder node = find.bySemanticsLabel(RegExp('^${RegExp.escape('${entry.value}, ${entry.key}')}'));
        expect(node, findsOneWidget, reason: entry.key);
        expect(tester.getSemantics(node), isSemantics(isButton: true, hasTapAction: true));
      }
      semantics.dispose();
    });

    testWidgets('badges show the better of ivory and dark green text', (tester) async {
      await _pumpFoundations(tester, await _preferences(tester, language: 'en'), _desktop);
      final Finder swatch = find.byKey(const ValueKey('swatch-C6A05E'));
      await _reveal(tester, swatch);
      // Gold: dark green text is far better than ivory.
      final double ratio = contrastRatio(AppPalette.darkGreen, AppPalette.mutedGold);
      expect(ratio, greaterThan(contrastRatio(AppPalette.museumIvory, AppPalette.mutedGold)));
      expect(
        find.descendant(of: swatch, matching: find.textContaining(formatContrastRatio(ratio), findRichText: true)),
        findsOneWidget,
      );
    });
  });

  group('live contrast', () {
    testWidgets('all seven pairs are listed with their ratio and rating', (tester) async {
      await _pumpFoundations(tester, await _preferences(tester, language: 'en', phase2Identity: true), _desktop);
      final AppLocalizations l10n = _l10n(tester);
      await _reveal(tester, find.byKey(const ValueKey('contrast-summary')));

      for (final String label in [
        l10n.contrastBodyText,
        l10n.contrastMutedText,
        l10n.contrastAccent,
        l10n.contrastPrimaryButton,
        l10n.contrastGlassText,
        l10n.contrastMutedGlass,
        l10n.contrastAccentGlass,
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      // Body text in the light theme: dark green, measured on ivory and on
      // the backdrop's pools of light; the lowest ratio is the one shown
      // (it used to be the flat ivory ratio only).
      final GlassTheme glass = _theme(tester).extension<GlassTheme>()!;
      final List<Color> page = [
        AppPalette.museumIvory,
        compositeOver(glass.backdrop.lightPool, AppPalette.museumIvory),
        compositeOver(glass.backdrop.secondaryPool, glass.backdrop.bottom),
      ];
      final double lowest = page
          .map((background) => contrastRatio(AppPalette.darkGreen, background))
          .reduce((a, b) => a < b ? a : b);
      expect(lowest, lessThan(contrastRatio(AppPalette.darkGreen, AppPalette.museumIvory)));
      final Finder bodyRow = find.byKey(const ValueKey('contrast-row-0'));
      expect(
        find.descendant(of: bodyRow, matching: find.text(Bidi.isolateLtr(formatContrastRatio(lowest)))),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('contrast-summary')), findsOneWidget);
      expect(find.text(l10n.dsContrastWorstCase), findsOneWidget);
    });

    for (final String theme in ['light', 'dark', 'midnight']) {
      testWidgets('$theme: every pair passes AA on its worst background', (tester) async {
        await _pumpFoundations(tester, await _preferences(tester, language: 'en', theme: theme), _desktop);
        final AppLocalizations l10n = _l10n(tester);
        await _reveal(tester, find.byKey(const ValueKey('contrast-summary')));
        // The summary counts the pairs whose lowest ratio reaches 4.5:1.
        expect(find.text(l10n.contrastSummary(7, 7)), findsOneWidget);
      });
    }

    testWidgets('the gold eyebrow is reported on the backdrop, not on the flat surface', (tester) async {
      await _pumpFoundations(tester, await _preferences(tester, language: 'en'), _desktop);
      await _reveal(tester, find.byKey(const ValueKey('contrast-row-2')));
      final ThemeData theme = _theme(tester);
      final Color accent = theme.extension<MuseumColors>()!.accentGold;
      final Color surface = theme.colorScheme.surface;
      final Finder accentRow = find.byKey(const ValueKey('contrast-row-2'));
      // In the light theme the beige pools make the wall darker than ivory,
      // so the flat-surface ratio would overstate the contrast.
      final String flat = formatContrastRatio(contrastRatio(accent, surface));
      expect(find.descendant(of: accentRow, matching: find.text(Bidi.isolateLtr(flat))), findsNothing);
      expect(
        find.descendant(of: accentRow, matching: find.textContaining('backdrop.', findRichText: true)),
        findsOneWidget,
      );
    });

    testWidgets('dark: gold on glass is measured at the glass top edge, under the sheen', (tester) async {
      await _pumpFoundations(tester, await _preferences(tester, language: 'en', theme: 'dark'), _desktop);
      await _reveal(tester, find.byKey(const ValueKey('contrast-row-6')));
      final ThemeData theme = _theme(tester);
      final GlassTheme glass = theme.extension<GlassTheme>()!;
      final Color accent = theme.extension<MuseumColors>()!.accentGold;
      // Card eyebrows sit where the (lighter) sheen lies over the dark glass
      // fill, which lowers the contrast of light text: that is the worst case.
      final Color page = compositeOver(glass.backdrop.secondaryPool, glass.backdrop.bottom);
      final Color fill = glass.fillFor(GlassLevel.regular);
      final Color sheened = compositeOver(Color.alphaBlend(glass.sheen, fill), page);
      final double withSheen = contrastRatio(accent, sheened);
      expect(withSheen, lessThan(contrastRatio(accent, compositeOver(fill, page))));
      expect(withSheen, greaterThanOrEqualTo(WcagContrast.aa));
      final Finder accentGlassRow = find.byKey(const ValueKey('contrast-row-6'));
      expect(
        find.descendant(of: accentGlassRow, matching: find.text(Bidi.isolateLtr(formatContrastRatio(withSheen)))),
        findsOneWidget,
      );
      expect(
        find.descendant(of: accentGlassRow, matching: find.textContaining('+ sheen', findRichText: true)),
        findsOneWidget,
      );
    });

    testWidgets('follows the theme when it changes', (tester) async {
      await _pumpFoundations(tester, await _preferences(tester, language: 'en', phase2Identity: true), _desktop);
      final AppLocalizations l10n = _l10n(tester);
      await _reveal(tester, find.byKey(const ValueKey('contrast-row-3')));
      final Finder primaryRow = find.byKey(const ValueKey('contrast-row-3'));

      // Light theme: ivory label on the deep green primary button.
      final String light = formatContrastRatio(contrastRatio(AppPalette.museumIvory, AppPalette.deepMuseumGreen));
      expect(find.descendant(of: primaryRow, matching: find.text(Bidi.isolateLtr(light))), findsOneWidget);

      await tester.tap(
        find.descendant(of: find.byKey(const ValueKey('theme-segmented')), matching: find.text(l10n.themeShortDark)),
      );
      await tester.pumpAndSettle();

      // Dark theme: dark green label on the gold primary button.
      final String dark = formatContrastRatio(contrastRatio(AppPalette.darkGreen, AppPalette.mutedGold));
      expect(_theme(tester).colorScheme.brightness, Brightness.dark);
      expect(find.descendant(of: primaryRow, matching: find.text(Bidi.isolateLtr(dark))), findsOneWidget);
      expect(find.descendant(of: primaryRow, matching: find.text(Bidi.isolateLtr(light))), findsNothing);
    });

    testWidgets('follows the theme when it changes (default Natural Calm appearance)', (tester) async {
      await _pumpFoundations(tester, await _preferences(tester, language: 'en'), _desktop);
      final AppLocalizations l10n = _l10n(tester);
      await _reveal(tester, find.byKey(const ValueKey('contrast-row-3')));
      final Finder primaryRow = find.byKey(const ValueKey('contrast-row-3'));
      String expected(ThemeData theme) => formatContrastRatio(
        contrastRatio(theme.colorScheme.onPrimary, compositeOver(theme.colorScheme.primary, theme.colorScheme.surface)),
      );

      final String light = expected(_theme(tester));
      expect(_theme(tester).colorScheme.brightness, Brightness.light);
      expect(find.descendant(of: primaryRow, matching: find.text(Bidi.isolateLtr(light))), findsOneWidget);

      await tester.tap(
        find.descendant(of: find.byKey(const ValueKey('theme-segmented')), matching: find.text(l10n.themeShortDark)),
      );
      await tester.pumpAndSettle();

      final String dark = expected(_theme(tester));
      expect(_theme(tester).colorScheme.brightness, Brightness.dark);
      expect(dark, isNot(light));
      expect(find.descendant(of: primaryRow, matching: find.text(Bidi.isolateLtr(dark))), findsOneWidget);
      expect(find.descendant(of: primaryRow, matching: find.text(Bidi.isolateLtr(light))), findsNothing);
    });
  });

  group('typography', () {
    testWidgets('shows the artifact rendering samples verbatim and right-to-left', (tester) async {
      await _pumpFoundations(tester, await _preferences(tester, language: 'en'), _phone);
      for (final RenderingSample sample in renderingSamples) {
        final Finder text = find.text(sample.text);
        await _reveal(tester, text);
        expect(text, findsOneWidget);
        expect(tester.widget<Text>(text).textDirection, TextDirection.rtl);
      }
    });
  });

  group('glass levels', () {
    testWidgets('shows the three levels with values read from the theme', (tester) async {
      await _pumpFoundations(tester, await _preferences(tester), _desktop);
      final AppLocalizations l10n = _l10n(tester);
      await _reveal(tester, find.byKey(const ValueKey('glass-level-elevated')));
      final GlassTheme glass = _theme(tester).extension<GlassTheme>()!;
      for (final GlassLevel level in GlassLevel.values) {
        final GlassLayerStyle style = glass.style(level);
        expect(
          find.descendant(
            of: find.byKey(ValueKey('glass-level-${level.name}')),
            matching: find.text(l10n.glassSpec((style.fill.a * 100).round(), style.blurSigma.round())),
          ),
          findsOneWidget,
        );
      }
      expect(find.byKey(const ValueKey('glass-reduced-note')), findsNothing);
    });

    testWidgets('explains when transparency is reduced', (tester) async {
      await _pumpFoundations(tester, await _preferences(tester, reduceTransparency: true), _phone);
      final AppLocalizations l10n = _l10n(tester);
      await _reveal(tester, find.byKey(const ValueKey('glass-reduced-note')));
      expect(find.text(l10n.glassReducedNote), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
