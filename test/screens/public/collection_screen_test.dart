import 'package:flutter/foundation.dart' show FlutterExceptionHandler;
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/screens/artifact/artifact_details_screen.dart';
import 'package:kfs_digital_museum/screens/collection/collection_screen.dart';
import 'package:kfs_digital_museum/screens/collection/widgets/artifact_list_row.dart';
import 'package:kfs_digital_museum/screens/public/widgets/public_page.dart';
import 'package:kfs_digital_museum/services/collection_search.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/widgets/collection/artifact_card.dart';
import 'package:kfs_digital_museum/widgets/collection/collection_view.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_button.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

const Size desktop = Size(1440, 900);
const Size tallDesktop = Size(1440, 4200);
const Size mobile = Size(390, 844);

/// Lets the seed asset load (real I/O) and the page settle.
Future<void> settle(WidgetTester tester) async {
  for (int round = 0; round < 3; round++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
}

Future<PreferencesService> openAt(
  WidgetTester tester,
  String location, {
  Size size = desktop,
  Map<String, Object> stored = const {},
  bool freshStore = true,
}) async {
  useLargeViewport(tester, size: size);
  if (freshStore) useInMemoryPreferences({'onboarding.completed': true, ...stored});
  final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(buildTestApp(preferences, initialLocation: location));
  await settle(tester);
  expect(find.byType(CollectionScreen), findsOneWidget);
  return preferences;
}

CollectionQuery routeQuery(WidgetTester tester) => tester.widget<CollectionScreen>(find.byType(CollectionScreen)).query;

Finder headerCount(String text) =>
    find.descendant(of: find.byKey(const ValueKey('collection-count')), matching: find.textContaining(text));

List<String> cardIds(WidgetTester tester) => [
  for (final ArtifactCard card in tester.widgetList<ArtifactCard>(find.byType(ArtifactCard))) card.artifact.id,
];

/// The page's vertical scroll view.
Finder get pageScrollable =>
    find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first;

/// Scrolls down until a widget of [finder] is built, then into view.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  for (int i = 0; i < 60 && finder.evaluate().isEmpty; i++) {
    await tester.drag(pageScrollable, const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(finder, findsWidgets);
  await tester.ensureVisible(finder.first);
  await tester.pump(const Duration(milliseconds: 100));
}

/// Scrolls [finder] to the middle of the window, clear of the shell's
/// floating top and bottom bars.
Future<void> centre(WidgetTester tester, Finder finder) async {
  await tester.runAsync(() => Scrollable.ensureVisible(tester.element(finder), alignment: 0.5));
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> scrollTop(WidgetTester tester) async {
  await tester.drag(pageScrollable, const Offset(0, 30000));
  await settle(tester);
}

/// Brings the widget with [key] into view and taps it.
Future<void> tapKey(WidgetTester tester, String key) async {
  final Finder finder = find.byKey(ValueKey(key));
  await centre(tester, finder);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(finder);
}

Future<void> typeSearch(WidgetTester tester, String text) async {
  await centre(tester, find.byKey(const ValueKey('collection-search')));
  await tester.enterText(
    find.descendant(of: find.byKey(const ValueKey('collection-search')), matching: find.byType(TextField)),
    text,
  );
  await tester.pump(const Duration(milliseconds: 300));
  await settle(tester);
}

/// A widget test that fails on any layout error raised by this page.
/// Every error counts, the shared public shell's included.
void pageTest(String description, Future<void> Function(WidgetTester tester) body) {
  testWidgets(description, (tester) async {
    final List<String> errors = [];
    final FlutterExceptionHandler? previous = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      final String text = details.toString();
      printOnFailure(text);
      errors.add(details.exceptionAsString().split('\n').first);
    };
    try {
      await body(tester);
    } finally {
      FlutterError.onError = previous;
    }
    expect(errors, isEmpty);
  });
}

void main() {
  pageTest('shows the whole collection with real data (Arabic, desktop)', (tester) async {
    await openAt(tester, '/collection', size: tallDesktop);

    expect(find.text('مجموعة القطع الأثرية'), findsOneWidget);
    expect(headerCount('21 قطعة'), findsOneWidget);
    expect(cardIds(tester), hasLength(21));
    expect(cardIds(tester).first, 'ART-0001');
    // Five proposed categories as chips, labelled as a proposal.
    expect(find.byKey(const ValueKey('category-chip-deities')), findsOneWidget);
    expect(find.text('تصفّح حسب التصنيف المقترح'), findsOneWidget);
    // Real photographs now show for every artifact; no English notice in Arabic.
    expect(find.text('صورة القطعة قيد الإعداد'), findsNothing);
    expect(find.byType(RawImage), findsWidgets);
    expect(find.byType(EnglishNotice), findsNothing);
  });

  pageTest('the category in the URL filters the collection (8 deities)', (tester) async {
    await openAt(tester, '/collection?category=deities', size: tallDesktop);

    expect(headerCount('8 قطع'), findsOneWidget);
    expect(headerCount('من أصل 21'), findsOneWidget);
    expect(cardIds(tester), hasLength(8));
    expect(find.byKey(const ValueKey('active-filter-category')), findsOneWidget);

    // Removing the chip clears the filter and updates the URL.
    await tapKey(tester, 'remove-filter-category');
    await settle(tester);
    expect(routeQuery(tester).categoryKey, isNull);
    expect(headerCount('21 قطعة'), findsOneWidget);
  });

  pageTest('category chips filter and write the URL', (tester) async {
    await openAt(tester, '/collection', size: tallDesktop);
    await tapKey(tester, 'category-chip-royal_sculpture');
    await settle(tester);
    expect(routeQuery(tester).categoryKey, 'royal_sculpture');
    expect(cardIds(tester), hasLength(4));
  });

  pageTest('opening a card while the search is still debouncing keeps the artifact open', (tester) async {
    await openAt(tester, '/collection', size: tallDesktop);
    await centre(tester, find.byKey(const ValueKey('collection-search')));
    await tester.enterText(
      find.descendant(of: find.byKey(const ValueKey('collection-search')), matching: find.byType(TextField)),
      'تحتمس',
    );
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.byKey(const ValueKey('artifact-card-ART-0001')));
    await tester.pump(const Duration(milliseconds: 50));
    await settle(tester);
    expect(find.byType(ArtifactDetailsScreen), findsOneWidget);
    expect(tester.widget<ArtifactDetailsScreen>(find.byType(ArtifactDetailsScreen)).artifactId, 'ART-0001');
  });

  pageTest('search text narrows the results (debounced) and is kept in the URL', (tester) async {
    await openAt(tester, '/collection', size: tallDesktop);

    await typeSearch(tester, 'تحتمس');
    expect(routeQuery(tester).text, 'تحتمس');
    // The name of ART-0009, and the place of manufacture of ART-0019.
    expect(headerCount('قطعتان'), findsOneWidget);
    expect(cardIds(tester), ['ART-0009', 'ART-0019']);
    expect(find.byKey(const ValueKey('active-filter-text')), findsOneWidget);

    // Museum numbers in Latin letters are searchable too.
    await typeSearch(tester, 'JE30346');
    expect(cardIds(tester), ['ART-0001']);
  });

  pageTest('a museum filter from the toolbar menu', (tester) async {
    await openAt(tester, '/collection', size: tallDesktop);
    await tapKey(tester, 'filter-museum');
    await tester.pump(const Duration(milliseconds: 300));
    await tapKey(tester, 'filter-option-museum-m01');
    await settle(tester);
    expect(routeQuery(tester).museumId, 'm01');
    expect(headerCount('7 قطع'), findsOneWidget);
  });

  pageTest('sort oldest puts dated artifacts first and undated last, and is remembered', (tester) async {
    final PreferencesService prefs = await openAt(tester, '/collection?sort=oldest', size: tallDesktop);

    final List<String> ids = cardIds(tester);
    expect(ids, hasLength(21));
    expect(ids.first, 'ART-0014'); // 2500 BCE, the earliest stated date.
    // No usable date or era: listed last, in catalogue order.
    expect(ids.sublist(18), ['ART-0002', 'ART-0003', 'ART-0007']);
    expect(find.text('تُدرج في النهاية القطع التي لا يتوفر لها تاريخ يمكن الترتيب به.'), findsOneWidget);
    expect(prefs.getString(PreferenceKeys.collectionSort), 'oldest');
  });

  pageTest('a URL without sort keeps the remembered sort', (tester) async {
    await openAt(tester, '/collection', size: tallDesktop, stored: {PreferenceKeys.collectionSort: 'newest'});
    final List<String> ids = cardIds(tester);
    // Newest stated date first: the Rosetta stone (196 BCE).
    expect(ids.first, 'ART-0011');
    expect(ids.sublist(18), ['ART-0002', 'ART-0003', 'ART-0007']);
  });

  pageTest('grid / list toggle persists across a reload (mobile)', (tester) async {
    final PreferencesService prefs = await openAt(tester, '/collection', size: mobile);
    expect(prefs.getString(PreferenceKeys.collectionLayout), isNull);

    await tapKey(tester, 'layout-list');
    await settle(tester);
    await scrollTo(tester, find.byType(ArtifactListRow));
    expect(find.byType(ArtifactCard), findsNothing);
    expect(prefs.getString(PreferenceKeys.collectionLayout), 'list');

    // Reload: a new app on the same browser storage.
    await tester.pumpWidget(const SizedBox());
    await openAt(tester, '/collection', size: mobile, freshStore: false);
    await scrollTo(tester, find.byType(ArtifactListRow));
  });

  pageTest('no results: empty state and clear filters', (tester) async {
    await openAt(tester, '/collection?q=zzzz&museum=m02');
    expect(find.byKey(const ValueKey('collection-empty')), findsOneWidget);
    expect(find.text('لا توجد قطع تطابق هذا العرض'), findsOneWidget);

    await tapKey(tester, 'empty-clear-filters');
    await settle(tester);
    expect(routeQuery(tester).hasFilters, isFalse);
    expect(find.byKey(const ValueKey('collection-empty')), findsNothing);
    await scrollTop(tester);
    expect(headerCount('21 قطعة'), findsOneWidget);
    final TextField field = tester.widget<TextField>(
      find.descendant(of: find.byKey(const ValueKey('collection-search')), matching: find.byType(TextField)),
    );
    expect(field.controller!.text, isEmpty);
  });

  pageTest('clear all removes every active filter', (tester) async {
    await openAt(tester, '/collection?category=deities&period=new_kingdom');
    expect(find.byKey(const ValueKey('active-filter-period')), findsOneWidget);
    await tapKey(tester, 'clear-all-filters');
    await settle(tester);
    expect(routeQuery(tester).hasFilters, isFalse);
  });

  pageTest('English interface: labels in English, values in Arabic with the notice', (tester) async {
    await openAt(tester, '/collection', size: tallDesktop, stored: {'settings.language': 'en'});
    expect(find.text('Artifacts of the collection'), findsOneWidget);
    expect(headerCount('21 artifacts'), findsOneWidget);
    expect(find.byType(EnglishNotice), findsOneWidget);
    expect(find.text('Deities'), findsWidgets);
    // Artifact names stay in the original Arabic.
    expect(find.text('تحتمس الثالث'), findsOneWidget);
    // Real photographs are bundled for every artifact now.
    expect(find.text('Photograph in preparation'), findsNothing);
    expect(find.byType(RawImage), findsWidgets);
  });

  pageTest('mobile: filters open in a sheet and apply on confirm', (tester) async {
    await openAt(tester, '/collection', size: mobile);
    expect(find.byKey(const ValueKey('filter-museum')), findsNothing);

    await tapKey(tester, 'open-filters');
    await tester.pump(const Duration(milliseconds: 700));
    await tapKey(tester, 'sheet-category-deities');
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('عرض 8 نتائج'), findsOneWidget);

    await tapKey(tester, 'sheet-apply');
    await tester.pump(const Duration(milliseconds: 700));
    await settle(tester);
    expect(routeQuery(tester).categoryKey, 'deities');
    expect(headerCount('8 قطع'), findsOneWidget);
  });

  pageTest('mobile: the sheet reset clears the facets but keeps the search text, so its count is what is shown', (
    tester,
  ) async {
    await openAt(tester, '/collection?q=تمثال', size: mobile);
    String applyLabel() => tester
        .widgetList<Text>(find.descendant(of: find.byKey(const ValueKey('sheet-apply')), matching: find.byType(Text)))
        .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
        .join();
    bool resetEnabled() => tester.widget<GlassButton>(find.byKey(const ValueKey('sheet-reset'))).onPressed != null;

    await tapKey(tester, 'open-filters');
    await tester.pump(const Duration(milliseconds: 700));
    final String textOnly = applyLabel();
    // Only text is set: there is no facet to reset.
    expect(resetEnabled(), isFalse);

    await tapKey(tester, 'sheet-category-deities');
    await tester.pump(const Duration(milliseconds: 200));
    expect(applyLabel(), isNot(textOnly));
    expect(resetEnabled(), isTrue);

    await tapKey(tester, 'sheet-reset');
    await tester.pump(const Duration(milliseconds: 200));
    expect(applyLabel(), textOnly);

    await tapKey(tester, 'sheet-apply');
    await tester.pump(const Duration(milliseconds: 700));
    await settle(tester);
    expect(routeQuery(tester).text, 'تمثال');
    expect(routeQuery(tester).hasFacets, isFalse);
  });

  for (final Size size in const [Size(360, 740), Size(768, 1024), Size(1024, 768), Size(1280, 800), Size(1440, 900)]) {
    for (final String language in const ['ar', 'en']) {
      pageTest('renders without layout errors at ${size.width.toInt()} px ($language)', (tester) async {
        await openAt(tester, '/collection?category=deities', size: size, stored: {'settings.language': language});
        // Grid, down to the footer.
        await scrollTo(tester, find.byType(ArtifactCard));
        await scrollTo(tester, find.byType(MuseumFooter));
        // List, down to the footer.
        await scrollTop(tester);
        await tapKey(tester, 'layout-list');
        await settle(tester);
        await scrollTo(tester, find.byType(ArtifactListRow));
        await scrollTo(tester, find.byType(MuseumFooter));
      });
    }
  }

  for (final String theme in const ['dark', 'midnight']) {
    pageTest('renders in the $theme theme (desktop and mobile)', (tester) async {
      await openAt(tester, '/collection', size: tallDesktop, stored: {'settings.themePreference': theme});
      expect(cardIds(tester), hasLength(21));
      await tapKey(tester, 'filter-category');
      await tester.pump(const Duration(milliseconds: 300));
      await tapKey(tester, 'filter-option-category-stelae');
      await settle(tester);
      expect(cardIds(tester), hasLength(2));
      await tester.pumpWidget(const SizedBox());
      await openAt(tester, '/collection', size: mobile, stored: {'settings.themePreference': theme});
      await scrollTo(tester, find.byType(ArtifactCard));
    });
  }
}
