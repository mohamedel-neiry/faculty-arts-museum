import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../models/artifact.dart';
import '../../providers/image_resolver_provider.dart';
import '../../theme/app_tokens.dart';
import '../../theme/museum_colors.dart';
import 'artifact_placeholder.dart';

/// A photograph from a URL or a bundled asset (through
/// [artifactImageResolverProvider], so tests can inject in-memory images),
/// with an honest error state.
class ArtifactPhoto extends ConsumerWidget {
  const ArtifactPhoto({super.key, required this.source, required this.fit, this.compact = false, this.semanticLabel});

  final String source;
  final BoxFit fit;
  final bool compact;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Image(
      image: ref.watch(artifactImageResolverProvider).resolve(source),
      fit: fit,
      semanticLabel: semanticLabel,
      gaplessPlayback: true,
      errorBuilder: (context, error, stack) => _PhotoError(compact: compact),
    );
  }
}

class _PhotoError extends StatelessWidget {
  const _PhotoError({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: colors.hairline.withValues(alpha: 0.2),
      child: Center(
        child: compact
            ? Icon(
                Icons.broken_image_outlined,
                size: 20,
                color: colors.mutedText,
                semanticLabel: l10n.artifactPhotoError,
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.broken_image_outlined, size: 32, color: colors.mutedText),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.artifactPhotoError,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.mutedText),
                  ),
                ],
              ),
      ),
    );
  }
}

/// The picture at the top of an artifact card, list row or category
/// sample: the primary photograph when one has been supplied, otherwise
/// the labelled placeholder niche (never a stand-in photograph).
///
/// A photograph is never stretched or cropped: it is fitted inside the
/// frame with its own aspect ratio ([BoxFit.contain]) on a quiet wall tone,
/// so no part of the object is cut off by the frame.
class ArtifactThumbnail extends StatelessWidget {
  const ArtifactThumbnail({
    super.key,
    required this.artifact,
    this.showCaption = true,
    this.compact = true,
    this.captionBottomInset = 0,
  });

  final Artifact artifact;
  final bool showCaption;
  final bool compact;

  /// Extra space below the placeholder's caption (e.g. above a floating glass caption).
  final double captionBottomInset;

  @override
  Widget build(BuildContext context) {
    if (!artifact.media.hasImages) {
      return ArtifactImagePlaceholder(
        objectType: artifact.objectType,
        showCaption: showCaption,
        compact: compact,
        captionBottomInset: captionBottomInset,
      );
    }
    final MuseumColors colors = MuseumColors.of(context);
    return Semantics(
      image: true,
      label: artifact.nameAr,
      child: ColoredBox(
        color: colors.hairline.withValues(alpha: 0.12),
        child: SizedBox.expand(
          child: ArtifactPhoto(source: artifact.media.images.first, fit: BoxFit.contain, compact: true),
        ),
      ),
    );
  }
}
