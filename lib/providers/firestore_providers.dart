import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The default Firestore database ([Firebase.initializeApp] in `main()`).
/// Repositories (dashboard artifact management, Phase 4) read and write
/// through this instance rather than creating their own.
final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);
