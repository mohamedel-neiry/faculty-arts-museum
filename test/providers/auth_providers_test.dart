import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/providers/auth_providers.dart';
import 'package:kfs_digital_museum/services/auth_service.dart';

/// Lets a pending-but-never-resolving provider's `async*` body reach its
/// first `await` (on `firebaseInitProvider.future`) before an assertion.
Future<void> _flush() => Future<void>.delayed(Duration.zero);

/// Waits for [authStateProvider] to leave its loading state (data or
/// error), however many hops that takes. Used instead of
/// `container.read(authStateProvider.future)`: for a `StreamProvider`
/// whose body fails because an `await`ed upstream dependency (here
/// `firebaseInitProvider.future`) rejected, rather than because the
/// returned stream itself emitted an error event, that `.future` getter
/// does not reliably complete in this Riverpod version — watching the
/// provider directly does.
Future<AsyncValue<User?>> _settled(ProviderContainer container) {
  final Completer<AsyncValue<User?>> completer = Completer<AsyncValue<User?>>();
  late final ProviderSubscription<AsyncValue<User?>> sub;
  void check(AsyncValue<User?> value) {
    if (!value.isLoading && !completer.isCompleted) {
      completer.complete(value);
      scheduleMicrotask(sub.close);
    }
  }

  sub = container.listen(authStateProvider, (_, next) => check(next));
  check(container.read(authStateProvider));
  return completer.future;
}

void main() {
  test('while Firebase initialization is pending, authStateProvider stays loading', () async {
    final Completer<void> neverCompletes = Completer<void>();
    final ProviderContainer container = ProviderContainer(
      overrides: [firebaseInitProvider.overrideWith((ref) => neverCompletes.future)],
    );
    addTearDown(container.dispose);
    // addTearDown runs LIFO, so this (registered after container.dispose)
    // completes the future BEFORE the container is disposed — avoiding a
    // spurious "disposed during loading" error for a future this test
    // never intends to resolve on its own.
    addTearDown(() {
      if (!neverCompletes.isCompleted) neverCompletes.complete();
    });

    container.listen(authStateProvider, (_, _) {});
    await _flush();

    expect(container.read(authStateProvider).isLoading, isTrue);
  });

  test('when Firebase initialization fails, authStateProvider surfaces the error, not signed-out', () async {
    final ProviderContainer container = ProviderContainer(
      overrides: [
        firebaseInitProvider.overrideWith((ref) async => throw Exception('could not reach Firebase')),
      ],
    );
    addTearDown(container.dispose);

    final AsyncValue<User?> state = await _settled(container);
    expect(state.hasError, isTrue);
    // Critically, a failed init must never be mistaken for "signed out":
    // AdminGuard treats signed-out (auth.value == null) very differently
    // (an "unauthenticated" message) from an error (an error state with
    // retry) — this failure must take the error path.
    expect(state.hasValue, isFalse);
  });

  test('retrying after a failed initialization starts a fresh attempt and can then succeed', () async {
    int attempts = 0;
    bool shouldSucceed = false;
    final ProviderContainer container = ProviderContainer(
      overrides: [
        firebaseInitProvider.overrideWith((ref) async {
          attempts++;
          if (!shouldSucceed) throw Exception('transient failure');
        }),
        // A real Firebase.initializeApp() is never reached in this test
        // (firebaseInitProvider is overridden above); authServiceProvider
        // only needs to be safe to construct once init "succeeds".
        authServiceProvider.overrideWithValue(
          AuthService(MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'admin-1'))),
        ),
      ],
    );
    addTearDown(container.dispose);

    AsyncValue<User?> state = await _settled(container);
    expect(attempts, 1);
    expect(state.hasError, isTrue);

    // Mirrors AdminGuard's retry handler: invalidating authStateProvider
    // alone would just re-await the same already-failed future and error
    // again instantly, never actually retrying Firebase init.
    shouldSucceed = true;
    container.invalidate(firebaseInitProvider);
    container.invalidate(authStateProvider);
    state = await _settled(container);

    expect(attempts, 2);
    expect(state.hasError, isFalse);
  });

  test('once initialization completes, sign-in state flows through normally', () async {
    final MockFirebaseAuth mockAuth = MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'admin-1'));
    final ProviderContainer container = ProviderContainer(
      overrides: [
        firebaseInitProvider.overrideWith((ref) async {}),
        authServiceProvider.overrideWithValue(AuthService(mockAuth)),
      ],
    );
    addTearDown(container.dispose);

    final AsyncValue<User?> state = await _settled(container);
    expect(state.value?.uid, 'admin-1');
  });

  test('firebaseInitProvider is not re-run just because multiple providers await it', () async {
    int calls = 0;
    final ProviderContainer container = ProviderContainer(
      overrides: [firebaseInitProvider.overrideWith((ref) async => calls++)],
    );
    addTearDown(container.dispose);

    // Two independent readers, neither invalidating the provider.
    await container.read(firebaseInitProvider.future);
    await container.read(firebaseInitProvider.future);
    container.listen(authStateProvider, (_, _) {});
    await _flush();

    expect(calls, 1);
  });
}
