import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../localization/collection_labels.dart';
import '../../../localization/generated/app_localizations.dart';
import '../../../models/museum_collection.dart';
import '../../../routing/app_routes.dart';
import '../../../services/collection_search.dart';
import '../../../theme/app_motion.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/glass_theme.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/collection/collection_view.dart';
import '../../../widgets/collection/source_text.dart';
import '../../../widgets/glass/focus_ring.dart';
import '../../../widgets/glass/glass_button.dart';
import '../../../widgets/glass/glass_container.dart';
import '../../../widgets/glass/glass_search_field.dart';
import '../../public/widgets/public_page.dart';
import 'home_artifact_grid.dart';
import 'home_data.dart';

/// Explore home (Part 6.4): search first, then the proposed categories and
/// the holding museums as quick filters, then every artifact in a dense,
/// informative grid. Every number is computed from the loaded collection.
class HomeDiscovery extends StatefulWidget {
  const HomeDiscovery({super.key, required this.collection});

  final MuseumCollection collection;

  @override
  State<HomeDiscovery> createState() => _HomeDiscoveryState();
}

class _HomeDiscoveryState extends State<HomeDiscovery> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _submit(String text) {
    final String query = text.trim();
    context.goNamed(
      AppRoute.collection.name,
      queryParameters: {if (query.isNotEmpty) CollectionQuery.textParam: query},
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final WindowClass window = WindowClass.of(context);
    final MuseumCollection collection = widget.collection;
    final HomeStatistics stats = HomeStatistics.of(collection);
    final bool english = Localizations.localeOf(context).languageCode == 'en';

    final Widget searchPanel = GlassContainer(
      key: const ValueKey('home-discovery-search'),
      material: GlassMaterial.liquid,
      padding: EdgeInsets.all(window.isMobile ? AppSpacing.md : AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassSearchField(
            controller: _search,
            hintText: l10n.browseDiscoverSearchHint,
            onSubmitted: _submit,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.smd,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              GlassButton(
                key: const ValueKey('home-discovery-submit'),
                label: l10n.browseDiscoverSearchAction,
                icon: Icons.search,
                onPressed: () => _submit(_search.text),
              ),
              GlassButton(
                key: const ValueKey('home-discovery-advanced'),
                label: l10n.browseDiscoverAdvanced,
                icon: Icons.tune,
                variant: GlassButtonVariant.secondary,
                onPressed: () => context.goNamed(AppRoute.collection.name),
              ),
              Text(
                [
                  l10n.artifactCount(stats.artifacts),
                  '${stats.museums} ${l10n.homeStatMuseums(stats.museums)}',
                  '${stats.categories} ${l10n.homeStatCategories(stats.categories)}',
                ].join('  ·  '),
                key: const ValueKey('home-discovery-stats'),
                style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText),
              ),
            ],
          ),
        ],
      ),
    );

    final List<Widget> categoryChips = [
      for (final MuseumCategory c in collection.categories)
        _DiscoverChip(
          key: ValueKey('home-discover-category-${c.key}'),
          label: l10n.categoryName(c),
          count: collection.countInCategory(c.id),
          onTap: () =>
              context.goNamed(AppRoute.collection.name, queryParameters: {CollectionQuery.categoryParam: c.key}),
        ),
    ];
    final List<Widget> museumChips = [
      for (final MuseumHolding h in museumHoldings(collection))
        _DiscoverChip(
          key: ValueKey('home-discover-museum-${h.museum.id}'),
          label: h.museum.nameAr,
          source: true,
          count: h.count,
          onTap: () =>
              context.goNamed(AppRoute.collection.name, queryParameters: {CollectionQuery.museumParam: h.museum.id}),
        ),
    ];

    Widget group(String title, List<Widget> chips, {String? note}) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTypography.eyebrow(context)),
            if (note != null) ...[
              const SizedBox(height: AppSpacing.xxs),
              Text(note, style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText)),
            ],
            const SizedBox(height: AppSpacing.smd),
            Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: chips),
          ],
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EditorialHeading(eyebrow: l10n.browseDiscoverEyebrow, title: l10n.browseDiscoverTitle, large: true),
        SizedBox(height: window.isMobile ? AppSpacing.lg : AppSpacing.xl),
        searchPanel,
        const SizedBox(height: AppSpacing.xl),
        if (window.isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: group(l10n.browseDiscoverCategories, categoryChips, note: l10n.categoriesProposedNote)),
              const SizedBox(width: AppSpacing.xl),
              Expanded(child: group(l10n.browseDiscoverMuseums, museumChips)),
            ],
          )
        else ...[
          group(l10n.browseDiscoverCategories, categoryChips, note: l10n.categoriesProposedNote),
          const SizedBox(height: AppSpacing.lg),
          group(l10n.browseDiscoverMuseums, museumChips),
        ],
        SizedBox(height: window.isMobile ? AppSpacing.xl : AppSpacing.xxl),
        EditorialHeading(title: l10n.browseDiscoverAll, lead: l10n.artifactCount(collection.artifacts.length)),
        if (english) ...[const SizedBox(height: AppSpacing.md), const EnglishNotice()],
        const SizedBox(height: AppSpacing.lg),
        HomeArtifactGrid(
          key: const ValueKey('home-discovery-grid'),
          artifacts: collection.artifacts,
          collection: collection,
        ),
      ],
    );
  }
}

/// A quick-filter pill (crystal glass) with a count; at least 48 px tall.
class _DiscoverChip extends StatefulWidget {
  const _DiscoverChip({super.key, required this.label, required this.count, required this.onTap, this.source = false});

  final String label;
  final int count;
  final VoidCallback onTap;

  /// The label is an Arabic source value (shown as written).
  final bool source;

  @override
  State<_DiscoverChip> createState() => _DiscoverChipState();
}

class _DiscoverChipState extends State<_DiscoverChip> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final BorderRadius radius = BorderRadius.circular(AppRadii.pill);
    final TextStyle? style = theme.textTheme.labelLarge;
    return FocusRing(
      focused: _focused,
      borderRadius: radius,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: _hovered || _focused ? 1 : 0),
        duration: AppMotion.fast,
        builder: (context, t, child) => GlassContainer(
          material: GlassMaterial.crystal,
          emphasis: t,
          borderRadius: radius,
          child: child,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: widget.onTap,
            onHover: (v) => setState(() => _hovered = v),
            onFocusChange: (v) => setState(() => _focused = v),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppTargets.minTouch),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: widget.source
                          ? SourceText(widget.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: style)
                          : Text(widget.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '${widget.count}',
                      style: theme.textTheme.labelMedium?.copyWith(color: colors.accentGold),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
