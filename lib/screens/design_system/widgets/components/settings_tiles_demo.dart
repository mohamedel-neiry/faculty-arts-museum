import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../localization/generated/app_localizations.dart';
import '../../../../models/app_settings.dart';
import '../../../../providers/settings_provider.dart';
import '../../../../widgets/glass/glass_settings_tile.dart';
import '../../../../widgets/settings/display_options.dart';

/// [GlassSettingsTile]s bound to the real settings of this browser: two
/// value tiles that open the display options, and two toggles.
class SettingsTilesDemo extends ConsumerWidget {
  const SettingsTilesDemo({super.key});

  static String themeName(AppLocalizations l10n, AppThemePreference preference) => switch (preference) {
        AppThemePreference.system => l10n.themeSystem,
        AppThemePreference.light => l10n.themeLight,
        AppThemePreference.dark => l10n.themeDark,
        AppThemePreference.midnight => l10n.themeMidnight,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppSettings settings = ref.watch(settingsProvider);
    final SettingsNotifier notifier = ref.read(settingsProvider.notifier);
    // The operating system's preference always wins; the toggle then shows
    // "on" and cannot be turned off here (as in the display options panel).
    // Read through MediaQuery so the tile follows the system setting live.
    final bool systemReduces = MediaQuery.disableAnimationsOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassSettingsTile(
          key: const ValueKey('tile-theme'),
          icon: Icons.palette_outlined,
          title: l10n.themeLabel,
          value: themeName(l10n, settings.themePreference),
          onTap: () => showDisplayOptionsSheet(context),
        ),
        const Divider(height: 1),
        GlassSettingsTile(
          key: const ValueKey('tile-language'),
          icon: Icons.translate,
          title: l10n.languageLabel,
          value: settings.language == AppLanguage.arabic ? l10n.languageArabic : l10n.languageEnglish,
          onTap: () => showDisplayOptionsSheet(context),
        ),
        const Divider(height: 1),
        GlassSettingsTile.toggle(
          key: const ValueKey('tile-reduce-motion'),
          icon: Icons.motion_photos_off_outlined,
          title: l10n.reduceMotionLabel,
          subtitle: l10n.reduceMotionHint,
          value: settings.reduceMotion || systemReduces,
          onChanged: systemReduces ? null : (value) => notifier.setReduceMotion(value: value),
        ),
        const Divider(height: 1),
        GlassSettingsTile.toggle(
          key: const ValueKey('tile-reduce-transparency'),
          icon: Icons.blur_off_outlined,
          title: l10n.reduceTransparencyLabel,
          subtitle: l10n.reduceTransparencyHint,
          value: settings.reduceTransparency,
          onChanged: (value) => notifier.setReduceTransparency(value: value),
        ),
      ],
    );
  }
}
