import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/app/museum_app.dart';
import 'package:kfs_digital_museum/providers/core_providers.dart';
import 'package:kfs_digital_museum/providers/explore_providers.dart';
import 'package:kfs_digital_museum/routing/app_router.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_met_api.dart';
import '../../helpers/test_app.dart';

/// The Explore pages through the whole app, with a local fake adapter in
/// place of the network (the real API is verified in the browser).
void main() {
  final List<int> thirty = [for (int i = 1; i <= 30; i++) 1000 + i];

  Future<void> openApp(
    WidgetTester tester,
    String location,
    FakeMetAdapter adapter, {
    String language = 'en',
    Size size = const Size(1280, 2600),
  }) async {
    useLargeViewport(tester, size: size);
    useInMemoryPreferences({'settings.language': language, 'onboarding.completed': true});
    final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesServiceProvider.overrideWithValue(preferences),
          initialLocationProvider.overrideWithValue(location),
          metDioProvider.overrideWithValue(fakeMetDio(adapter)),
        ],
        child: const MuseumApp(),
      ),
    );
  }

  FakeMetAdapter serving(List<int> ids) =>
      FakeMetAdapter({'/v1.1/search': searchServing(ids), '/v1/objects/': objectServing});

  testWidgets('shows a loading state, then the first page of Met objects', (tester) async {
    final FakeMetAdapter adapter = serving(thirty);
    await openApp(tester, '/explore', adapter);
    await tester.pump();
    expect(find.byKey(const ValueKey('explore-loading')), findsOneWidget);
    await pumpUntilFound(tester, find.byKey(const ValueKey('met-artwork-1001')));
    expect(find.text('Showing 12 of 30 objects'), findsOneWidget);
    expect(find.byKey(const ValueKey('explore-source-notice')), findsOneWidget);
    expect(adapter.requests.first.queryParameters['departmentId'], 10);
  });

  testWidgets('"Load more" appends the next page; scrolling to the end loads the rest', (tester) async {
    final FakeMetAdapter adapter = serving(thirty);
    await openApp(tester, '/explore', adapter);
    await pumpUntilFound(tester, find.byKey(const ValueKey('explore-load-more')));
    await tester.ensureVisible(find.byKey(const ValueKey('explore-load-more')));
    await tester.tap(find.byKey(const ValueKey('explore-load-more')));
    await pumpUntilFound(tester, find.text('Showing 24 of 30 objects'));

    // Infinite scroll: nearing the end asks for the next page by itself.
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -3000));
    await pumpUntilCondition(tester, () => adapter.countOf('/v1.1/search') == 3, reason: 'third page requested');
    await tester.scrollUntilVisible(find.byKey(const ValueKey('explore-end')), 400, scrollable: _page());
    expect(find.byKey(const ValueKey('met-artwork-1030')), findsOneWidget);
    expect(adapter.countOf('/v1.1/search'), 3, reason: 'three pages, each requested once');
  });

  testWidgets('no matching object shows the empty state', (tester) async {
    await openApp(tester, '/explore', serving(const []));
    await pumpUntilFound(tester, find.byKey(const ValueKey('explore-empty')));
    expect(find.text('No objects found'), findsOneWidget);
  });

  for (final (FakeResponse response, String key, String title) in const [
    (FakeResponse.error(DioExceptionType.connectionError), 'noConnection', 'No internet connection'),
    (FakeResponse.error(DioExceptionType.connectionTimeout), 'connectionTimeout', 'The connection timed out'),
    (FakeResponse.error(DioExceptionType.receiveTimeout), 'receiveTimeout', 'The answer took too long'),
    (FakeResponse({'message': 'unavailable'}, status: 503), 'server', "The Met's server returned an error"),
  ]) {
    testWidgets('a $key failure is explained, and Retry loads the objects', (tester) async {
      bool failing = true;
      final FakeMetAdapter adapter = FakeMetAdapter({
        '/v1.1/search': (request) => failing ? response : searchServing(thirty)(request),
        '/v1/objects/': objectServing,
      });
      await openApp(tester, '/explore', adapter);
      await pumpUntilFound(tester, find.byKey(ValueKey('explore-error-$key')));
      expect(find.text(title), findsOneWidget);

      failing = false;
      await tester.tap(find.text('Try again'));
      await pumpUntilFound(tester, find.byKey(const ValueKey('met-artwork-1001')));
      expect(find.byKey(ValueKey('explore-error-$key')), findsNothing);
    });
  }

  testWidgets('opening an object passes it to its page: no second request', (tester) async {
    final FakeMetAdapter adapter = serving([545821]);
    await openApp(tester, '/explore', adapter);
    await pumpUntilFound(tester, find.byKey(const ValueKey('met-artwork-545821')));
    final int requests = adapter.requests.length;
    await tester.tap(find.byKey(const ValueKey('met-artwork-545821')));
    await pumpUntilFound(tester, find.byKey(const ValueKey('explore-artwork-title')));
    expect(find.text('Object 545821'), findsWidgets);
    expect(find.text('Rogers Fund, 1926'), findsOneWidget);
    expect(adapter.requests.length, requests);
  });

  testWidgets('an object address opens directly and fetches that object', (tester) async {
    final FakeMetAdapter adapter = serving(const []);
    await openApp(tester, '/explore/545821', adapter);
    await pumpUntilFound(tester, find.byKey(const ValueKey('explore-artwork-title')));
    expect(adapter.requests.single.path, '/v1/objects/545821');
  });

  testWidgets('an object the Met does not have says so', (tester) async {
    await openApp(tester, '/explore/999999999', FakeMetAdapter({}));
    await pumpUntilFound(tester, find.text('Object not found'));
  });

  testWidgets('a malformed object address is not found, with no request', (tester) async {
    final FakeMetAdapter adapter = serving(const []);
    await openApp(tester, '/explore/abc', adapter);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('explore-artwork-title')), findsNothing);
    expect(adapter.requests, isEmpty);
  });

  testWidgets('browsing the museum catalogue sends no request to the API', (tester) async {
    final FakeMetAdapter adapter = FakeMetAdapter({
      '/': (request) => const FakeResponse.error(DioExceptionType.connectionError),
    });
    await openApp(tester, '/collection', adapter);
    await pumpUntilFound(tester, find.textContaining('artifacts'));
    expect(adapter.requests, isEmpty);
  });

  for (final (Size size, String language) in const [
    (Size(320, 640), 'ar'),
    (Size(390, 844), 'en'),
    (Size(820, 1180), 'ar'),
    (Size(1440, 900), 'en'),
  ]) {
    testWidgets('list and details lay out without overflow at ${size.width.toInt()} px ($language)', (tester) async {
      await openApp(tester, '/explore', serving(thirty), language: language, size: size);
      await pumpUntilFound(tester, find.byKey(const ValueKey('explore-count')));
      await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -2000));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.scrollUntilVisible(find.byKey(const ValueKey('met-artwork-1001')), -300, scrollable: _page());
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byKey(const ValueKey('met-artwork-1001')));
      await pumpUntilFound(tester, find.byKey(const ValueKey('explore-artwork-title'), skipOffstage: false));
      await tester.drag(find.byType(CustomScrollView).last, const Offset(0, -2000));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
    });
  }
}

/// The vertical scrollable of the page on screen.
Finder _page() => find.descendant(of: find.byType(CustomScrollView).last, matching: find.byType(Scrollable)).first;
