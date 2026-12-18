import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../models/met_artwork.dart';
import '../../providers/explore_providers.dart';
import '../../routing/app_routes.dart';
import '../../theme/app_tokens.dart';
import '../../theme/museum_colors.dart';
import '../../widgets/glass/glass_button.dart';
import '../../widgets/glass/glass_loading_indicator.dart';
import '../../widgets/glass/glass_search_field.dart';
import '../../widgets/glass/glass_states.dart';
import '../public/widgets/public_page.dart';
import 'widgets/explore_feedback.dart';
import 'widgets/met_artwork_card.dart';

/// "Explore more": Egyptian objects of The Metropolitan Museum of Art, loaded
/// with dio from its public API, a page at a time as the visitor scrolls.
///
/// Kept apart from the faculty museum's catalogue: nothing here is stored
/// with the museum's artifacts, and a failed request never affects them.
class ExploreScreen extends ConsumerWidget {
  const ExploreScreen({super.key});

  /// How close to the end of the list (in pixels) the next page is asked for.
  static const double loadMoreDistance = 600;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ExploreState state = ref.watch(exploreProvider);
    final ExploreNotifier explore = ref.read(exploreProvider.notifier);
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final double width = MediaQuery.sizeOf(context).width;
    final double side = math.max(
      AppSpacing.pagePadding(WindowClass.of(context)),
      (width - AppBreakpoints.maxContentWidth) / 2,
    );
    final EdgeInsets horizontal = EdgeInsets.symmetric(horizontal: side);

    Widget box(Widget child, {double bottom = 0}) => SliverPadding(
      padding: horizontal.copyWith(bottom: bottom),
      sliver: SliverToBoxAdapter(child: child),
    );

    final List<Widget> results;
    if (state.isLoading) {
      results = [box(const _FirstPageLoading(key: ValueKey('explore-loading')))];
    } else if (state.failure case final failure?) {
      results = [box(ExploreFailureView(failure: failure, onRetry: explore.retry))];
    } else if (state.isEmpty) {
      results = [box(_EmptyResults(query: state.query))];
    } else {
      results = [
        SliverPadding(
          padding: horizontal,
          sliver: _ArtworkGrid(artworks: state.artworks),
        ),
        box(
          _ListEnd(state: state, onLoadMore: explore.loadMore, onRetry: explore.retry),
          bottom: AppSpacing.lg,
        ),
      ];
    }

    return BackdropGroup(
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < loadMoreDistance) explore.loadMore();
          return false;
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: SizedBox(height: safe.top + AppSpacing.xl)),
            box(_Header(state: state, onSearch: explore.search), bottom: AppSpacing.xl),
            ...results,
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxxl)),
            SliverToBoxAdapter(child: MuseumFooter(bottomInset: safe.bottom)),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.state, required this.onSearch});

  final ExploreState state;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool showCount = !state.isLoading && state.failure == null && state.artworks.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EditorialHeading(eyebrow: l10n.exploreEyebrow, title: l10n.exploreTitle, lead: l10n.exploreLead),
        const SizedBox(height: AppSpacing.lg),
        const ExternalSourceNotice(),
        const SizedBox(height: AppSpacing.lg),
        _SearchBox(initialQuery: state.query, onSearch: onSearch),
        if (showCount) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.exploreResultsCount(state.artworks.length, state.total),
            key: const ValueKey('explore-count'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: MuseumColors.of(context).mutedText),
          ),
        ],
      ],
    );
  }
}

/// The search field. It owns its controller, starting from the search
/// already shown (when the visitor comes back to the page), and searches
/// when the visitor submits.
class _SearchBox extends StatefulWidget {
  const _SearchBox({required this.initialQuery, required this.onSearch});

  final String initialQuery;
  final ValueChanged<String> onSearch;

  @override
  State<_SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<_SearchBox> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialQuery);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassSearchField(
      key: const ValueKey('explore-search'),
      controller: _controller,
      hintText: AppLocalizations.of(context).exploreSearchHint,
      onSubmitted: widget.onSearch,
    );
  }
}

/// The loaded objects, in as many columns as the width allows.
class _ArtworkGrid extends StatelessWidget {
  const _ArtworkGrid({required this.artworks});

  final List<MetArtwork> artworks;

  /// Height of a card's text below its photograph, before text scaling.
  static const double _textHeight = 120;

  @override
  Widget build(BuildContext context) {
    final double textScale = MediaQuery.textScalerOf(context).scale(1);
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.crossAxisExtent;
        final int columns = (width / 300).ceil().clamp(1, 4);
        final double tileWidth = (width - AppSpacing.lg * (columns - 1)) / columns;
        return SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: AppSpacing.lg,
            crossAxisSpacing: AppSpacing.lg,
            mainAxisExtent: tileWidth * 0.75 + _textHeight * textScale,
          ),
          itemCount: artworks.length,
          itemBuilder: (context, index) {
            final MetArtwork artwork = artworks[index];
            return MetArtworkCard(
              artwork: artwork,
              onTap: () => context.pushNamed(
                AppRoute.exploreArtwork.name,
                pathParameters: {AppRoute.objectIdParam: '${artwork.id}'},
                extra: artwork,
              ),
            );
          },
        );
      },
    );
  }
}

class _FirstPageLoading extends StatelessWidget {
  const _FirstPageLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
      child: Center(
        child: GlassLoadingIndicator(size: 40, semanticsLabel: AppLocalizations.of(context).exploreLoading),
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GlassEmptyState(
      key: const ValueKey('explore-empty'),
      icon: Icons.search_off,
      title: l10n.exploreEmptyTitle,
      message: query.isEmpty ? l10n.exploreEmptyAllBody : l10n.exploreEmptyBody(query),
    );
  }
}

/// Below the grid: the next page loading, its failure with Retry, a "Load
/// more" button (also for keyboard and screen-reader users, who may not
/// scroll), or the end of the results.
class _ListEnd extends StatelessWidget {
  const _ListEnd({required this.state, required this.onLoadMore, required this.onRetry});

  final ExploreState state;
  final VoidCallback onLoadMore;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Widget child;
    if (state.isLoadingMore) {
      child = const GlassLoadingIndicator(key: ValueKey('explore-loading-more'));
    } else if (state.loadMoreFailure case final failure?) {
      child = ExploreFailureView(failure: failure, onRetry: onRetry);
    } else if (state.hasMore) {
      child = GlassButton(
        key: const ValueKey('explore-load-more'),
        label: l10n.exploreLoadMore,
        icon: Icons.expand_more,
        variant: GlassButtonVariant.secondary,
        onPressed: onLoadMore,
      );
    } else {
      child = Text(
        l10n.exploreEndOfResults,
        key: const ValueKey('explore-end'),
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: MuseumColors.of(context).mutedText),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Center(child: child),
    );
  }
}
