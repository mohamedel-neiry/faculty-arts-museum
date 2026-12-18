import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/models/admin_artifact.dart';
import 'package:kfs_digital_museum/models/artifact.dart';

void main() {
  test('toFirestoreMap round-trips the text, media and publish state', () {
    const AdminArtifact artifact = AdminArtifact(
      id: 'abc123',
      ar: ArtifactText({ArtifactField.name: 'تمثال'}),
      en: ArtifactText({ArtifactField.name: 'Statue'}),
      media: ArtifactMedia(images: ['img.jpg'], audioAr: 'ar.mp3'),
      categoryId: 'deities',
      published: true,
    );

    final Map<String, dynamic> map = artifact.toFirestoreMap();

    expect(map['id'], 'abc123');
    expect(map['category_id'], 'deities');
    expect(map['published'], true);
    expect((map['ar'] as Map)[ArtifactField.name.key], 'تمثال');
    expect((map['en'] as Map)[ArtifactField.name.key], 'Statue');
    expect((map['media'] as Map)['audio_ar'], 'ar.mp3');
  });

  test('nameAr falls back to the id when no Arabic name was entered', () {
    const AdminArtifact artifact = AdminArtifact(id: 'xyz');
    expect(artifact.nameAr, 'xyz');
  });

  test('needsAttention is true with no description and no audio', () {
    const AdminArtifact artifact = AdminArtifact(id: 'a1');
    expect(artifact.needsAttention, isTrue);
  });

  test('needsAttention is false once a description and one audio language exist', () {
    const AdminArtifact artifact = AdminArtifact(
      id: 'a1',
      ar: ArtifactText({ArtifactField.description: 'وصف القطعة'}),
      media: ArtifactMedia(audioAr: 'ar.mp3'),
    );
    expect(artifact.needsAttention, isFalse);
  });

  test('copyWith changes only the given fields', () {
    const AdminArtifact artifact = AdminArtifact(id: 'a1', published: false);
    final AdminArtifact published = artifact.copyWith(published: true);
    expect(published.id, 'a1');
    expect(published.published, isTrue);
    expect(artifact.published, isFalse);
  });
}
