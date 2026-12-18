import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/network/api_failure.dart';
import '../../localization/generated/app_localizations.dart';
import '../../models/met_artwork.dart';
import '../../providers/explore_providers.dart';
import '../../routing/app_routes.dart';
import '../../theme/app_tokens.dart';
import '../../theme/museum_colors.dart';
import '../../widgets/glass/glass_icon_button.dart';
import '../../widgets/glass/glass_loading_indicator.dart';
import '../public/widgets/public_page.dart';
import 'widgets/explore_feedback.dart';
import 'widgets/met_image.dart';

/// One Met object: its photographs and catalogue details, labelled as
/// external content.
///
/// Opened from the Explore list, the object arrives as [initial] and shows
/// at once with no request. Opened from an address (`/explore/545821`), it
/// is fetched by [objectId] through [metArtworkProvider].
class ExploreArtworkScreen extends ConsumerWidget {
  const ExploreArtworkScreen({super.key, required this.objectId, this.initial});

  final int objectId;
  final MetArtwork? initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MetArtwork? passed = initial;
    final AsyncValue<MetArtwork> artwork = passed != null
        ? AsyncValue.data(passed)
        : ref.watch(metArtworkProvider(objectId));
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final double width = MediaQuery.sizeOf(context).width;
    final double side = math.max(
      AppSpacing.pagePadding(WindowClass.of(context)),
      (width - AppBreakpoints.maxContentWidth) / 2,
    );

    final Widget body = artwork.when(
      data: (artwork) => _ArtworkDetails(artwork: artwork),
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
        child: Center(child: GlassLoadingIndicator(key: ValueKey('explore-artwork-loading'), size: 40)),
      ),
      error: (error, _) => ExploreFailureView(
        failure: error is ApiFailure ? error : const ApiFailure(ApiFailureKind.unexpected),
        onRetry: () => ref.invalidate(metArtworkProvider(objectId)),
      ),
    );

    return BackdropGroup(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: SizedBox(height: safe.top + AppSpacing.lg)),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: side),
            sliver: SliverList.list(
              children: [
                const _BackRow(),
                const SizedBox(height: AppSpacing.lg),
                body,
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxxl)),
          SliverToBoxAdapter(child: MuseumFooter(bottomInset: safe.bottom)),
        ],
      ),
    );
  }
}

class _BackRow extends StatelessWidget {
  const _BackRow();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      children: [
        GlassIconButton(
          key: const ValueKey('explore-artwork-back'),
          icon: Icons.arrow_back,
          tooltip: l10n.exploreBackToList,
          onPressed: () => context.canPop() ? context.pop() : context.goNamed(AppRoute.explore.name),
        ),
        const SizedBox(width: AppSpacing.smd),
        Expanded(
          child: Text(
            l10n.exploreTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: MuseumColors.of(context).mutedText),
          ),
        ),
      ],
    );
  }
}

/// Photographs beside the details on wide windows, above them on narrow ones.
class _ArtworkDetails extends StatelessWidget {
  const _ArtworkDetails({required this.artwork});

  final MetArtwork artwork;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final Widget photographs = _Photographs(key: ValueKey('photos-${artwork.id}'), urls: artwork.allImageUrls);
        final Widget facts = _Facts(artwork: artwork);
        if (constraints.maxWidth < 840) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [photographs, const SizedBox(height: AppSpacing.xl), facts],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 6, child: photographs),
            const SizedBox(width: AppSpacing.xl),
            Expanded(flex: 5, child: facts),
          ],
        );
      },
    );
  }
}

/// The selected photograph and, when there are several, a strip of
/// thumbnails to choose from. The selection is this view's own state.
class _Photographs extends StatefulWidget {
  const _Photographs({super.key, required this.urls});

  final List<String> urls;

  @override
  State<_Photographs> createState() => _PhotographsState();
}

class _PhotographsState extends State<_Photographs> {
  int _selected = 0;

  static const double _thumbnailSize = 72;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> urls = widget.urls;
    final String shown = urls.isEmpty ? '' : urls[_selected];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.lg),
            child: MetImage(key: ValueKey(shown), url: shown, fit: BoxFit.contain),
          ),
        ),
        if (urls.length > 1) ...[
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: _thumbnailSize,
            child: ListView.builder(
              key: const ValueKey('explore-photo-strip'),
              scrollDirection: Axis.horizontal,
              itemCount: urls.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                child: _Thumbnail(
                  url: urls[index],
                  size: _thumbnailSize,
                  selected: index == _selected,
                  label: l10n.exploreShowPhotograph(index + 1, urls.length),
                  onTap: () => setState(() => _selected = index),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    required this.url,
    required this.size,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final String url;
  final double size;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MuseumColors colors = MuseumColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: Container(
          width: size,
          height: size,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(color: selected ? colors.accentGold : colors.hairline, width: selected ? 2 : 1),
          ),
          child: MetImage(url: url),
        ),
      ),
    );
  }
}

/// Title, the external-source notice and every detail the Met publishes
/// for the object; empty details are left out.
class _Facts extends StatelessWidget {
  const _Facts({required this.artwork});

  final MetArtwork artwork;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final List<(String, String)> facts = [
      (l10n.exploreFieldObjectName, artwork.objectName),
      (l10n.exploreFieldDate, artwork.date),
      (l10n.exploreFieldPeriod, artwork.period),
      (l10n.exploreFieldDynasty, artwork.dynasty),
      (l10n.exploreFieldMedium, artwork.medium),
      (l10n.exploreFieldDimensions, artwork.dimensions),
      (l10n.exploreFieldFindspot, artwork.findspot),
      (l10n.exploreFieldCredit, artwork.creditLine),
      (l10n.exploreFieldAccession, artwork.accessionNumber),
      (l10n.exploreFieldSourcePage, artwork.objectUrl),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          artwork.displayTitle.isNotEmpty ? artwork.displayTitle : l10n.exploreUntitled,
          key: const ValueKey('explore-artwork-title'),
          textDirection: TextDirection.ltr,
          style: theme.textTheme.headlineSmall,
        ),
        if (artwork.isPublicDomain) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.explorePublicDomain,
            style: theme.textTheme.labelMedium?.copyWith(color: MuseumColors.of(context).accentGold),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        const ExternalSourceNotice(),
        const SizedBox(height: AppSpacing.lg),
        for (final (String label, String value) in facts)
          if (value.isNotEmpty) _Fact(label: label, value: value),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelMedium?.copyWith(color: MuseumColors.of(context).mutedText)),
          const SizedBox(height: AppSpacing.xxs),
          SelectableText(value, textDirection: TextDirection.ltr, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}
