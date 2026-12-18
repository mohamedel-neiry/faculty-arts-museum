import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../providers/core_providers.dart';
import '../../theme/app_tokens.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import '../glass/glass_container.dart';

/// Tells the user honestly that Firebase is not connected.
/// Renders nothing once Firebase is configured.
class RuntimeModeBanner extends ConsumerWidget {
  const RuntimeModeBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(appEnvironmentProvider).isFirebaseConfigured) {
      return const SizedBox.shrink();
    }
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MuseumColors museum = MuseumColors.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      child: GlassContainer(
        // A banner carries a paragraph over the page: liquid glass, readable
        // at every clarity.
        material: GlassMaterial.liquid,
        borderRadius: BorderRadius.circular(AppRadii.md),
        edgeColor: museum.warning.withValues(alpha: 0.45),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.cloud_off_outlined, color: museum.warning),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.previewModeTitle, style: textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(l10n.previewModeBody, style: textTheme.bodyMedium?.copyWith(color: museum.mutedText)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
