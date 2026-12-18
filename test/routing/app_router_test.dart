import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kfs_digital_museum/providers/collection_providers.dart';
import 'package:kfs_digital_museum/routing/app_router.dart';
import 'package:kfs_digital_museum/routing/app_routes.dart';
import 'package:kfs_digital_museum/screens/artifact/artifact_details_screen.dart';
import 'package:kfs_digital_museum/screens/collection/collection_screen.dart';
import 'package:kfs_digital_museum/screens/design_system/design_system_shell.dart';
import 'package:kfs_digital_museum/screens/home/home_screen.dart';
import 'package:kfs_digital_museum/screens/not_found/not_found_screen.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

void main() {
  late PreferencesService preferences;

  setUp(() async {
    useInMemoryPreferences();
    preferences = await PreferencesService.create();
  });

  Future<GoRouter> pumpApp(WidgetTester tester) async {
    useLargeViewport(tester);
    await tester.pumpWidget(buildTestApp(preferences));
    // The bundled catalogue (and now the real photographs) is read and
    // hashed off the fake clock: pumpAndSettle alone never resolves that
    // real asynchronous work, so the collection is awaited explicitly first.
    final ProviderContainer container = ProviderScope.containerOf(tester.element(find.byType(HomeScreen)));
    await pumpUntilCondition(tester, () => container.read(collectionProvider).isLoading == false);
    await tester.pumpAndSettle();
    return container.read(appRouterProvider);
  }

  testWidgets('opens an artifact by its permanent ID (QR target)', (tester) async {
    final router = await pumpApp(tester);
    router.go('/artifacts/ART-0005');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // The artifact page itself (Phase 3), for exactly that permanent ID,
    // once the verified catalogue has loaded.
    expect(find.byWidgetPredicate((w) => w is ArtifactDetailsScreen && w.artifactId == 'ART-0005'), findsOneWidget);
    await pumpUntilFound(tester, find.byKey(const ValueKey('artifact-name')));
    expect(find.byKey(const ValueKey('artifact-not-found')), findsNothing);
    expect(find.textContaining('ART-0005'), findsWidgets);
  });

  testWidgets('rejects addresses that are not permanent IDs', (tester) async {
    final router = await pumpApp(tester);
    for (final path in ['/artifacts/ART-5', '/artifacts/JE30346', '/does-not-exist']) {
      router.go(path);
      await tester.pumpAndSettle();
      expect(find.byType(NotFoundScreen), findsOneWidget, reason: path);
      expect(find.text('الصفحة غير موجودة'), findsWidgets, reason: path);
    }
  });

  testWidgets('named navigation to the collection and back home', (tester) async {
    final router = await pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('nav-collection')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CollectionScreen), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/collection');
    expect(find.text('المجموعة'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('brand-home')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/');
  });

  testWidgets('artifact entry passes the route parameter', (tester) async {
    final router = await pumpApp(tester);
    final Finder card = find.byKey(const ValueKey('artifact-card-ART-0001'));
    await pumpUntilFound(tester, card);
    await tester.ensureVisible(card);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(card);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byWidgetPredicate((w) => w is ArtifactDetailsScreen && w.artifactId == 'ART-0001'), findsOneWidget);
    expect(router.state.uri.path, '/artifacts/ART-0001');
    expect(find.textContaining('ART-0001'), findsWidgets);
  });

  testWidgets('the design system address opens its first section', (tester) async {
    final router = await pumpApp(tester);
    router.go('/design-system');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(router.routerDelegate.currentConfiguration.uri.path, '/design-system/foundations');
    final shell = tester.widget<DesignSystemShell>(find.byType(DesignSystemShell));
    expect(shell.section, DesignSystemSection.foundations);
  });

  testWidgets('every design system section has its own address', (tester) async {
    final router = await pumpApp(tester);
    for (final section in DesignSystemSection.values) {
      router.go('/design-system/${section.name}');
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.widget<DesignSystemShell>(find.byType(DesignSystemShell)).section, section);
    }
  });

  testWidgets('unknown design system sections are not found', (tester) async {
    final router = await pumpApp(tester);
    router.go('/design-system/colours');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(NotFoundScreen), findsOneWidget);
    expect(find.byType(DesignSystemShell), findsNothing);
  });

  testWidgets('Settings links to the design system (review tools)', (tester) async {
    final router = await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('open-settings')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final Finder link = find.byKey(const ValueKey('open-design-system'));
    await tester.ensureVisible(link);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(link);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(router.routerDelegate.currentConfiguration.uri.path, '/design-system/foundations');
  });

  test('the app opens on the splash screen by default', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(initialLocationProvider), AppRoute.splash.path);
  });
}
