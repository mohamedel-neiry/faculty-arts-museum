import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/admin_artifact.dart';

/// Source of the admin-managed catalog: Firestore's `artifacts` collection,
/// the same one `firestore.rules` protects (published read for everyone,
/// create/update/delete for administrators only). Independent of the
/// bundled seed the public site reads until Phase 5 unifies them.
abstract interface class AdminArtifactRepository {
  /// Every artifact, most recently updated first. Never filters by
  /// `published`: the dashboard, unlike visitors, manages drafts too.
  Stream<List<AdminArtifact>> watchAll();

  Future<AdminArtifact?> getById(String id);

  /// Creates a new document and returns its id.
  Future<String> create(AdminArtifact draft);

  Future<void> update(String id, AdminArtifact data);

  Future<void> delete(String id);

  Future<void> setPublished(String id, bool published);
}

class FirestoreAdminArtifactRepository implements AdminArtifactRepository {
  FirestoreAdminArtifactRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _artifacts => _firestore.collection('artifacts');

  @override
  Stream<List<AdminArtifact>> watchAll() {
    return _artifacts.orderBy('updated_at', descending: true).snapshots().map(
          (snapshot) => [for (final doc in snapshot.docs) AdminArtifact.fromFirestore(doc)],
        );
  }

  @override
  Future<AdminArtifact?> getById(String id) async {
    final DocumentSnapshot<Map<String, dynamic>> doc = await _artifacts.doc(id).get();
    if (!doc.exists) return null;
    return AdminArtifact.fromFirestore(doc);
  }

  @override
  Future<String> create(AdminArtifact draft) async {
    final DocumentReference<Map<String, dynamic>> ref = _artifacts.doc();
    await ref.set({
      ...draft.copyWith().toFirestoreMap(),
      'id': ref.id,
      'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  @override
  Future<void> update(String id, AdminArtifact data) async {
    await _artifacts.doc(id).update({
      ...data.toFirestoreMap(),
      'updated_at': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> delete(String id) => _artifacts.doc(id).delete();

  @override
  Future<void> setPublished(String id, bool published) async {
    await _artifacts.doc(id).update({
      'published': published,
      'updated_at': FieldValue.serverTimestamp(),
    });
  }
}
