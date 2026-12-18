import 'package:material_ui/material_ui.dart';

import '../../../../localization/generated/app_localizations.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../theme/glass_theme.dart';
import '../../../../widgets/glass/glass_container.dart';
import '../../../../widgets/glass/glass_section_header.dart';

/// A [GlassSectionHeader] specimen with every part shown: number, gold
/// hairline, eyebrow, title and subtitle.
class HeaderDemo extends StatelessWidget {
  const HeaderDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GlassContainer(
      level: GlassLevel.subtle,
      padding: EdgeInsets.all(WindowClass.of(context).isMobile ? AppSpacing.md : AppSpacing.lg),
      child: GlassSectionHeader(
        key: const ValueKey('header-sample'),
        index: '00',
        eyebrow: l10n.headerSampleEyebrow,
        title: l10n.headerSampleTitle,
        subtitle: l10n.headerSampleSubtitle,
      ),
    );
  }
}
