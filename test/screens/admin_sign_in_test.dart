import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/app/museum_app.dart';
import 'package:kfs_digital_museum/providers/admin_providers.dart';
import 'package:kfs_digital_museum/providers/auth_providers.dart';
import 'package:kfs_digital_museum/providers/core_providers.dart';
import 'package:kfs_digital_museum/routing/app_router.dart';
import 'package:kfs_digital_museum/screens/admin/admin_sign_in_screen.dart';
import 'package:kfs_digital_museum/services/auth_service.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

/// Firebase starts on demand: never for visitors, as soon as the sign-in
/// screen opens for administrators.
void main() {
  late int initCalls;
  late bool failFirstInit;
  late MockFirebaseAuth auth;

  Future<void> openApp(WidgetTester tester, String location) async {
    useLargeViewport(tester);
    useInMemoryPreferences({'settings.language': 'en'});
    final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesServiceProvider.overrideWithValue(preferences),
          initialLocationProvider.overrideWithValue(location),
          firebaseInitProvider.overrideWith((ref) async {
            initCalls++;
            if (failFirstInit && initCalls == 1) throw Exception('could not reach Firebase');
          }),
          authServiceProvider.overrideWithValue(AuthService(auth)),
          // Not an administrator: the guard answers without Firestore.
          isAdminProvider.overrideWith((ref) => Stream<bool>.value(false)),
        ],
        child: const MuseumApp(),
      ),
    );
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  setUp(() {
    initCalls = 0;
    failFirstInit = false;
    auth = MockFirebaseAuth(mockUser: MockUser(uid: 'admin-1', email: 'curator@example.com'));
  });

  testWidgets('a visitor never starts Firebase', (tester) async {
    await openApp(tester, '/');
    expect(initCalls, 0);
  });

  testWidgets('opening the sign-in screen starts Firebase once', (tester) async {
    await openApp(tester, '/admin/sign-in');
    expect(find.byType(AdminSignInScreen), findsOneWidget);
    expect(initCalls, 1);
  });

  testWidgets('a failed start is retried on submit, then signing in works', (tester) async {
    failFirstInit = true;
    await openApp(tester, '/admin/sign-in');
    expect(initCalls, 1);
    expect(auth.currentUser, isNull);

    await tester.enterText(find.byKey(const ValueKey('admin-sign-in-email')), 'curator@example.com');
    await tester.enterText(find.byKey(const ValueKey('admin-sign-in-password')), 'secret-password');
    await tester.tap(find.byKey(const ValueKey('admin-sign-in-submit')));
    // Through the sign-in and the page transition to the dashboard route.
    for (int i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(initCalls, 2, reason: 'the failed start is retried, once');
    expect(auth.currentUser?.uid, 'admin-1');
    // Signed in, then sent to the dashboard route, still behind the guard.
    expect(find.byType(AdminSignInScreen), findsNothing);
    expect(find.byKey(const ValueKey('admin-guard-denied')), findsOneWidget);
  });
}
