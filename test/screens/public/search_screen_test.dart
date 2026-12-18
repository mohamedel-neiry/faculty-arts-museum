import 'package:flutter/foundation.dart' show FlutterExceptionHandler;
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/screens/artifact/artifact_details_screen.dart';
import 'package:kfs_digital_museum/screens/collection/collection_screen.dart';
import 'package:kfs_digital_museum/screens/public/widgets/public_page.dart';
import 'package:kfs_digital_museum/screens/search/search_screen.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/widgets/collection/collection_view.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

const Size tallDesktop = Size(1440, 3200);
const Size mobile = Size(390, 844);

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
  expect(find.byType(SearchScreen), findsOneWidget);
}

Finder get field => find.descendant(of: find.byKey(const ValueKey('search-field')), matching: find.byType(TextField));

Future<void> type(WidgetTester tester, String text) async {
  await tester.enterText(field, text);
  await tester.pump(const Duration(milliseconds: 350));
  await settle(tester);
}

/// Scrolls [finder] to the middle of the window (clear of the shell bars).
Future<void> centre(WidgetTester tester, Finder finder) async {
  await tester.runAsync(() => Scrollable.ensureVisible(tester.element(finder), alignment: 0.5));
  await tester.pump(const Duration(milliseconds: 100));
}

/// Scrolls down until a widget of [finder] is built, then into view.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  final Finder page = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first;
  for (int i = 0; i < 60 && finder.evaluate().isEmpty; i++) {
    await tester.drag(page, const Offset(0, -300));
    // Real photographs decoding into a newly-built section need a runAsync
    // nudge, or the search-idle suggestions never finish building.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(finder, findsWidgets);
  await centre(tester, finder.first);
}

Future<void> scrollTop(WidgetTester tester) async {
  await tester.drag(
    find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first,
    const Offset(0, 30000),
  );
  await settle(tester);
}

Finder hit(String id) => find.byKey(ValueKey('search-hit-$id'));

List<String> hitIds(WidgetTester tester, String group) => [
  for (final Element e
      in find
          .descendant(
            of: find.byKey(ValueKey('search-group-$group')),
            matching: find.byWidgetPredicate(
              (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('search-hit-'),
            ),
          )
          .evaluate())
    (e.widget.key! as ValueKey<String>).value.substring('search-hit-'.length),
];

String urlText(WidgetTester tester) => tester.widget<SearchScreen>(find.byType(SearchScreen)).initialText;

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
  pageTest('empty query: prompt, searched fields and suggestions from the data', (tester) async {
    await openAt(tester, '/search');

    expect(find.text('ابحث في المجموعة'), findsOneWidget);
    expect(find.byKey(const ValueKey('search-idle')), findsOneWidget);
    expect(find.text('ابدأ الكتابة للبحث في المجموعة، أو اختر أحد الاقتراحات.'), findsOneWidget);
    // Searched fields, with the PDF's field labels.
    expect(find.text('الحقول التي يشملها البحث'), findsOneWidget);
    expect(find.text('الرقم المتحفي للقطعة'), findsOneWidget);
    // The museum holding most artifacts is suggested first, with its count.
    expect(find.byKey(const ValueKey('suggestion-museum-المتحف المصري بالتحرير')), findsOneWidget);
    expect(find.byKey(const ValueKey('suggestion-name-تحتمس الثالث')), findsOneWidget);
    expect(find.byKey(const ValueKey('search-results')), findsNothing);
  });

  pageTest('finds by name; name matches are ranked before other fields', (tester) async {
    await openAt(tester, '/search');
    await type(tester, 'تحتمس');

    expect(find.text('قطعتان'), findsOneWidget);
    expect(hitIds(tester, 'name'), ['ART-0009']);
    // ART-0019 mentions the name in another field, and says which one.
    expect(hitIds(tester, 'other'), ['ART-0019']);
    expect(find.descendant(of: hit('ART-0019'), matching: find.textContaining('وُجد في:')), findsOneWidget);
    // The URL follows the query.
    expect(urlText(tester), 'تحتمس');
  });

  pageTest('ignores diacritics and hamza forms', (tester) async {
    await openAt(tester, '/search');
    await type(tester, 'تُحتَمس');
    expect(hit('ART-0009'), findsOneWidget);

    await type(tester, 'أخناتون');
    expect(hit('ART-0005'), findsOneWidget);
    await type(tester, 'اخناتون');
    expect(hit('ART-0005'), findsOneWidget);
    await type(tester, 'إخناتون');
    expect(hit('ART-0005'), findsOneWidget);
  });

  pageTest('finds Latin museum numbers and names the matched field', (tester) async {
    await openAt(tester, '/search');
    await type(tester, 'JE30346');
    expect(hitIds(tester, 'other'), ['ART-0001']);
    expect(find.text('وُجد في: الرقم المتحفي للقطعة'), findsOneWidget);
    expect(find.text('قطعة واحدة'), findsOneWidget);
  });

  pageTest('no results, then clear', (tester) async {
    await openAt(tester, '/search');
    await type(tester, 'zzzzqq');
    expect(find.byKey(const ValueKey('search-no-results')), findsOneWidget);
    expect(find.text('لا توجد نتائج لهذا البحث'), findsOneWidget);

    await centre(tester, find.byKey(const ValueKey('search-clear')));
    await tester.tap(find.byKey(const ValueKey('search-clear')));
    await settle(tester);
    expect(find.byKey(const ValueKey('search-idle')), findsOneWidget);
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);
    expect(urlText(tester), isEmpty);
  });

  pageTest('opening a result before the URL catches up keeps the artifact open', (tester) async {
    await openAt(tester, '/search');
    await tester.enterText(field, 'سيرابيس');
    // Results show at once; the URL follows after a short pause.
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(hit('ART-0003'));
    await tester.pump(const Duration(milliseconds: 50));
    await settle(tester);
    expect(find.byType(ArtifactDetailsScreen), findsOneWidget);
    expect(tester.widget<ArtifactDetailsScreen>(find.byType(ArtifactDetailsScreen)).artifactId, 'ART-0003');
  });

  pageTest('typing replaces the browser history entry instead of adding one per word', (tester) async {
    final List<Map<Object?, Object?>> updates = [];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.navigation, (call) async {
      if (call.method == 'routeInformationUpdated') updates.add(call.arguments! as Map<Object?, Object?>);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.navigation, null));
    await openAt(tester, '/search');
    updates.clear();
    await type(tester, 'تم');
    await type(tester, 'تمثال');
    final List<Map<Object?, Object?>> typed = updates
        .where((u) => '${u['uri'] ?? u['location']}'.contains('q='))
        .toList();
    expect(typed, hasLength(2));
    expect(typed.every((u) => u['replace'] == true), isTrue, reason: '$typed');
    expect(urlText(tester), 'تمثال');
  });

  pageTest('reads the query from the URL', (tester) async {
    await openAt(tester, '/search?q=سيرابيس');
    expect(tester.widget<TextField>(field).controller!.text, 'سيرابيس');
    expect(hitIds(tester, 'name'), ['ART-0003']);
  });

  pageTest('a suggestion fills the query', (tester) async {
    await openAt(tester, '/search');
    const Key key = ValueKey('suggestion-museum-المتحف المصري بالتحرير');
    await centre(tester, find.byKey(key));
    await tester.tap(find.byKey(key));
    await settle(tester);
    expect(tester.widget<TextField>(field).controller!.text, 'المتحف المصري بالتحرير');
    expect(urlText(tester), 'المتحف المصري بالتحرير');
    expect(find.text('7 قطع'), findsOneWidget);
  });

  pageTest('"Open in the collection" carries the query', (tester) async {
    await openAt(tester, '/search?q=تحتمس');
    await centre(tester, find.byKey(const ValueKey('search-open-collection')));
    await tester.tap(find.byKey(const ValueKey('search-open-collection')));
    await settle(tester);
    expect(find.byType(CollectionScreen), findsOneWidget);
    expect(tester.widget<CollectionScreen>(find.byType(CollectionScreen)).query.text, 'تحتمس');
  });

  pageTest('English interface: English labels, Arabic values and the notice', (tester) async {
    await openAt(tester, '/search?q=JE30346', stored: {'settings.language': 'en'});
    expect(find.text('Search the collection'), findsOneWidget);
    expect(find.text('1 artifact'), findsOneWidget);
    expect(find.byType(EnglishNotice), findsOneWidget);
    expect(find.text('Found in: Museum number'), findsOneWidget);
    expect(find.text('كاعبر (شيخ البلد)'), findsOneWidget);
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
        await openAt(tester, '/search', size: size, stored: {'settings.language': language});
        await scrollTo(tester, find.byKey(const ValueKey('search-idle')));
        await scrollTo(tester, find.byType(MuseumFooter));
        await scrollTop(tester);
        await type(tester, 'المتحف');
        await scrollTo(tester, find.byKey(const ValueKey('search-results')));
        await scrollTo(tester, find.byType(MuseumFooter));
        await scrollTop(tester);
        await type(tester, 'zzzz');
        await scrollTo(tester, find.byKey(const ValueKey('search-no-results')));
      });
    }
  }

  for (final String theme in const ['dark', 'midnight']) {
    pageTest('renders in the $theme theme', (tester) async {
      await openAt(tester, '/search?q=تمثال', stored: {'settings.themePreference': theme});
      expect(find.byKey(const ValueKey('search-results')), findsOneWidget);
    });
  }
}
