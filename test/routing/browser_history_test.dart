import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kfs_digital_museum/providers/onboarding_provider.dart';
import 'package:kfs_digital_museum/routing/app_router.dart';
import 'package:kfs_digital_museum/routing/app_routes.dart';
import 'package:kfs_digital_museum/screens/artifact/artifact_details_screen.dart';
import 'package:kfs_digital_museum/screens/design_system/design_system_shell.dart';
import 'package:kfs_digital_museum/screens/home/home_screen.dart';
import 'package:kfs_digital_museum/screens/onboarding/onboarding_screen.dart';
import 'package:kfs_digital_museum/screens/splash/splash_screen.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

/// One `routeInformationUpdated` message the app sent to the browser.
class _HistoryUpdate {
  _HistoryUpdate(Map<Object?, Object?> arguments)
    : uri = arguments['uri']! as String,
      state = arguments['state'],
      replace = arguments['replace']! as bool;

  final String uri;
  final Object? state;

  /// True: the current browser-history entry was replaced; false: pushed.
  final bool replace;

  @override
  String toString() => '${replace ? 'replace' : 'push'} $uri';
}

/// Records what the app reports to the browser history (the engine side of
/// SystemChannels.navigation is mocked).
List<_HistoryUpdate> _recordHistory(WidgetTester tester) {
  final List<_HistoryUpdate> updates = [];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.navigation, (call) async {
    if (call.method == 'routeInformationUpdated') {
      updates.add(_HistoryUpdate(call.arguments as Map<Object?, Object?>));
    }
    return null;
  });
  addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.navigation, null));
  return updates;
}

/// What the browser sends when the visitor presses Back (or Forward) to an
/// entry: its address and the state the app stored for it.
Future<void> _browserTraversesTo(WidgetTester tester, _HistoryUpdate entry) async {
  final ByteData message = SystemChannels.navigation.codec.encodeMethodCall(
    MethodCall('pushRouteInformation', {'location': entry.uri, 'state': entry.state}),
  );
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(SystemChannels.navigation.name, message, (_) {});
}

Future<void> _pumpFor(WidgetTester tester, Duration total) async {
  const Duration frame = Duration(milliseconds: 50);
  for (Duration elapsed = Duration.zero; elapsed < total; elapsed += frame) {
    await tester.pump(frame);
  }
}

Future<void> _open(WidgetTester tester, String location, [Map<String, Object> stored = const {}]) async {
  useLargeViewport(tester);
  useInMemoryPreferences(stored);
  final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(buildTestApp(preferences, initialLocation: location));
  await tester.pump();
}

GoRouter _router(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(Navigator).first)).read(appRouterProvider);

String _path(WidgetTester tester) => _router(tester).routerDelegate.currentConfiguration.uri.path;

const Map<String, Object> _onboarded = {'onboarding.completed': true};

const ValueKey<String> _enterKey = ValueKey('splash-enter');

void main() {
  group('splash', () {
    testWidgets('returning visitor: pressing Enter Museum replaces its history entry', (tester) async {
      final List<_HistoryUpdate> history = _recordHistory(tester);
      await _open(tester, '/splash', _onboarded);
      await _pumpFor(tester, const Duration(milliseconds: 300));
      await tester.tap(find.byKey(_enterKey));
      await _pumpFor(tester, const Duration(milliseconds: 800));
      expect(find.byType(HomeScreen), findsOneWidget);

      final List<_HistoryUpdate> home = history.where((update) => update.uri == '/').toList();
      expect(home, isNotEmpty, reason: '$history');
      expect(home.every((update) => update.replace), isTrue, reason: '$history');
      // Nothing was ever pushed: Back cannot return to the splash.
      expect(history.where((update) => !update.replace), isEmpty, reason: '$history');
    });

    testWidgets('first visit: pressing Enter Museum replaces the splash with the introduction', (tester) async {
      final List<_HistoryUpdate> history = _recordHistory(tester);
      await _open(tester, '/splash');
      await _pumpFor(tester, const Duration(milliseconds: 300));
      await tester.tap(find.byKey(_enterKey));
      await _pumpFor(tester, const Duration(milliseconds: 800));
      expect(find.byType(OnboardingScreen), findsOneWidget);

      final List<_HistoryUpdate> welcome = history.where((update) => update.uri == '/welcome').toList();
      expect(welcome, isNotEmpty, reason: '$history');
      expect(welcome.every((update) => update.replace), isTrue, reason: '$history');
    });

    testWidgets('the splash never leaves on its own, with no button press', (tester) async {
      final List<_HistoryUpdate> history = _recordHistory(tester);
      await _open(tester, '/splash', _onboarded);
      await _pumpFor(tester, const Duration(seconds: 6));
      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
      expect(history.where((update) => update.uri != '/splash'), isEmpty, reason: '$history');
    });
  });

  group('finished introduction', () {
    testWidgets('Back to /welcome after finishing it shows the start page instead', (tester) async {
      final List<_HistoryUpdate> history = _recordHistory(tester);
      await _open(tester, '/', _onboarded);
      await _pumpFor(tester, const Duration(seconds: 1));

      // An in-app visit to the introduction (as the replay button does)
      // leaves a /welcome entry in the history.
      _router(tester).goNamed(AppRoute.onboarding.name);
      await _pumpFor(tester, const Duration(seconds: 1));
      expect(find.byType(OnboardingScreen), findsOneWidget);
      final _HistoryUpdate welcomeEntry = history.lastWhere((update) => update.uri == '/welcome');

      _router(tester).go('/');
      await _pumpFor(tester, const Duration(seconds: 1));
      expect(find.byType(HomeScreen), findsOneWidget);

      // The browser goes back to that entry: the app redirects to home.
      final int before = history.length;
      await _browserTraversesTo(tester, welcomeEntry);
      await _pumpFor(tester, const Duration(seconds: 1));
      expect(_path(tester), '/');
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsNothing);

      // The redirect replaces that /welcome entry instead of pushing a new
      // entry on top of it: a push would leave the /welcome entry right
      // behind the start page again, so every Back would land on it and be
      // sent forward (a Back-button trap), and Forward history would be lost.
      final List<_HistoryUpdate> afterBack = history.sublist(before);
      expect(afterBack.map((update) => update.uri), contains('/'), reason: '$afterBack');
      expect(afterBack.every((update) => update.replace), isTrue, reason: '$afterBack');
    });

    testWidgets('a fresh page load at /welcome goes to the start page', (tester) async {
      await _open(tester, '/welcome', _onboarded);
      await _pumpFor(tester, const Duration(seconds: 1));
      expect(_path(tester), '/');
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsNothing);
    });

    testWidgets('a first-time visitor still sees /welcome', (tester) async {
      await _open(tester, '/welcome');
      await _pumpFor(tester, const Duration(seconds: 1));
      expect(_path(tester), '/welcome');
      expect(find.byType(OnboardingScreen), findsOneWidget);
    });

    testWidgets('"Replay the introduction" in Settings still opens it', (tester) async {
      await _open(tester, '/settings', _onboarded);
      await _pumpFor(tester, const Duration(seconds: 1));
      await tester.ensureVisible(find.byKey(const ValueKey('replay-introduction')));
      await tester.tap(find.byKey(const ValueKey('replay-introduction')));
      await _pumpFor(tester, const Duration(seconds: 1));
      expect(_path(tester), '/welcome');
      expect(find.byType(OnboardingScreen), findsOneWidget);
    });

    testWidgets('/welcome?replay=1 opens it explicitly, even on a fresh page load', (tester) async {
      await _open(tester, '/welcome?replay=1', _onboarded);
      await _pumpFor(tester, const Duration(seconds: 1));
      expect(_path(tester), '/welcome');
      expect(find.byType(OnboardingScreen), findsOneWidget);
      final ProviderContainer container = ProviderScope.containerOf(tester.element(find.byType(OnboardingScreen)));
      expect(container.read(onboardingProvider), isTrue);
    });
  });

  group('deep links open directly, without the splash', () {
    testWidgets('an artifact address', (tester) async {
      final List<_HistoryUpdate> history = _recordHistory(tester);
      await _open(tester, '/artifacts/ART-0005');
      await _pumpFor(tester, const Duration(seconds: 1));
      expect(find.byType(SplashScreen), findsNothing);
      expect(find.byWidgetPredicate((w) => w is ArtifactDetailsScreen && w.artifactId == 'ART-0005'), findsOneWidget);
      await pumpUntilFound(tester, find.byKey(const ValueKey('artifact-name')));
      expect(find.textContaining('ART-0005'), findsWidgets);
      expect(history.map((update) => update.uri), isNot(contains('/splash')));
    });

    testWidgets('a design system section', (tester) async {
      await _open(tester, '/design-system/motion');
      await _pumpFor(tester, const Duration(seconds: 1));
      expect(find.byType(SplashScreen), findsNothing);
      expect(tester.widget<DesignSystemShell>(find.byType(DesignSystemShell)).section, DesignSystemSection.motion);
    });
  });

  group('an artifact opened from a list', () {
    testWidgets('puts its own permanent address in the browser, and Back and Forward work', (tester) async {
      final List<_HistoryUpdate> history = _recordHistory(tester);
      await _open(tester, '/collection?q=سيرابيس', {'onboarding.completed': true});
      await pumpUntilFound(tester, find.byKey(const ValueKey('artifact-card-ART-0003')));
      await _pumpFor(tester, const Duration(milliseconds: 600));
      final _HistoryUpdate list = history.last;
      expect(Uri.parse(list.uri).path, '/collection');

      await tester.tap(find.byKey(const ValueKey('artifact-card-ART-0003')));
      await _pumpFor(tester, const Duration(seconds: 1));
      expect(find.byWidgetPredicate((w) => w is ArtifactDetailsScreen && w.artifactId == 'ART-0003'), findsOneWidget);
      // A new entry with the artifact's address: reloading, bookmarking or
      // copying the link opens this artifact, not the list.
      final _HistoryUpdate opened = history.last;
      expect(opened.uri, '/artifacts/ART-0003');
      expect(opened.replace, isFalse);

      // Back: the list, with its search.
      await _browserTraversesTo(tester, list);
      await _pumpFor(tester, const Duration(seconds: 1));
      expect(find.byType(ArtifactDetailsScreen), findsNothing);
      expect(_path(tester), '/collection');
      expect(_router(tester).routerDelegate.currentConfiguration.uri.queryParameters['q'], 'سيرابيس');

      // Forward: the artifact again.
      await _browserTraversesTo(tester, opened);
      await _pumpFor(tester, const Duration(seconds: 1));
      expect(find.byWidgetPredicate((w) => w is ArtifactDetailsScreen && w.artifactId == 'ART-0003'), findsOneWidget);
    });
  });
}
