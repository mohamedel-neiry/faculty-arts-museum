import 'package:flutter/foundation.dart' show FlutterExceptionHandler;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kfs_digital_museum/models/artifact.dart';
import 'package:kfs_digital_museum/models/museum_collection.dart';
import 'package:kfs_digital_museum/repositories/artifact_repository.dart';
import 'package:kfs_digital_museum/screens/home/home_screen.dart';
import 'package:kfs_digital_museum/screens/home/widgets/home_data.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/widgets/collection/collection_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

const Size phone = Size(390, 844);
const Size smallPhone = Size(360, 740);
const Size tablet = Size(768, 1024);
const Size laptop = Size(1280, 800);
const Size desktop = Size(1440, 900);

late GoRouter _router;

/// A widget test that fails on any layout error raised by the home page.
///
/// Every error counts, the shared top bar's included.
void homeTest(String description, Future<void> Function(WidgetTester tester) body) {
  testWidgets(description, (tester) async {
    final List<String> errors = [];
    final FlutterExceptionHandler? previous = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      final String text = details.toString();
      final String first = details.exceptionAsString().split('\n').first;
      errors.add(first);
      printOnFailure(text);
    };
    try {
      await body(tester);
    } finally {
      FlutterError.onError = previous;
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    }
    expect(errors, isEmpty, reason: errors.join('\n'));
  });
}

Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (int i = 0; i < 30 && finder.evaluate().isEmpty; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> openHome(WidgetTester tester, {Size size = desktop, Map<String, Object> preferences = const {}}) async {
  useLargeViewport(tester, size: size);
  useInMemoryPreferences({'onboarding.completed': true, ...preferences});
  final PreferencesService service = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(buildTestApp(service, initialLocation: '/'));
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  await _waitFor(tester, find.byKey(const ValueKey('home-stat-artifacts')));
  expect(find.byType(HomeScreen), findsOneWidget);
  _router = GoRouter.of(tester.element(find.byType(HomeScreen)));
  // Let entrances finish.
  for (int i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The location shown, including pushed pages (artifact pages are pushed).
String location() => _router.state.uri.toString();

/// The page's vertical scrollable (the page also holds horizontal ones).
Finder get pageScrollable =>
    find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first;

Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  // Build lazily laid out sections, then bring the target to mid-screen
  // (clear of the top and bottom bars).
  if (finder.evaluate().isEmpty) await tester.scrollUntilVisible(finder, 300, scrollable: pageScrollable);
  await tester.pump();
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  // Let the fling stop: a scrolling list ignores taps.
  for (int i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Scrolls through the whole page so every section is laid out (an
/// overflow anywhere fails the test).
Future<void> scrollThroughPage(WidgetTester tester) async {
  for (int i = 0; i < 40; i++) {
    await tester.drag(pageScrollable, const Offset(0, -500));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(find.byKey(const ValueKey('footer-home')), findsOneWidget);
}

Future<void> tapAndRoute(WidgetTester tester, Finder finder) async {
  await scrollTo(tester, finder);
  await tester.tap(finder);
  // The router resolves the new location asynchronously (redirects).
  for (int i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

String textIn(WidgetTester tester, Key key, int index) =>
    tester.widgetList<Text>(find.descendant(of: find.byKey(key), matching: find.byType(Text))).elementAt(index).data!;

void main() {
  late MuseumCollection collection;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    collection = await SeedArtifactRepository().loadCollection();
  });

  group('home page with the real collection', () {
    homeTest('hero shows the site name, faculty line and both calls to action', (tester) async {
      await openHome(tester);
      expect(find.text('المتحف التعليمي لقسم الآثار'), findsWidgets);
      expect(find.text('كلية الآداب · جامعة كفر الشيخ'), findsOneWidget);
      expect(find.byKey(const ValueKey('home-hero-explore')), findsOneWidget);
      expect(find.byKey(const ValueKey('home-hero-search')), findsOneWidget);
      // The hero's main visual is labelled as the faculty's own photograph.
      expect(find.bySemanticsLabel(RegExp('صورة فوتوغرافية لمبنى كلية الآداب')), findsOneWidget);
    });

    homeTest('primary call to action opens the collection', (tester) async {
      await openHome(tester);
      await tapAndRoute(tester, find.byKey(const ValueKey('home-hero-explore')));
      expect(location(), '/collection');
    });

    homeTest('secondary call to action opens search', (tester) async {
      await openHome(tester);
      await tapAndRoute(tester, find.byKey(const ValueKey('home-hero-search')));
      expect(location(), '/search');
    });

    homeTest('statistics equal the counts computed from the collection', (tester) async {
      await openHome(tester);
      final HomeStatistics stats = HomeStatistics.of(collection);
      // Independent check of the seed facts.
      expect(stats.artifacts, 21);
      expect(stats.museums, 8);
      expect(stats.cities, 8);
      expect(stats.categories, 5);
      expect(stats.artifacts, collection.artifacts.length);
      expect(stats.museums, {for (final Artifact a in collection.artifacts) a.museumId}.length);

      await scrollTo(tester, find.byKey(const ValueKey('home-stat-artifacts')));
      expect(textIn(tester, const ValueKey('home-stat-artifacts'), 0), '21');
      expect(textIn(tester, const ValueKey('home-stat-museums'), 0), '8');
      expect(textIn(tester, const ValueKey('home-stat-cities'), 0), '8');
      expect(textIn(tester, const ValueKey('home-stat-categories'), 0), '5');
      // The category figure says the categories are proposals.
      expect(textIn(tester, const ValueKey('home-stat-categories'), 1), contains('مقترح'));
    });

    homeTest('featured selection shows the curated cards and opens an artifact', (tester) async {
      await openHome(tester);
      final List<Artifact> featured = homeFeaturedArtifacts(collection);
      expect(featured.map((a) => a.id), homeFeaturedArtifactIds);
      await scrollTo(tester, find.text('مختارات من المجموعة'));
      for (final Artifact a in featured) {
        await scrollTo(tester, find.byKey(ValueKey('artifact-card-${a.id}')));
        expect(find.byKey(ValueKey('artifact-card-${a.id}')), findsOneWidget);
      }
      await tapAndRoute(tester, find.byKey(const ValueKey('artifact-card-ART-0001')));
      expect(location(), '/artifacts/ART-0001');
    });

    homeTest('featured "view all" opens the collection', (tester) async {
      await openHome(tester);
      await tapAndRoute(tester, find.byKey(const ValueKey('home-featured-view-all')));
      expect(location(), '/collection');
    });

    homeTest('category tiles show counts and open the filtered collection', (tester) async {
      await openHome(tester);
      for (final MuseumCategory c in collection.categories) {
        await scrollTo(tester, find.byKey(ValueKey('home-category-${c.key}')));
      }
      // Each tile is labelled as a proposed category.
      expect(find.text('تصنيف مقترح'), findsNWidgets(collection.categories.length));
      final Finder deities = find.byKey(const ValueKey('home-category-deities'));
      expect(find.descendant(of: deities, matching: find.text('8 قطع')), findsOneWidget);
      await tapAndRoute(tester, deities);
      expect(location(), '/collection?category=deities');
    });

    homeTest('museum tiles are computed from the data and open the filtered collection', (tester) async {
      await openHome(tester);
      final List<MuseumHolding> holdings = museumHoldings(collection);
      expect(holdings.length, 8);
      expect(holdings.first.museum.id, 'm01');
      expect(holdings.fold<int>(0, (sum, h) => sum + h.count), collection.artifacts.length);
      final Finder tile = find.byKey(const ValueKey('home-museum-m01'));
      await scrollTo(tester, tile);
      expect(find.descendant(of: tile, matching: find.text('المتحف المصري بالتحرير')), findsOneWidget);
      expect(find.descendant(of: tile, matching: find.text('7 قطع')), findsOneWidget);
      await tapAndRoute(tester, tile);
      expect(location(), '/collection?museum=m01');
    });

    homeTest('introduction placeholder is labelled and links to About', (tester) async {
      await openHome(tester);
      final Finder box = find.byKey(const ValueKey('home-intro-placeholder'));
      await scrollTo(tester, box);
      expect(find.descendant(of: box, matching: find.text('محتوى مؤقت')), findsOneWidget);
      expect(find.text('سيظهر هنا التعريف الرسمي للمتحف حين توفّره الكلية.'), findsOneWidget);
      // The example permanent ID comes from the data.
      expect(find.textContaining('ART-0001'), findsWidgets);
      await tapAndRoute(tester, find.byKey(const ValueKey('home-intro-about')));
      expect(location(), '/about');
    });

    homeTest('closing band links to the collection and the categories', (tester) async {
      await openHome(tester);
      await tapAndRoute(tester, find.byKey(const ValueKey('home-closing-categories')));
      expect(location(), '/categories');
    });

    homeTest('the developer credit never appears on the home page', (tester) async {
      await openHome(tester);
      await scrollThroughPage(tester);
      expect(find.textContaining('النعيري'), findsNothing);
      expect(find.textContaining('برمجة و تطوير'), findsNothing);
    });
  });

  group('English interface', () {
    homeTest('shows English labels, the English notice and Arabic source names', (tester) async {
      await openHome(tester, preferences: {'settings.language': 'en'});
      expect(find.text('Archaeology Educational Museum'), findsWidgets);
      expect(find.text('Explore the collection'), findsWidgets);
      expect(find.text('Search the artifacts'), findsOneWidget);
      expect(Directionality.of(tester.element(find.byType(HomeScreen))), TextDirection.ltr);

      await scrollTo(tester, find.byKey(const ValueKey('home-stat-categories')));
      expect(textIn(tester, const ValueKey('home-stat-artifacts'), 1), 'artifacts');
      expect(textIn(tester, const ValueKey('home-stat-categories'), 1), 'proposed categories');

      await scrollTo(tester, find.byType(EnglishNotice));
      expect(find.text('Selected from the collection'), findsOneWidget);
      expect(find.text('English translation not yet available'), findsOneWidget);
      // Artifact names stay in the original Arabic (no machine translation).
      await scrollTo(tester, find.byKey(const ValueKey('artifact-card-ART-0001')));
      expect(find.text(collection.artifactById('ART-0001')!.nameAr), findsOneWidget);

      await scrollTo(tester, find.byKey(const ValueKey('home-category-deities')));
      expect(find.text('Deities'), findsOneWidget);
      expect(find.text('Proposed category'), findsWidgets);
      await scrollTo(tester, find.byKey(const ValueKey('home-intro-placeholder')));
      expect(find.text('Placeholder'), findsOneWidget);
      expect(find.text("The museum's own introduction will appear here once supplied by the faculty."), findsOneWidget);
    });
  });

  group('responsive layouts render without exceptions', () {
    for (final (String name, Size size) in [
      ('small phone', smallPhone),
      ('phone', phone),
      ('tablet', tablet),
      ('laptop', laptop),
      ('desktop', desktop),
    ]) {
      homeTest('$name in Arabic', (tester) async {
        await openHome(tester, size: size);
        await scrollThroughPage(tester);
      });
    }

    homeTest('phone in English, midnight theme, reduced motion', (tester) async {
      await openHome(
        tester,
        size: phone,
        preferences: {'settings.language': 'en', 'settings.themePreference': 'midnight', 'settings.reduceMotion': true},
      );
      await scrollThroughPage(tester);
    });

    homeTest('small phone with larger text (x1.3)', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      await openHome(tester, size: const Size(360, 640));
      await scrollThroughPage(tester);
    });

    homeTest('desktop in English, dark theme', (tester) async {
      await openHome(tester, preferences: {'settings.language': 'en', 'settings.themePreference': 'dark'});
      await scrollThroughPage(tester);
    });

    homeTest('phone uses a snapping carousel for the featured selection', (tester) async {
      await openHome(tester, size: phone);
      final Finder carousel = find.byKey(const ValueKey('home-featured-carousel'));
      await scrollTo(tester, carousel);
      expect(find.byType(PageView), findsOneWidget);
      expect(find.byKey(const ValueKey('home-featured-view-all')), findsOneWidget);
      // Swipe towards the next card (start-to-end in RTL is a drag to the right).
      await tester.drag(carousel, const Offset(300, 0));
      for (int i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final PageController controller = tester.widget<PageView>(find.byType(PageView)).controller!;
      expect(controller.page, closeTo(1, 0.01));
      expect(find.byKey(const ValueKey('artifact-card-ART-0011')), findsOneWidget);
    });
  });
}
