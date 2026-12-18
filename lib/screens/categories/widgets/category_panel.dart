import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../localization/collection_labels.dart';
import '../../../localization/generated/app_localizations.dart';
import '../../../models/artifact.dart';
import '../../../models/museum_collection.dart';
import '../../../routing/app_routes.dart';
import '../../../services/collection_search.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/glass_theme.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/collection/artifact_card.dart';
import '../../../widgets/collection/artifact_photo.dart';
import '../../../widgets/collection/source_text.dart';
import '../../../widgets/glass/glass_container.dart';

/// Roman numeral of [n] (1 → I); plain digits above 39.
String romanNumeral(int n) {
  if (n < 1 || n > 39) return '$n';
  const List<String> tens = ['', 'X', 'XX', 'XXX'];
  const List<String> ones = ['', 'I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII', 'IX'];
  return '${tens[n ~/ 10]}${ones[n % 10]}';
}

/// How a [CategoryPanel] arranges itself.
enum CategoryPanelLayout {
  /// Text above the sample niches (columns of the magazine grid, mobile).
  stacked,

  /// Text beside the sample niches (a full-width closing panel).
  wide,
}

/// One proposed category as a large editorial vitrine panel: its numeral,
/// name (and the proposed Arabic name in the English interface), the
/// computed number of artifacts, up to three placeholder niches drawn from
/// the object types of its artifacts with their names as written, and a
/// link that opens the collection filtered by the category.
class CategoryPanel extends StatelessWidget {
  const CategoryPanel({
    super.key,
    required this.category,
    required this.collection,
    required this.number,
    this.layout = CategoryPanelLayout.stacked,
    this.fill = false,
  });

  final MuseumCategory category;
  final MuseumCollection collection;

  /// Position in the list, shown as a Roman numeral.
  final int number;
  final CategoryPanelLayout layout;

  /// True when the panel is stretched to its row's height (pushes the link
  /// to the bottom).
  final bool fill;

  static const int sampleCount = 3;

  void _open(BuildContext context) {
    context.goNamed(AppRoute.collection.name, queryParameters: {CollectionQuery.categoryParam: category.key});
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WindowClass window = WindowClass.of(context);
    final List<Artifact> artifacts = collection.artifactsInCategory(category.id);
    final List<Artifact> samples = artifacts.take(sampleCount).toList();
    final String name = l10n.categoryName(category);
    final String count = l10n.artifactCount(artifacts.length);

    final Widget topLine = _PanelTopLine(number: number, categoryKey: category.key, count: count);
    final Widget titles = _PanelTitles(name: name, nameAr: category.nameAr);
    final Widget samplesBlock = _SamplesBlock(samples: samples);
    const Widget link = Align(alignment: AlignmentDirectional.centerStart, child: _ViewArtifactsLink());

    final Widget content = switch (layout) {
      CategoryPanelLayout.stacked => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
        children: [
          topLine,
          const SizedBox(height: AppSpacing.lg),
          titles,
          const SizedBox(height: AppSpacing.lg),
          if (fill) const Spacer(),
          samplesBlock,
          const _PanelDivider(),
          link,
        ],
      ),
      CategoryPanelLayout.wide => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                topLine,
                const SizedBox(height: AppSpacing.lg),
                titles,
                const SizedBox(height: AppSpacing.lg),
                link,
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xxl),
          Expanded(flex: 3, child: samplesBlock),
        ],
      ),
    };

    // Liquid glass with hover lift, spring press and a focus ring (the
    // same interactive surface as the artifact cards).
    return ArtifactCardSurface(
      key: ValueKey('category-panel-${category.key}'),
      radius: AppRadii.xl,
      excludeChildSemantics: false,
      semanticLabel: l10n.categoriesPanelSemantics(name, count),
      onTap: () => _open(context),
      child: Padding(
        padding: EdgeInsets.all(window.isMobile ? AppSpacing.lg : AppSpacing.xl),
        child: content,
      ),
    );
  }
}

/// The Roman numeral and the artifact-count pill.
class _PanelTopLine extends StatelessWidget {
  const _PanelTopLine({required this.number, required this.categoryKey, required this.count});

  final int number;
  final String categoryKey;
  final String count;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    return Row(
      children: [
        ExcludeSemantics(
          child: Text(
            romanNumeral(number),
            style: AppTypography.withWeight(
              theme.textTheme.headlineMedium!,
              FontWeight.w500,
            ).copyWith(color: colors.accentGold, fontFamily: AppFontFamilies.manrope, height: 1.2),
          ),
        ),
        const Spacer(),
        Flexible(
          flex: 4,
          child: GlassContainer(
            key: ValueKey('category-count-$categoryKey'),
            material: GlassMaterial.crystal,
            showShadow: false,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.smd, vertical: AppSpacing.xs),
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: Text(count, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.labelMedium),
          ),
        ),
      ],
    );
  }
}

/// The eyebrow, the category name and, in English, the proposed Arabic name.
class _PanelTitles extends StatelessWidget {
  const _PanelTitles({required this.name, required this.nameAr});

  final String name;
  final String nameAr;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WindowClass window = WindowClass.of(context);
    final bool english = Localizations.localeOf(context).languageCode == 'en';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.proposedCategory, style: AppTypography.eyebrow(context)),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          header: true,
          child: Text(name, style: window.isMobile ? theme.textTheme.headlineSmall : theme.textTheme.headlineMedium),
        ),
        if (english) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.categoriesArabicName, style: theme.textTheme.labelSmall?.copyWith(color: colors.mutedText)),
          SourceText(
            nameAr,
            display: true,
            style: theme.textTheme.titleMedium?.copyWith(color: colors.mutedText),
          ),
        ],
      ],
    );
  }
}

/// The samples label above a row of [CategoryPanel.sampleCount] niches.
class _SamplesBlock extends StatelessWidget {
  const _SamplesBlock({required this.samples});

  final List<Artifact> samples;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.categoriesSamplesLabel, style: theme.textTheme.labelSmall?.copyWith(color: colors.mutedText)),
        const SizedBox(height: AppSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < CategoryPanel.sampleCount; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.smd),
              Expanded(child: i < samples.length ? _SampleNiche(artifact: samples[i]) : const SizedBox.shrink()),
            ],
          ],
        ),
      ],
    );
  }
}

class _ViewArtifactsLink extends StatelessWidget {
  const _ViewArtifactsLink();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            l10n.categoriesViewArtifacts,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.withWeight(
              theme.textTheme.labelLarge!,
              FontWeight.w600,
            ).copyWith(color: colors.accentGold),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Icon(Icons.arrow_forward, size: 18, color: colors.accentGold),
      ],
    );
  }
}

class _PanelDivider extends StatelessWidget {
  const _PanelDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Container(height: 1, color: MuseumColors.of(context).hairline),
    );
  }
}

/// A small arched niche: the object-type placeholder (never a photograph)
/// and the artifact's name exactly as written.
class _SampleNiche extends StatelessWidget {
  const _SampleNiche({required this.artifact});

  final Artifact artifact;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          // Radii larger than the niche are scaled down to a full arch.
          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadii.pill)),
          child: AspectRatio(
            aspectRatio: 3 / 4,
            child: ArtifactThumbnail(artifact: artifact),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SourceText(artifact.nameAr, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
