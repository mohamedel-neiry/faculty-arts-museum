import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/routing/app_router.dart';
import 'package:kfs_digital_museum/routing/app_routes.dart';
import 'package:kfs_digital_museum/screens/collection/collection_screen.dart';
import 'package:kfs_digital_museum/screens/favorites/favorites_screen.dart';
import 'package:kfs_digital_museum/screens/home/home_screen.dart';
import 'package:kfs_digital_museum/screens/public/public_shell.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/theme/app_motion.dart';
import 'package:kfs_digital_museum/theme/museum_page_transitions.dart';
import 'package:kfs_digital_museum/widgets/compare/compare_tray.dart';
import 'package:kfs_digital_museum/widgets/experience/experience_mode_selector.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_icon_button.dart';
import 'package:kfs_digital_museum/widgets/navigation/liquid_tab_bar.dart';
import 'package:kfs_digital_museum/widgets/navigation/nav_destinations.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

const Size _phone = Size(390, 844);
const Size _tablet = Size(820, 1180);
const Size _laptop = Size(1280, 900);
const Size _desktop = Size(1440, 900);

Future<void> _pumpFor(WidgetTester tester, [Duration total = const Duration(milliseconds: 900)]) async {
  const Duration frame = Duration(milliseconds: 50);
  for (Duration elapsed = Duration.zero; elapsed < total; elapsed += frame) {
    await tester.pump(frame);
  }
}

Future<GoRouter> _open(
  WidgetTester tester, {
  Size size = _phone,
  String language = 'ar',
  String location = '/',
  Map<String, Object> stored = const {},
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  useInMemoryPreferences({'settings.language': language, 'onboarding.completed': true, ...stored});
  final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(buildTestApp(preferences, initialLocation: location));
  await _pumpFor(tester);
  return ProviderScope.containerOf(tester.element(find.byType(PublicShell))).read(appRouterProvider);
}

String _path(GoRouter router) => router.state.uri.path;

LiquidTabBarState _bar(WidgetTester tester) =>
    tester.state<LiquidTabBarState>(find.byKey(PublicShell.primaryNavigationKey));

AppLocalizations _l10n(WidgetTester tester) => AppLocalizations.of(tester.element(find.byType(PublicShell)));

Finder _navItem(AppRoute route) => find.byKey(ValueKey('nav-${route.name}'));

Future<void> _openMore(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('open-more')));
  await _pumpFor(tester, const Duration(milliseconds: 700));
}

void main() {
  tearDown(() => TestWidgetsFlutterBinding.instance.platformDispatcher.clearAccessibilityFeaturesTestValue());

  group('exactly three primary destinations', () {
    for (final (String name, Size size) in const [
      ('mobile', _phone),
      ('tablet', _tablet),
      ('laptop', _laptop),
      ('desktop', _desktop),
    ]) {
      for (final String language in const ['ar', 'en']) {
        testWidgets('$name ($language): Home, Collection, Favorites and nothing else', (tester) async {
          await _open(tester, size: size, language: language);
          final AppLocalizations l10n = _l10n(tester);
          expect(find.byType(LiquidTabBar), findsOneWidget);
          final Finder items = find.descendant(
            of: find.byKey(PublicShell.primaryNavigationKey),
            matching: find.byType(LiquidTabItem),
          );
          expect(items, findsNWidgets(3));
          final List<String> labels = [
            for (final Element item in items.evaluate()) (item.widget as LiquidTabItem).data.label,
          ];
          expect(labels, [
            for (final AppRoute route in MuseumNavigation.primary) MuseumNavigation.labelOf(l10n, route),
          ]);
          for (final AppRoute route in MuseumNavigation.primary) {
            expect(_navItem(route), findsOneWidget, reason: route.name);
          }
          // No other page is a primary navigation item any more.
          for (final AppRoute route in MuseumNavigation.more) {
            expect(_navItem(route), findsNothing, reason: route.name);
          }
          // Everything else stays reachable from the top bar.
          expect(find.byKey(const ValueKey('open-search')), findsOneWidget);
          expect(find.byType(ExperienceModeButton), findsOneWidget);
          expect(find.byKey(const ValueKey('open-more')), findsOneWidget);

          final Rect bar = tester.getRect(find.byKey(PublicShell.primaryNavigationKey));
          if (size.width >= 1024) {
            // In the top bar, centred.
            expect(bar.top, lessThan(PublicShell.topBarHeight));
            expect(bar.center.dx, closeTo(size.width / 2, 2));
            expect(find.byKey(const ValueKey('open-settings')), findsOneWidget);
          } else {
            // A floating bar at the bottom that leaves the page free above it.
            expect(bar.bottom, lessThanOrEqualTo(size.height));
            expect(bar.top, greaterThan(size.height - 120));
          }
          // Comfortable touch targets.
          for (final Element item in items.evaluate()) {
            expect(item.size!.height, greaterThanOrEqualTo(48));
            expect(item.size!.width, greaterThanOrEqualTo(48));
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  testWidgets('tapping the primary items navigates and moves the lens', (tester) async {
    final GoRouter router = await _open(tester);
    expect(_bar(tester).shownIndex, 0);
    await tester.tap(_navItem(AppRoute.collection));
    await _pumpFor(tester);
    expect(_path(router), '/collection');
    expect(find.byType(CollectionScreen), findsOneWidget);
    expect(_bar(tester).lensPosition, closeTo(1, 0.001));

    await tester.tap(_navItem(AppRoute.favorites));
    await _pumpFor(tester);
    expect(_path(router), '/favorites');
    expect(find.byType(FavoritesScreen), findsOneWidget);
    expect(_bar(tester).lensPosition, closeTo(2, 0.001));
  });

  testWidgets('rapid taps end on the last tapped destination, without duplicate navigations', (tester) async {
    final GoRouter router = await _open(tester);
    final List<String> visited = [];
    void record() => visited.add(router.routerDelegate.currentConfiguration.uri.toString());
    router.routerDelegate.addListener(record);
    addTearDown(() => router.routerDelegate.removeListener(record));

    for (final AppRoute route in const [
      AppRoute.collection,
      AppRoute.favorites,
      AppRoute.favorites,
      AppRoute.home,
      AppRoute.collection,
      AppRoute.favorites,
    ]) {
      await tester.tap(_navItem(route));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await _pumpFor(tester, const Duration(seconds: 2));

    expect(_path(router), '/favorites');
    expect(find.byType(FavoritesScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
    expect(find.byType(CollectionScreen), findsNothing);
    expect(_bar(tester).shownIndex, 2);
    expect(_bar(tester).lensPosition, closeTo(2, 0.001));
    expect(_bar(tester).isAnimating, isFalse);
    // The doubled tap on Favorites did not navigate twice in a row.
    for (int i = 1; i < visited.length; i++) {
      expect(visited[i] == '/favorites' && visited[i - 1] == '/favorites', isFalse, reason: '$visited');
    }
  });

  testWidgets('the selected item follows the route, nested pages included', (tester) async {
    final GoRouter router = await _open(tester);
    final Map<String, int?> expected = {
      '/collection?category=deities': 1,
      '/artifacts/ART-0001': 1,
      '/favorites': 2,
      '/': 0,
      '/about': null,
      '/settings/appearance': null,
      '/compare': null,
      '/categories': null,
      '/search': null,
      '/settings': null,
    };
    for (final MapEntry<String, int?> entry in expected.entries) {
      router.go(entry.key);
      await _pumpFor(tester);
      expect(_bar(tester).shownIndex, entry.value, reason: entry.key);
      if (entry.value != null) expect(_bar(tester).lensPosition, closeTo(entry.value!.toDouble(), 0.001));
      final GlassIconButton more = tester.widget<GlassIconButton>(find.byKey(const ValueKey('open-more')));
      // The More button shows that the current page is one of its pages.
      expect(more.selected, entry.value == null, reason: entry.key);
    }
  });

  testWidgets('deep links open with the right selection', (tester) async {
    await _open(tester, location: '/artifacts/ART-0003');
    expect(_bar(tester).shownIndex, 1);
    expect(_bar(tester).lensPosition, 1);
  });

  for (final Size size in const [_phone, _desktop]) {
    testWidgets('More (${size.width.toInt()} px) lists every other page and opens each of them', (tester) async {
      final GoRouter router = await _open(tester, size: size);
      final Map<AppRoute, String> paths = {
        AppRoute.search: '/search',
        AppRoute.categories: '/categories',
        AppRoute.compare: '/compare',
        AppRoute.about: '/about',
        AppRoute.settings: '/settings',
        AppRoute.appearance: '/settings/appearance',
      };
      for (final MapEntry<AppRoute, String> entry in paths.entries) {
        await _openMore(tester);
        for (final AppRoute route in MuseumNavigation.more) {
          expect(find.byKey(ValueKey('more-${route.name}')), findsOneWidget, reason: route.name);
        }
        expect(find.byKey(const ValueKey('more-experience-mode')), findsOneWidget);
        expect(find.byKey(const ValueKey('more-display-options')), findsOneWidget);
        expect(find.text(_l10n(tester).navMoreExplore), findsOneWidget);
        expect(find.text(_l10n(tester).navMorePersonalize), findsOneWidget);

        await tester.tap(find.byKey(ValueKey('more-${entry.key.name}')));
        await _pumpFor(tester);
        expect(_path(router), entry.value, reason: entry.key.name);
        expect(find.byKey(const ValueKey('more-search')), findsNothing, reason: 'the sheet closes');
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('More: the current page is marked, mode and display options open their sheets', (tester) async {
    await _open(tester, location: '/about');
    await _openMore(tester);
    final SemanticsHandle semantics = tester.ensureSemantics();
    expect(
      tester.getSemantics(find.byKey(const ValueKey('more-about'))),
      isSemantics(isSelected: true, isButton: true),
    );
    semantics.dispose();

    await tester.tap(find.byKey(const ValueKey('more-experience-mode')));
    await _pumpFor(tester);
    expect(find.byType(ExperienceModeSelector), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await _pumpFor(tester);
    expect(find.byType(ExperienceModeSelector), findsNothing);

    await _openMore(tester);
    await tester.tap(find.byKey(const ValueKey('more-display-options')));
    await _pumpFor(tester);
    expect(find.byKey(const ValueKey('theme-segmented')), findsOneWidget);
  });

  testWidgets('search button opens search', (tester) async {
    final GoRouter router = await _open(tester);
    await tester.tap(find.byKey(const ValueKey('open-search')));
    await _pumpFor(tester);
    expect(_path(router), '/search');
  });

  for (final String language in const ['ar', 'en']) {
    testWidgets('mirrored in ${language == 'ar' ? 'RTL' : 'LTR'}: item order and lens travel', (tester) async {
      await _open(tester, language: language);
      final double home = tester.getCenter(_navItem(AppRoute.home)).dx;
      final double collection = tester.getCenter(_navItem(AppRoute.collection)).dx;
      final double favorites = tester.getCenter(_navItem(AppRoute.favorites)).dx;
      if (language == 'ar') {
        expect(home, greaterThan(collection));
        expect(collection, greaterThan(favorites));
      } else {
        expect(home, lessThan(collection));
        expect(collection, lessThan(favorites));
      }
      Finder lens() => find.byKey(const ValueKey('liquid-tab-lens'));
      expect(tester.getCenter(lens()).dx, closeTo(home, 1));
      await tester.tap(_navItem(AppRoute.favorites));
      await _pumpFor(tester);
      expect(tester.getCenter(lens()).dx, closeTo(favorites, 1));
    });

    testWidgets('page transitions are direction-aware and mirrored ($language)', (tester) async {
      final GoRouter router = await _open(tester, language: language);
      final double sign = language == 'ar' ? -1 : 1;

      MuseumRouteTransition transitionOf(Type screen) => tester.widget<MuseumRouteTransition>(
        find.ancestor(of: find.byType(screen), matching: find.byType(MuseumRouteTransition)).first,
      );

      Future<void> pumpUntilTransition(MuseumPageKind kind) async {
        final Finder transition = find.byWidgetPredicate((w) => w is MuseumRouteTransition && w.kind == kind);
        for (int i = 0; i < 10 && transition.evaluate().isEmpty; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(transition, findsOneWidget, reason: kind.name);
        // Still entering: the transition is in progress, not skipped.
        expect(tester.widget<MuseumRouteTransition>(transition).animation.isCompleted, isFalse);
      }

      // Forward (Home -> Favorites): enters from the end side.
      router.go('/favorites');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(transitionOf(FavoritesScreen).kind, MuseumPageKind.tab);
      expect(transitionOf(FavoritesScreen).direction, 1);
      final double enteringForward = tester.getTopLeft(find.byType(FavoritesScreen)).dx;
      expect(enteringForward * sign, greaterThan(0));
      await _pumpFor(tester);
      expect(tester.getTopLeft(find.byType(FavoritesScreen)).dx, 0);

      // Back (Favorites -> Collection): enters from the start side.
      router.go('/collection');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(transitionOf(CollectionScreen).direction, -1);
      expect(tester.getTopLeft(find.byType(CollectionScreen)).dx * sign, lessThan(0));
      await _pumpFor(tester);

      // An artifact is pushed as a detail page.
      router.go('/artifacts/ART-0001');
      await pumpUntilTransition(MuseumPageKind.detail);
      await _pumpFor(tester);

      // Fullscreen reading fades and scales.
      router.go('/artifacts/ART-0001/read');
      await pumpUntilTransition(MuseumPageKind.fullscreen);
      await _pumpFor(tester);
    });
  }

  testWidgets('reduced motion: lens jumps, pages only cross-fade quickly', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    final GoRouter router = await _open(tester, language: 'en');
    await tester.tap(_navItem(AppRoute.favorites));
    await tester.pump();
    expect(_bar(tester).isAnimating, isFalse);
    expect(_bar(tester).lensPosition, 2);
    await tester.pump(const Duration(milliseconds: 16));
    // No sliding: the incoming page is in place from the first frame.
    expect(tester.getTopLeft(find.byType(FavoritesScreen)).dx, 0);
    expect(
      find.descendant(of: find.byType(MuseumRouteTransition), matching: find.byType(SlideTransition)),
      findsNothing,
    );
    await tester.pump(AppMotion.reducedFade);
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.byType(HomeScreen), findsNothing);
    expect(_path(router), '/favorites');
  });

  testWidgets('keyboard: a focused primary item is activated with Enter', (tester) async {
    final GoRouter router = await _open(tester, size: _desktop, language: 'en');
    Focus.of(tester.element(find.byKey(const ValueKey('nav-favorites')))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await _pumpFor(tester);
    expect(_path(router), '/favorites');
    // Focus stays on the activated item (the new page did not take it).
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'LiquidTabBar item 2');
    // Arrow keys move along the bar in visual order.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await _pumpFor(tester);
    expect(_path(router), '/collection');
  });

  testWidgets('back and forward: pop and browser history keep the selection in step', (tester) async {
    final GoRouter router = await _open(tester, size: _desktop);
    router.go('/collection');
    await _pumpFor(tester);
    unawaited(router.push('/artifacts/ART-0002'));
    await _pumpFor(tester);
    expect(_path(router), '/artifacts/ART-0002');
    expect(_bar(tester).shownIndex, 1);

    router.pop();
    await _pumpFor(tester);
    expect(_path(router), '/collection');
    expect(find.byType(CollectionScreen), findsOneWidget);
    expect(_bar(tester).shownIndex, 1);

    // The browser's Back/Forward arrive as route information for an entry.
    Future<void> browserTo(String location) async {
      final ByteData message = SystemChannels.navigation.codec.encodeMethodCall(
        MethodCall('pushRouteInformation', {'location': location, 'state': null}),
      );
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        SystemChannels.navigation.name,
        message,
        (_) {},
      );
      await _pumpFor(tester);
    }

    await browserTo('/favorites');
    expect(_path(router), '/favorites');
    expect(_bar(tester).shownIndex, 2);
    await browserTo('/');
    expect(_path(router), '/');
    expect(_bar(tester).shownIndex, 0);
    expect(_bar(tester).lensPosition, closeTo(0, 0.001));
    await browserTo('/about');
    expect(_bar(tester).shownIndex, isNull);
  });

  for (final Size size in const [_phone, _desktop]) {
    testWidgets('the compare tray appears with a selection and never covers the navigation (${size.width})', (
      tester,
    ) async {
      await _open(
        tester,
        size: size,
        stored: {
          'compare.artifactIds': ['ART-0001', 'ART-0002'],
        },
      );
      final Finder tray = find.byKey(const ValueKey('compare-tray'));
      await pumpUntilFound(tester, tray);
      expect(find.byType(CompareTray), findsOneWidget);
      final Rect trayRect = tester.getRect(tray);
      final Rect navRect = tester.getRect(find.byKey(PublicShell.primaryNavigationKey));
      expect(trayRect.overlaps(navRect), isFalse);
      if (size.width < 1024) expect(trayRect.bottom, lessThanOrEqualTo(navRect.top));
      expect(trayRect.bottom, lessThanOrEqualTo(size.height));
    });
  }

  testWidgets('the compare tray is hidden when nothing is selected', (tester) async {
    await _open(tester);
    expect(find.byType(CompareTray), findsOneWidget);
    expect(find.byKey(const ValueKey('compare-tray')), findsNothing);
  });
}
