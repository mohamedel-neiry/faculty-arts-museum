import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../localization/collection_labels.dart';
import '../../../localization/generated/app_localizations.dart';
import '../../../models/museum_collection.dart';
import '../../../routing/app_routes.dart';
import '../../../services/collection_search.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/glass/glass_card.dart';
import '../../../widgets/motion/reveal_on_scroll.dart';
import '../../public/widgets/public_page.dart';
import 'home_ornaments.dart';

/// The proposed categories as an asymmetric editorial grid (two tiles over
/// three on wide windows, one column on phones). Each tile opens the
/// collection filtered to its category.
class HomeCategories extends StatelessWidget {
  const HomeCategories({super.key, required this.collection});

  final MuseumCollection collection;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WindowClass window = WindowClass.of(context);
    final List<MuseumCategory> categories = collection.categories;
    final double gap = window.isWide ? AppSpacing.lg : AppSpacing.md;

    final double textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);

    Widget tile(int index, double height) => RevealOnScroll(
      index: index,
      child: _CategoryTile(
        index: index,
        category: categories[index],
        count: collection.countInCategory(categories[index].id),
        // Fixed heights keep each row even; larger system text gets more room.
        height: height + (textScale - 1) * 120,
      ),
    );

    final Widget grid;
    if (window.isMobile) {
      grid = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < categories.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            tile(i, i == 0 ? 208 : 184),
          ],
        ],
      );
    } else {
      // First row: two tiles, unequal; following rows: up to three.
      final List<List<int>> rows = [];
      int next = 0;
      while (next < categories.length) {
        final int size = rows.isEmpty ? 2 : 3;
        rows.add([for (int i = next; i < next + size && i < categories.length; i++) i]);
        next += size;
      }
      grid = Column(
        children: [
          for (int r = 0; r < rows.length; r++) ...[
            if (r > 0) SizedBox(height: gap),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int k = 0; k < rows[r].length; k++) ...[
                  if (k > 0) SizedBox(width: gap),
                  Expanded(flex: r == 0 ? (k == 0 ? 5 : 7) : 1, child: tile(rows[r][k], r == 0 ? 248 : 216)),
                ],
              ],
            ),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EditorialHeading(
          eyebrow: l10n.homeCategoriesEyebrow,
          title: l10n.homeCategoriesTitle,
          lead: l10n.categoriesProposedNote,
        ),
        SizedBox(height: window.isMobile ? AppSpacing.lg : AppSpacing.xl),
        grid,
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.index, required this.category, required this.count, required this.height});

  final int index;
  final MuseumCategory category;
  final int count;
  final double height;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool mobile = WindowClass.of(context).isMobile;
    final String name = l10n.categoryName(category);
    final String countLabel = l10n.artifactCount(count);
    final String numeral = (index + 1).toString().padLeft(2, '0');

    return GlassCard(
      key: ValueKey('home-category-${category.key}'),
      padding: EdgeInsets.all(mobile ? AppSpacing.md : AppSpacing.lg),
      semanticLabel: '$name، $countLabel، ${l10n.proposedCategory}. ${l10n.homeCategoryOpenHint}',
      excludeChildSemantics: true,
      onTap: () =>
          context.goNamed(AppRoute.collection.name, queryParameters: {CollectionQuery.categoryParam: category.key}),
      child: SizedBox(
        height: height - (mobile ? AppSpacing.md : AppSpacing.lg) * 2,
        child: Stack(
          children: [
            PositionedDirectional(
              end: 0,
              bottom: 0,
              child: ArchOutline(
                width: 56.0 + (index % 3) * 14,
                height: 84,
                color: colors.accentGold.withValues(alpha: 0.22),
                steps: 1 + index % 2,
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      numeral,
                      textDirection: TextDirection.ltr,
                      style: AppTypography.withWeight(
                        theme.textTheme.headlineMedium!,
                        FontWeight.w300,
                      ).copyWith(color: colors.accentGold, height: 1),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(child: ProposedTag(label: l10n.proposedCategory)),
                  ],
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 64),
                  child: Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.withWeight(
                      (mobile ? theme.textTheme.titleLarge : theme.textTheme.headlineSmall)!,
                      FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        countLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(color: colors.mutedText),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Icon(Icons.arrow_forward, size: 16, color: colors.mutedText),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
