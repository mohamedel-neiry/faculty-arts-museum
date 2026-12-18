import 'package:material_ui/material_ui.dart';

import '../../../../localization/generated/app_localizations.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../theme/glass_theme.dart';
import '../../../../theme/museum_colors.dart';

/// A small, quiet "Demo" pill for the header of a block whose controls only
/// demonstrate behaviour (nothing is saved, opened, searched or sent).
///
/// It is deliberately calm: a hairline pill on subtle glass with muted text,
/// no gold and no glow, so it labels the block without competing with it.
/// The muted text keeps AA contrast on glass (see the live contrast checks).
class DemoBadge extends StatelessWidget {
  const DemoBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors museum = MuseumColors.of(context);
    final GlassTheme glass = GlassTheme.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: glass.fillFor(GlassLevel.subtle),
        shape: StadiumBorder(side: BorderSide(color: glass.edge)),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
        child: Text(
          AppLocalizations.of(context).demoChip,
          maxLines: 1,
          style: theme.textTheme.labelSmall?.copyWith(color: museum.mutedText),
        ),
      ),
    );
  }
}
