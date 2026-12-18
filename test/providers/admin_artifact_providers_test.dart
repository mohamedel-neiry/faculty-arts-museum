import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/models/admin_artifact.dart';
import 'package:kfs_digital_museum/models/artifact.dart';
import 'package:kfs_digital_museum/providers/admin_artifact_providers.dart';

void main() {
  group('AdminDashboardStats.from', () {
    test('counts total, published, drafts and needs-attention, and caps recently-updated at 5', () {
      final List<AdminArtifact> artifacts = [
        for (int i = 0; i < 7; i++)
          AdminArtifact(
            id: 'a$i',
            published: i.isEven,
            ar: i == 0 ? const ArtifactText({ArtifactField.description: 'وصف'}) : const ArtifactText({}),
            media: i == 0 ? const ArtifactMedia(audioAr: 'ar.mp3') : const ArtifactMedia(),
          ),
      ];

      final AdminDashboardStats stats = AdminDashboardStats.from(artifacts);

      expect(stats.total, 7);
      expect(stats.published, 4); // 0,2,4,6
      expect(stats.drafts, 3); // 1,3,5
      expect(stats.needsAttention, 6); // every artifact except a0
      expect(stats.recentlyUpdated.length, 5);
    });

    test('an empty catalog reports all zeros and no recent items', () {
      final AdminDashboardStats stats = AdminDashboardStats.from(const []);
      expect(stats.total, 0);
      expect(stats.published, 0);
      expect(stats.drafts, 0);
      expect(stats.needsAttention, 0);
      expect(stats.recentlyUpdated, isEmpty);
    });
  });
}
