import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/app_settings.dart';
import '../../../models/artifact.dart';
import '../../../models/museum_collection.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/experience/experience_profile.dart';
import '../../../theme/glass_theme.dart';
import '../../../widgets/collection/artifact_card.dart';
import '../../../widgets/glass/glass_container.dart';
import '../../../widgets/glass/glass_skeleton.dart';
import 'artifact_list_row.dart';

/// Columns, gaps, card style and card height of the collection grid for a
/// given width, experience mode ([ExperienceProfile]) and image presentation.
///
/// Columns follow the mode's minimum tile width
/// ([ExperienceProfile.gridMinTileWidth]): Gallery and Cinematic hang a few
/// very large images, Explore a dense informative grid. "Very large /
/// dominant" imagery widens the minimum tile by half again (fewer, larger
/// images); phones use a smaller minimum so the dense modes keep two columns.
///
/// Every card style has a bounded height (see [artifactCardTextBlockHeight]),
/// so the grid can lay out lazily with a fixed extent. The text block is
/// scaled with the visitor's text size so it never overflows.
class CollectionGridMetrics {
  const CollectionGridMetrics._({
    required this.columns,
    required this.spacing,
    required this.extent,
    required this.style,
    required this.imageAspectRatio,
  });

  factory CollectionGridMetrics.of(
    BuildContext context,
    double width, {
    ExperienceProfile profile = ExperienceProfile.classic,
    ImagePresentation presentation = ImagePresentation.editorial,
  }) {
    final WindowClass window = WindowClass.of(context);
    final double spacing = window.isMobile ? AppSpacing.smd : profile.gridSpacing;
    final double minTile = minTileWidth(window, profile, presentation);
    final int columns = math.max(1, math.min(maxColumns, ((width + spacing) / (minTile + spacing)).floor()));
    final double cardWidth = (width - spacing * (columns - 1)) / columns;
    final ArtifactCardStyle style = profile.cardStyle;
    final double aspect = artifactCardImageAspect(style, profile);
    return CollectionGridMetrics._(
      columns: columns,
      spacing: spacing,
      style: style,
      imageAspectRatio: aspect,
      extent: cardWidth / aspect + artifactCardTextBlockHeight(context, style),
    );
  }

  /// The widest grid has this many columns.
  static const int maxColumns = 5;

  /// The smallest tile width before another column is added.
  static double minTileWidth(WindowClass window, ExperienceProfile profile, ImagePresentation presentation) {
    final double base = profile.gridMinTileWidth * (window.isMobile ? 0.62 : 1);
    // Modes that prefer dominant imagery are already tuned for very large tiles.
    final bool enlarge = presentation == ImagePresentation.dominant && !profile.prefersDominantImages;
    return enlarge ? base * 1.5 : base;
  }

  final int columns;
  final double spacing;
  final double extent;
  final ArtifactCardStyle style;

  /// Width / height of each card's image.
  final double imageAspectRatio;

  SliverGridDelegate get delegate => SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: spacing,
        crossAxisSpacing: spacing,
        mainAxisExtent: extent,
      );
}

/// The artifacts as a lazily built grid of [ArtifactCard]s in the
/// experience mode's card style.
class ArtifactGridSliver extends ConsumerWidget {
  const ArtifactGridSliver({super.key, required this.artifacts, required this.collection});

  final List<Artifact> artifacts;
  final MuseumCollection collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ExperienceProfile profile = ref.watch(experienceProfileProvider);
    final ImagePresentation presentation = ref.watch(effectiveImagePresentationProvider);
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final CollectionGridMetrics metrics = CollectionGridMetrics.of(
          context,
          constraints.crossAxisExtent,
          profile: profile,
          presentation: presentation,
        );
        return SliverGrid.builder(
          gridDelegate: metrics.delegate,
          itemCount: artifacts.length,
          itemBuilder: (context, index) => Align(
            alignment: AlignmentDirectional.topStart,
            child: ArtifactCard(
              key: ValueKey('grid-${artifacts[index].id}'),
              artifact: artifacts[index],
              collection: collection,
              style: metrics.style,
              imageAspectRatio: metrics.imageAspectRatio,
            ),
          ),
        );
      },
    );
  }
}

/// The artifacts as a lazily built list of compact rows (larger thumbnails
/// with very large / dominant imagery).
class ArtifactListSliver extends ConsumerWidget {
  const ArtifactListSliver({super.key, required this.artifacts, required this.collection});

  final List<Artifact> artifacts;
  final MuseumCollection collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool dominant = ref.watch(effectiveImagePresentationProvider) == ImagePresentation.dominant;
    return SliverList.separated(
      itemCount: artifacts.length,
      separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.smd),
      itemBuilder: (context, index) => ArtifactListRow(
        key: ValueKey('list-${artifacts[index].id}'),
        artifact: artifacts[index],
        collection: collection,
        large: dominant,
      ),
    );
  }
}

/// Skeleton cards shown while the collection loads.
class ArtifactGridSkeletonSliver extends ConsumerWidget {
  const ArtifactGridSkeletonSliver({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ExperienceProfile profile = ref.watch(experienceProfileProvider);
    final ImagePresentation presentation = ref.watch(effectiveImagePresentationProvider);
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final CollectionGridMetrics metrics = CollectionGridMetrics.of(
          context,
          constraints.crossAxisExtent,
          profile: profile,
          presentation: presentation,
        );
        return SliverToBoxAdapter(
          child: GlassSkeletonGroup(
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              gridDelegate: metrics.delegate,
              itemCount: math.max(metrics.columns * 2, 4),
              itemBuilder: (context, index) => const _SkeletonCard(),
            ),
          ),
        );
      },
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return const GlassContainer(
      level: GlassLevel.regular,
      padding: EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: GlassSkeleton(height: double.infinity, radius: AppRadii.md)),
          SizedBox(height: AppSpacing.md),
          GlassSkeleton(width: 80, height: 10),
          SizedBox(height: AppSpacing.sm),
          GlassSkeleton(height: 16),
          SizedBox(height: AppSpacing.sm),
          GlassSkeleton(width: 120, height: 12),
        ],
      ),
    );
  }
}
