import 'dart:io';

import 'package:flutter/foundation.dart' show FlutterExceptionHandler;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/models/artifact.dart';
import 'package:kfs_digital_museum/models/museum_collection.dart';
import 'package:kfs_digital_museum/repositories/artifact_repository.dart';
import 'package:kfs_digital_museum/screens/collection/collection_screen.dart';
import 'package:kfs_digital_museum/screens/collection/widgets/choice_pill.dart';
import 'package:kfs_digital_museum/screens/search/search_screen.dart';
import 'package:kfs_digital_museum/services/collection_search.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/widgets/collection/artifact_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

/// Advanced search on the collection page (spec §8.3): the Explore filter
/// sidebar, the mobile sheet, scope and dynasty filters, removable chips,
/// clear all, helpful empty states, relevance sort and the URL (deep links,
/// back / forward).
const Size tallDesktop = Size(1440, 4200);
const Size mobile = Size(390, 844);
const Map<String, Object> explore = {'experience.mode': 'explore'};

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
}

CollectionQuery routeQuery(WidgetTester tester) => tester.widget<CollectionScreen>(find.byType(CollectionScreen)).query;

List<String> cardIds(WidgetTester tester) => [
  for (final ArtifactCard card in tester.widgetList<ArtifactCard>(find.byType(ArtifactCard))) card.artifact.id,
];

Future<void> tapKey(WidgetTester tester, String key) async {
  final Finder finder = find.byKey(ValueKey(key));
  // To the middle of the window, clear of the shell's floating bars.
  await tester.runAsync(() => Scrollable.ensureVisible(tester.element(finder), alignment: 0.5));
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(finder);
  await settle(tester);
}

bool pillSelected(WidgetTester tester, String key) => tester.widget<ChoicePill>(find.byKey(ValueKey(key))).selected;

/// One `routeInformationUpdated` message the app sent to the browser.
class HistoryUpdate {
  HistoryUpdate(Map<Object?, Object?> arguments)
    : uri = arguments['uri']! as String,
      state = arguments['state'],
      replace = arguments['replace']! as bool;

  final String uri;
  final Object? state;
  final bool replace;
}

List<HistoryUpdate> recordHistory(WidgetTester tester) {
  final List<HistoryUpdate> updates = [];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.navigation, (call) async {
    if (call.method == 'routeInformationUpdated') updates.add(HistoryUpdate(call.arguments as Map<Object?, Object?>));
    return null;
  });
  addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.navigation, null));
  return updates;
}

/// What the browser sends on Back / Forward to [entry].
Future<void> browserTraversesTo(WidgetTester tester, HistoryUpdate entry) async {
  final ByteData message = SystemChannels.navigation.codec.encodeMethodCall(
    MethodCall('pushRouteInformation', {'location': entry.uri, 'state': entry.state}),
  );
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(SystemChannels.navigation.name, message, (_) {});
  await settle(tester);
}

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
  final AppLocalizations ar = lookupAppLocalizations(const Locale('ar'));

  setUpAll(() {
    collection = SeedArtifactRepository.parseSeed(File(SeedArtifactRepository.assetPath).readAsStringSync());
  });

  List<String> expected(CollectionQuery query) => [
    for (final Artifact a in CollectionSearch.apply(collection, query)) a.id,
  ];

  group('responsive filter panel', () {
    pageTest('Explore mode on a wide window: a persistent sidebar replaces the toolbar menus', (tester) async {
      await openAt(tester, '/collection', stored: explore);
      expect(find.byKey(const ValueKey('collection-filter-sidebar')), findsOneWidget);
      expect(find.byKey(const ValueKey('filter-museum')), findsNothing);
      expect(find.byKey(const ValueKey('open-filters')), findsNothing);
      // Only metadata the catalogue holds: every section has real options.
      for (final String section in ['scope', 'category', 'museum', 'city', 'period', 'dynasty', 'sort']) {
        expect(find.byKey(ValueKey('sidebar-section-$section')), findsOneWidget, reason: section);
      }
      // The sidebar sits beside the results, not above them.
      final Rect sidebar = tester.getRect(find.byKey(const ValueKey('collection-filter-sidebar')));
      final Rect firstCard = tester.getRect(find.byType(ArtifactCard).first);
      expect(firstCard.top, lessThan(sidebar.bottom));
      expect(sidebar.overlaps(firstCard), isFalse);
    });

    pageTest('Classic mode on a wide window: filters are toolbar menus (scope and dynasty included)', (tester) async {
      await openAt(tester, '/collection');
      expect(find.byKey(const ValueKey('collection-filter-sidebar')), findsNothing);
      for (final String id in ['scope', 'sort', 'category', 'museum', 'city', 'period', 'dynasty']) {
        expect(find.byKey(ValueKey('filter-$id')), findsOneWidget, reason: id);
      }
    });

    pageTest('Explore mode on a phone: the filters open in a sheet', (tester) async {
      await openAt(tester, '/collection', size: mobile, stored: explore);
      expect(find.byKey(const ValueKey('collection-filter-sidebar')), findsNothing);
      await tapKey(tester, 'open-filters');
      expect(find.byKey(const ValueKey('sheet-section-dynasty')), findsOneWidget);
      await tapKey(tester, 'sheet-dynasty-26');
      await tapKey(tester, 'sheet-apply');
      expect(routeQuery(tester).dynasty, 26);
      // The grid is lazy on a phone: the cards built are the first results, in order.
      final List<String> ids = cardIds(tester);
      expect(ids, isNotEmpty);
      expect(ids, expected(const CollectionQuery(dynasty: 26)).take(ids.length).toList());
      expect(find.byKey(const ValueKey('active-filter-dynasty')), findsOneWidget);
    });
  });

  group('filters, chips and clear all', () {
    pageTest('category and dynasty combine; each chip removes only its filter; clear all removes the rest', (
      tester,
    ) async {
      await openAt(tester, '/collection', stored: explore);
      await tapKey(tester, 'sidebar-category-deities');
      await tapKey(tester, 'sidebar-dynasty-18');
      expect(routeQuery(tester).categoryKey, 'deities');
      expect(routeQuery(tester).dynasty, 18);
      expect(cardIds(tester), ['ART-0012', 'ART-0015']);
      expect(find.byKey(const ValueKey('active-filter-category')), findsOneWidget);
      expect(find.byKey(const ValueKey('active-filter-dynasty')), findsOneWidget);
      expect(find.text(ar.srchDynastyLabel(18)), findsWidgets);

      // A museum on top: still AND.
      await tapKey(tester, 'sidebar-museum-m04');
      expect(cardIds(tester), ['ART-0012', 'ART-0015']);
      await tapKey(tester, 'remove-filter-museum');
      expect(routeQuery(tester).museumId, isNull);

      await tapKey(tester, 'remove-filter-dynasty');
      expect(routeQuery(tester).dynasty, isNull);
      expect(routeQuery(tester).categoryKey, 'deities');
      expect(find.byKey(const ValueKey('active-filter-dynasty')), findsNothing);
      expect(cardIds(tester), expected(const CollectionQuery(categoryKey: 'deities')));
      expect(pillSelected(tester, 'sidebar-dynasty-all'), isTrue);

      await tapKey(tester, 'sidebar-period-late_period');
      expect(find.byKey(const ValueKey('active-filter-period')), findsOneWidget);
      await tapKey(tester, 'sidebar-clear-all');
      expect(routeQuery(tester).hasFilters, isFalse);
      expect(find.byKey(const ValueKey('active-filter-category')), findsNothing);
      expect(cardIds(tester), hasLength(21));
    });

    pageTest('a second tap on the chosen pill removes that filter', (tester) async {
      await openAt(tester, '/collection?city=c01', stored: explore);
      expect(pillSelected(tester, 'sidebar-city-c01'), isTrue);
      await tapKey(tester, 'sidebar-city-c01');
      expect(routeQuery(tester).cityId, isNull);
    });

    pageTest('the scope chip names the field and removing it removes the search', (tester) async {
      await openAt(tester, '/collection?q=حورس&in=description', stored: explore);
      expect(find.text(ar.srchChipInScope('حورس', ar.srchScopeDescription)), findsOneWidget);
      expect(pillSelected(tester, 'sidebar-scope-description'), isTrue);
      expect(cardIds(tester), expected(const CollectionQuery(text: 'حورس', scope: SearchScope.description)));
      await tapKey(tester, 'remove-filter-text');
      expect(routeQuery(tester).hasText, isFalse);
      expect(cardIds(tester), hasLength(21));
    });
  });

  group('sort', () {
    pageTest('relevance puts name matches before description matches', (tester) async {
      await openAt(tester, '/collection?q=حورس&sort=relevance');
      final List<String> ids = cardIds(tester);
      expect(ids, expected(const CollectionQuery(text: 'حورس', sort: CollectionSort.relevance)));
      expect(CollectionSearch.matchTier(collection.artifactById(ids.first)!, 'حورس'), 0);
    });

    pageTest('name sort from the sidebar', (tester) async {
      await openAt(tester, '/collection?category=stelae', stored: explore);
      await tapKey(tester, 'sidebar-sort-name');
      expect(routeQuery(tester).sort, CollectionSort.name);
      expect(cardIds(tester), expected(const CollectionQuery(categoryKey: 'stelae', sort: CollectionSort.name)));
    });
  });

  group('helpful empty states', () {
    pageTest('a narrowed scope offers searching every field', (tester) async {
      // "تمساحان" is only in a description.
      await openAt(tester, '/collection?q=تمساحان&in=name');
      expect(find.byKey(const ValueKey('collection-empty')), findsOneWidget);
      await tapKey(tester, 'empty-search-all-fields');
      expect(routeQuery(tester).scope, SearchScope.all);
      expect(routeQuery(tester).text, 'تمساحان');
      expect(cardIds(tester), ['ART-0018']);
    });

    pageTest('text plus filters: explains it and offers keeping only the search', (tester) async {
      await openAt(tester, '/collection?q=نفرتيتي&category=deities');
      expect(find.byKey(const ValueKey('collection-empty')), findsOneWidget);
      expect(find.text(ar.srchEmptyFilters), findsOneWidget);
      await tapKey(tester, 'empty-keep-text');
      expect(routeQuery(tester).categoryKey, isNull);
      expect(routeQuery(tester).text, 'نفرتيتي');
      expect(cardIds(tester), ['ART-0019']);
    });

    pageTest('an English query that finds nothing says the catalogue texts are Arabic', (tester) async {
      await openAt(tester, '/collection?q=spaceship', stored: {'settings.language': 'en'});
      expect(find.byKey(const ValueKey('collection-empty-arabic-note')), findsOneWidget);
      expect(find.byKey(const ValueKey('empty-keep-text')), findsNothing);
      await tapKey(tester, 'empty-clear-filters');
      expect(cardIds(tester), hasLength(21));
    });

    pageTest('an English category name finds that category (English UI)', (tester) async {
      await openAt(tester, '/collection?q=Deities', stored: {'settings.language': 'en'});
      expect(cardIds(tester), expected(const CollectionQuery(categoryKey: 'deities')));
    });
  });

  group('URL', () {
    pageTest('a deep link restores text, scope, every filter and the sort', (tester) async {
      await openAt(
        tester,
        '/collection?q=تمثال&in=name&category=deities&museum=m01&city=c01&period=late_period&dynasty=26&sort=name',
        stored: explore,
      );
      const CollectionQuery query = CollectionQuery(
        text: 'تمثال',
        scope: SearchScope.name,
        categoryKey: 'deities',
        museumId: 'm01',
        cityId: 'c01',
        periodKey: 'late_period',
        dynasty: 26,
        sort: CollectionSort.name,
      );
      expect(routeQuery(tester), query);
      for (final String key in [
        'sidebar-scope-name',
        'sidebar-category-deities',
        'sidebar-museum-m01',
        'sidebar-city-c01',
        'sidebar-period-late_period',
        'sidebar-dynasty-26',
        'sidebar-sort-name',
      ]) {
        expect(pillSelected(tester, key), isTrue, reason: key);
      }
      for (final String id in ['text', 'category', 'museum', 'city', 'period', 'dynasty']) {
        expect(find.byKey(ValueKey('active-filter-$id')), findsOneWidget, reason: id);
      }
      expect(cardIds(tester), expected(query));
      final TextField field = tester.widget<TextField>(
        find.descendant(of: find.byKey(const ValueKey('collection-search')), matching: find.byType(TextField)),
      );
      expect(field.controller!.text, 'تمثال');
    });

    pageTest('each filter change is a history entry: Back and Forward restore the view', (tester) async {
      final List<HistoryUpdate> history = recordHistory(tester);
      await openAt(tester, '/collection', stored: explore);
      await tapKey(tester, 'sidebar-category-deities');
      await tapKey(tester, 'sidebar-dynasty-26');
      final List<HistoryUpdate> pushes = [
        for (final HistoryUpdate u in history)
          if (!u.replace) u,
      ];
      expect(pushes.length, greaterThanOrEqualTo(2));
      final HistoryUpdate deities = pushes.lastWhere((u) => !u.uri.contains('dynasty'));
      final HistoryUpdate both = pushes.last;
      expect(Uri.parse(both.uri).queryParameters, {'category': 'deities', 'dynasty': '26'});

      await browserTraversesTo(tester, deities);
      expect(routeQuery(tester).categoryKey, 'deities');
      expect(routeQuery(tester).dynasty, isNull);
      expect(find.byKey(const ValueKey('active-filter-dynasty')), findsNothing);
      expect(cardIds(tester), expected(const CollectionQuery(categoryKey: 'deities')));

      await browserTraversesTo(tester, both);
      expect(routeQuery(tester).dynasty, 26);
      expect(find.byKey(const ValueKey('active-filter-dynasty')), findsOneWidget);
      expect(cardIds(tester), expected(const CollectionQuery(categoryKey: 'deities', dynasty: 26)));
    });
  });

  group('search page', () {
    pageTest('the scope is read from and written to the URL; description matches are labelled', (tester) async {
      await openAt(tester, '/search?q=تمساحان&in=description');
      expect(find.byType(SearchScreen), findsOneWidget);
      await pumpUntilFound(tester, find.byKey(const ValueKey('search-hit-ART-0018')));
      expect(
        find.byWidgetPredicate(
          (w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('search-hit-'),
        ),
        findsOneWidget,
      );
      expect(find.text(ar.srchDescriptionMatches), findsOneWidget);
    });

    pageTest('name scope on the search page finds nothing for a description-only word', (tester) async {
      await openAt(tester, '/search?q=تمساحان&in=name');
      expect(find.byType(SearchScreen), findsOneWidget);
      await settle(tester);
      expect(find.byKey(const ValueKey('search-hit-ART-0018')), findsNothing);
    });
  });
}
