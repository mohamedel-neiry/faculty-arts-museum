import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../models/artifact.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/glass/glass_card.dart';
import 'artifact_info.dart';

/// The catalogue description, verbatim, in a comfortable reading width.
class ArtifactDescription extends StatelessWidget {
  const ArtifactDescription({super.key, required this.artifact});

  final Artifact artifact;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool mobile = WindowClass.of(context).isMobile;
    return GlassCard(
      key: const ValueKey('artifact-description'),
      padding: EdgeInsets.symmetric(
        horizontal: mobile ? AppSpacing.lg : AppSpacing.xxl,
        vertical: mobile ? AppSpacing.lg : AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Flexible(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.fieldDescription,
                    style: mobile ? theme.textTheme.headlineSmall : theme.textTheme.headlineMedium,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(child: Container(height: 1, color: colors.hairline)),
            ],
          ),
          SizedBox(height: mobile ? AppSpacing.md : AppSpacing.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppBreakpoints.readableWidth + 120),
            child: ArtifactFieldValue(
              artifact: artifact,
              field: ArtifactField.description,
              style: theme.textTheme.bodyLarge?.copyWith(fontSize: mobile ? 17 : 19),
            ),
          ),
        ],
      ),
    );
  }
}
