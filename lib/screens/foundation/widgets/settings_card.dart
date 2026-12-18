import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../models/app_settings.dart';
import '../../../providers/settings_provider.dart';
import '../../../theme/app_tokens.dart';
import '../../../widgets/common/section_card.dart';

/// Language and theme selectors (persisted through [settingsProvider]).
class SettingsCard extends ConsumerWidget {
  const SettingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppSettings settings = ref.watch(settingsProvider);
    final SettingsNotifier notifier = ref.read(settingsProvider.notifier);
    final TextTheme textTheme = Theme.of(context).textTheme;

    final Map<AppThemePreference, String> themeLabels = {
      AppThemePreference.system: l10n.themeSystem,
      AppThemePreference.light: l10n.themeLight,
      AppThemePreference.dark: l10n.themeDark,
      AppThemePreference.midnight: l10n.themeMidnight,
    };

    return SectionCard(
      title: '${l10n.languageLabel} · ${l10n.themeLabel}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.languageLabel, style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final language in AppLanguage.values)
                ChoiceChip(
                  key: ValueKey('language-${language.code}'),
                  label: Text(
                    language == AppLanguage.arabic ? l10n.languageArabic : l10n.languageEnglish,
                  ),
                  selected: settings.language == language,
                  onSelected: (_) => notifier.setLanguage(language),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.themeLabel, style: textTheme.labelLarge),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final entry in themeLabels.entries)
                ChoiceChip(
                  key: ValueKey('theme-${entry.key.name}'),
                  label: Text(entry.value),
                  selected: settings.themePreference == entry.key,
                  onSelected: (_) => notifier.setThemePreference(entry.key),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
