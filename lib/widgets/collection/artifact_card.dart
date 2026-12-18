import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/bidi.dart';
import '../../localization/collection_labels.dart';
import '../../localization/generated/app_localizations.dart';
import '../../models/artifact.dart';
import '../../models/museum_collection.dart';
import '../../routing/app_routes.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_typography.dart';
import '../../theme/experience/experience_profile.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import '../glass/focus_ring.dart';
import '../glass/glass_container.dart';
import '../motion/spring_press.dart';
import 'artifact_photo.dart';
import 'compare_toggle.dart';
import 'favorite_button.dart';
import 'source_text.dart';

/// Opens the permanent page of [artifact], passing it along as `extra` so
/// the page can show it at once.
void openArtifact(BuildContext context, Artifact artifact) {
  context.pushNamed(
    AppRoute.artifact.name,
    pathParameters: {AppRoute.artifactIdParam: artifact.id},
    extra: artifact,
  );
}

/// What a screen reader says for an artifact card or row: the name as
/// written, the museum, the permanent ID, the category (marked as
/// proposed), any [extra] lines, and that no photograph exists yet.
String artifactSpokenLabel(
  BuildContext context,
  Artifact artifact,
  MuseumCollection collection, {
  List<String?> extra = const [],
}) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final MuseumCategory? category = collection.categoryById(artifact.categoryId);
  final bool arabic = Localizations.localeOf(context).languageCode == 'ar';
  return [
    artifact.nameAr,
    artifact.source[ArtifactField.museum],
    artifact.id,
    if (category != null) '${l10n.categoryName(category)} (${l10n.proposedCategory})',
    ...extra,
    if (!artifact.media.hasImages) l10n.photoPendingSemantics,
  ].whereType<String>().where((s) => s.trim().isNotEmpty).join(arabic ? '، ' : ', ');
}

/// Image aspect ratio (width / height) of a card of [style] in a mode with
/// [profile]. Image-only cards use the mode's tile shape; the others keep a
/// vitrine (4:5) or a square (dense cards) above their text.
double artifactCardImageAspect(ArtifactCardStyle style, ExperienceProfile profile) => switch (style) {
      ArtifactCardStyle.editorial => 4 / 5,
      ArtifactCardStyle.imageOnly => profile.gridAspectRatio,
      ArtifactCardStyle.informative => 1,
    };

/// Height of the text block under the image of a card of [style] (0 for
/// image-only cards, whose caption floats over the image). Every line is
/// bounded (max lines), so this is the tallest the block can be; grids use
/// it to lay out lazily with a fixed extent. Scales with the visitor's text size.
double artifactCardTextBlockHeight(BuildContext context, ArtifactCardStyle style) {
  final TextScaler scaler = MediaQuery.textScalerOf(context);
  final TextTheme text = Theme.of(context).textTheme;
  final double eyebrow = scaler.scale(text.labelMedium?.fontSize ?? 12) * 1.7;
  final double name = scaler.scale(17) * 1.45 * 2;
  final double small = scaler.scale(text.bodySmall?.fontSize ?? 12) * 1.7;
  final double label = scaler.scale(text.labelSmall?.fontSize ?? 11) * 1.7;
  const double padding = AppSpacing.smd + AppSpacing.md;
  final double base = padding + eyebrow + AppSpacing.xs + name + AppSpacing.xxs + small + AppSpacing.sm;
  return switch (style) {
    ArtifactCardStyle.imageOnly => 0,
    ArtifactCardStyle.editorial => base,
    // Plus a hairline and two label/value rows (period, materials).
    ArtifactCardStyle.informative => base + AppSpacing.sm + 1 + 2 * (AppSpacing.xs + label + small),
  };
}

/// Diameter of the favorite/compare toggles floating over a card: smaller on
/// phones, where two stacked 48 px buttons would cover too much of a narrow
/// grid tile.
double _cardIconSize(BuildContext context) => WindowClass.of(context).isMobile ? 38 : AppTargets.minTouch;

/// A vitrine card for one artifact: the photograph (or its labelled
/// placeholder niche), the name exactly as written and, depending on the
/// visitor's experience mode ([ExperienceProfile.cardStyle]):
///
/// * editorial (Classic): the image above a short editorial text block;
/// * imageOnly (Cinematic, Gallery): only the image, with the name in a
///   floating glass caption at its foot;
/// * informative (Explore): image plus metadata (museum, period, materials).
///
/// The card is liquid glass with hover lift, press (spring) and keyboard
/// focus feedback; the whole card opens the artifact page. Favorite and
/// compare toggles float in its top corner and never open the page.
class ArtifactCard extends ConsumerWidget {
  const ArtifactCard({
    super.key,
    required this.artifact,
    required this.collection,
    this.imageAspectRatio,
    this.style,
    this.showFavorite = true,
    this.showCompare = true,
  });

  final Artifact artifact;
  final MuseumCollection collection;

  /// Width / height of the image; defaults to [artifactCardImageAspect].
  /// Images are never stretched: photographs are fitted inside it.
  final double? imageAspectRatio;

  /// Overrides the experience mode's card style.
  final ArtifactCardStyle? style;
  final bool showFavorite;
  final bool showCompare;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ExperienceProfile profile = ref.watch(experienceProfileProvider);
    final ArtifactCardStyle cardStyle = style ?? profile.cardStyle;
    final double aspect = imageAspectRatio ?? artifactCardImageAspect(cardStyle, profile);
    final bool imageOnly = cardStyle == ArtifactCardStyle.imageOnly;

    final Widget image = AspectRatio(
      key: ValueKey('artifact-card-image-${artifact.id}'),
      aspectRatio: aspect,
      child: ArtifactThumbnail(
        artifact: artifact,
        compact: !imageOnly,
        // Keep the "photograph in preparation" label clear of the caption.
        captionBottomInset: imageOnly ? _FloatingCaption.reservedHeight(context) : 0,
      ),
    );

    final Widget content = switch (cardStyle) {
      ArtifactCardStyle.imageOnly => Stack(
          children: [
            image,
            PositionedDirectional(
              start: AppSpacing.sm,
              end: AppSpacing.sm,
              bottom: AppSpacing.sm,
              child: _FloatingCaption(artifact: artifact, collection: collection),
            ),
          ],
        ),
      _ => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
              child: image,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.smd, AppSpacing.md, AppSpacing.md),
              child: _TextBlock(artifact: artifact, collection: collection, style: cardStyle),
            ),
          ],
        ),
    };

    return Stack(
      key: ValueKey('artifact-card-style-${cardStyle.name}-${artifact.id}'),
      children: [
        ArtifactCardSurface(
          key: ValueKey('artifact-card-${artifact.id}'),
          material: imageOnly ? GlassMaterial.crystal : GlassMaterial.liquid,
          semanticLabel: artifactSpokenLabel(context, artifact, collection),
          onTap: () => openArtifact(context, artifact),
          child: content,
        ),
        if (showFavorite || showCompare)
          PositionedDirectional(
            top: AppSpacing.sm,
            end: AppSpacing.sm,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showFavorite) FavoriteButton(artifactId: artifact.id, size: _cardIconSize(context)),
                if (showFavorite && showCompare) const SizedBox(height: AppSpacing.xs),
                if (showCompare) CompareToggleButton(artifact: artifact, size: _cardIconSize(context)),
              ],
            ),
          ),
      ],
    );
  }
}

/// The interactive glass surface of a card: liquid glass that lifts 2 px
/// and gains emphasis on hover or keyboard focus, springs down while
/// pressed (no movement with reduced motion), shows a focus ring and
/// activates with Enter / Space. Its content is clipped to the card's corners.
class ArtifactCardSurface extends StatefulWidget {
  const ArtifactCardSurface({
    super.key,
    required this.child,
    required this.onTap,
    required this.semanticLabel,
    this.material = GlassMaterial.liquid,
    this.radius = AppRadii.lg,
    this.excludeChildSemantics = true,
  });

  final Widget child;
  final VoidCallback onTap;

  /// Replaces the content's text for screen readers (it says everything the card shows).
  final String semanticLabel;
  final GlassMaterial material;

  /// Corner radius of the surface.
  final double radius;

  /// Whether [semanticLabel] replaces the content for screen readers (it
  /// must then say everything the surface shows); otherwise it is read
  /// before the content (e.g. headings inside a category panel).
  final bool excludeChildSemantics;

  @override
  State<ArtifactCardSurface> createState() => _ArtifactCardSurfaceState();
}

class _ArtifactCardSurfaceState extends State<ArtifactCardSurface> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bool reduced = AppMotion.reduced(context);
    final bool raised = _hovered || _focused;
    final BorderRadius radius = BorderRadius.circular(widget.radius);
    return FocusRing(
      focused: _focused,
      borderRadius: radius,
      child: SpringPress(
        pressed: _pressed,
        pressedScale: 0.985,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: raised ? 1 : 0),
          duration: AppMotion.medium,
          curve: AppMotion.standard,
          builder: (context, t, child) => Transform.translate(
            offset: Offset(0, reduced ? 0 : -2 * t),
            child: GlassContainer(
              material: widget.material,
              emphasis: _pressed ? 1 : t * 0.7,
              borderRadius: radius,
              child: child,
            ),
          ),
          child: Semantics(
            button: true,
            label: widget.semanticLabel,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: widget.onTap,
                onHover: (value) => setState(() => _hovered = value),
                onFocusChange: (value) => setState(() => _focused = value),
                onHighlightChanged: (value) => setState(() => _pressed = value),
                borderRadius: radius,
                child: ExcludeSemantics(
                  excluding: widget.excludeChildSemantics,
                  child: ClipRRect(borderRadius: radius, child: widget.child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The text under the image of editorial and informative cards.
class _TextBlock extends StatelessWidget {
  const _TextBlock({required this.artifact, required this.collection, required this.style});

  final Artifact artifact;
  final MuseumCollection collection;
  final ArtifactCardStyle style;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MuseumCategory? category = collection.categoryById(artifact.categoryId);
    final String? museum = artifact.source[ArtifactField.museum];
    final TextStyle labelStyle = theme.textTheme.labelSmall!.copyWith(color: colors.mutedText);
    final TextStyle valueStyle = theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onSurface);

    Widget field(String label, ArtifactField f) => Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: labelStyle),
              FieldValueText(artifact.source[f], maxLines: 1, overflow: TextOverflow.ellipsis, style: valueStyle),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          [Bidi.isolateLtr(artifact.id), if (category != null) l10n.categoryName(category)].join('  ·  '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.eyebrow(context),
        ),
        const SizedBox(height: AppSpacing.xs),
        SourceText(
          artifact.nameAr,
          display: true,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium?.copyWith(fontSize: 17, fontWeight: FontWeight.w600),
        ),
        if (museum != null) ...[
          const SizedBox(height: AppSpacing.xxs),
          SourceText(
            museum,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText),
          ),
        ],
        if (style == ArtifactCardStyle.informative) ...[
          const SizedBox(height: AppSpacing.sm),
          Container(height: 1, color: colors.hairline.withValues(alpha: 0.6)),
          field(l10n.browseCardPeriodLabel, ArtifactField.periodDynasty),
          field(l10n.fieldLabel(ArtifactField.materialsTechniques), ArtifactField.materialsTechniques),
        ],
      ],
    );
  }
}

/// The floating glass caption of image-only cards: the name as written and
/// the permanent ID, on frosted glass for readability over any image, kept
/// to the foot of the frame so it covers as little of the object as possible.
class _FloatingCaption extends StatelessWidget {
  const _FloatingCaption({required this.artifact, required this.collection});

  final Artifact artifact;
  final MuseumCollection collection;

  /// Height kept free above the image's foot for the caption.
  static double reservedHeight(BuildContext context) {
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    return AppSpacing.sm + AppSpacing.smd * 2 + scaler.scale(16) * 1.5 + scaler.scale(11) * 1.7;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    return GlassContainer(
      key: ValueKey('artifact-card-caption-${artifact.id}'),
      material: GlassMaterial.frosted,
      borderRadius: BorderRadius.circular(AppRadii.md),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.smd, vertical: AppSpacing.smd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SourceText(
            artifact.nameAr,
            display: true,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(fontSize: 16, fontWeight: FontWeight.w600, height: 1.4),
          ),
          Text(
            Bidi.isolateLtr(artifact.id),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.eyebrow(context, color: colors.mutedText).copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}
