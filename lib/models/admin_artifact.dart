import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'artifact.dart';

/// One museum object as the admin dashboard manages it (Phase 4): a
/// Firestore document in the `artifacts` collection, independent of the
/// bundled seed the public site still reads ([ArtifactRepository]). Reuses
/// the seed's generic [ArtifactText]/[ArtifactField]/[ArtifactMedia] shapes,
/// which carry no seed-specific coupling.
@immutable
class AdminArtifact {
  const AdminArtifact({
    required this.id,
    this.ar = const ArtifactText({}),
    this.en = const ArtifactText({}),
    this.media = const ArtifactMedia(),
    this.categoryId,
    this.published = false,
    this.createdAt,
    this.updatedAt,
  });

  /// Reads one Firestore document. Tolerates a document with no `createdAt`
  /// or `updatedAt` yet (a write still in flight, or server-timestamp
  /// resolution pending).
  factory AdminArtifact.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final Map<String, dynamic> json = doc.data() ?? const {};
    DateTime? timestamp(String key) => (json[key] as Timestamp?)?.toDate();
    return AdminArtifact(
      id: doc.id,
      ar: ArtifactText.fromJson((json['ar'] as Map?)?.cast<String, dynamic>() ?? const {}),
      en: ArtifactText.fromJson((json['en'] as Map?)?.cast<String, dynamic>() ?? const {}),
      media: ArtifactMedia.fromJson((json['media'] as Map?)?.cast<String, dynamic>()),
      categoryId: json['category_id'] as String?,
      published: json['published'] as bool? ?? false,
      createdAt: timestamp('created_at'),
      updatedAt: timestamp('updated_at'),
    );
  }

  final String id;
  final ArtifactText ar;
  final ArtifactText en;
  final ArtifactMedia media;
  final String? categoryId;
  final bool published;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// The Arabic name, or [id] when none has been entered yet.
  String get nameAr {
    final String? name = ar[ArtifactField.name];
    return name == null || name.trim().isEmpty ? id : name;
  }

  /// Whether this artifact still needs attention before publishing: no
  /// description in either language, or no audio guide in either language.
  bool get needsAttention {
    final bool noDescription = (ar[ArtifactField.description] ?? '').trim().isEmpty &&
        (en[ArtifactField.description] ?? '').trim().isEmpty;
    final bool noAudio = media.audioAr == null && media.audioEn == null;
    return noDescription || noAudio;
  }

  AdminArtifact copyWith({
    ArtifactText? ar,
    ArtifactText? en,
    ArtifactMedia? media,
    String? categoryId,
    bool clearCategory = false,
    bool? published,
  }) {
    return AdminArtifact(
      id: id,
      ar: ar ?? this.ar,
      en: en ?? this.en,
      media: media ?? this.media,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      published: published ?? this.published,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Fields written by create/update. Timestamps are stamped separately by
  /// the repository ([FieldValue.serverTimestamp]), never computed here.
  Map<String, dynamic> toFirestoreMap() => {
        'id': id,
        'ar': ar.toJson(),
        'en': en.toJson(),
        'media': media.toJson(),
        'category_id': categoryId,
        'published': published,
      };

  @override
  bool operator ==(Object other) => other is AdminArtifact && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
