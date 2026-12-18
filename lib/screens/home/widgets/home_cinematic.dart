import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/bidi.dart';
import '../../../localization/collection_labels.dart';
import '../../../localization/generated/app_localizations.dart';
import '../../../models/artifact.dart';
import '../../../models/museum_collection.dart';
import '../../../routing/app_routes.dart';
import '../../../theme/app_motion.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/glass_theme.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/collection/artifact_card.dart';
import '../../../widgets/collection/artifact_photo.dart';
import '../../../widgets/collection/compare_toggle.dart';
import '../../../widgets/collection/favorite_button.dart';
import '../../../widgets/collection/source_text.dart';
import '../../../widgets/glass/glass_button.dart';
import '../../../widgets/glass/glass_container.dart';
import '../../../widgets/glass/glass_icon_button.dart';
import 'home_data.dart';

/// The artifacts in stage order: the editorial selection first, then the
/// rest of the collection in catalogue order.
List<Artifact> cinematicStageArtifacts(MuseumCollection collection) {
  final List<Artifact> featured = homeFeaturedArtifacts(collection);
  final Set<String> ids = {for (final Artifact a in featured) a.id};
  return [...featured, ...collection.artifacts.where((a) => !ids.contains(a.id))];
}

/// Cinematic home (Part 6.1): a dark, full-bleed stage that shows one
/// dominant artifact at a time, with a floating glass caption, previous /
/// next controls, swipe and arrow keys. The theme is dark in this mode
/// (see `resolveThemeVariant`); the stage adds a soft static spotlight.
class HomeCinematicStage extends StatefulWidget {
  const HomeCinematicStage({super.key, required this.collection, required this.heightFraction});

  final MuseumCollection collection;

  /// Stage height as a fraction of the viewport height.
  final double heightFraction;

  @override
  State<HomeCinematicStage> createState() => _HomeCinematicStageState();
}

class _HomeCinematicStageState extends State<HomeCinematicStage> {
  final PageController _controller = PageController();
  final FocusNode _focus = FocusNode(debugLabel: 'cinematic-stage');
  late List<Artifact> _artifacts = cinematicStageArtifacts(widget.collection);
  int _index = 0;

  @override
  void didUpdateWidget(HomeCinematicStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.collection != widget.collection) _artifacts = cinematicStageArtifacts(widget.collection);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _go(int index) {
    if (index < 0 || index >= _artifacts.length || !_controller.hasClients) return;
    if (AppMotion.reduced(context)) {
      _controller.jumpToPage(index);
    } else {
      _controller.animateToPage(index, duration: AppMotion.emphasis, curve: AppMotion.emphasizedDecelerate);
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    // Arrows follow the reading direction: in Arabic "left" moves forward.
    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      _go(rtl ? _index - 1 : _index + 1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      _go(rtl ? _index + 1 : _index - 1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    if (_artifacts.isEmpty) return const SizedBox.shrink();
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Size screen = MediaQuery.sizeOf(context);
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final WindowClass window = WindowClass.of(context);
    final double side = AppSpacing.pagePadding(window);
    final double textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    final double height =
        (screen.height * widget.heightFraction).clamp(window.isMobile ? 600.0 : 560.0, 1000.0) + (textScale - 1) * 160;
    final bool split = screen.width >= 900;
    final Artifact current = _artifacts[_index];

    final Widget pages = PageView.builder(
      key: const ValueKey('home-cinematic-pages'),
      controller: _controller,
      itemCount: _artifacts.length,
      onPageChanged: (index) => setState(() => _index = index),
      itemBuilder: (context, index) => _StageImage(
        artifact: _artifacts[index],
        collection: widget.collection,
      ),
    );

    final Widget previous = GlassIconButton(
      key: const ValueKey('home-cinematic-previous'),
      icon: Directionality.of(context) == TextDirection.rtl ? Icons.chevron_right : Icons.chevron_left,
      tooltip: l10n.browseStagePrevious,
      onPressed: _index > 0 ? () => _go(_index - 1) : null,
    );
    final Widget next = GlassIconButton(
      key: const ValueKey('home-cinematic-next'),
      icon: Directionality.of(context) == TextDirection.rtl ? Icons.chevron_left : Icons.chevron_right,
      tooltip: l10n.browseStageNext,
      onPressed: _index < _artifacts.length - 1 ? () => _go(_index + 1) : null,
    );

    final Widget caption = AnimatedSwitcher(
      duration: AppMotion.resolve(context, AppMotion.medium),
      child: _StageCaption(
        key: ValueKey('home-cinematic-caption-${current.id}'),
        artifact: current,
        collection: widget.collection,
        index: _index,
        total: _artifacts.length,
      ),
    );

    final Widget stage;
    if (split) {
      // The caption stands beside the image, never over it.
      stage = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(child: pages),
                PositionedDirectional(start: 0, top: 0, bottom: 0, child: Center(child: previous)),
                PositionedDirectional(end: 0, top: 0, bottom: 0, child: Center(child: next)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xl),
          SizedBox(
            width: 380,
            child: Align(alignment: AlignmentDirectional.bottomCenter, child: caption),
          ),
        ],
      );
    } else {
      stage = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(child: pages),
                PositionedDirectional(start: 0, top: 0, bottom: 0, child: Center(child: previous)),
                PositionedDirectional(end: 0, top: 0, bottom: 0, child: Center(child: next)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          caption,
        ],
      );
    }

    return Focus(
      focusNode: _focus,
      onKeyEvent: _onKey,
      child: Semantics(
        container: true,
        label: l10n.browseStageEyebrow,
        hint: l10n.browseStageHint,
        child: SizedBox(
          key: const ValueKey('home-cinematic-stage'),
          height: height,
          child: Stack(
            children: [
              const Positioned.fill(child: RepaintBoundary(child: _Spotlight())),
              Padding(
                padding: EdgeInsets.fromLTRB(side, safe.top + AppSpacing.md, side, AppSpacing.lg),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1400),
                    child: Listener(
                      // Clicking the stage gives it keyboard focus for the arrow keys.
                      onPointerDown: (_) => _focus.requestFocus(),
                      behavior: HitTestBehavior.translucent,
                      child: stage,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A static, soft spotlight on the dark stage (painted once).
class _Spotlight extends StatelessWidget {
  const _Spotlight();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color base = theme.colorScheme.surface;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0, -0.35),
          radius: 0.95,
          colors: [
            Color.lerp(base, Colors.white, theme.brightness == Brightness.dark ? 0.07 : 0.3)!,
            base.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}

/// One artifact's image, as large as the stage allows at 4:5, never stretched.
class _StageImage extends StatelessWidget {
  const _StageImage({required this.artifact, required this.collection});

  final Artifact artifact;
  final MuseumCollection collection;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTargets.minTouch + AppSpacing.sm),
      child: Center(
        child: AspectRatio(
          aspectRatio: 4 / 5,
          child: Semantics(
            button: true,
            label: artifactSpokenLabel(context, artifact, collection),
            excludeSemantics: true,
            child: GestureDetector(
              key: ValueKey('home-cinematic-image-${artifact.id}'),
              onTap: () => openArtifact(context, artifact),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GlassContainer(
                  material: GlassMaterial.edge,
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                    child: ArtifactThumbnail(artifact: artifact, compact: false),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The floating glass caption of the artifact on the stage.
class _StageCaption extends StatelessWidget {
  const _StageCaption({
    super.key,
    required this.artifact,
    required this.collection,
    required this.index,
    required this.total,
  });

  final Artifact artifact;
  final MuseumCollection collection;
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MuseumCategory? category = collection.categoryById(artifact.categoryId);
    final String? museum = artifact.source[ArtifactField.museum];
    final bool mobile = WindowClass.of(context).isMobile;

    return GlassContainer(
      material: GlassMaterial.floating,
      padding: EdgeInsets.all(mobile ? AppSpacing.md : AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  [
                    l10n.browseStageEyebrow,
                    if (category != null) l10n.categoryName(category),
                  ].join('  ·  '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.eyebrow(context),
                ),
              ),
              Text(
                l10n.browseStageCounter(index + 1, total),
                key: const ValueKey('home-cinematic-counter'),
                style: theme.textTheme.labelMedium?.copyWith(color: colors.mutedText),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SourceText(
            artifact.nameAr,
            display: true,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.withWeight(
              (mobile ? theme.textTheme.titleLarge : theme.textTheme.headlineSmall)!,
              FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            Bidi.isolateLtr(artifact.id),
            style: theme.textTheme.labelMedium?.copyWith(color: colors.mutedText),
          ),
          if (museum != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            SourceText(
              museum,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(color: colors.mutedText),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: GlassButton(
                    key: const ValueKey('home-cinematic-open'),
                    label: l10n.browseStageOpen,
                    trailingIcon: Icons.arrow_forward,
                    onPressed: () => openArtifact(context, artifact),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              FavoriteButton(artifactId: artifact.id),
              const SizedBox(width: AppSpacing.xs),
              CompareToggleButton(artifact: artifact),
            ],
          ),
        ],
      ),
    );
  }
}

/// Quiet links under the cinematic stage.
class HomeCinematicLinks extends StatelessWidget {
  const HomeCinematicLinks({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    return Column(
      children: [
        Text(
          l10n.browseStageHint,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.mutedText),
        ),
        const SizedBox(height: AppSpacing.lg),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.smd,
          children: [
            GlassButton(
              key: const ValueKey('home-hero-explore'),
              label: l10n.exploreCollection,
              trailingIcon: Icons.arrow_forward,
              onPressed: () => context.goNamed(AppRoute.collection.name),
            ),
            GlassButton(
              key: const ValueKey('home-hero-search'),
              label: l10n.homeSearchArtifacts,
              icon: Icons.search,
              variant: GlassButtonVariant.secondary,
              onPressed: () => context.goNamed(AppRoute.search.name),
            ),
          ],
        ),
      ],
    );
  }
}
