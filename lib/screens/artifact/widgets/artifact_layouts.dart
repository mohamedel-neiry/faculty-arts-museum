import 'package:material_ui/material_ui.dart';

import '../../../localization/collection_labels.dart';
import '../../../localization/generated/app_localizations.dart';
import '../../../models/app_settings.dart';
import '../../../models/artifact.dart';
import '../../../models/museum_collection.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/appearance/museum_tokens.dart';
import '../../../theme/experience/experience_profile.dart';
import '../../../theme/glass_theme.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/glass/glass_card.dart';
import '../../../widgets/glass/glass_container.dart';
import '../../../widgets/motion/entrance.dart';
import 'artifact_info.dart';
import 'artifact_page_parts.dart';
import 'artifact_stage.dart';

/// Size of the artifact stage for an image presentation (spec Part 7):
/// "large editorial" keeps the image balanced with the text, "very large /
/// dominant" gives it most of the window. The stage only changes its frame;
/// photographs are always shown whole ([BoxFit.contain]) and the
/// placeholder niche keeps its own aspect ratio, so nothing is stretched.
@immutable
class StageSizing {
  const StageSizing({
    required this.maxHeight,
    required this.minHeight,
    required this.viewportFraction,
    required this.portraitRatio,
  });

  final double maxHeight;
  final double minHeight;
  final double viewportFraction;
  final double portraitRatio;

  /// The sizing of [presentation] in a window of [window] class.
  factory StageSizing.of(ImagePresentation presentation, WindowClass window) {
    final bool mobile = window.isMobile;
    return switch (presentation) {
      ImagePresentation.editorial => StageSizing(
        maxHeight: mobile ? 560 : 680,
        minHeight: 320,
        viewportFraction: mobile ? 0.6 : 0.62,
        portraitRatio: mobile ? 1.12 : 1.22,
      ),
      ImagePresentation.dominant => StageSizing(
        maxHeight: mobile ? 760 : 1000,
        minHeight: 380,
        viewportFraction: mobile ? 0.72 : 0.8,
        portraitRatio: mobile ? 1.3 : 1.5,
      ),
    };
  }

  ArtifactStage stage(
    Artifact artifact, {
    required ValueChanged<int> onOpenGallery,
    ArtifactStageFrame frame = ArtifactStageFrame.glass,
  }) {
    return ArtifactStage(
      artifact: artifact,
      maxHeight: maxHeight,
      minHeight: minHeight,
      viewportFraction: viewportFraction,
      portraitRatio: portraitRatio,
      frame: frame,
      onOpenGallery: onOpenGallery,
    );
  }
}

/// The top of the artifact page (stage and information) composed for the
/// visitor's experience mode ([ExperienceProfile.artifactLayout]). Every
/// layout carries the key `artifact-layout-<name>`.
///
/// * editorial (Classic): image and text side by side, balanced.
/// * cinematic: a dark full-bleed band, the stage without a frame, the
///   actions in a floating glass bar.
/// * dominantImage (Gallery): the image takes most of the window; a compact
///   glass card carries the name and the actions, the catalogue follows.
/// * infoRich (Explore): image and a side panel with every catalogue field
///   and how many are recorded.
class ArtifactHero extends StatelessWidget {
  const ArtifactHero({
    super.key,
    required this.layout,
    required this.presentation,
    required this.artifact,
    required this.collection,
  });

  final ArtifactLayout layout;
  final ImagePresentation presentation;
  final Artifact artifact;
  final MuseumCollection? collection;

  void _openGallery(BuildContext context, int image) => openArtifactGallery(context, artifact.id, image: image);

  @override
  Widget build(BuildContext context) {
    final WindowClass window = WindowClass.of(context);
    final StageSizing sizing = StageSizing.of(presentation, window);
    final Widget child = switch (layout) {
      ArtifactLayout.editorial => _editorial(context, window, sizing),
      ArtifactLayout.cinematic => _cinematic(context, window, sizing),
      ArtifactLayout.dominantImage => _dominant(context, window, sizing),
      ArtifactLayout.infoRich => _infoRich(context, window, sizing),
    };
    return KeyedSubtree(key: ValueKey('artifact-layout-${layout.name}'), child: child);
  }

  Widget _sideBySide(
    WindowClass window, {
    required Widget stage,
    required Widget info,
    required int stageFlex,
    required int infoFlex,
    CrossAxisAlignment alignment = CrossAxisAlignment.start,
    double mobileStageWidth = 560,
  }) {
    if (window.isWide) {
      return Row(
        crossAxisAlignment: alignment,
        children: [
          Expanded(flex: stageFlex, child: stage),
          SizedBox(width: window == WindowClass.desktop ? AppSpacing.section * 0.75 : AppSpacing.xxl),
          Expanded(flex: infoFlex, child: info),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: mobileStageWidth),
            child: stage,
          ),
        ),
        SizedBox(height: window.isMobile ? AppSpacing.xl : AppSpacing.xxl),
        info,
      ],
    );
  }

  Widget _editorial(BuildContext context, WindowClass window, StageSizing sizing) {
    final bool dominant = presentation == ImagePresentation.dominant;
    return _sideBySide(
      window,
      stage: Entrance(child: sizing.stage(artifact, onOpenGallery: (i) => _openGallery(context, i))),
      info: Entrance(
        index: 1,
        child: ArtifactInfo(artifact: artifact, collection: collection),
      ),
      stageFlex: dominant ? 3 : 11,
      infoFlex: dominant ? 2 : 10,
      mobileStageWidth: dominant ? 720 : 560,
    );
  }

  Widget _cinematic(BuildContext context, WindowClass window, StageSizing sizing) {
    final MuseumTokens tokens = MuseumTokens.of(context);
    final double horizontal = AppSpacing.pagePadding(window);
    final ThemeData theme = Theme.of(context);
    // Cinematic stages are always at least "dominant".
    final StageSizing big = StageSizing.of(ImagePresentation.dominant, window);
    final Widget stage = big.stage(
      artifact,
      frame: ArtifactStageFrame.bare,
      onOpenGallery: (i) => _openGallery(context, i),
    );
    final Widget actions = GlassContainer(
      key: const ValueKey('artifact-floating-actions'),
      material: GlassMaterial.floating,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
      child: ArtifactActions(artifact: artifact, compact: true),
    );
    final Widget info = ArtifactInfo(
      artifact: artifact,
      collection: collection,
      showActions: false,
      showCatalogue: false,
      nameStyle: window.isMobile ? theme.textTheme.displaySmall : theme.textTheme.displayLarge,
    );
    final Widget caption = window.isWide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: info),
              const SizedBox(width: AppSpacing.xl),
              actions,
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              info,
              const SizedBox(height: AppSpacing.lg),
              Center(child: actions),
            ],
          );
    // The page places this layout full-bleed (see ArtifactDetailsView).
    return DecoratedBox(
      key: const ValueKey('artifact-cinematic-band'),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(tokens.background, Colors.black, 0.35)!,
            Color.lerp(tokens.background, Colors.black, 0.55)!,
            tokens.background,
          ],
          stops: const [0, 0.7, 1],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(horizontal, AppSpacing.xl, horizontal, AppSpacing.xxl),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppBreakpoints.maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Entrance(child: stage),
                SizedBox(height: window.isMobile ? AppSpacing.xl : AppSpacing.xxl),
                Entrance(index: 1, child: caption),
                const SizedBox(height: AppSpacing.xl),
                Center(child: _ScrollHint()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dominant(BuildContext context, WindowClass window, StageSizing sizing) {
    final ThemeData theme = Theme.of(context);
    // Gallery mode always gives the image most of the window.
    final StageSizing big = StageSizing.of(ImagePresentation.dominant, window);
    final Widget card = GlassContainer(
      key: const ValueKey('artifact-summary-card'),
      material: GlassMaterial.crystal,
      borderRadius: BorderRadius.circular(AppRadii.xl),
      padding: EdgeInsets.all(window.isMobile ? AppSpacing.lg : AppSpacing.xl),
      child: ArtifactInfo(
        artifact: artifact,
        collection: collection,
        showCatalogue: false,
        nameStyle: window.isMobile ? theme.textTheme.headlineLarge : theme.textTheme.displaySmall,
      ),
    );
    if (window.isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Entrance(child: big.stage(artifact, onOpenGallery: (i) => _openGallery(context, i))),
          ),
          const SizedBox(width: AppSpacing.xl),
          SizedBox(
            width: window == WindowClass.desktop ? 380 : 340,
            child: Entrance(index: 1, child: card),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Entrance(child: big.stage(artifact, onOpenGallery: (i) => _openGallery(context, i))),
        const SizedBox(height: AppSpacing.lg),
        Entrance(index: 1, child: card),
      ],
    );
  }

  Widget _infoRich(BuildContext context, WindowClass window, StageSizing sizing) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Widget panel = Semantics(
      container: true,
      label: l10n.artifactInfoPanelLabel,
      child: Column(
        key: const ValueKey('artifact-info-panel'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ArtifactInfo(
            artifact: artifact,
            collection: collection,
            showCatalogue: false,
            nameStyle: window.isMobile ? theme.textTheme.headlineLarge : theme.textTheme.displaySmall,
          ),
          const SizedBox(height: AppSpacing.xl),
          ArtifactCatalogueEntry(artifact: artifact),
          const SizedBox(height: AppSpacing.lg),
          ArtifactCatalogueReference(artifact: artifact),
          const SizedBox(height: AppSpacing.lg),
          ArtifactQrPanel(artifact: artifact),
        ],
      ),
    );
    return _sideBySide(
      window,
      stage: Entrance(child: sizing.stage(artifact, onOpenGallery: (i) => _openGallery(context, i))),
      info: Entrance(index: 1, child: panel),
      stageFlex: presentation == ImagePresentation.dominant ? 10 : 9,
      infoFlex: presentation == ImagePresentation.dominant ? 8 : 9,
    );
  }

}

/// "Scroll for the catalogue entry" under the cinematic band.
class _ScrollHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.keyboard_arrow_down, size: 20, color: colors.mutedText),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            l10n.artifactScrollForDetails,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(color: colors.mutedText),
          ),
        ),
      ],
    );
  }
}

/// Every catalogue field of the artifact (all but the name, which is the
/// heading), verbatim, with how many of them are recorded (counted from the
/// data; a missing value says "Not provided", nothing is filled in).
class ArtifactCatalogueEntry extends StatelessWidget {
  const ArtifactCatalogueEntry({super.key, required this.artifact});

  final Artifact artifact;

  /// The fields listed (every field except the name).
  static const List<ArtifactField> fields = [...ArtifactField.detailFields, ArtifactField.description];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int recorded = ArtifactField.values.where(artifact.source.has).length;
    return Column(
      key: const ValueKey('artifact-catalogue-entry'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.artifactAllFieldsTitle, style: AppTypography.eyebrow(context, color: colors.mutedText)),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.artifactFieldsRecorded(recorded, ArtifactField.values.length),
          key: const ValueKey('artifact-fields-recorded'),
          style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText),
        ),
        const SizedBox(height: AppSpacing.smd),
        GlassCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < fields.length; i++) ...[
                if (i > 0) Container(height: 1, color: colors.hairline),
                MergeSemantics(
                  child: Padding(
                    key: ValueKey('artifact-entry-${fields[i].key}'),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.smd),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.fieldLabel(fields[i]),
                          style: AppTypography.withWeight(
                            theme.textTheme.labelMedium!,
                            FontWeight.w600,
                          ).copyWith(color: colors.mutedText),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        ArtifactFieldValue(artifact: artifact, field: fields[i], style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
