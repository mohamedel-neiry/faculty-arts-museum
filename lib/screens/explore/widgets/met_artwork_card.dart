import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../models/met_artwork.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/glass/glass_card.dart';
import 'met_image.dart';

/// One Met object in the Explore grid: photograph, title, date and dynasty.
/// The text is English as published by the source, so it is laid out left
/// to right in both interface languages.
class MetArtworkCard extends StatelessWidget {
  const MetArtworkCard({super.key, required this.artwork, required this.onTap});

  final MetArtwork artwork;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final String title = artwork.displayTitle.isNotEmpty ? artwork.displayTitle : l10n.exploreUntitled;
    final String subtitle = [artwork.date, artwork.dynasty].where((part) => part.isNotEmpty).join(' · ');
    return GlassCard(
      key: ValueKey('met-artwork-${artwork.id}'),
      padding: EdgeInsets.zero,
      onTap: onTap,
      semanticLabel: l10n.exploreOpenArtwork(title),
      excludeChildSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The grid gives every tile the same height; the photograph takes
          // what the text leaves, so larger text never overflows the tile.
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadii.lg)),
              child: MetImage(url: artwork.thumbnailUrl),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  textDirection: TextDirection.ltr,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    subtitle,
                    textDirection: TextDirection.ltr,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
