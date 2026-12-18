import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../models/artifact.dart';
import '../../models/museum_collection.dart';
import '../../providers/collection_providers.dart';
import '../../routing/app_routes.dart';
import '../../services/collection_search.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_typography.dart';
import '../../theme/experience/experience_profile.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import '../../widgets/collection/collection_view.dart';
import '../../widgets/glass/glass_button.dart';
import '../../widgets/glass/glass_card.dart';
import '../../widgets/glass/glass_container.dart';
import '../../widgets/glass/glass_states.dart';
import '../../widgets/motion/entrance.dart';
import '../public/widgets/public_page.dart';
import 'widgets/collection_chips.dart';
import 'widgets/collection_facets.dart';
import 'widgets/collection_results.dart';
import 'widgets/collection_toolbar.dart';
import 'widgets/filter_panel.dart';

/// The collection page (spec §11, §8.3 advanced search): search over names,
/// descriptions and the other catalogue fields (with a scope), filters for
/// the metadata the catalogue holds, sort, removable active-filter chips,
/// clear all, grid or list.
///
/// Filters sit in a persistent glass sidebar on wide windows in Explore mode
/// ([ExperienceProfile.showFilterSidebar]), inline in the toolbar on other
/// wide windows, and in a sheet on mobile and tablet.
///
/// The URL is the source of truth (`/collection?category=deities&q=...`):
/// every change navigates to the new location, and the route's [query] is
/// copied into [collectionQueryProvider]. A URL without `sort` keeps the
/// sort order the visitor chose last (remembered in the browser).
class CollectionScreen extends ConsumerStatefulWidget {
  const CollectionScreen({super.key, this.query = const CollectionQuery()});

  /// The view requested by the URL (search text, filters, sort).
  final CollectionQuery query;

  @override
  ConsumerState<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends ConsumerState<CollectionScreen> {
  static const Duration _debounce = Duration(milliseconds: 250);

  late final TextEditingController _search = TextEditingController(text: widget.query.text);
  Timer? _searchTimer;

  MuseumCollection? _resultsData;
  CollectionQuery? _resultsQuery;
  List<Artifact> _resultsCache = const [];

  MuseumCollection? _facetsData;
  Locale? _facetsLocale;
  CollectionFacets? _facetsCache;

  @override
  void initState() {
    super.initState();
    _scheduleProviderSync();
  }

  @override
  void didUpdateWidget(CollectionScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query == widget.query) return;
    // Back/forward or a link changed the URL: show its text unless the
    // visitor is in the middle of typing.
    final bool typing = _searchTimer?.isActive ?? false;
    if (!typing && _search.text.trim() != widget.query.text.trim()) {
      _search.text = widget.query.text;
    }
    _scheduleProviderSync();
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// The URL's query; its sort falls back to the remembered sort when the
  /// URL does not name one (catalogue order is the URL default).
  CollectionQuery _effective(CollectionSort remembered) =>
      widget.query.sort == CollectionSort.catalogue ? widget.query.copyWith(sort: remembered) : widget.query;

  CollectionQuery get _current => _effective(ref.read(collectionQueryProvider).sort);

  void _scheduleProviderSync() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final CollectionQuery current = ref.read(collectionQueryProvider);
      final CollectionQuery effective = _effective(current.sort);
      if (current != effective) ref.read(collectionQueryProvider.notifier).set(effective);
    });
  }

  /// Applies [query]: remembers it and moves the URL to its location.
  ///
  /// A filter, sort or category change adds a history entry (Back undoes
  /// it); typing ([typing]) replaces the current entry, so Back does not
  /// replay partial words. A late debounced update is dropped once an
  /// artifact has been opened on top of this page: go() would close it.
  void _apply(CollectionQuery query, {bool typing = false}) {
    if (!mounted) return;
    _searchTimer?.cancel();
    if (typing && !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    ref.read(collectionQueryProvider.notifier).set(query);
    final String location = context.namedLocation(AppRoute.collection.name, queryParameters: query.toQueryParameters());
    if (typing) {
      Router.neglect(context, () => context.go(location));
    } else {
      context.go(location);
    }
  }

  void _onSearchChanged(String text) {
    _searchTimer?.cancel();
    _searchTimer = Timer(_debounce, () => _apply(_current.copyWith(text: text), typing: true));
  }

  void _onQueryChanged(CollectionQuery query) {
    if (query.text.trim() != _search.text.trim()) _search.text = query.text;
    _apply(query);
  }

  void _clearAll() {
    _search.clear();
    _apply(_current.cleared());
  }

  /// Empty state: removes the filters, keeps the search text.
  void _keepTextOnly() => _apply(_current.withoutFacets());

  /// Empty state: searches every field again.
  void _searchAllFields() => _apply(_current.copyWith(scope: SearchScope.all));

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<MuseumCollection> collection = ref.watch(collectionProvider);
    final CollectionSort remembered = ref.watch(collectionQueryProvider.select((q) => q.sort));
    final CollectionLayout layout = ref.watch(collectionLayoutProvider);
    final bool sidebarMode = ref.watch(experienceProfileProvider.select((p) => p.showFilterSidebar));
    final CollectionQuery query = _effective(remembered);
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final double width = MediaQuery.sizeOf(context).width;
    final WindowClass window = WindowClass.of(context);
    final bool sidebar = sidebarMode && window.isWide;
    final double pagePadding = AppSpacing.pagePadding(window);
    // Explore's sidebar gets a little more room than the editorial page width.
    final double maxWidth = sidebar ? _sidebarMaxContentWidth : AppBreakpoints.maxContentWidth;
    final double side = math.max(pagePadding, (width - maxWidth) / 2);
    final EdgeInsets horizontal = EdgeInsets.symmetric(horizontal: side);
    final Widget placeholderHeader = _BoxSliver(
      padding: horizontal.copyWith(bottom: AppSpacing.xl),
      child: const Entrance(child: _Header(count: null, total: null)),
    );

    final List<Widget> body = collection.when(
      loading: () => [
        placeholderHeader,
        SliverPadding(padding: horizontal, sliver: const ArtifactGridSkeletonSliver()),
      ],
      error: (error, _) => [
        placeholderHeader,
        _BoxSliver(
          padding: horizontal,
          child: CollectionError(error: error, onRetry: () => ref.invalidate(collectionProvider)),
        ),
      ],
      data: (data) => _dataSlivers(
        data,
        l10n: l10n,
        query: query,
        layout: layout,
        sidebar: sidebar,
        horizontal: horizontal,
      ),
    );

    return _CollectionScrollView(safe: safe, body: body);
  }

  /// Caches the last computed search results, keyed by the collection
  /// instance and the query, so a rebuild that changes neither (a layout or
  /// window-size change, for instance) doesn't redo the search/sort pass.
  List<Artifact> _searchResults(MuseumCollection data, CollectionQuery query) {
    if (identical(_resultsData, data) && _resultsQuery == query) return _resultsCache;
    _resultsData = data;
    _resultsQuery = query;
    return _resultsCache = CollectionSearch.apply(data, query);
  }

  /// Caches the last computed facets, keyed by the collection instance and
  /// the current locale, so a rebuild that changes neither doesn't redo the
  /// per-facet counting passes.
  CollectionFacets _facetsOf(MuseumCollection data, AppLocalizations l10n) {
    final Locale locale = Localizations.localeOf(context);
    if (identical(_facetsData, data) && _facetsLocale == locale) return _facetsCache!;
    _facetsData = data;
    _facetsLocale = locale;
    return _facetsCache = CollectionFacets.of(data, l10n);
  }

  /// Header, toolbar, category chips or filter sidebar, and the results.
  List<Widget> _dataSlivers(
    MuseumCollection data, {
    required AppLocalizations l10n,
    required CollectionQuery query,
    required CollectionLayout layout,
    required bool sidebar,
    required EdgeInsets horizontal,
  }) {
    final CollectionFacets facets = _facetsOf(data, l10n);
    final List<Artifact> results = _searchResults(data, query);
    final List<Widget> resultSlivers = _resultSlivers(
      data,
      facets: facets,
      results: results,
      l10n: l10n,
      query: query,
      layout: layout,
      sidebar: sidebar,
      horizontal: horizontal,
    );

    return [
      _BoxSliver(
        padding: horizontal.copyWith(bottom: AppSpacing.xl),
        child: Entrance(
          child: _Header(count: results.length, total: query.hasFilters ? facets.total : null),
        ),
      ),
      _BoxSliver(
        padding: horizontal.copyWith(bottom: AppSpacing.lg),
        child: Entrance(
          index: 1,
          child: CollectionToolbar(
            collection: data,
            facets: facets,
            query: query,
            searchController: _search,
            onSearchChanged: _onSearchChanged,
            onQueryChanged: _onQueryChanged,
            showFilters: !sidebar,
          ),
        ),
      ),
      if (!sidebar)
        _BoxSliver(
          padding: horizontal.copyWith(bottom: AppSpacing.lg),
          child: Entrance(
            index: 2,
            child: CategoryChipsRow(
              facets: facets,
              selected: query.categoryKey,
              onSelected: (key) => _onQueryChanged(query.copyWith(categoryKey: () => key)),
            ),
          ),
        ),
      if (sidebar)
        _SidebarLayout(
          padding: horizontal,
          sidebar: Entrance(
            index: 2,
            child: _FilterSidebar(facets: facets, query: query, onChanged: _onQueryChanged, onClearAll: _clearAll),
          ),
          results: resultSlivers,
        )
      else
        ...resultSlivers,
    ];
  }

  /// Notices, the results heading, and the results or the empty state.
  List<Widget> _resultSlivers(
    MuseumCollection data, {
    required CollectionFacets facets,
    required List<Artifact> results,
    required AppLocalizations l10n,
    required CollectionQuery query,
    required CollectionLayout layout,
    required bool sidebar,
    required EdgeInsets horizontal,
  }) {
    final List<ActiveFilter> active = activeFiltersOf(
      l10n: l10n,
      facets: facets,
      query: query,
      onChanged: _onQueryChanged,
    );
    final bool english = Localizations.localeOf(context).languageCode == 'en';
    final bool undatedLast =
        (query.sort == CollectionSort.oldest || query.sort == CollectionSort.newest) &&
        results.any((a) => a.derived.sortYear == null);

    // Boxes inside the results column of the sidebar layout get no page padding.
    Widget place(Widget child, {double bottom = 0}) => _BoxSliver(
      padding: sidebar ? EdgeInsets.only(bottom: bottom) : horizontal.copyWith(bottom: bottom),
      child: child,
    );

    return [
      if (active.isNotEmpty)
        place(
          ActiveFiltersBar(filters: active, onClearAll: _clearAll),
          bottom: AppSpacing.lg,
        ),
      if (english && results.isNotEmpty) place(const EnglishNotice(), bottom: AppSpacing.lg),
      if (undatedLast) place(_Note(text: l10n.collectionUndatedLast), bottom: AppSpacing.md),
      place(Semantics(header: true, label: l10n.collectionResultsHeading, child: const SizedBox.shrink())),
      if (results.isEmpty)
        place(
          _EmptyResults(
            query: query,
            onClearAll: _clearAll,
            onKeepText: _keepTextOnly,
            onSearchAllFields: _searchAllFields,
          ),
        )
      else
        sidebar
            ? _resultsSliver(layout, results, data)
            : SliverPadding(padding: horizontal, sliver: _resultsSliver(layout, results, data)),
    ];
  }

  static const double _sidebarWidth = 300;
  static const double _sidebarMaxContentWidth = 1360;

  Widget _resultsSliver(CollectionLayout layout, List<Artifact> results, MuseumCollection data) =>
      layout == CollectionLayout.grid
      ? ArtifactGridSliver(artifacts: results, collection: data)
      : ArtifactListSliver(artifacts: results, collection: data);
}

/// A box widget placed in the scroll view as a padded sliver.
class _BoxSliver extends StatelessWidget {
  const _BoxSliver({required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: padding,
      sliver: SliverToBoxAdapter(child: child),
    );
  }
}

/// The scrolling page: top inset, the page's slivers, then the footer.
class _CollectionScrollView extends StatelessWidget {
  const _CollectionScrollView({required this.safe, required this.body});

  final EdgeInsets safe;
  final List<Widget> body;

  @override
  Widget build(BuildContext context) {
    return BackdropGroup(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: SizedBox(height: safe.top + AppSpacing.xl)),
          ...body,
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxxl)),
          SliverToBoxAdapter(child: MuseumFooter(bottomInset: safe.bottom)),
        ],
      ),
    );
  }
}

/// The wide Explore layout: the filter sidebar beside the results column.
class _SidebarLayout extends StatelessWidget {
  const _SidebarLayout({required this.padding, required this.sidebar, required this.results});

  final EdgeInsets padding;
  final Widget sidebar;
  final List<Widget> results;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: padding,
      sliver: SliverCrossAxisGroup(
        slivers: [
          SliverConstrainedCrossAxis(
            maxExtent: _CollectionScreenState._sidebarWidth,
            sliver: SliverToBoxAdapter(child: sidebar),
          ),
          const SliverConstrainedCrossAxis(
            maxExtent: AppSpacing.xl,
            sliver: SliverToBoxAdapter(child: SizedBox.shrink()),
          ),
          SliverCrossAxisExpanded(flex: 1, sliver: SliverMainAxisGroup(slivers: results)),
        ],
      ),
    );
  }
}

/// The persistent filter panel of wide Explore layouts: every filter and the
/// sort order as pills, applied at once.
class _FilterSidebar extends StatelessWidget {
  const _FilterSidebar({required this.facets, required this.query, required this.onChanged, required this.onClearAll});

  final CollectionFacets facets;
  final CollectionQuery query;
  final ValueChanged<CollectionQuery> onChanged;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int active = CollectionFacets.activeCount(query);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.collectionFiltersSheetTitle,
      child: GlassContainer(
        key: const ValueKey('collection-filter-sidebar'),
        material: GlassMaterial.liquid,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(Icons.tune, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(l10n.srchSidebarTitle, style: theme.textTheme.titleMedium),
                  ),
                ),
                Text(
                  l10n.srchSidebarActive(active),
                  style: theme.textTheme.labelMedium?.copyWith(color: colors.mutedText),
                ),
              ],
            ),
            if (query.hasFilters) ...[
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const ValueKey('sidebar-clear-all'),
                  style: TextButton.styleFrom(minimumSize: const Size(0, AppTargets.minTouch)),
                  onPressed: onClearAll,
                  icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                  label: Text(l10n.collectionClearAll),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Divider(height: 1, color: colors.hairline),
            const SizedBox(height: AppSpacing.lg),
            CollectionFilterPanel(keyPrefix: 'sidebar', facets: facets, query: query, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

/// No results: says why, and offers the way out that fits the view —
/// widening the search scope, keeping the search without the filters, or
/// clearing everything. A Latin-script query also learns that the catalogue
/// texts are Arabic.
class _EmptyResults extends StatelessWidget {
  const _EmptyResults({
    required this.query,
    required this.onClearAll,
    required this.onKeepText,
    required this.onSearchAllFields,
  });

  final CollectionQuery query;
  final VoidCallback onClearAll;
  final VoidCallback onKeepText;
  final VoidCallback onSearchAllFields;

  static final RegExp _latin = RegExp('[A-Za-z]');
  static final RegExp _arabic = RegExp('[\u0600-\u06FF]');

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final String text = query.text.trim();
    final bool latinOnly = _latin.hasMatch(text) && !_arabic.hasMatch(text);
    final bool narrowedScope = query.hasText && query.scope != SearchScope.all;
    final bool textAndFilters = query.hasText && query.hasFacets;
    return GlassCard(
      key: const ValueKey('collection-empty'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl, horizontal: AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlassEmptyState(
            icon: Icons.search_off_outlined,
            title: l10n.collectionEmptyTitle,
            message: textAndFilters ? l10n.srchEmptyFilters : l10n.collectionEmptyBody,
          ),
          if (latinOnly) ...[
            const SizedBox(height: AppSpacing.md),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Text(
                l10n.srchEmptyArabicNote,
                key: const ValueKey('collection-empty-arabic-note'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: colors.mutedText),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.smd,
            runSpacing: AppSpacing.smd,
            children: [
              if (narrowedScope)
                GlassButton(
                  key: const ValueKey('empty-search-all-fields'),
                  label: l10n.srchEmptyAllFields,
                  icon: Icons.travel_explore,
                  onPressed: onSearchAllFields,
                ),
              if (textAndFilters)
                GlassButton(
                  key: const ValueKey('empty-keep-text'),
                  label: l10n.srchEmptyKeepText,
                  icon: Icons.filter_alt_off_outlined,
                  variant: narrowedScope ? GlassButtonVariant.secondary : GlassButtonVariant.primary,
                  onPressed: onKeepText,
                ),
              GlassButton(
                key: const ValueKey('empty-clear-filters'),
                label: l10n.collectionClearFilters,
                icon: Icons.restart_alt,
                variant: GlassButtonVariant.secondary,
                onPressed: onClearAll,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Eyebrow, title, lead and the live result count.
class _Header extends StatelessWidget {
  const _Header({required this.count, required this.total});

  /// Null while loading.
  final int? count;

  /// The size of the whole collection, shown when filters are active.
  final int? total;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Widget? counter = count == null
        ? null
        : Semantics(
            liveRegion: true,
            container: true,
            child: Container(
              key: const ValueKey('collection-count'),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              decoration: BoxDecoration(
                color: colors.accentGold.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppRadii.pill),
                border: Border.all(color: colors.accentGold.withValues(alpha: 0.45)),
              ),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: l10n.artifactCount(count!),
                      style: AppTypography.withWeight(theme.textTheme.titleSmall!, FontWeight.w600),
                    ),
                    if (total != null)
                      TextSpan(
                        text: '  ${l10n.collectionOutOfTotal(total!)}',
                        style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText),
                      ),
                  ],
                ),
              ),
            ),
          );
    return EditorialHeading(
      eyebrow: l10n.collectionEyebrow,
      title: l10n.collectionTitle,
      lead: l10n.collectionLead,
      large: true,
      trailing: counter,
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final MuseumColors colors = MuseumColors.of(context);
    return Row(
      children: [
        Icon(Icons.info_outline, size: 16, color: colors.accentGold),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.mutedText)),
        ),
      ],
    );
  }
}
