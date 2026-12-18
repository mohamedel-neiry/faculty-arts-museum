import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../models/app_settings.dart';
import '../../../models/artifact.dart';
import '../../../models/museum_collection.dart';
import '../../../routing/app_routes.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/experience/experience_profile.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/collection/artifact_card.dart';
import '../../../widgets/glass/glass_button.dart';
import '../../../widgets/motion/reveal_on_scroll.dart';
import '../../collection/widgets/collection_results.dart';
import '../../public/widgets/public_page.dart';
import 'home_cinematic.dart';

/// Image shapes (width / height) cycled down each column of the wall, so
/// the hang reads as a salon wall rather than a uniform grid.
const List<double> galleryWallAspects = [0.8, 1.0, 0.72, 0.9];

/// Gallery home (Part 6.3): a short heading, then a wall of very large
/// image frames with minimal text (image-only cards with a floating glass
/// caption). Columns follow the mode's very wide minimum tile, so wide
/// windows hang two or three frames per row and phones one.
class HomeGalleryWall extends ConsumerWidget {
  const HomeGalleryWall({super.key, required this.collection});

  final MuseumCollection collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final ExperienceProfile profile = ref.watch(experienceProfileProvider);
    final ImagePresentation presentation = ref.watch(effectiveImagePresentationProvider);
    final WindowClass window = WindowClass.of(context);
    final List<Artifact> artifacts = cinematicStageArtifacts(collection);

    final Widget wall = LayoutBuilder(
      builder: (context, constraints) {
        final double spacing = window.isMobile ? AppSpacing.md : profile.gridSpacing + AppSpacing.sm;
        final double minTile = CollectionGridMetrics.minTileWidth(window, profile, presentation);
        final int columns = ((constraints.maxWidth + spacing) / (minTile + spacing)).floor().clamp(1, 3);
        return Row(
          key: const ValueKey('home-gallery-wall'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int c = 0; c < columns; c++) ...[
              if (c > 0) SizedBox(width: spacing),
              Expanded(
                child: Padding(
                  // Offset the middle column, as on a hung wall.
                  padding: EdgeInsetsDirectional.only(top: columns > 1 && c.isOdd ? AppSpacing.xxxl : 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (int i = c; i < artifacts.length; i += columns) ...[
                        if (i >= columns) SizedBox(height: spacing),
                        RevealOnScroll(
                          index: c,
                          child: ArtifactCard(
                            artifact: artifacts[i],
                            collection: collection,
                            style: ArtifactCardStyle.imageOnly,
                            imageAspectRatio: galleryWallAspects[(i ~/ columns + c) % galleryWallAspects.length],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EditorialHeading(
          eyebrow: l10n.browseWallEyebrow,
          title: l10n.browseWallTitle,
          trailing: GlassButton(
            key: const ValueKey('home-featured-view-all'),
            label: l10n.viewAll,
            trailingIcon: Icons.arrow_forward,
            variant: GlassButtonVariant.secondary,
            onPressed: () => context.goNamed(AppRoute.collection.name),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Icon(Icons.no_photography_outlined, size: 16, color: colors.mutedText),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                l10n.browseWallNote,
                key: const ValueKey('home-gallery-note'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.mutedText),
              ),
            ),
          ],
        ),
        SizedBox(height: window.isMobile ? AppSpacing.lg : AppSpacing.xl),
        wall,
      ],
    );
  }
}
