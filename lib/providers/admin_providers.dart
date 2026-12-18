import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_providers.dart';
import 'firestore_providers.dart';

/// Whether the signed-in user is an authorised administrator: the sole
/// source of truth is their own `admins/{uid}` Firestore document, never the
/// fact of being signed in (`firestore.rules` enforces the same split — this
/// provider mirrors it for the UI, it does not replace it).
///
/// Emits `false` at once while signed out; while signed in, follows the
/// document live (a revoked `admins/{uid}` signs the user's access out of
/// the dashboard without a page reload).
///
/// In debug builds only, logs the UID being checked and the result (never
/// the account's email or password) — the usual real-world cause of
/// "signed in but denied" is that no `admins/{uid}` document exists for
/// that exact UID (e.g. it was created under the wrong ID in the Firebase
/// Console), and this UID is what the owner needs to go verify there.
final isAdminProvider = StreamProvider<bool>((ref) {
  final String? uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return Stream<bool>.value(false);
  return ref
      .watch(firestoreProvider)
      .collection('admins')
      .doc(uid)
      .snapshots()
      .map((doc) => doc.exists)
      .handleError((Object error, StackTrace stackTrace) {
        if (kDebugMode) {
          debugPrint('[isAdminProvider] uid=$uid: Firestore read of admins/$uid failed: $error');
        }
        throw error;
      })
      .map((bool exists) {
        if (kDebugMode) {
          debugPrint('[isAdminProvider] uid=$uid: admins/$uid exists=$exists');
        }
        return exists;
      });
});
