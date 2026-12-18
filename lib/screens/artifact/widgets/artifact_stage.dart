import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../models/artifact.dart';
import '../../../theme/app_motion.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/glass_theme.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/collection/artifact_photo.dart';
import '../../../widgets/collection/artifact_placeholder.dart';
import '../../../widgets/glass/focus_ring.dart';
import '../../../widgets/glass/glass_container.dart';
import '../../../widgets/glass/glass_icon_button.dart';

/// How the stage is framed.
enum ArtifactStageFrame {
  /// A liquid-glass vitrine (editorial, gallery, explore and 3D layouts).
  glass,

  /// No frame: the stage sits directly on a dark full-bleed band (cinematic).
  bare,
}

/// Width / height of the placeholder niche. The niche keeps this shape at
/// every stage size, so it is never stretched (spec Part 7).
const double kNicheAspectRatio = 4 / 5;

/// The vitrine on the artifact page: the artifact's photographs.
///
/// The artifact's own images (primary first, thumbnails), shown whole
/// ([BoxFit.contain], original aspect ratio), or the labelled empty-niche
/// placeholder when none have been supplied.
///
/// The stage size is set by the layout of the visitor's experience mode and
/// image presentation: the image area is at most [maxHeight], at most
/// [viewportFraction] of the window height and at most [portraitRatio] times
/// its width, and never less than [minHeight].
class ArtifactStage extends StatefulWidget {
  const ArtifactStage({
    super.key,
    required this.artifact,
    this.maxHeight = 760,
    this.minHeight = 320,
    this.viewportFraction = 0.62,
    this.portraitRatio = 1.22,
    this.frame = ArtifactStageFrame.glass,
    this.onOpenGallery,
  });

  final Artifact artifact;
  final double maxHeight;
  final double minHeight;
  final double viewportFraction;
  final double portraitRatio;
  final ArtifactStageFrame frame;

  /// Opens the fullscreen gallery at the given 1-based image. Null hides
  /// the stage's fullscreen button.
  final ValueChanged<int>? onOpenGallery;

  @override
  State<ArtifactStage> createState() => _ArtifactStageState();
}

class _ArtifactStageState extends State<ArtifactStage> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool mobile = WindowClass.of(context).isMobile;
    final double inset = mobile ? AppSpacing.smd : AppSpacing.lg;
    final List<String> images = widget.artifact.media.images;
    final int selected = images.isEmpty ? 0 : _selected.clamp(0, images.length - 1);

    final Widget openButton = GlassIconButton(
      key: const ValueKey('stage-open-gallery'),
      icon: Icons.fullscreen,
      tooltip: images.isEmpty ? l10n.artifactViewFullscreen : l10n.artifactViewPhotoFullscreen('${selected + 1}'),
      onPressed: () => widget.onOpenGallery?.call(selected + 1),
    );

    final Widget content = widget.artifact.media.hasImages
        ? _PhotoGallery(
            key: const ValueKey('stage-photos'),
            artifact: widget.artifact,
            selected: selected,
            onSelect: (index) => setState(() => _selected = index),
            onOpen: widget.onOpenGallery,
          )
        : Center(
            key: const ValueKey('stage-placeholder-frame'),
            child: AspectRatio(
              aspectRatio: kNicheAspectRatio,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      key: const ValueKey('stage-placeholder'),
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      child: ArtifactImagePlaceholder(objectType: widget.artifact.objectType),
                    ),
                  ),
                  // On the niche itself, so it stays with it at every stage width.
                  if (widget.onOpenGallery != null)
                    PositionedDirectional(top: AppSpacing.sm, end: AppSpacing.sm, child: openButton),
                ],
              ),
            ),
          );

    final Widget area = LayoutBuilder(
      builder: (context, constraints) {
        final double viewport = MediaQuery.sizeOf(context).height;
        final double height = math.min(
          constraints.maxWidth * widget.portraitRatio,
          math.min(widget.maxHeight, viewport * widget.viewportFraction),
        );
        return SizedBox(
          key: const ValueKey('artifact-stage-area'),
          height: math.max(height, widget.minHeight),
          child: Stack(
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: AnimatedSwitcher(duration: AppMotion.resolve(context, AppMotion.medium), child: content),
                ),
              ),
              if (widget.onOpenGallery != null && images.isNotEmpty)
                PositionedDirectional(top: AppSpacing.sm, end: AppSpacing.sm, child: openButton),
            ],
          ),
        );
      },
    );

    if (widget.frame == ArtifactStageFrame.bare) return area;
    return GlassContainer(
      material: GlassMaterial.liquid,
      borderRadius: BorderRadius.circular(AppRadii.xl),
      padding: EdgeInsets.all(inset),
      child: area,
    );
  }
}

/// The artifact's photographs: the selected one large (tap opens it
/// fullscreen), thumbnails below.
class _PhotoGallery extends StatelessWidget {
  const _PhotoGallery({
    super.key,
    required this.artifact,
    required this.selected,
    required this.onSelect,
    required this.onOpen,
  });

  final Artifact artifact;
  final int selected;
  final ValueChanged<int> onSelect;
  final ValueChanged<int>? onOpen;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> images = artifact.media.images;
    final int count = images.length;
    Widget photo = Semantics(
      image: true,
      label: l10n.artifactPhotoSemantics('${selected + 1}', '$count', artifact.nameAr),
      excludeSemantics: true,
      child: ArtifactPhoto(key: ValueKey(images[selected]), source: images[selected], fit: BoxFit.contain),
    );
    if (onOpen != null) {
      // Pointer shortcut; keyboard and screen-reader users have the labelled button.
      photo = MouseRegion(
        cursor: SystemMouseCursors.zoomIn,
        child: GestureDetector(onTap: () => onOpen!(selected + 1), child: photo),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ClipRRect(borderRadius: BorderRadius.circular(AppRadii.lg), child: photo),
        ),
        if (count > 1) ...[
          const SizedBox(height: AppSpacing.smd),
          SizedBox(
            height: 64,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: count,
              separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) => StageThumbnail(
                key: ValueKey('stage-thumb-$index'),
                source: images[index],
                selected: index == selected,
                tooltip: l10n.artifactPhotoShow('${index + 1}'),
                onTap: () => onSelect(index),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// A square photograph thumbnail (stage and fullscreen gallery).
class StageThumbnail extends StatefulWidget {
  const StageThumbnail({
    super.key,
    required this.source,
    required this.selected,
    required this.tooltip,
    required this.onTap,
    this.size = 64,
  });

  final String source;
  final bool selected;
  final String tooltip;
  final VoidCallback onTap;
  final double size;

  @override
  State<StageThumbnail> createState() => _StageThumbnailState();
}

class _StageThumbnailState extends State<StageThumbnail> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final MuseumColors colors = MuseumColors.of(context);
    final BorderRadius radius = BorderRadius.circular(AppRadii.smd);
    final double size = math.max(widget.size, AppTargets.minTouch);
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        selected: widget.selected,
        label: widget.tooltip,
        child: FocusRing(
          focused: _focused,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: widget.onTap,
            onFocusChange: (focused) => setState(() => _focused = focused),
            child: AnimatedContainer(
              duration: AppMotion.resolve(context, AppMotion.fast),
              width: size,
              height: size,
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(
                  color: widget.selected ? colors.accentGold : colors.hairline,
                  width: widget.selected ? 2 : 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: radius,
                child: ExcludeSemantics(
                  child: ArtifactPhoto(source: widget.source, fit: BoxFit.cover, compact: true),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
