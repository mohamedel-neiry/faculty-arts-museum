import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/app_settings.dart';
import '../../models/artifact.dart';
import '../../models/museum_collection.dart';
import '../../providers/collection_providers.dart';
import '../../theme/app_tokens.dart';
import '../../theme/experience/experience_profile.dart';
import '../../widgets/collection/collection_view.dart';
import '../../widgets/motion/reveal_on_scroll.dart';
import '../public/widgets/public_page.dart';
import 'widgets/artifact_audio_guide.dart';
import 'widgets/artifact_description.dart';
import 'widgets/artifact_info.dart';
import 'widgets/artifact_layouts.dart';
import 'widgets/artifact_page_parts.dart';
import 'widgets/artifact_related.dart';

/// The permanent page of one artifact (`/artifacts/ART-NNNN`, the QR code
/// target): the vitrine stage (photographs / 3D), the catalogue text exactly
/// as written, the audio guide, related artifacts and catalogue navigation.
///
/// Shows [initial] at once when the opening page passed it; otherwise a
/// skeleton until the collection is loaded. An unknown ID shows a not-found
/// state; a failed load shows the collection error with retry.
class ArtifactDetailsScreen extends ConsumerWidget {
  const ArtifactDetailsScreen({super.key, required this.artifactId, this.initial});

  /// Permanent ID from the URL (`/artifacts/ART-NNNN`).
  final String artifactId;

  /// The artifact passed by the page that opened this one (go_router `extra`), shown at once.
  final Artifact? initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<MuseumCollection> state = ref.watch(collectionProvider);
    final MuseumCollection? collection = state.value;
    void retry() => ref.invalidate(collectionProvider);

    if (collection != null) {
      final Artifact? artifact = collection.artifactById(artifactId);
      if (artifact == null) {
        return PublicPage(
          sections: [
            const ArtifactBreadcrumb(),
            ArtifactNotFound(artifactId: artifactId),
          ],
        );
      }
      return ArtifactDetailsView(artifact: artifact, collection: collection);
    }
    if (initial != null) {
      return ArtifactDetailsView(artifact: initial!, error: state.error, onRetry: retry);
    }
    if (state.hasError) {
      return PublicPage(
        sections: [
          const ArtifactBreadcrumb(),
          CollectionError(error: state.error!, onRetry: retry),
        ],
      );
    }
    return const PublicPage(sections: [ArtifactBreadcrumb(), ArtifactDetailsSkeleton()]);
  }
}

/// The artifact page's content. [collection] is null while it loads (or
/// after it failed, with [error]); the parts that need it wait for it.
///
/// The top of the page follows the visitor's experience mode
/// ([ExperienceProfile.artifactLayout], see [ArtifactHero]) and image
/// presentation ([effectiveImagePresentationProvider]).
class ArtifactDetailsView extends ConsumerWidget {
  const ArtifactDetailsView({super.key, required this.artifact, this.collection, this.error, this.onRetry});

  final Artifact artifact;
  final MuseumCollection? collection;
  final Object? error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final WindowClass window = WindowClass.of(context);
    final ArtifactLayout layout = ref.watch(experienceProfileProvider.select((p) => p.artifactLayout));
    final ImagePresentation presentation = ref.watch(effectiveImagePresentationProvider);
    final MuseumCollection? loaded = collection;
    final List<Artifact> related = loaded?.relatedTo(artifact) ?? const [];

    final Widget hero = ArtifactHero(
      layout: layout,
      presentation: presentation,
      artifact: artifact,
      collection: loaded,
    );
    final bool catalogueBelow = layout == ArtifactLayout.cinematic || layout == ArtifactLayout.dominantImage;

    return PublicPage(
      spacing: window.isMobile ? AppSpacing.xxl : AppSpacing.xxxl,
      sections: [
        ArtifactBreadcrumb(name: artifact.nameAr),
        if (layout == ArtifactLayout.cinematic) PageSection(fullBleed: true, child: hero) else hero,
        // Explore lists the description in its side panel with every field.
        if (layout != ArtifactLayout.infoRich) RevealOnScroll(child: ArtifactDescription(artifact: artifact)),
        if (catalogueBelow)
          PageSection(
            maxWidth: 960,
            child: RevealOnScroll(child: ArtifactCatalogue(artifact: artifact)),
          ),
        RevealOnScroll(child: ArtifactAudioGuide(artifact: artifact)),
        if (loaded != null && related.isNotEmpty) ArtifactRelated(related: related, collection: loaded),
        if (loaded != null)
          RevealOnScroll(
            child: ArtifactSiblings(artifact: artifact, collection: loaded),
          ),
        if (loaded == null && error != null) CollectionError(error: error!, onRetry: onRetry),
      ],
    );
  }
}
