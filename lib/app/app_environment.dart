import 'package:flutter/foundation.dart' show immutable;

/// Where content and accounts come from.
enum BackendMode {
  /// No Firebase configuration: content comes from the bundled seed (Phase 3),
  /// sign-in and the dashboard are unavailable.
  localPreview,

  /// Firebase configured with the owner's project (from Phase 4).
  firebase,
}

/// Runtime environment of the app.
@immutable
class AppEnvironment {
  const AppEnvironment({required this.backendMode});

  /// The owner's Firebase project (`faculty-arts-museum-7dab8`) is configured
  /// (Phase 4): `firebase_options.dart` is generated and `Firebase.initializeApp`
  /// runs in `main()`. The public collection still reads the verified seed
  /// until it is migrated to Firestore.
  static const AppEnvironment current = AppEnvironment(backendMode: BackendMode.firebase);

  final BackendMode backendMode;

  bool get isFirebaseConfigured => backendMode == BackendMode.firebase;
}
