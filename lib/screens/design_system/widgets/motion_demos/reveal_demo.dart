import 'package:material_ui/material_ui.dart';

import '../../../../localization/generated/app_localizations.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../theme/app_typography.dart';
import '../../../../theme/glass_theme.dart';
import '../../../../theme/museum_colors.dart';
import '../../../../widgets/glass/glass_container.dart';
import '../../../../widgets/motion/reveal_on_scroll.dart';
import '../ds_page.dart';

/// Four sample cards, each wrapped in [RevealOnScroll]: they enter (with a
/// short stagger) the first time they scroll into view.
class RevealDemo extends StatelessWidget {
  const RevealDemo({super.key});

  static const int cardCount = 4;

  /// Key of the [RevealOnScroll] around the card at [index].
  static ValueKey<String> cardKey(int index) => ValueKey('motion-reveal-$index');

  @override
  Widget build(BuildContext context) {
    return DsGrid(
      minChildWidth: 200,
      children: [
        for (int i = 0; i < cardCount; i++)
          RevealOnScroll(key: cardKey(i), index: i, child: _RevealCard(number: i + 1)),
      ],
    );
  }
}

class _RevealCard extends StatelessWidget {
  const _RevealCard({required this.number});

  final int number;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return GlassContainer(
      level: GlassLevel.subtle,
      borderRadius: BorderRadius.circular(AppRadii.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      constraints: const BoxConstraints(minHeight: 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Text(
              number.toString().padLeft(2, '0'),
              style: AppTypography.tabular(AppTypography.eyebrow(context)),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(AppLocalizations.of(context).revealCard(number), style: text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: AppSpacing.xl,
            height: 1,
            child: ColoredBox(color: MuseumColors.of(context).hairline),
          ),
        ],
      ),
    );
  }
}
