import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/common/section_card.dart';
import '../rendering_samples.dart';

/// Shows verbatim Arabic strings from the artifact data. The samples are always
/// laid out right-to-left, also when the interface is in English, exactly as
/// artifact text will be.
class RenderingSamplesCard extends StatelessWidget {
  const RenderingSamplesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    return SectionCard(
      title: l10n.renderingSamplesTitle,
      subtitle: l10n.renderingSamplesNote,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final sample in renderingSamples)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    sample.text,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: textTheme.headlineSmall,
                  ),
                  Text(
                    l10n.sampleSource('${sample.workingId} · ${sample.field}'),
                    style: textTheme.labelMedium?.copyWith(
                      color: MuseumColors.of(context).mutedText,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
