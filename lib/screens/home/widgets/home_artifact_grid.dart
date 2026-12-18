import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/app_settings.dart';
import '../../../models/artifact.dart';
import '../../../models/museum_collection.dart';
import '../../../theme/experience/experience_profile.dart';
import '../../../widgets/collection/artifact_card.dart';
import '../../collection/widgets/collection_results.dart';

/// The artifacts as a (non-lazy) grid inside a home section, with the same
/// columns, card style and image size as the collection grid of the
/// current experience mode and image presentation ([CollectionGridMetrics]).
class HomeArtifactGrid extends ConsumerWidget {
  const HomeArtifactGrid({super.key, required this.artifacts, required this.collection});

  final List<Artifact> artifacts;
  final MuseumCollection collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ExperienceProfile profile = ref.watch(experienceProfileProvider);
    final ImagePresentation presentation = ref.watch(effectiveImagePresentationProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        final CollectionGridMetrics metrics = CollectionGridMetrics.of(
          context,
          constraints.maxWidth,
          profile: profile,
          presentation: presentation,
        );
        final double width =
            ((constraints.maxWidth - metrics.spacing * (metrics.columns - 1)) / metrics.columns).floorToDouble();
        return Wrap(
          spacing: metrics.spacing,
          runSpacing: metrics.spacing,
          children: [
            for (final Artifact artifact in artifacts)
              SizedBox(
                width: width,
                child: ArtifactCard(
                  artifact: artifact,
                  collection: collection,
                  style: metrics.style,
                  imageAspectRatio: metrics.imageAspectRatio,
                ),
              ),
          ],
        );
      },
    );
  }
}
