import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../models/artifact.dart';
import '../../../models/museum_collection.dart';
import '../../../routing/app_routes.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/glass_theme.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/collection/artifact_card.dart';
import '../../../widgets/collection/source_text.dart';
import '../../../widgets/glass/glass_card.dart';
import '../../../widgets/motion/reveal_on_scroll.dart';
import '../../public/widgets/public_page.dart';

/// Up to four related artifacts (MuseumCollection.relatedTo).
class ArtifactRelated extends StatelessWidget {
  const ArtifactRelated({super.key, required this.related, required this.collection});

  final List<Artifact> related;
  final MuseumCollection collection;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        EditorialHeading(title: l10n.artifactRelatedTitle, lead: l10n.artifactRelatedLead),
        const SizedBox(height: AppSpacing.lg),
        LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final int columns = width >= 960 ? 4 : (width >= 620 ? 3 : 2);
            final double gap = width >= 620 ? AppSpacing.lg : AppSpacing.smd;
            final double itemWidth = ((width - gap * (columns - 1)) / columns).floorToDouble();
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (int i = 0; i < related.length; i++)
                  SizedBox(
                    key: ValueKey('related-${related[i].id}'),
                    width: itemWidth,
                    child: RevealOnScroll(
                      index: i,
                      child: ArtifactCard(artifact: related[i], collection: collection),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Previous and next artifact in catalogue order.
class ArtifactSiblings extends StatelessWidget {
  const ArtifactSiblings({super.key, required this.artifact, required this.collection});

  final Artifact artifact;
  final MuseumCollection collection;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final ThemeData theme = Theme.of(context);
    final List<Artifact> all = collection.artifacts;
    final int index = all.indexOf(artifact);
    if (index < 0) return const SizedBox.shrink();
    final Artifact? previous = index > 0 ? all[index - 1] : null;
    final Artifact? next = index < all.length - 1 ? all[index + 1] : null;
    final bool mobile = WindowClass.of(context).isMobile;

    final Widget previousLink = previous == null
        ? const SizedBox.shrink()
        : _SiblingLink(
            key: const ValueKey('artifact-previous'),
            label: l10n.artifactPrevious,
            artifact: previous,
            next: false,
          );
    final Widget nextLink = next == null
        ? const SizedBox.shrink()
        : _SiblingLink(key: const ValueKey('artifact-next'), label: l10n.artifactNext, artifact: next, next: true);

    return Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(child: Container(height: 1, color: colors.hairline)),
              Flexible(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: Text(
                    l10n.artifactCataloguePosition('${index + 1}', '${all.length}'),
                    key: const ValueKey('artifact-catalogue-position'),
                    textAlign: TextAlign.center,
                    style: AppTypography.tabular(theme.textTheme.labelMedium!).copyWith(color: colors.mutedText),
                  ),
                ),
              ),
              Expanded(child: Container(height: 1, color: colors.hairline)),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (mobile)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                previousLink,
                if (previous != null && next != null) const SizedBox(height: AppSpacing.smd),
                nextLink,
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: previousLink),
                const SizedBox(width: AppSpacing.lg),
                Expanded(child: nextLink),
              ],
            ),
        ],
      ),
    );
  }
}

class _SiblingLink extends StatelessWidget {
  const _SiblingLink({super.key, required this.label, required this.artifact, required this.next});

  final String label;
  final Artifact artifact;
  final bool next;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final bool ltrUi = Directionality.of(context) == TextDirection.ltr;
    final TextAlign startAlign = ltrUi ? TextAlign.left : TextAlign.right;
    final TextAlign endAlign = ltrUi ? TextAlign.right : TextAlign.left;
    final Widget icon = Icon(next ? Icons.arrow_forward : Icons.arrow_back, color: colors.accentGold);
    final Widget text = Expanded(
      child: Column(
        crossAxisAlignment: next ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: AppTypography.eyebrow(context)),
          const SizedBox(height: AppSpacing.xxs),
          SourceText(
            artifact.nameAr,
            display: true,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: next ? endAlign : startAlign,
            style: theme.textTheme.titleMedium,
          ),
        ],
      ),
    );
    return GlassCard(
      level: GlassLevel.subtle,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      semanticLabel: '$label: ${artifact.nameAr}',
      excludeChildSemantics: true,
      onTap: () => context.pushReplacementNamed(
        AppRoute.artifact.name,
        pathParameters: {AppRoute.artifactIdParam: artifact.id},
        extra: artifact,
      ),
      child: Row(
        children: next
            ? [text, const SizedBox(width: AppSpacing.md), icon]
            : [icon, const SizedBox(width: AppSpacing.md), text],
      ),
    );
  }
}
