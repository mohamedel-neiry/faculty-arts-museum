import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../models/museum_collection.dart';
import '../../theme/app_tokens.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import '../../widgets/collection/collection_view.dart';
import '../../widgets/glass/glass_card.dart';
import '../../widgets/glass/glass_container.dart';
import '../../widgets/glass/glass_skeleton.dart';
import '../../widgets/glass/glass_states.dart';
import '../../widgets/motion/entrance.dart';
import '../../widgets/motion/reveal_on_scroll.dart';
import '../public/widgets/public_page.dart';
import 'widgets/category_panel.dart';

/// The proposed categories as an asymmetric editorial grid (spec §11).
///
/// | Window | Arrangement |
/// |---|---|
/// | laptop / desktop | pairs of panels with alternating 3 : 2 and 2 : 3 widths; an odd last panel spans the row with its niches beside the text |
/// | tablet | pairs of equal panels; an odd last panel spans the row |
/// | mobile | one column |
///
/// Every number is computed from the loaded collection; the categories are
/// labelled as proposals and each panel opens `/collection?category=<key>`.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PublicPage(
      sections: [
        CollectionView(
          loading: const _CategoriesLoading(),
          builder: (context, collection) => _CategoriesContent(collection: collection),
        ),
      ],
    );
  }
}

class _CategoriesContent extends StatelessWidget {
  const _CategoriesContent({required this.collection});

  final MuseumCollection collection;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WindowClass window = WindowClass.of(context);
    final List<MuseumCategory> categories = collection.categories;
    final double gap = window.isMobile ? AppSpacing.md : AppSpacing.lg;

    final List<Widget> rows = [];
    if (categories.isEmpty) {
      rows.add(GlassCard(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl, horizontal: AppSpacing.lg),
        child: GlassEmptyState(icon: Icons.category_outlined, title: l10n.categoriesEmptyTitle),
      ));
    } else if (window.isMobile) {
      for (int i = 0; i < categories.length; i++) {
        rows.add(CategoryPanel(category: categories[i], collection: collection, number: i + 1));
      }
    } else {
      for (int i = 0; i < categories.length; i += 2) {
        if (i + 1 >= categories.length) {
          rows.add(CategoryPanel(
            category: categories[i],
            collection: collection,
            number: i + 1,
            layout: window.isWide ? CategoryPanelLayout.wide : CategoryPanelLayout.stacked,
          ));
          break;
        }
        // Alternate the wide side from row to row, as in a magazine spread.
        final bool startWide = (i ~/ 2).isEven;
        final int startFlex = window.isWide ? (startWide ? 3 : 2) : 1;
        final int endFlex = window.isWide ? (startWide ? 2 : 3) : 1;
        rows.add(IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: startFlex,
                child: CategoryPanel(category: categories[i], collection: collection, number: i + 1, fill: true),
              ),
              SizedBox(width: gap),
              Expanded(
                flex: endFlex,
                child: CategoryPanel(category: categories[i + 1], collection: collection, number: i + 2, fill: true),
              ),
            ],
          ),
        ));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Entrance(child: _CategoriesHeader(count: categories.length)),
        SizedBox(height: window.isMobile ? AppSpacing.xl : AppSpacing.xxl),
        for (int i = 0; i < rows.length; i++) ...[
          if (i > 0) SizedBox(height: gap),
          RevealOnScroll(index: i, child: rows[i]),
        ],
      ],
    );
  }
}

class _CategoriesHeader extends StatelessWidget {
  const _CategoriesHeader({required this.count});

  final int? count;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    return EditorialHeading(
      eyebrow: l10n.categoriesEyebrow,
      title: l10n.categoriesTitle,
      lead: l10n.categoriesProposedNote,
      large: true,
      trailing: count == null
          ? null
          : GlassContainer(
              key: const ValueKey('categories-summary'),
              material: GlassMaterial.crystal,
              edgeColor: colors.accentGold.withValues(alpha: 0.45),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              borderRadius: BorderRadius.circular(AppRadii.pill),
              child: Text(l10n.categoriesSummary(count!), style: Theme.of(context).textTheme.titleSmall),
            ),
    );
  }
}

class _CategoriesLoading extends StatelessWidget {
  const _CategoriesLoading();

  @override
  Widget build(BuildContext context) {
    final bool mobile = WindowClass.of(context).isMobile;
    Widget block() => const GlassCard(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlassSkeleton(width: 40, height: 24),
              SizedBox(height: AppSpacing.lg),
              GlassSkeleton(width: 220, height: 28),
              SizedBox(height: AppSpacing.lg),
              GlassSkeleton(height: 140, radius: AppRadii.lg),
            ],
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _CategoriesHeader(count: null),
        const SizedBox(height: AppSpacing.xxl),
        GlassSkeletonGroup(
          child: mobile
              ? Column(children: [block(), const SizedBox(height: AppSpacing.md), block()])
              : Row(
                  children: [
                    Expanded(flex: 3, child: block()),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(flex: 2, child: block()),
                  ],
                ),
        ),
      ],
    );
  }
}
