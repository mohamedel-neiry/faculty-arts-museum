import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kfs_digital_museum/app/museum_app.dart';
import 'package:kfs_digital_museum/core/utils/sign_in_validators.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/providers/admin_providers.dart';
import 'package:kfs_digital_museum/providers/auth_providers.dart';
import 'package:kfs_digital_museum/providers/core_providers.dart';
import 'package:kfs_digital_museum/routing/app_router.dart';
import 'package:kfs_digital_museum/screens/admin/admin_sign_in_screen.dart';
import 'package:kfs_digital_museum/services/auth_service.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

/// The admin route guard (go_router `redirect`) and the sign-in form.
void main() {
  late MockFirebaseAuth auth;
  late int initCalls;

  Future<void> openApp(WidgetTester tester, String location) async {
    useLargeViewport(tester);
    useInMemoryPreferences({'settings.language': 'en'});
    final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesServiceProvider.overrideWithValue(preferences),
          initialLocationProvider.overrideWithValue(location),
          firebaseInitProvider.overrideWith((ref) async => initCalls++),
          authServiceProvider.overrideWithValue(AuthService(auth)),
          // Signed in but not an administrator: the guard answers without Firestore.
          isAdminProvider.overrideWith((ref) => Stream<bool>.value(false)),
        ],
        child: const MuseumApp(),
      ),
    );
  }

  String location(WidgetTester tester) {
    final GoRouter router = ProviderScope.containerOf(tester.element(find.byType(MuseumApp))).read(appRouterProvider);
    return router.routerDelegate.currentConfiguration.uri.toString();
  }

  MockUser curator() => MockUser(uid: 'curator-1', email: 'curator@example.com');

  setUp(() => initCalls = 0);

  group('admin redirect', () {
    for (final String page in ['/admin', '/admin/artifacts', '/admin/artifacts/new', '/admin/artifacts/ART-0001/edit']) {
      testWidgets('a signed-out visitor opening $page is sent to sign in', (tester) async {
        auth = MockFirebaseAuth(mockUser: curator());
        await openApp(tester, page);
        await pumpUntilFound(tester, find.byKey(const ValueKey('admin-sign-in-email')));
        expect(location(tester), '/admin/sign-in?from=${Uri.encodeComponent(page)}');
      });
    }

    testWidgets('a signed-in user stays on the admin page; AdminGuard then checks the role', (tester) async {
      auth = MockFirebaseAuth(signedIn: true, mockUser: curator());
      await openApp(tester, '/admin/artifacts');
      await pumpUntilFound(tester, find.byKey(const ValueKey('admin-guard-denied')));
      expect(location(tester), '/admin/artifacts');
    });

    testWidgets('signing out on an admin page sends the user to sign in', (tester) async {
      auth = MockFirebaseAuth(signedIn: true, mockUser: curator());
      await openApp(tester, '/admin');
      await pumpUntilFound(tester, find.byKey(const ValueKey('admin-guard-denied')));
      await tester.runAsync(auth.signOut);
      await pumpUntilFound(tester, find.byKey(const ValueKey('admin-sign-in-email')));
      expect(location(tester), '/admin/sign-in?from=%2Fadmin');
    });

    testWidgets('signing in returns to the page that was asked for', (tester) async {
      auth = MockFirebaseAuth(mockUser: curator());
      await openApp(tester, '/admin/artifacts');
      await pumpUntilFound(tester, find.byKey(const ValueKey('admin-sign-in-email')));
      await tester.enterText(find.byKey(const ValueKey('admin-sign-in-email')), 'curator@example.com');
      await tester.enterText(find.byKey(const ValueKey('admin-sign-in-password')), 'correct-horse');
      await tester.tap(find.byKey(const ValueKey('admin-sign-in-submit')));
      await pumpUntilCondition(tester, () => location(tester) == '/admin/artifacts', reason: 'back on the artifacts page');
      await pumpUntilFound(tester, find.byKey(const ValueKey('admin-guard-denied')));
    });

    testWidgets('public pages never start Firebase', (tester) async {
      auth = MockFirebaseAuth(mockUser: curator());
      await openApp(tester, '/collection');
      await tester.pump(const Duration(seconds: 1));
      expect(initCalls, 0);
    });

    test('only an admin address of this app is accepted as the return location', () {
      expect(AdminSignInScreen.returnLocation('/admin/artifacts'), '/admin/artifacts');
      expect(AdminSignInScreen.returnLocation('/admin/artifacts/ART-0002/edit'), '/admin/artifacts/ART-0002/edit');
      expect(AdminSignInScreen.returnLocation(null), '/admin');
      expect(AdminSignInScreen.returnLocation('https://evil.example/admin'), '/admin');
      expect(AdminSignInScreen.returnLocation('//evil.example/admin'), '/admin');
      expect(AdminSignInScreen.returnLocation('/collection'), '/admin');
      expect(AdminSignInScreen.returnLocation('/administrator'), '/admin');
      expect(AdminSignInScreen.returnLocation('/admin/sign-in'), '/admin');
    });
  });

  group('sign-in form validation', () {
    final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
    final AppLocalizations ar = lookupAppLocalizations(const Locale('ar'));

    test('email: required, then a valid address', () {
      expect(SignInValidators.email(null, en), 'Enter your email.');
      expect(SignInValidators.email('   ', en), 'Enter your email.');
      expect(SignInValidators.email('curator', en), 'That email address is not valid.');
      expect(SignInValidators.email('curator@museum', en), 'That email address is not valid.');
      expect(SignInValidators.email('a@b@c.eg', en), 'That email address is not valid.');
      expect(SignInValidators.email(' curator@kfs.edu.eg ', en), isNull);
      expect(SignInValidators.email('', ar), 'أدخل بريدك الإلكتروني.');
    });

    test('password: required, then at least six characters', () {
      expect(SignInValidators.password('', en), 'Enter your password.');
      expect(SignInValidators.password('12345', en), 'A password has at least 6 characters.');
      expect(SignInValidators.password('123456', en), isNull);
      expect(SignInValidators.password(null, ar), 'أدخل كلمة المرور.');
    });

    testWidgets('invalid fields show their messages and nothing is sent', (tester) async {
      auth = MockFirebaseAuth(mockUser: curator());
      await openApp(tester, '/admin/sign-in');
      await pumpUntilFound(tester, find.byKey(const ValueKey('admin-sign-in-email')));

      await tester.tap(find.byKey(const ValueKey('admin-sign-in-submit')));
      await tester.pump();
      expect(find.text('Enter your email.'), findsOneWidget);
      expect(find.text('Enter your password.'), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('admin-sign-in-email')), 'not-an-email');
      await tester.enterText(find.byKey(const ValueKey('admin-sign-in-password')), '123');
      await tester.tap(find.byKey(const ValueKey('admin-sign-in-submit')));
      await tester.pump();
      expect(find.text('That email address is not valid.'), findsOneWidget);
      expect(find.text('A password has at least 6 characters.'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 500));
      expect(auth.currentUser, isNull, reason: 'the form was not submitted');
      expect(location(tester), '/admin/sign-in');
    });
  });
}
