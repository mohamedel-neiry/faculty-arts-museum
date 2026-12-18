import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../firebase_options.dart';
import '../services/auth_service.dart';

/// Initializes the default Firebase app exactly once. Started on demand,
/// only when an admin screen first needs it (the sign-in screen, or
/// [AdminGuard] through [authStateProvider]) — never in `main()`, so
/// visitors never wait for or download it; every reader below awaits this
/// SAME provider instance rather than calling [Firebase.initializeApp]
/// itself, so it only ever runs once per attempt. A failed attempt stays
/// failed until something invalidates this provider (see [AdminGuard]'s
/// retry button), which starts a fresh attempt.
final firebaseInitProvider = FutureProvider<void>(
  (ref) async {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  },
  // Riverpod retries a failed provider automatically by default (with
  // backoff) before it ever reports a terminal error — that would leave
  // `authStateProvider`/`AdminGuard` showing "loading" for a long,
  // unpredictable time after a real failure, and race with the explicit
  // retry button below. One attempt, one terminal result; the button is
  // the only retry mechanism.
  retry: (retryCount, error) => null,
);

/// The app's [AuthService], backed by the default Firebase project. Not
/// safe to read before [firebaseInitProvider] resolves (see
/// [authStateProvider], the only reader before that point).
final authServiceProvider = Provider<AuthService>((ref) => AuthService(FirebaseAuth.instance));

/// The signed-in administrator, or null while signed out or before the
/// first auth state event arrives. Stays loading while Firebase itself is
/// still initializing (not only while waiting for the first auth event),
/// and goes to error if initialization failed — so [AdminGuard] shows its
/// existing loading/error states, never `child`, for as long as Firebase
/// isn't ready.
final authStateProvider = StreamProvider<User?>(
  (ref) async* {
    await ref.watch(firebaseInitProvider.future);
    yield* ref.watch(authServiceProvider).authStateChanges;
  },
  // Same reasoning as firebaseInitProvider.retry: without this, a failed
  // firebaseInitProvider.future leaves THIS provider auto-retrying (its
  // own default, separate from firebaseInitProvider's) instead of
  // settling into a terminal AsyncError — AdminGuard would show the
  // loading state indefinitely instead of its error+retry state.
  retry: (retryCount, error) => null,
);
