import 'package:material_ui/material_ui.dart';

import '../../../../localization/generated/app_localizations.dart';
import '../../../../theme/app_motion.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../theme/app_typography.dart';
import '../../../../theme/glass_theme.dart';
import '../../../../theme/museum_colors.dart';
import '../../../../widgets/glass/glass_button.dart';
import '../../../../widgets/glass/glass_container.dart';
import '../../../../widgets/motion/entrance.dart';

/// Six glass tiles that enter one after another with [Entrance]. Each tile
/// shows its own delay, taken from [AppMotion.staggerDelay]. The replay
/// button rebuilds the tiles, so the stagger plays again.
class StaggeredEntranceDemo extends StatefulWidget {
  const StaggeredEntranceDemo({super.key});

  static const int tileCount = 6;

  static const ValueKey<String> replayKey = ValueKey('motion-entrance-replay');

  /// Key of the tile at [index] (its [Entrance] is a descendant).
  static ValueKey<String> tileKey(int index) => ValueKey('motion-entrance-tile-$index');

  @override
  State<StaggeredEntranceDemo> createState() => _StaggeredEntranceDemoState();
}

class _StaggeredEntranceDemoState extends State<StaggeredEntranceDemo> {
  int _run = 0;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final int columns = width >= 720 ? 6 : (width >= 400 ? 3 : 2);
            final double tileWidth = ((width - AppSpacing.smd * (columns - 1)) / columns).floorToDouble();
            return KeyedSubtree(
              key: ValueKey<int>(_run),
              child: Wrap(
                spacing: AppSpacing.smd,
                runSpacing: AppSpacing.smd,
                children: [
                  for (int i = 0; i < StaggeredEntranceDemo.tileCount; i++)
                    SizedBox(
                      key: StaggeredEntranceDemo.tileKey(i),
                      width: tileWidth,
                      child: Entrance(index: i, child: _StaggerTile(number: i + 1, delay: AppMotion.staggerDelay(i))),
                    ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: GlassButton(
            key: StaggeredEntranceDemo.replayKey,
            label: l10n.replay,
            icon: Icons.replay,
            variant: GlassButtonVariant.secondary,
            onPressed: () => setState(() => _run++),
          ),
        ),
      ],
    );
  }
}

class _StaggerTile extends StatelessWidget {
  const _StaggerTile({required this.number, required this.delay});

  final int number;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final int milliseconds = delay.inMilliseconds;
    return Semantics(
      label: AppLocalizations.of(context).motionStaggerTile(number, milliseconds),
      excludeSemantics: true,
      child: GlassContainer(
        level: GlassLevel.subtle,
        borderRadius: BorderRadius.circular(AppRadii.md),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(number.toString().padLeft(2, '0'), style: AppTypography.tabular(text.titleLarge!)),
            const SizedBox(height: AppSpacing.xs),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '+$milliseconds ms',
                maxLines: 1,
                style: AppTypography.tabular(text.labelMedium!.copyWith(color: MuseumColors.of(context).mutedText)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
