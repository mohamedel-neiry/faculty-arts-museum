import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../models/museum_collection.dart';
import '../../../routing/app_routes.dart';
import '../../../services/collection_search.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/glass_theme.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/collection/source_text.dart';
import '../../../widgets/glass/glass_card.dart';
import '../../public/widgets/public_page.dart';
import 'home_data.dart';

/// "Browse by museum": the holding museums computed from the artifacts,
/// with their counts, each opening the collection filtered to it. Names
/// stay exactly as written in the catalogue.
class HomeMuseums extends StatelessWidget {
  const HomeMuseums({super.key, required this.collection});

  final MuseumCollection collection;

  /// Tile height: room for the count, a two-line name and the city, grown
  /// with the reader's text size (as the category tiles do).
  static double tileHeight(BuildContext context) {
    final double textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    return 148 + (textScale - 1) * 110;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WindowClass window = WindowClass.of(context);
    final List<MuseumHolding> holdings = museumHoldings(collection);
    final double gap = window.isWide ? AppSpacing.lg : AppSpacing.md;

    final Widget body;
    if (window.isMobile) {
      body = SizedBox(
        height: tileHeight(context),
        child: ListView.separated(
          key: const ValueKey('home-museums-strip'),
          scrollDirection: Axis.horizontal,
          itemCount: holdings.length,
          separatorBuilder: (context, index) => SizedBox(width: gap),
          itemBuilder: (context, index) => SizedBox(width: 248, child: _MuseumTile(holding: holdings[index])),
        ),
      );
    } else {
      final int columns = window.isWide ? 4 : 2;
      body = LayoutBuilder(
        builder: (context, constraints) {
          final double width = (constraints.maxWidth - gap * (columns - 1)) / columns;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final MuseumHolding h in holdings)
                SizedBox(
                  width: width,
                  child: _MuseumTile(holding: h),
                ),
            ],
          );
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EditorialHeading(eyebrow: l10n.homeMuseumsEyebrow, title: l10n.homeMuseumsTitle, lead: l10n.homeMuseumsLead),
        SizedBox(height: window.isMobile ? AppSpacing.lg : AppSpacing.xl),
        body,
      ],
    );
  }
}

class _MuseumTile extends StatelessWidget {
  const _MuseumTile({required this.holding});

  final MuseumHolding holding;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String count = l10n.artifactCount(holding.count);
    final City? city = holding.city;
    return GlassCard(
      key: ValueKey('home-museum-${holding.museum.id}'),
      level: GlassLevel.subtle,
      padding: const EdgeInsets.all(AppSpacing.md),
      semanticLabel: '${holding.museum.nameAr}${city == null ? '' : '، ${city.nameAr}'}، $count',
      excludeChildSemantics: true,
      onTap: () =>
          context.goNamed(AppRoute.collection.name, queryParameters: {CollectionQuery.museumParam: holding.museum.id}),
      child: SizedBox(
        height: HomeMuseums.tileHeight(context) - AppSpacing.md * 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.account_balance_outlined, size: 18, color: colors.accentGold),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    count,
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(color: colors.mutedText),
                  ),
                ),
              ],
            ),
            const Spacer(),
            SourceText(
              holding.museum.nameAr,
              display: true,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (city != null)
              SourceText(
                city.nameAr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText),
              ),
          ],
        ),
      ),
    );
  }
}
