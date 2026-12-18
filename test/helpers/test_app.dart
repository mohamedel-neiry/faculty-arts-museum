import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/app/museum_app.dart';
import 'package:kfs_digital_museum/providers/core_providers.dart';
import 'package:kfs_digital_museum/routing/app_router.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Replaces browser storage with a fresh in-memory store.
/// Call once per test; later [PreferencesService.create] calls share the store,
/// which simulates reloading the page.
void useInMemoryPreferences([Map<String, Object> initialData = const {}]) {
  SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.withData(
    Map<String, Object>.of(initialData),
  );
}

/// Builds the app. Tests start on the development start page ('/') unless
/// [initialLocation] says otherwise (e.g. '/splash', the real entry point).
Widget buildTestApp(PreferencesService preferences, {String initialLocation = '/'}) {
  return ProviderScope(
    overrides: [
      preferencesServiceProvider.overrideWithValue(preferences),
      initialLocationProvider.overrideWithValue(initialLocation),
    ],
    child: const MuseumApp(),
  );
}

/// Uses a tall desktop-sized viewport so the whole foundation screen is built.
void useLargeViewport(WidgetTester tester, {Size size = const Size(1280, 2600)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Pumps until [condition] holds, letting real asynchronous work (the
/// bundled catalogue is read and hashed off the fake clock) complete between
/// frames. Fails with [reason] if it never does.
Future<void> pumpUntilCondition(
  WidgetTester tester,
  bool Function() condition, {
  String reason = 'condition not met in time',
}) async {
  for (int i = 0; i < 100 && !condition(); i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(condition(), isTrue, reason: reason);
}

/// Pumps until [finder] finds at least one widget (see [pumpUntilCondition]).
Future<void> pumpUntilFound(WidgetTester tester, Finder finder) =>
    pumpUntilCondition(tester, () => finder.evaluate().isNotEmpty, reason: 'not found: $finder');
