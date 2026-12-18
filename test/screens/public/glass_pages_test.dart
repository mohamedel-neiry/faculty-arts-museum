import 'package:flutter/foundation.dart' show FlutterExceptionHandler;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kfs_digital_museum/core/utils/bidi.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/screens/about/about_screen.dart';
import 'package:kfs_digital_museum/screens/favorites/favorites_screen.dart';
import 'package:kfs_digital_museum/screens/favorites/widgets/favorites_widgets.dart';
import 'package:kfs_digital_museum/screens/not_found/not_found_screen.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/theme/app_tokens.dart';
import 'package:kfs_digital_museum/theme/experience/experience_profile.dart';
import 'package:kfs_digital_museum/theme/glass_theme.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_container.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

const Size phone = Size(390, 844);
const Size desktop = Size(1440, 900);

final AppLocalizations ar = lookupAppLocalizations(const Locale('ar'));
final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

Future<void> settle(WidgetTester tester, {int frames = 12}) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  for (int i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> open(
  WidgetTester tester,
  String location, {
  Size size = phone,
  bool english = false,
  Map<String, Object> extra = const {},
}) async {
  useLargeViewport(tester, size: size);
  useInMemoryPreferences({'onboarding.completed': true, if (english) 'settings.language': 'en', ...extra});
  final PreferencesService service = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(buildTestApp(service, initialLocation: location));
  await settle(tester);
}

/// Scrolls every scrollable of the page to its end, so lazily built
/// sections are laid out too.
Future<void> scrollAll(WidgetTester tester) async {
  for (int i = 0; i < 8; i++) {
    for (final Element element in find.byType(Scrollable).evaluate()) {
      final ScrollableState state = (element as StatefulElement).state as ScrollableState;
      if (state.position.axis == Axis.vertical && state.position.hasContentDimensions) {
        state.position.jumpTo(state.position.maxScrollExtent);
      }
    }
    await tester.pump(const Duration(milliseconds: 100));
  }
}

ScrollableState pageScrollable(WidgetTester tester) => find
    .byType(Scrollable)
    .evaluate()
    .map((element) => (element as StatefulElement).state as ScrollableState)
    .firstWhere((state) => state.position.axis == Axis.vertical);

double pageOffset(WidgetTester tester) => pageScrollable(tester).position.pixels;

/// Scrolls the page down by part of a screen; false at the end.
Future<bool> stepDown(WidgetTester tester) async {
  final ScrollPosition position = pageScrollable(tester).position;
  if (position.pixels >= position.maxScrollExtent) return false;
  position.jumpTo((position.pixels + 300).clamp(0, position.maxScrollExtent));
  // Real photographs decoding into a newly-built lazy section need a
  // runAsync nudge, or the section's final height (and so maxScrollExtent)
  // never settles and the walk can stop short of the page's real bottom.
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 600));
  return true;
}

/// Scrolls down until [finder] is built and on screen.
Future<void> revealDown(WidgetTester tester, Finder finder) async {
  for (int i = 0; i < 40 && finder.evaluate().isEmpty; i++) {
    if (!await stepDown(tester)) break;
  }
  expect(finder, findsOneWidget);
  await tester.ensureVisible(finder);
  await tester.pump(const Duration(milliseconds: 600));
}

/// Runs [body] and returns every layout error it caused (overflow included).
Future<List<String>> pageErrors(Future<void> Function() body) async {
  final List<String> errors = [];
  final FlutterExceptionHandler? previous = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    printOnFailure(details.toString());
    errors.add(details.exceptionAsString().split('\n').first);
  };
  try {
    await body();
  } finally {
    FlutterError.onError = previous;
  }
  return errors;
}

void main() {
  group('not found', () {
    for (final Size size in [phone, desktop]) {
      for (final bool english in [false, true]) {
        testWidgets('a centred liquid-glass panel at ${size.width.toInt()} px (${english ? 'en' : 'ar'})', (
          tester,
        ) async {
          final AppLocalizations l10n = english ? en : ar;
          final List<String> errors = await pageErrors(() async {
            await open(tester, '/no-such-room', size: size, english: english);
            await scrollAll(tester);
          });
          expect(errors, isEmpty);
          expect(find.byType(NotFoundScreen), findsOneWidget);
          expect(find.text(l10n.glassNotFoundEyebrow), findsOneWidget);
          expect(find.text(l10n.glassNotFoundLead), findsOneWidget);
          // The address is shown isolated, so its slashes keep their order in Arabic.
          expect(find.text(l10n.notFoundBody(Bidi.isolateLtr('/no-such-room'))), findsOneWidget);
          for (final String key in ['not-found-home', 'not-found-collection', 'not-found-search']) {
            expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);
            expect(tester.getSize(find.byKey(ValueKey(key))).height, greaterThanOrEqualTo(AppTargets.minTouch));
          }
          final Rect panel = tester.getRect(find.byKey(const ValueKey('not-found-panel')));
          final double width = size.width;
          expect(panel.left, greaterThanOrEqualTo(0));
          expect(panel.right, lessThanOrEqualTo(width));
          expect((panel.center.dx - width / 2).abs(), lessThan(1), reason: 'centred horizontally');
          if (size == desktop) {
            expect(
              panel.center.dy,
              greaterThan(size.height * 0.4),
              reason: 'centred in the window, not stuck at the top',
            );
          }
          expect(
            Directionality.of(tester.element(find.byType(NotFoundScreen))),
            english ? TextDirection.ltr : TextDirection.rtl,
          );
        });
      }
    }

    for (final (String key, String path) in [
      ('not-found-home', '/'),
      ('not-found-collection', '/collection'),
      ('not-found-search', '/search'),
    ]) {
      testWidgets('$key leads back into the museum ($path)', (tester) async {
        await open(tester, '/no-such-room', size: desktop);
        final GoRouter router = GoRouter.of(tester.element(find.byType(NotFoundScreen)));
        await tester.tap(find.byKey(ValueKey(key)));
        await settle(tester, frames: 8);
        expect(router.routerDelegate.currentConfiguration.uri.path, path);
        expect(find.byType(NotFoundScreen), findsNothing);
      });
    }
  });

  group('favorites', () {
    test('columns follow the experience mode: fewer, larger images in Gallery than in Explore', () {
      ExperienceProfile profile(ExperienceMode mode) => ExperienceProfile.of(mode);
      const double width = 1200;
      final int gallery = favoritesColumnsFor(width, profile(ExperienceMode.gallery), WindowClass.desktop);
      final int explore = favoritesColumnsFor(width, profile(ExperienceMode.explore), WindowClass.desktop);
      final int classic = favoritesColumnsFor(width, profile(ExperienceMode.classic), WindowClass.desktop);
      expect(gallery, lessThan(explore));
      expect(gallery, lessThanOrEqualTo(classic));
      expect(classic, lessThanOrEqualTo(explore));
      for (final ExperienceMode mode in ExperienceMode.values) {
        for (final WindowClass window in WindowClass.values) {
          for (final double w in [300.0, 358.0, 700.0, 1200.0]) {
            final int columns = favoritesColumnsFor(w, profile(mode), window);
            expect(columns, inInclusiveRange(1, favoritesColumns(window)), reason: '$mode $window $w');
          }
        }
      }
      // A phone never squeezes images into tiny thumbnails.
      expect(favoritesColumnsFor(358, profile(ExperienceMode.gallery), WindowClass.mobile), 1);
    });

    for (final ExperienceMode mode in [ExperienceMode.gallery, ExperienceMode.explore]) {
      testWidgets('the grid uses the shared artifact cards in ${mode.name} mode', (tester) async {
        await open(
          tester,
          '/favorites',
          size: const Size(1440, 2400),
          english: true,
          extra: {
            PreferenceKeys.experienceMode: mode.name,
            PreferenceKeys.favorites: ['ART-0001', 'ART-0002', 'ART-0003', 'ART-0004', 'ART-0005'],
          },
        );
        expect(tester.takeException(), isNull);
        final Finder grid = find.byKey(const ValueKey('favorites-grid'));
        expect(grid, findsOneWidget);
        final List<double> tops = [
          for (final String id in ['ART-0005', 'ART-0004', 'ART-0003', 'ART-0002', 'ART-0001'])
            tester.getTopLeft(find.byKey(ValueKey('artifact-card-$id'))).dy,
        ];
        final int firstRow = tops.where((top) => (top - tops.first).abs() < 1).length;
        final ExperienceProfile profile = ExperienceProfile.of(mode);
        expect(firstRow, favoritesColumnsFor(tester.getSize(grid).width, profile, WindowClass.desktop));
      });
    }

    for (final bool english in [false, true]) {
      testWidgets('the empty state is liquid glass with a crystal disc at 390 px (${english ? 'en' : 'ar'})', (
        tester,
      ) async {
        final Finder empty = find.byKey(const ValueKey('favorites-empty'));
        final List<String> errors = await pageErrors(() async {
          await open(tester, '/favorites', english: english);
          await revealDown(tester, empty);
          expect(find.byType(FavoritesScreen), findsOneWidget);
          final Iterable<GlassContainer> glass = tester.widgetList<GlassContainer>(
            find.descendant(of: empty, matching: find.byType(GlassContainer)),
          );
          expect(glass.any((container) => container.material == GlassMaterial.crystal), isTrue);
          expect(tester.getRect(empty).left, greaterThanOrEqualTo(0));
          expect(tester.getRect(empty).right, lessThanOrEqualTo(phone.width));
          await scrollAll(tester);
        });
        expect(errors, isEmpty);
      });
    }
  });

  group('about', () {
    for (final bool english in [false, true]) {
      testWidgets('figures on crystal glass, principles framed in edge glass at 390 px (${english ? 'en' : 'ar'})', (
        tester,
      ) async {
        final Finder panel = find.byKey(const ValueKey('about-facts-panel'));
        final Set<Key?> edgeFrames = {};
        final List<String> errors = await pageErrors(() async {
          await open(tester, '/about', english: english);
          expect(find.byType(AboutScreen), findsOneWidget);
          await revealDown(tester, panel);
          expect(tester.widget<GlassContainer>(panel).material, GlassMaterial.crystal);
          expect(
            find.descendant(of: panel, matching: find.byKey(const ValueKey('about-stat-artifacts'))),
            findsOneWidget,
          );
          final Rect rect = tester.getRect(panel);
          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(phone.width));
          // Walk down the page and collect the edge-glass icon frames.
          for (int i = 0; i < 40; i++) {
            for (final Element element in find.byType(GlassContainer).evaluate()) {
              final GlassContainer container = element.widget as GlassContainer;
              if (container.material == GlassMaterial.edge) {
                edgeFrames.add(ValueKey(tester.getRect(find.byWidget(container)).top + pageOffset(tester)));
              }
            }
            if (!await stepDown(tester)) break;
          }
          await scrollAll(tester);
        });
        expect(errors, isEmpty);
        expect(edgeFrames.length, greaterThanOrEqualTo(4), reason: 'one edge frame per principle card');
      });
    }
  });
}
