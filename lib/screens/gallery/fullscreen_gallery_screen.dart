import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../models/artifact.dart';
import '../../models/museum_collection.dart';
import '../../providers/image_resolver_provider.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_tokens.dart';
import '../../theme/appearance/museum_tokens.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import '../../widgets/collection/artifact_placeholder.dart';
import '../../widgets/collection/collection_view.dart';
import '../../widgets/collection/source_text.dart';
import '../../widgets/glass/glass_button.dart';
import '../../widgets/glass/glass_container.dart';
import '../../widgets/glass/glass_icon_button.dart';
import '../../widgets/glass/glass_loading_indicator.dart';
import '../artifact/widgets/artifact_page_parts.dart' show ArtifactNotFound, closeArtifactView;
import '../artifact/widgets/artifact_stage.dart' show StageThumbnail, kNicheAspectRatio;

/// Fullscreen gallery of an artifact's photographs
/// (`/artifacts/ART-0001/gallery?image=2`), outside the public shell.
///
/// * Photographs are shown whole ([BoxFit.contain], never stretched), one at
///   a time, with zoom (pinch, double-tap, mouse wheel, the zoom buttons and
///   the + / − / 0 keys), panning while zoomed, previous / next (buttons,
///   arrow keys following the reading direction, swipe), a counter and a
///   thumbnail strip when there is more than one photograph. Each photograph
///   has a loading state and an error state with retry.
/// * The collection has no photographs yet: then the labelled placeholder
///   niche and an honest "no photographs yet" message are shown, never a
///   stand-in picture.
/// * Escape or the close button returns to the artifact page (focus goes
///   back to the control that opened the gallery).
class FullscreenGalleryScreen extends ConsumerWidget {
  const FullscreenGalleryScreen({super.key, required this.artifactId, this.initialImage = 1});

  /// Permanent ID from the URL.
  final String artifactId;

  /// 1-based image to open first (`?image=N`); out-of-range values are clamped.
  final int initialImage;

  /// Parses the `image` query value; missing or invalid values give 1.
  static int parseImage(String? value) {
    final int? parsed = int.tryParse(value ?? '');
    return parsed == null || parsed < 1 ? 1 : parsed;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MuseumTokens tokens = MuseumTokens.of(context);
    void close() => closeArtifactView(context, artifactId);

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): close},
      child: Focus(
        autofocus: true,
        child: Scaffold(
          key: const ValueKey('fullscreen-gallery'),
          backgroundColor: Color.lerp(tokens.background, Colors.black, 0.2),
          body: Semantics(
            scopesRoute: true,
            explicitChildNodes: true,
            label: l10n.pageGallery,
            child: CollectionView(
              builder: (context, collection) => _GalleryBody(
                artifactId: artifactId,
                collection: collection,
                initialImage: initialImage,
                onClose: close,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GalleryBody extends StatelessWidget {
  const _GalleryBody({
    required this.artifactId,
    required this.collection,
    required this.initialImage,
    required this.onClose,
  });

  final String artifactId;
  final MuseumCollection collection;
  final int initialImage;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final Artifact? artifact = collection.artifactById(artifactId);
    if (artifact == null) {
      return _Frame(
        onClose: onClose,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ArtifactNotFound(artifactId: artifactId),
            ),
          ),
        ),
      );
    }
    if (!artifact.media.hasImages) return _EmptyGallery(artifact: artifact, onClose: onClose);
    return _GalleryViewer(artifact: artifact, initialImage: initialImage, onClose: onClose);
  }
}

/// The close button over [child] (and a [title] when given).
class _Frame extends StatelessWidget {
  const _Frame({required this.onClose, required this.child, this.title});

  final VoidCallback onClose;
  final Widget child;
  final Widget? title;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Stack(
        children: [
          Positioned.fill(child: child),
          PositionedDirectional(
            top: AppSpacing.md,
            start: AppSpacing.md,
            end: AppSpacing.md,
            child: Row(
              children: [
                GlassIconButton(
                  key: const ValueKey('gallery-close'),
                  icon: Icons.close,
                  tooltip: l10n.galleryClose,
                  level: GlassLevel.elevated,
                  onPressed: onClose,
                ),
                const SizedBox(width: AppSpacing.md),
                if (title != null) Expanded(child: title!) else const Spacer(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// No photographs yet: the labelled niche and an honest message, no picture.
class _EmptyGallery extends StatelessWidget {
  const _EmptyGallery({required this.artifact, required this.onClose});

  final Artifact artifact;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final bool wide = MediaQuery.sizeOf(context).width >= 900;

    final Widget niche = ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * (wide ? 0.72 : 0.5)),
      child: AspectRatio(
        aspectRatio: kNicheAspectRatio,
        child: ClipRRect(
          key: const ValueKey('gallery-placeholder'),
          borderRadius: BorderRadius.circular(AppRadii.xl),
          child: ArtifactImagePlaceholder(objectType: artifact.objectType),
        ),
      ),
    );
    final Widget message = GlassContainer(
      key: const ValueKey('gallery-empty'),
      material: GlassMaterial.liquid,
      borderRadius: BorderRadius.circular(AppRadii.xl),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.photo_library_outlined, size: 32, color: colors.accentGold),
          const SizedBox(height: AppSpacing.md),
          SourceText(artifact.nameAr, style: theme.textTheme.titleMedium?.copyWith(color: colors.mutedText)),
          const SizedBox(height: AppSpacing.sm),
          Semantics(header: true, child: Text(l10n.galleryNoImagesTitle, style: theme.textTheme.headlineSmall)),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.galleryNoImagesBody, style: theme.textTheme.bodyLarge?.copyWith(color: colors.mutedText)),
          const SizedBox(height: AppSpacing.lg),
          GlassButton(
            key: const ValueKey('gallery-back'),
            label: l10n.galleryBackToArtifact,
            icon: Directionality.of(context) == TextDirection.rtl ? Icons.arrow_forward : Icons.arrow_back,
            variant: GlassButtonVariant.secondary,
            onPressed: onClose,
          ),
        ],
      ),
    );
    return _Frame(
      onClose: onClose,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.section, AppSpacing.lg, AppSpacing.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: wide
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: niche),
                      const SizedBox(width: AppSpacing.xxl),
                      SizedBox(width: 400, child: message),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      niche,
                      const SizedBox(height: AppSpacing.lg),
                      message,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// The photographs: one at a time, zoomable, with navigation.
class _GalleryViewer extends StatefulWidget {
  const _GalleryViewer({required this.artifact, required this.initialImage, required this.onClose});

  final Artifact artifact;
  final int initialImage;
  final VoidCallback onClose;

  @override
  State<_GalleryViewer> createState() => _GalleryViewerState();
}

class _GalleryViewerState extends State<_GalleryViewer> with SingleTickerProviderStateMixin {
  static const double minScale = 1;
  static const double maxScale = 5;
  static const double zoomStep = 1.5;
  static const double doubleTapScale = 2.5;

  /// Horizontal distance (logical px) or speed (px/s) that counts as a swipe.
  static const double swipeDistance = 60;
  static const double swipeVelocity = 400;

  final TransformationController _transform = TransformationController();

  /// Holds keyboard focus so the arrow / zoom keys work at once (Escape is
  /// handled above, by the screen).
  final FocusNode _keys = FocusNode(debugLabel: 'gallery-keys');
  late final AnimationController _zoomAnimation = AnimationController(vsync: this, duration: AppMotion.medium);
  Animation<Matrix4>? _zoomTween;
  late int _index;
  double _scale = 1;
  Offset? _doubleTapPosition;
  Size _viewport = Size.zero;

  /// Horizontal drag of the current one-finger interaction at scale 1.
  double _dragDx = 0;
  bool _swipeCandidate = false;

  List<String> get _images => widget.artifact.media.images;

  @override
  void initState() {
    super.initState();
    _index = (widget.initialImage - 1).clamp(0, _images.length - 1);
    _transform.addListener(_onTransform);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _keys.requestFocus();
    });
    _zoomAnimation.addListener(() {
      final Animation<Matrix4>? tween = _zoomTween;
      if (tween != null) _transform.value = tween.value;
    });
  }

  @override
  void dispose() {
    _transform.removeListener(_onTransform);
    _transform.dispose();
    _keys.dispose();
    _zoomAnimation.dispose();
    super.dispose();
  }

  void _onTransform() {
    final double scale = _transform.value.getMaxScaleOnAxis();
    if ((scale - _scale).abs() > 0.001) setState(() => _scale = scale);
  }

  bool get _zoomed => _scale > minScale + 0.01;

  void _go(int index) {
    if (index < 0 || index >= _images.length || index == _index) return;
    _zoomAnimation.stop();
    _transform.value = Matrix4.identity();
    setState(() {
      _index = index;
      _scale = 1;
    });
  }

  void _next() => _go(_index + 1);
  void _previous() => _go(_index - 1);

  /// Zooms to [target] around [focal] (viewport coordinates; the centre by default).
  void _zoomTo(double target, {Offset? focal}) {
    final double scale = target.clamp(minScale, maxScale);
    final Offset center = focal ?? _viewport.center(Offset.zero);
    Matrix4 end;
    if (scale <= minScale + 0.001) {
      end = Matrix4.identity();
    } else {
      // Keep the scene point under [center] where it is.
      final Offset scenePoint = _transform.toScene(center);
      end = Matrix4.identity()
        ..translateByDouble(center.dx - scenePoint.dx * scale, center.dy - scenePoint.dy * scale, 0, 1)
        ..scaleByDouble(scale, scale, 1, 1);
      end = _clamp(end, scale);
    }
    if (AppMotion.reduced(context)) {
      _transform.value = end;
      return;
    }
    _zoomTween = Matrix4Tween(
      begin: _transform.value.clone(),
      end: end,
    ).animate(CurvedAnimation(parent: _zoomAnimation, curve: AppMotion.gentle));
    _zoomAnimation.forward(from: 0);
  }

  /// Keeps the zoomed content covering the viewport (no empty margins).
  Matrix4 _clamp(Matrix4 matrix, double scale) {
    final double minX = _viewport.width - _viewport.width * scale;
    final double minY = _viewport.height - _viewport.height * scale;
    final double x = matrix.storage[12].clamp(minX, 0);
    final double y = matrix.storage[13].clamp(minY, 0);
    return Matrix4.identity()
      ..translateByDouble(x, y, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  void _zoomIn() => _zoomTo(_scale * zoomStep);
  void _zoomOut() => _zoomTo(_scale / zoomStep);
  void _resetZoom() => _zoomTo(minScale);

  void _onDoubleTap() {
    if (_zoomed) {
      _resetZoom();
    } else {
      _zoomTo(doubleTapScale, focal: _doubleTapPosition);
    }
  }

  void _onInteractionStart(ScaleStartDetails details) {
    _zoomAnimation.stop();
    _dragDx = 0;
    _swipeCandidate = details.pointerCount == 1 && !_zoomed;
  }

  void _onInteractionUpdate(ScaleUpdateDetails details) {
    if (details.pointerCount > 1 || _zoomed) _swipeCandidate = false;
    if (_swipeCandidate) _dragDx += details.focalPointDelta.dx;
  }

  void _onInteractionEnd(ScaleEndDetails details) {
    if (!_swipeCandidate) return;
    _swipeCandidate = false;
    final double velocity = details.velocity.pixelsPerSecond.dx;
    final double dx = _dragDx.abs() >= swipeDistance ? _dragDx : (velocity.abs() >= swipeVelocity ? velocity : 0);
    if (dx == 0) return;
    // Content flows with the reading direction: in RTL the next photograph
    // comes in from the left, so it is reached by swiping right.
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final bool forward = rtl ? dx > 0 : dx < 0;
    forward ? _next() : _previous();
  }

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final int total = _images.length;

    return CallbackShortcuts(
      bindings: {
        // Arrow keys follow the reading direction.
        const SingleActivator(LogicalKeyboardKey.arrowRight): rtl ? _previous : _next,
        const SingleActivator(LogicalKeyboardKey.arrowLeft): rtl ? _next : _previous,
        const SingleActivator(LogicalKeyboardKey.home): () => _go(0),
        const SingleActivator(LogicalKeyboardKey.end): () => _go(total - 1),
        const SingleActivator(LogicalKeyboardKey.equal): _zoomIn,
        const SingleActivator(LogicalKeyboardKey.equal, shift: true): _zoomIn,
        const SingleActivator(LogicalKeyboardKey.add): _zoomIn,
        const SingleActivator(LogicalKeyboardKey.numpadAdd): _zoomIn,
        const SingleActivator(LogicalKeyboardKey.minus): _zoomOut,
        const SingleActivator(LogicalKeyboardKey.numpadSubtract): _zoomOut,
        const SingleActivator(LogicalKeyboardKey.digit0): _resetZoom,
      },
      child: Focus(
        focusNode: _keys,
        child: _Frame(
          onClose: widget.onClose,
          title: _GalleryTitle(name: widget.artifact.nameAr),
          child: Column(
            children: [
              Expanded(
                child: ClipRect(
                  child: _ViewerStage(
                    index: _index,
                    total: total,
                    source: _images[_index],
                    artifactName: widget.artifact.nameAr,
                    transform: _transform,
                    minScale: minScale,
                    maxScale: maxScale,
                    panEnabled: _zoomed,
                    onViewport: (size) => _viewport = size,
                    onDoubleTapDown: (details) => _doubleTapPosition = details.localPosition,
                    onDoubleTap: _onDoubleTap,
                    onInteractionStart: _onInteractionStart,
                    onInteractionUpdate: _onInteractionUpdate,
                    onInteractionEnd: _onInteractionEnd,
                  ),
                ),
              ),
              _BottomBar(
                controls: _GalleryControls(
                  index: _index,
                  total: total,
                  scale: _scale,
                  onPrevious: _index > 0 ? _previous : null,
                  onNext: _index < total - 1 ? _next : null,
                  onZoomOut: _zoomed ? _zoomOut : null,
                  onZoomIn: _scale < maxScale - 0.01 ? _zoomIn : null,
                  onZoomReset: _zoomed ? _resetZoom : null,
                ),
                thumbnails: total > 1 ? _GalleryThumbnails(images: _images, selected: _index, onSelected: _go) : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The zoomable, swipeable area showing the current photograph.
class _ViewerStage extends StatelessWidget {
  const _ViewerStage({
    required this.index,
    required this.total,
    required this.source,
    required this.artifactName,
    required this.transform,
    required this.minScale,
    required this.maxScale,
    required this.panEnabled,
    required this.onViewport,
    required this.onDoubleTapDown,
    required this.onDoubleTap,
    required this.onInteractionStart,
    required this.onInteractionUpdate,
    required this.onInteractionEnd,
  });

  final int index;
  final int total;
  final String source;
  final String artifactName;
  final TransformationController transform;
  final double minScale;
  final double maxScale;
  final bool panEnabled;

  /// Receives the viewport size on every layout.
  final ValueChanged<Size> onViewport;
  final GestureTapDownCallback onDoubleTapDown;
  final VoidCallback onDoubleTap;
  final GestureScaleStartCallback onInteractionStart;
  final GestureScaleUpdateCallback onInteractionUpdate;
  final GestureScaleEndCallback onInteractionEnd;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool mobile = WindowClass.of(context).isMobile;
    return LayoutBuilder(
      builder: (context, constraints) {
        onViewport(constraints.biggest);
        return GestureDetector(
          onDoubleTapDown: onDoubleTapDown,
          onDoubleTap: onDoubleTap,
          child: InteractiveViewer(
            key: ValueKey('gallery-viewer-$index'),
            transformationController: transform,
            minScale: minScale,
            maxScale: maxScale,
            panEnabled: panEnabled,
            onInteractionStart: onInteractionStart,
            onInteractionUpdate: onInteractionUpdate,
            onInteractionEnd: onInteractionEnd,
            child: SizedBox.fromSize(
              size: constraints.biggest,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  mobile ? AppSpacing.sm : AppSpacing.xxl,
                  mobile ? 76 : 88,
                  mobile ? AppSpacing.sm : AppSpacing.xxl,
                  AppSpacing.md,
                ),
                child: RepaintBoundary(
                  child: _GalleryPhoto(
                    key: ValueKey('gallery-image-$index'),
                    source: source,
                    semanticLabel: l10n.artifactPhotoSemantics('${index + 1}', '$total', artifactName),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The controls and, when given, the thumbnail strip under the photograph.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.controls, this.thumbnails});

  final Widget controls;
  final Widget? thumbnails;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        math.max(AppSpacing.md, MediaQuery.paddingOf(context).bottom),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          controls,
          if (thumbnails != null) ...[const SizedBox(height: AppSpacing.smd), Center(child: thumbnails)],
        ],
      ),
    );
  }
}

/// Previous / next, the counter and the zoom controls; a null callback disables its button.
class _GalleryControls extends StatelessWidget {
  const _GalleryControls({
    required this.index,
    required this.total,
    required this.scale,
    required this.onPrevious,
    required this.onNext,
    required this.onZoomOut,
    required this.onZoomIn,
    required this.onZoomReset,
  });

  final int index;
  final int total;
  final double scale;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onZoomOut;
  final VoidCallback? onZoomIn;
  final VoidCallback? onZoomReset;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final bool mobile = WindowClass.of(context).isMobile;
    return GlassContainer(
      key: const ValueKey('gallery-controls'),
      material: GlassMaterial.floating,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.center,
        spacing: AppSpacing.xxs,
        children: [
          GlassIconButton(
            key: const ValueKey('gallery-previous'),
            icon: rtl ? Icons.chevron_right : Icons.chevron_left,
            tooltip: l10n.galleryPrevious,
            glass: false,
            onPressed: onPrevious,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Semantics(
              liveRegion: true,
              child: Text(
                l10n.galleryCounter(index + 1, total),
                key: const ValueKey('gallery-counter'),
                style: theme.textTheme.labelLarge,
              ),
            ),
          ),
          GlassIconButton(
            key: const ValueKey('gallery-next'),
            icon: rtl ? Icons.chevron_left : Icons.chevron_right,
            tooltip: l10n.galleryNext,
            glass: false,
            onPressed: onNext,
          ),
          Container(width: 1, height: 24, color: colors.hairline),
          GlassIconButton(
            key: const ValueKey('gallery-zoom-out'),
            icon: Icons.zoom_out,
            tooltip: l10n.galleryZoomOut,
            glass: false,
            onPressed: onZoomOut,
          ),
          // Phones keep one row of controls; the zoom level is announced by
          // the buttons' state there.
          if (!mobile)
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 48),
              child: Text(
                l10n.galleryZoomLevel((scale * 100).round()),
                key: const ValueKey('gallery-zoom-level'),
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(color: colors.mutedText),
              ),
            ),
          GlassIconButton(
            key: const ValueKey('gallery-zoom-in'),
            icon: Icons.zoom_in,
            tooltip: l10n.galleryZoomIn,
            glass: false,
            onPressed: onZoomIn,
          ),
          GlassIconButton(
            key: const ValueKey('gallery-zoom-reset'),
            icon: Icons.fit_screen_outlined,
            tooltip: l10n.galleryZoomReset,
            glass: false,
            onPressed: onZoomReset,
          ),
        ],
      ),
    );
  }
}

/// The thumbnail strip; tapping one shows that photograph.
class _GalleryThumbnails extends StatelessWidget {
  const _GalleryThumbnails({required this.images, required this.selected, required this.onSelected});

  final List<String> images;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: l10n.galleryThumbnails,
      child: SizedBox(
        height: 64,
        child: ListView.separated(
          key: const ValueKey('gallery-thumbnails'),
          scrollDirection: Axis.horizontal,
          shrinkWrap: true,
          itemCount: images.length,
          separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.sm),
          itemBuilder: (context, index) => StageThumbnail(
            key: ValueKey('gallery-thumb-$index'),
            source: images[index],
            selected: index == selected,
            tooltip: l10n.artifactPhotoShow('${index + 1}'),
            size: 56,
            onTap: () => onSelected(index),
          ),
        ),
      ),
    );
  }
}

/// The artifact's name and, on larger screens, the keyboard hint.
class _GalleryTitle extends StatelessWidget {
  const _GalleryTitle({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final bool mobile = WindowClass.of(context).isMobile;
    return Row(
      children: [
        Expanded(
          child: SourceText(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium,
          ),
        ),
        if (!mobile) ...[
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: Text(
              l10n.galleryKeyboardHint,
              key: const ValueKey('gallery-keyboard-hint'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: theme.textTheme.labelSmall?.copyWith(color: colors.mutedText),
            ),
          ),
        ],
      ],
    );
  }
}

/// One photograph, whole ([BoxFit.contain]), with loading and error states.
class _GalleryPhoto extends ConsumerStatefulWidget {
  const _GalleryPhoto({super.key, required this.source, required this.semanticLabel});

  final String source;
  final String semanticLabel;

  @override
  ConsumerState<_GalleryPhoto> createState() => _GalleryPhotoState();
}

class _GalleryPhotoState extends ConsumerState<_GalleryPhoto> {
  int _attempt = 0;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final ImageProvider image = ref.watch(artifactImageResolverProvider).resolve(widget.source);
    return Image(
      key: ValueKey('gallery-photo-$_attempt'),
      image: image,
      fit: BoxFit.contain,
      semanticLabel: widget.semanticLabel,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || frame != null) return child;
        return Center(
          key: const ValueKey('gallery-loading'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const GlassLoadingIndicator(),
              const SizedBox(height: AppSpacing.md),
              Text(l10n.galleryLoading, style: theme.textTheme.bodyMedium?.copyWith(color: colors.mutedText)),
            ],
          ),
        );
      },
      errorBuilder: (context, error, stack) => Center(
        key: const ValueKey('gallery-error'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.broken_image_outlined, size: 40, color: colors.mutedText),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.artifactPhotoError, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.galleryErrorBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: colors.mutedText),
            ),
            const SizedBox(height: AppSpacing.lg),
            GlassButton(
              key: const ValueKey('gallery-retry'),
              label: l10n.retry,
              icon: Icons.refresh,
              variant: GlassButtonVariant.secondary,
              onPressed: () {
                image.evict();
                setState(() => _attempt++);
              },
            ),
          ],
        ),
      ),
    );
  }
}
