import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../widgets/ds_page.dart';
import '../widgets/foundations/contrast_block.dart';
import '../widgets/foundations/glass_levels_block.dart';
import '../widgets/foundations/layout_tokens_block.dart';
import '../widgets/foundations/palette_block.dart';
import '../widgets/foundations/typography_block.dart';

/// Design system section 01: colour, live contrast, type, glass levels and
/// the layout tokens. Everything shown is read from the theme and the
/// tokens, so the page always documents what the app actually uses.
class FoundationsSection extends StatelessWidget {
  const FoundationsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DsPage(
      index: '01',
      eyebrow: l10n.dsFoundationsEyebrow,
      title: l10n.dsFoundationsTitle,
      intro: l10n.dsFoundationsIntro,
      children: const [
        PaletteBlock(key: ValueKey('foundations-palette')),
        LiveContrastBlock(key: ValueKey('foundations-contrast')),
        TypographyBlock(key: ValueKey('foundations-type')),
        GlassLevelsBlock(key: ValueKey('foundations-glass')),
        LayoutTokensBlock(key: ValueKey('foundations-layout')),
      ],
    );
  }
}
