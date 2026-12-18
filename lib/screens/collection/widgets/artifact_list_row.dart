import 'package:material_ui/material_ui.dart';

import '../../../core/utils/bidi.dart';
import '../../../localization/collection_labels.dart';
import '../../../localization/generated/app_localizations.dart';
import '../../../models/artifact.dart';
import '../../../models/museum_collection.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/collection/artifact_card.dart';
import '../../../widgets/collection/artifact_photo.dart';
import '../../../widgets/collection/artifact_placeholder.dart';
import '../../../widgets/collection/compare_toggle.dart';
import '../../../widgets/collection/favorite_button.dart';
import '../../../widgets/collection/source_text.dart';
import '../../../widgets/glass/glass_card.dart';

/// A compact horizontal row for one artifact (collection list layout and
/// search results): a small placeholder niche, the name exactly as written,
/// the museum, the period as written, the permanent ID and a favorite toggle.
class ArtifactListRow extends StatelessWidget {
  const ArtifactListRow({
    super.key,
    required this.artifact,
    required this.collection,
    this.note,
    this.showFavorite = true,
    this.showCompare = true,
    this.large = false,
  });

  final Artifact artifact;
  final MuseumCollection collection;

  /// An extra muted line (e.g. which field matched a search).
  final String? note;
  final bool showFavorite;

  /// Shows the compare toggle under the favorite toggle (it never opens the artifact).
  final bool showCompare;

  /// A larger thumbnail, for the "very large / dominant" image presentation.
  final bool large;

  static const double _thumbWidth = 72;
  static const double _thumbHeight = 90;
  static const double _largeThumbWidth = 112;
  static const double _largeThumbHeight = 140;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GlassCard(
          key: ValueKey('artifact-row-${artifact.id}'),
          padding: EdgeInsetsDirectional.fromSTEB(
            AppSpacing.smd,
            AppSpacing.smd,
            showFavorite || showCompare ? AppTargets.minTouch + AppSpacing.md : AppSpacing.md,
            AppSpacing.smd,
          ),
          semanticLabel: artifactSpokenLabel(
            context,
            artifact,
            collection,
            extra: [artifact.source[ArtifactField.periodDynasty], note],
          ),
          excludeChildSemantics: true,
          onTap: () => openArtifact(context, artifact),
          child: Row(
            children: [
              _RowThumbnail(
                artifact: artifact,
                width: large ? _largeThumbWidth : _thumbWidth,
                height: large ? _largeThumbHeight : _thumbHeight,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _RowInfo(
                  artifact: artifact,
                  category: collection.categoryById(artifact.categoryId),
                  note: note,
                ),
              ),
            ],
          ),
        ),
        if (showFavorite || showCompare)
          PositionedDirectional(
            top: 0,
            bottom: 0,
            end: AppSpacing.sm,
            child: Center(
              child: _RowActions(artifact: artifact, showFavorite: showFavorite, showCompare: showCompare),
            ),
          ),
      ],
    );
  }
}

/// The rounded thumbnail niche: the photograph, or a placeholder with a "photo pending" mark.
class _RowThumbnail extends StatelessWidget {
  const _RowThumbnail({required this.artifact, required this.width, required this.height});

  final Artifact artifact;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.smd),
      child: SizedBox(
        width: width,
        height: height,
        child: artifact.media.hasImages
            ? ArtifactThumbnail(artifact: artifact)
            : Tooltip(
                message: AppLocalizations.of(context).photoPending,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ArtifactImagePlaceholder(
                      objectType: artifact.objectType,
                      showCaption: false,
                      compact: true,
                    ),
                    // Too small for the caption: a visible "no
                    // photograph yet" mark instead.
                    PositionedDirectional(
                      bottom: AppSpacing.xs,
                      end: AppSpacing.xs,
                      child: _PhotoPendingBadge(key: ValueKey('photo-pending-badge-${artifact.id}')),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

/// The text side of the row: one column on mobile, heading plus museum and period columns wider.
class _RowInfo extends StatelessWidget {
  const _RowInfo({required this.artifact, required this.category, required this.note});

  final Artifact artifact;
  final MuseumCategory? category;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool columns = !WindowClass.of(context).isMobile;
    final MuseumCategory? category = this.category;
    final String? museum = artifact.source[ArtifactField.museum];
    final TextStyle labelStyle = theme.textTheme.labelSmall!.copyWith(color: colors.mutedText);
    final TextStyle valueStyle = theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onSurface);

    final Widget eyebrow = Text(
      [Bidi.isolateLtr(artifact.id), if (category != null) l10n.categoryName(category)].join('  ·  '),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTypography.eyebrow(context),
    );
    final Widget name = SourceText(
      artifact.nameAr,
      display: true,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.titleMedium?.copyWith(fontSize: 17, fontWeight: FontWeight.w600),
    );
    final Widget? noteLine = note == null
        ? null
        : Padding(
            padding: const EdgeInsetsDirectional.only(top: AppSpacing.xxs),
            child: Text(note!, maxLines: 1, overflow: TextOverflow.ellipsis, style: labelStyle),
          );

    if (columns) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                eyebrow,
                const SizedBox(height: AppSpacing.xxs),
                name,
                ?noteLine,
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            flex: 3,
            child: _FieldColumn(
              artifact: artifact,
              field: ArtifactField.museum,
              labelStyle: labelStyle,
              valueStyle: valueStyle,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            flex: 3,
            child: _FieldColumn(
              artifact: artifact,
              field: ArtifactField.periodDynasty,
              labelStyle: labelStyle,
              valueStyle: valueStyle,
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        eyebrow,
        const SizedBox(height: AppSpacing.xxs),
        name,
        if (museum != null)
          SourceText(
            museum,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: valueStyle.copyWith(color: colors.mutedText),
          ),
        ?noteLine,
      ],
    );
  }
}

/// A field label over its value, as written in the source.
class _FieldColumn extends StatelessWidget {
  const _FieldColumn({
    required this.artifact,
    required this.field,
    required this.labelStyle,
    required this.valueStyle,
  });

  final Artifact artifact;
  final ArtifactField field;
  final TextStyle labelStyle;
  final TextStyle valueStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppLocalizations.of(context).fieldLabel(field),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: labelStyle,
        ),
        FieldValueText(artifact.source[field], maxLines: 2, overflow: TextOverflow.ellipsis, style: valueStyle),
      ],
    );
  }
}

/// The favorite and compare toggles stacked at the row's end.
class _RowActions extends StatelessWidget {
  const _RowActions({required this.artifact, required this.showFavorite, required this.showCompare});

  final Artifact artifact;
  final bool showFavorite;
  final bool showCompare;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showFavorite) FavoriteButton(artifactId: artifact.id, glass: false),
        if (showFavorite && showCompare) const SizedBox(height: AppSpacing.xs),
        if (showCompare) CompareToggleButton(artifact: artifact, glass: false),
      ],
    );
  }
}

/// A small round mark on a thumbnail that has no photograph yet.
class _PhotoPendingBadge extends StatelessWidget {
  const _PhotoPendingBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final MuseumColors colors = MuseumColors.of(context);
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.85),
          shape: BoxShape.circle,
          border: Border.all(color: colors.accentGold.withValues(alpha: 0.5), width: 0.8),
        ),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Icon(Icons.no_photography_outlined, size: 13, color: colors.accentGold),
        ),
      ),
    );
  }
}
