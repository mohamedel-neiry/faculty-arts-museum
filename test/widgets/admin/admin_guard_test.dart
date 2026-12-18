import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/providers/admin_providers.dart';
import 'package:kfs_digital_museum/providers/auth_providers.dart';
import 'package:kfs_digital_museum/theme/app_theme.dart';
import 'package:kfs_digital_museum/widgets/admin/admin_guard.dart';
import 'package:material_ui/material_ui.dart';

const ValueKey<String> contentKey = ValueKey('admin-guard-content');

Future<void> pumpGuard(
  WidgetTester tester, {
  required Stream<User?> auth,
  Stream<bool>? isAdmin,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authStateProvider.overrideWith((ref) => auth),
        if (isAdmin != null) isAdminProvider.overrideWith((ref) => isAdmin),
      ],
      child: MaterialApp(
        theme: AppTheme.build(
          const AppThemeRequest.identity(variant: AppThemeVariant.light, language: AppLanguage.english),
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: AdminGuard(child: SizedBox(key: contentKey))),
      ),
    ),
  );
  // Lets the stream's first event (or error) reach the provider.
  await tester.pump();
}

void main() {
  testWidgets('still resolving sign-in shows the checking state, not the content', (tester) async {
    await pumpGuard(tester, auth: StreamController<User?>().stream);
    await tester.pump();

    expect(find.byKey(const ValueKey('admin-guard-checking')), findsOneWidget);
    expect(find.byKey(contentKey), findsNothing);
  });

  testWidgets('sign-in failure shows the error state, not the content', (tester) async {
    await pumpGuard(tester, auth: Stream<User?>.error(Exception('network down')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('admin-guard-error')), findsOneWidget);
    expect(find.byKey(contentKey), findsNothing);
  });

  testWidgets('signed out shows the unauthenticated state, not the content', (tester) async {
    await pumpGuard(tester, auth: Stream<User?>.value(null));
    await tester.pump();

    expect(find.byKey(const ValueKey('admin-guard-unauthenticated')), findsOneWidget);
    expect(find.byKey(contentKey), findsNothing);
  });

  testWidgets('signed in, still checking admins/{uid}, shows the checking state', (tester) async {
    final MockUser user = MockUser(uid: 'visitor-1');
    await pumpGuard(tester, auth: Stream<User?>.value(user), isAdmin: StreamController<bool>().stream);
    await tester.pump();

    expect(find.byKey(const ValueKey('admin-guard-checking')), findsOneWidget);
    expect(find.byKey(contentKey), findsNothing);
  });

  testWidgets('signed in without an admins/{uid} document shows access denied, not the content', (tester) async {
    final MockUser user = MockUser(uid: 'visitor-1');
    await pumpGuard(tester, auth: Stream<User?>.value(user), isAdmin: Stream<bool>.value(false));
    await tester.pump();

    expect(find.byKey(const ValueKey('admin-guard-denied')), findsOneWidget);
    expect(find.byKey(contentKey), findsNothing);
  });

  testWidgets('the admins/{uid} check failing shows the error state, not the content', (tester) async {
    final MockUser user = MockUser(uid: 'visitor-1');
    await pumpGuard(tester, auth: Stream<User?>.value(user), isAdmin: Stream<bool>.error(Exception('denied')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('admin-guard-error')), findsOneWidget);
    expect(find.byKey(contentKey), findsNothing);
  });

  testWidgets('signed in with an admins/{uid} document shows the dashboard content', (tester) async {
    final MockUser user = MockUser(uid: 'admin-1');
    await pumpGuard(tester, auth: Stream<User?>.value(user), isAdmin: Stream<bool>.value(true));
    await tester.pump();

    expect(find.byKey(contentKey), findsOneWidget);
    expect(find.byKey(const ValueKey('admin-guard-denied')), findsNothing);
  });
}
