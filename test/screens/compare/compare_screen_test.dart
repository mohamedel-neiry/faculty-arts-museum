import 'dart:io';

import 'package:flutter/foundation.dart' show FlutterExceptionHandler;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kfs_digital_museum/localization/collection_labels.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/models/artifact.dart';
import 'package:kfs_digital_museum/models/museum_collection.dart';
import 'package:kfs_digital_museum/providers/compare_provider.dart';
import 'package:kfs_digital_museum/repositories/artifact_repository.dart';
import 'package:kfs_digital_museum/routing/app_router.dart';
import 'package:kfs_digital_museum/screens/artifact/artifact_details_screen.dart';
import 'package:kfs_digital_museum/screens/compare/compare_rows.dart';
import 'package:kfs_digital_museum/screens/compare/compare_screen.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

const Size desktop = Size(1440, 2600);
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

Future<ProviderContainer> openAt(
  WidgetTester tester,
  String location, {
  Size size = desktop,
  Map<String, Object> stored = const {},
}) async {
  useLargeViewport(tester, size: size);
  useInMemoryPreferences({'onboarding.completed': true, ...stored});
  final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(buildTestApp(preferences, initialLocation: location));
  await settle(tester);
  return ProviderScope.containerOf(tester.element(find.byType(Navigator).first));
}

String location(ProviderContainer container) =>
    container.read(appRouterProvider).routerDelegate.currentConfiguration.uri.toString();

/// The text inside the cell of [row] for [id].
Finder cell(String row, String id) => find.byKey(ValueKey('compare-cell-$row-$id'));

Finder textIn(Finder parent, String text) => find.descendant(of: parent, matching: find.text(text));

Future<void> tapKey(WidgetTester tester, String key) async {
  final Finder finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(finder);
  await settle(tester);
}

/// A widget test that fails on any layout error.
void pageTest(String description, Future<void> Function(WidgetTester tester) body) {
  testWidgets(description, (tester) async {
    final List<String> errors = [];
    final FlutterExceptionHandler? previous = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      printOnFailure(details.toString());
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
  late MuseumCollection collection;

  setUpAll(() {
    collection = SeedArtifactRepository.parseSeed(File(SeedArtifactRepository.assetPath).readAsStringSync());
  });

  group('rows', () {
    final AppLocalizations ar = lookupAppLocalizations(const Locale('ar'));

    test('one row per catalogue field, in order, plus name and category', () {
      final List<Artifact> two = [collection.artifactById('ART-0001')!, collection.artifactById('ART-0006')!];
      final List<CompareRow> rows = CompareRows.of(two, collection, ar);
      expect(rows.first.id, 'name');
      expect(rows[1].id, 'category');
      expect(
        [for (final CompareRow r in rows.skip(2)) r.field],
        [...ArtifactField.detailFields, ArtifactField.description],
      );
    });

    test('differences: same museum, city and category are not highlighted; different names are', () {
      // ART-0001 and ART-0006: both Egyptian Museum (m01), Cairo, private individuals, Dynasty 5.
      final List<Artifact> two = [collection.artifactById('ART-0001')!, collection.artifactById('ART-0006')!];
      final Map<String, bool> differs = {
        for (final CompareRow r in CompareRows.of(two, collection, ar)) r.id: r.differs,
      };
      expect(differs['name'], isTrue);
      expect(differs['category'], isFalse);
      expect(differs[ArtifactField.museum.key], isFalse);
      expect(differs[ArtifactField.currentCity.key], isFalse);
      expect(differs[ArtifactField.description.key], isTrue);
    });

    test('a missing value differs from a recorded one; a single artifact never differs', () {
      final List<Artifact> two = [collection.artifactById('ART-0001')!, collection.artifactById('ART-0020')!];
      final Map<String, bool> differs = {
        for (final CompareRow r in CompareRows.of(two, collection, ar)) r.id: r.differs,
      };
      expect(differs[ArtifactField.description.key], isTrue);
      expect(differs[ArtifactField.provenance.key], isTrue);
      expect(CompareRows.of([collection.artifactById('ART-0001')!], collection, ar).any((r) => r.differs), isFalse);
    });
  });

  pageTest('deep link: side by side, rows aligned, values verbatim, "غير متوفر" where missing', (tester) async {
    final ProviderContainer container = await openAt(tester, '/compare?ids=ART-0001,ART-0020');
    expect(find.byType(CompareScreen), findsOneWidget);
    await pumpUntilFound(tester, find.byKey(const ValueKey('compare-table')));
    expect(container.read(compareSelectionProvider), ['ART-0001', 'ART-0020']);

    final Artifact a1 = collection.artifactById('ART-0001')!;
    final Artifact a20 = collection.artifactById('ART-0020')!;

    // Side by side: the second column starts after the first ends (RTL: to its left).
    final Rect c1 = tester.getRect(find.byKey(const ValueKey('compare-column-ART-0001')));
    final Rect c20 = tester.getRect(find.byKey(const ValueKey('compare-column-ART-0020')));
    expect(c20.right, lessThanOrEqualTo(c1.left + 0.5));
    expect(c1.top, c20.top);

    // Every row: both cells start on the same line.
    for (final CompareRow row in CompareRows.of([a1, a20], collection, lookupAppLocalizations(const Locale('ar')))) {
      final double top1 = tester.getTopLeft(cell(row.id, 'ART-0001')).dy;
      final double top20 = tester.getTopLeft(cell(row.id, 'ART-0020')).dy;
      expect(top1, top20, reason: 'row ${row.id} is aligned');
    }
    // Rows follow each other: the description row is below the name row.
    expect(
      tester.getTopLeft(cell('description', 'ART-0001')).dy,
      greaterThan(tester.getTopLeft(cell('name', 'ART-0001')).dy),
    );

    // Values verbatim.
    expect(textIn(cell('name', 'ART-0001'), a1.nameAr), findsOneWidget);
    expect(textIn(cell('description', 'ART-0001'), a1.source[ArtifactField.description]!), findsOneWidget);
    expect(
      textIn(cell(ArtifactField.museumNumber.key, 'ART-0001'), a1.source[ArtifactField.museumNumber]!),
      findsOneWidget,
    );
    // ART-0020 has no description and no provenance in the catalogue.
    expect(textIn(cell('description', 'ART-0020'), 'غير متوفر'), findsOneWidget);
    expect(textIn(cell(ArtifactField.provenance.key, 'ART-0020'), 'غير متوفر'), findsOneWidget);
    expect(textIn(cell('description', 'ART-0001'), 'غير متوفر'), findsNothing);

    // Real photographs are bundled for every artifact now.
    expect(
      find.descendant(of: find.byKey(const ValueKey('compare-table')), matching: find.byType(Image)),
      findsWidgets,
    );
  });

  pageTest('English: missing values say "Not provided"; Arabic source values stay verbatim', (tester) async {
    await openAt(tester, '/compare?ids=ART-0020,ART-0003', stored: {'settings.language': 'en'});
    await pumpUntilFound(tester, find.byKey(const ValueKey('compare-table')));
    expect(textIn(cell('description', 'ART-0020'), 'Not provided'), findsOneWidget);
    expect(textIn(cell('name', 'ART-0003'), collection.artifactById('ART-0003')!.nameAr), findsOneWidget);
    expect(find.text('Highlight differences'), findsOneWidget);
  });

  pageTest('highlight differences marks only the rows whose values differ', (tester) async {
    await openAt(tester, '/compare?ids=ART-0001,ART-0006');
    await pumpUntilFound(tester, find.byKey(const ValueKey('compare-table')));
    final AppLocalizations ar = lookupAppLocalizations(const Locale('ar'));
    final List<CompareRow> rows = CompareRows.of(
      [collection.artifactById('ART-0001')!, collection.artifactById('ART-0006')!],
      collection,
      ar,
    );
    final int differing = rows.where((r) => r.differs).length;
    expect(find.text(ar.cmpDifferencesCount(differing)), findsOneWidget);

    String labelOf(String id) => tester.getSemantics(find.byKey(ValueKey('compare-label-$id'))).label;
    // Off: no row announces a difference.
    expect(labelOf('name'), ar.fieldLabel(ArtifactField.name));

    await tapKey(tester, 'compare-highlight');
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    for (final CompareRow row in rows) {
      expect(labelOf(row.id), row.differs ? ar.cmpRowDiffers(row.label) : row.label, reason: row.id);
      final TableRow tableRow = tester
          .widget<Table>(find.byKey(const ValueKey('compare-table')))
          .children
          .firstWhere((r) => r.key == ValueKey('compare-row-${row.id}'));
      expect((tableRow.decoration! as BoxDecoration).color != null, row.differs, reason: row.id);
    }
    expect(labelOf(ArtifactField.museum.key), ar.fieldLabel(ArtifactField.museum));

    await tapKey(tester, 'compare-highlight');
    expect(labelOf('name'), ar.fieldLabel(ArtifactField.name));
  });

  pageTest('remove an artifact: the selection and the address follow', (tester) async {
    final ProviderContainer container = await openAt(tester, '/compare?ids=ART-0001,ART-0003,ART-0005');
    await pumpUntilFound(tester, find.byKey(const ValueKey('compare-column-ART-0003')));
    await tapKey(tester, 'compare-remove-ART-0003');
    expect(container.read(compareSelectionProvider), ['ART-0001', 'ART-0005']);
    expect(find.byKey(const ValueKey('compare-column-ART-0003')), findsNothing);
    expect(Uri.parse(location(container)).queryParameters['ids'], 'ART-0001,ART-0005');
  });

  pageTest('clear empties the comparison and shows the empty state', (tester) async {
    final ProviderContainer container = await openAt(tester, '/compare?ids=ART-0001,ART-0003');
    await pumpUntilFound(tester, find.byKey(const ValueKey('compare-clear')));
    await tapKey(tester, 'compare-clear');
    expect(container.read(compareSelectionProvider), isEmpty);
    expect(find.byKey(const ValueKey('compare-empty')), findsOneWidget);
    expect(Uri.parse(location(container)).path, '/compare');
    expect(Uri.parse(location(container)).queryParameters.containsKey('ids'), isFalse);
  });

  pageTest('add from the collection: the picker adds up to four, then stops', (tester) async {
    final ProviderContainer container = await openAt(tester, '/compare?ids=ART-0001');
    await pumpUntilFound(tester, find.byKey(const ValueKey('compare-add')));
    expect(find.byKey(const ValueKey('compare-hint')), findsOneWidget);
    await tapKey(tester, 'compare-add');
    expect(find.byKey(const ValueKey('compare-add-list')), findsOneWidget);

    // The picker search narrows the list.
    await tester.enterText(
      find.descendant(of: find.byKey(const ValueKey('compare-add-search')), matching: find.byType(TextField)),
      'نفرتيتي',
    );
    await settle(tester);
    expect(find.byKey(const ValueKey('compare-add-ART-0019')), findsOneWidget);
    expect(find.byKey(const ValueKey('compare-add-ART-0003')), findsNothing);
    await tapKey(tester, 'compare-add-ART-0019');
    expect(container.read(compareSelectionProvider), ['ART-0001', 'ART-0019']);

    await tester.enterText(
      find.descendant(of: find.byKey(const ValueKey('compare-add-search')), matching: find.byType(TextField)),
      '',
    );
    await settle(tester);
    await tapKey(tester, 'compare-add-ART-0002');
    await tapKey(tester, 'compare-add-ART-0003');
    expect(container.read(compareSelectionProvider), ['ART-0001', 'ART-0019', 'ART-0002', 'ART-0003']);
    expect(tester.widget<Text>(find.byKey(const ValueKey('compare-add-slots'))).data, 'اكتملت المقارنة');

    // Full: a fifth cannot be added.
    await tapKey(tester, 'compare-add-ART-0004');
    expect(container.read(compareSelectionProvider), hasLength(maxCompareArtifacts));
    expect(container.read(compareSelectionProvider), isNot(contains('ART-0004')));

    // A tap on a selected one removes it again (the list is lazy: back to its top first).
    await tester.drag(find.byKey(const ValueKey('compare-add-list')), const Offset(0, 2000));
    await settle(tester);
    await tapKey(tester, 'compare-add-ART-0002');
    expect(container.read(compareSelectionProvider), ['ART-0001', 'ART-0019', 'ART-0003']);

    // Close the sheet: the table and the address show the new selection.
    await tester.tapAt(const Offset(100, 600));
    await settle(tester);
    expect(find.byKey(const ValueKey('compare-column-ART-0019')), findsOneWidget);
    expect(Uri.parse(location(container)).queryParameters['ids'], 'ART-0001,ART-0019,ART-0003');
  });

  pageTest('a full comparison offers no add slot', (tester) async {
    await openAt(tester, '/compare?ids=ART-0001,ART-0002,ART-0003,ART-0004');
    await pumpUntilFound(tester, find.byKey(const ValueKey('compare-column-ART-0004')));
    expect(find.byKey(const ValueKey('compare-add')), findsNothing);
    expect(find.byKey(const ValueKey('compare-add-slot')), findsNothing);
  });

  pageTest('invalid and unknown IDs are named and dropped, never guessed', (tester) async {
    final ProviderContainer container = await openAt(tester, '/compare?ids=ART-0001,BOGUS,ART-9999');
    await pumpUntilFound(tester, find.byKey(const ValueKey('compare-column-ART-0001')));
    await settle(tester);
    expect(container.read(compareSelectionProvider), ['ART-0001']);
    final Finder notice = find.byKey(const ValueKey('compare-missing'));
    expect(notice, findsOneWidget);
    final String text = tester.widget<Text>(notice).data!;
    expect(text, contains('BOGUS'));
    expect(text, contains('ART-9999'));
    expect(find.byKey(const ValueKey('compare-column-ART-9999')), findsNothing);
    // The address is cleaned.
    expect(Uri.parse(location(container)).queryParameters['ids'], 'ART-0001');
  });

  pageTest('a link with more than four IDs compares the first four and says so', (tester) async {
    final ProviderContainer container = await openAt(
      tester,
      '/compare?ids=ART-0005,ART-0004,ART-0003,ART-0002,ART-0001',
    );
    await pumpUntilFound(tester, find.byKey(const ValueKey('compare-too-many')));
    expect(container.read(compareSelectionProvider), ['ART-0005', 'ART-0004', 'ART-0003', 'ART-0002']);
    expect(find.byKey(const ValueKey('compare-column-ART-0001')), findsNothing);
  });

  pageTest('without ids the saved selection is shown (persisted across reloads)', (tester) async {
    final ProviderContainer container = await openAt(
      tester,
      '/compare',
      stored: {
        'compare.artifactIds': ['ART-0011', 'ART-0003'],
      },
    );
    await pumpUntilFound(tester, find.byKey(const ValueKey('compare-column-ART-0011')));
    expect(find.byKey(const ValueKey('compare-column-ART-0003')), findsOneWidget);
    expect(container.read(compareSelectionProvider), ['ART-0011', 'ART-0003']);
  });

  pageTest('open an artifact from its column', (tester) async {
    final ProviderContainer container = await openAt(tester, '/compare?ids=ART-0001,ART-0003');
    await pumpUntilFound(tester, find.byKey(const ValueKey('compare-open-ART-0003')));
    await tapKey(tester, 'compare-open-ART-0003');
    expect(find.byWidgetPredicate((w) => w is ArtifactDetailsScreen && w.artifactId == 'ART-0003'), findsOneWidget);
    // A change made on the artifact page (its compare toggle)…
    container.read(compareSelectionProvider.notifier).add('ART-0007');
    await settle(tester);
    expect(find.byWidgetPredicate((w) => w is ArtifactDetailsScreen && w.artifactId == 'ART-0003'), findsOneWidget);
    // …and Back returns to the comparison, whose address catches up.
    container.read(appRouterProvider).pop();
    await settle(tester);
    expect(find.byType(ArtifactDetailsScreen), findsNothing);
    expect(find.byKey(const ValueKey('compare-column-ART-0007')), findsOneWidget);
    expect(container.read(compareSelectionProvider), ['ART-0001', 'ART-0003', 'ART-0007']);
    expect(Uri.parse(location(container)).queryParameters['ids'], 'ART-0001,ART-0003,ART-0007');
  });

  for (final String language in ['ar', 'en']) {
    pageTest('mobile ($language): labels above values and the table scrolls sideways', (tester) async {
      await openAt(
        tester,
        '/compare?ids=ART-0001,ART-0003,ART-0020',
        size: mobile,
        stored: {'settings.language': language},
      );
      await pumpUntilFound(tester, find.byKey(const ValueKey('compare-table')));
      expect(find.byKey(const ValueKey('compare-horizontal-scroll')), findsOneWidget);
      expect(find.byKey(const ValueKey('compare-scroll-hint')), findsOneWidget);
      // No label column: the label is repeated inside each value cell.
      expect(find.byKey(const ValueKey('compare-label-name')), findsNothing);
      final AppLocalizations l10n = lookupAppLocalizations(Locale(language));
      expect(textIn(cell('description', 'ART-0001'), l10n.fieldLabel(ArtifactField.description)), findsOneWidget);
      // Remove buttons are real touch targets.
      final Size remove = tester.getSize(find.byKey(const ValueKey('compare-remove-ART-0001')));
      expect(remove.width, greaterThanOrEqualTo(48));
      expect(remove.height, greaterThanOrEqualTo(48));
    });
  }

  pageTest('the empty comparison offers browsing and adding', (tester) async {
    await openAt(tester, '/compare');
    expect(find.byKey(const ValueKey('compare-empty')), findsOneWidget);
    await pumpUntilFound(tester, find.byKey(const ValueKey('compare-empty-add')));
    expect(find.byKey(const ValueKey('compare-browse')), findsOneWidget);
  });

  group('tray', () {
    pageTest('shows the selection on other pages, opens the comparison, hides on it, clears', (tester) async {
      final ProviderContainer container = await openAt(
        tester,
        '/collection',
        stored: {
          'compare.artifactIds': ['ART-0001', 'ART-0003'],
        },
      );
      final Finder tray = find.byKey(const ValueKey('compare-tray'));
      expect(tray, findsOneWidget);
      expect(
        find.descendant(of: tray, matching: find.text(lookupAppLocalizations(const Locale('ar')).compareTrayCount(2))),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const ValueKey('compare-tray-open')));
      await settle(tester);
      expect(find.byType(CompareScreen), findsOneWidget);
      expect(Uri.parse(location(container)).queryParameters['ids'], 'ART-0001,ART-0003');
      expect(find.byKey(const ValueKey('compare-tray')), findsNothing);

      container.read(appRouterProvider).go('/collection');
      await settle(tester);
      expect(find.byKey(const ValueKey('compare-tray')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('compare-tray-clear')));
      await settle(tester);
      expect(container.read(compareSelectionProvider), isEmpty);
      expect(find.byKey(const ValueKey('compare-tray')), findsNothing);
    });
  });

  test('parseIds splits and trims the address value', () {
    expect(CompareScreen.parseIds(null), isNull);
    expect(CompareScreen.parseIds(''), isEmpty);
    expect(CompareScreen.parseIds(' ART-0001 ,,ART-0003'), ['ART-0001', 'ART-0003']);
    expect(GoRouter, isNotNull);
  });
}
