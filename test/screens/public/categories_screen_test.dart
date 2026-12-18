import 'package:flutter/foundation.dart' show FlutterExceptionHandler;
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/screens/categories/categories_screen.dart';
import 'package:kfs_digital_museum/screens/categories/widgets/category_panel.dart';
import 'package:kfs_digital_museum/screens/collection/collection_screen.dart';
import 'package:kfs_digital_museum/screens/public/widgets/public_page.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/widgets/collection/source_text.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

const Size tallDesktop = Size(1440, 3200);
const Size mobile = Size(390, 844);

/// The proposed categories in data order and their expected counts
/// (computed by the page from the seed; asserted here).
const Map<String, String> arabicCounts = {
  'royal_sculpture': '4 قطع',
  'deities': '8 قطع',
  'private_individuals': '5 قطع',
  'funerary': 'قطعتان',
  'stelae': 'قطعتان',
};

Future<void> settle(WidgetTester tester) async {
  for (int round = 0; round < 3; round++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
}

Future<void> openAt(
  WidgetTester tester,
  String location, {
  Size size = tallDesktop,
  Map<String, Object> stored = const {},
}) async {
  useLargeViewport(tester, size: size);
  useInMemoryPreferences({'onboarding.completed': true, ...stored});
  final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(buildTestApp(preferences, initialLocation: location));
  await settle(tester);
  expect(find.byType(CategoriesScreen), findsOneWidget);
}

/// Scrolls [finder] to the middle of the window (clear of the shell bars).
Future<void> centre(WidgetTester tester, Finder finder) async {
  await tester.runAsync(() => Scrollable.ensureVisible(tester.element(finder), alignment: 0.5));
  await tester.pump(const Duration(milliseconds: 100));
}

Finder panel(String key) => find.byKey(ValueKey('category-panel-$key'));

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
  test('Roman numerals', () {
    expect([for (int i = 1; i <= 5; i++) romanNumeral(i)], ['I', 'II', 'III', 'IV', 'V']);
    expect(romanNumeral(9), 'IX');
    expect(romanNumeral(14), 'XIV');
  });

  pageTest('five proposed categories with computed counts 4 / 8 / 5 / 2 / 2', (tester) async {
    await openAt(tester, '/categories');

    expect(find.text('تصفّح حسب التصنيف'), findsOneWidget);
    expect(find.byType(CategoryPanel), findsNWidgets(5));
    for (final MapEntry<String, String> entry in arabicCounts.entries) {
      expect(panel(entry.key), findsOneWidget);
      expect(
        find.descendant(of: find.byKey(ValueKey('category-count-${entry.key}')), matching: find.text(entry.value)),
        findsOneWidget,
        reason: entry.key,
      );
    }
    // Labelled as proposals: one eyebrow per panel and the note in the header.
    expect(find.text('تصنيف مقترح'), findsNWidgets(5));
    expect(find.text('تصنيف أولي مقترح، يخضع لمراجعة المتحف.'), findsOneWidget);
    expect(find.text('5 تصنيفات مقترحة'), findsOneWidget);
    // Roman numerals I–V.
    for (final String numeral in const ['I', 'II', 'III', 'IV', 'V']) {
      expect(find.text(numeral), findsOneWidget);
    }
  });

  pageTest('panels show up to three artifact names as written, with their real photographs', (tester) async {
    await openAt(tester, '/categories');
    // Deities: the first three in catalogue order.
    for (final String name in const ['المعبود سيرابيس', 'تمثال للإله أوزيريس', 'تمثال الإلهة ايزيس']) {
      expect(find.descendant(of: panel('deities'), matching: find.text(name)), findsOneWidget);
    }
    expect(find.descendant(of: panel('deities'), matching: find.text('رأس للمعبودة حتحور')), findsNothing);
    // Real photographs are bundled for all 21 artifacts now, so no panel
    // shows the "no picture yet" niche or the placeholder label.
    expect(find.bySemanticsLabel('لا توجد صورة لهذه القطعة بعد'), findsNothing);
    expect(find.text('صورة القطعة قيد الإعداد'), findsNothing);
    expect(find.byType(RawImage), findsWidgets);
  });

  pageTest('a panel opens the collection filtered by its category', (tester) async {
    await openAt(tester, '/categories');
    await centre(tester, panel('deities'));
    await tester.tap(panel('deities'));
    await settle(tester);

    expect(find.byType(CollectionScreen), findsOneWidget);
    final CollectionScreen screen = tester.widget<CollectionScreen>(find.byType(CollectionScreen));
    expect(screen.query.categoryKey, 'deities');
    expect(
      find.descendant(of: find.byKey(const ValueKey('collection-count')), matching: find.textContaining('8 قطع')),
      findsOneWidget,
    );
  });

  pageTest('English interface: English names with the proposed Arabic name', (tester) async {
    await openAt(tester, '/categories', stored: {'settings.language': 'en'});
    expect(find.text('Browse by category'), findsOneWidget);
    expect(find.text('Deities'), findsOneWidget);
    expect(find.text('Proposed Arabic name'), findsNWidgets(5));
    expect(find.widgetWithText(SourceText, 'المعبودات والآلهة'), findsOneWidget);
    expect(find.text('8 artifacts'), findsOneWidget);
    expect(find.text('2 artifacts'), findsNWidgets(2));
    expect(find.text('Proposed category'), findsNWidgets(5));
  });

  for (final Size size in const [
    Size(360, 740),
    mobile,
    Size(768, 1024),
    Size(1024, 768),
    Size(1280, 800),
    Size(1440, 900),
  ]) {
    for (final String language in const ['ar', 'en']) {
      pageTest('renders without layout errors at ${size.width.toInt()} px ($language)', (tester) async {
        await openAt(tester, '/categories', size: size, stored: {'settings.language': language});
        expect(find.byType(CategoryPanel), findsNWidgets(5));
        await centre(tester, panel('stelae'));
        await tester.pump(const Duration(seconds: 1));
        await centre(tester, find.byType(MuseumFooter));
      });
    }
  }

  pageTest('mobile: a panel lower on the page navigates too', (tester) async {
    await openAt(tester, '/categories', size: mobile);
    await centre(tester, panel('stelae'));
    await tester.tap(panel('stelae'));
    await settle(tester);
    expect(tester.widget<CollectionScreen>(find.byType(CollectionScreen)).query.categoryKey, 'stelae');
  });

  for (final String theme in const ['dark', 'midnight']) {
    pageTest('renders in the $theme theme', (tester) async {
      await openAt(tester, '/categories', stored: {'settings.themePreference': theme});
      expect(find.byType(CategoryPanel), findsNWidgets(5));
    });
  }
}
