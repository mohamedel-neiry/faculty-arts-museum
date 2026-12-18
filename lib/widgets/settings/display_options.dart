import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../models/app_settings.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_tokens.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import '../glass/glass_bottom_sheet.dart';
import '../glass/glass_button.dart';
import '../glass/glass_container.dart';
import '../glass/glass_segmented_control.dart';
import '../glass/glass_settings_tile.dart';
import '../motion/system_reduced_motion.dart';

/// Theme selector bound to [settingsProvider] (short labels, four options).
class ThemeSegmentedControl extends ConsumerWidget {
  const ThemeSegmentedControl({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppThemePreference selected = ref.watch(settingsProvider.select((s) => s.themePreference));
    return GlassSegmentedControl<AppThemePreference>(
      key: const ValueKey('theme-segmented'),
      semanticLabel: l10n.themeLabel,
      selected: selected,
      onChanged: (value) => ref.read(settingsProvider.notifier).setThemePreference(value),
      segments: [
        GlassSegment(
          value: AppThemePreference.system,
          label: l10n.themeShortSystem,
          icon: Icons.brightness_auto_outlined,
        ),
        GlassSegment(value: AppThemePreference.light, label: l10n.themeShortLight, icon: Icons.light_mode_outlined),
        GlassSegment(value: AppThemePreference.dark, label: l10n.themeShortDark, icon: Icons.dark_mode_outlined),
        GlassSegment(
          value: AppThemePreference.midnight,
          label: l10n.themeShortMidnight,
          icon: Icons.nights_stay_outlined,
        ),
      ],
    );
  }
}

/// Language selector bound to [settingsProvider]. Each language is named in
/// its own script.
class LanguageSegmentedControl extends ConsumerWidget {
  const LanguageSegmentedControl({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppLanguage selected = ref.watch(settingsProvider.select((s) => s.language));
    return GlassSegmentedControl<AppLanguage>(
      key: const ValueKey('language-segmented'),
      semanticLabel: l10n.languageLabel,
      selected: selected,
      onChanged: (value) => ref.read(settingsProvider.notifier).setLanguage(value),
      segments: [
        GlassSegment(value: AppLanguage.arabic, label: l10n.languageArabic),
        GlassSegment(value: AppLanguage.english, label: l10n.languageEnglish),
      ],
    );
  }
}

/// A compact button that switches to the other language. Shows the other
/// language's short name ("EN" in Arabic, "ع" in English). Screen readers
/// get one button, named after the action, that they can activate.
class LanguageSwitchButton extends ConsumerWidget {
  const LanguageSwitchButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppLanguage language = ref.watch(settingsProvider.select((s) => s.language));
    final AppLanguage other = language == AppLanguage.arabic ? AppLanguage.english : AppLanguage.arabic;
    final String otherName = other == AppLanguage.arabic ? l10n.languageArabic : l10n.languageEnglish;
    final String shortName = other == AppLanguage.arabic ? l10n.languageShortArabic : l10n.languageShortEnglish;
    void switchLanguage() => ref.read(settingsProvider.notifier).setLanguage(other);
    return Tooltip(
      message: '${l10n.changeLanguage}: $otherName',
      excludeFromSemantics: true,
      child: Semantics(
        // Its own node: otherwise it merges into the bar around it (and the
        // page title would become part of this button's label).
        container: true,
        button: true,
        enabled: true,
        label: '${l10n.changeLanguage}: $otherName',
        // The visible button below is excluded (its label is only "EN" /
        // "ع"), so this node must carry the action itself.
        onTap: switchLanguage,
        excludeSemantics: true,
        child: GlassContainer(
          level: GlassLevel.subtle,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          child: SizedBox.square(
            dimension: AppTargets.minTouch,
            child: TextButton(
              key: const ValueKey('language-switch'),
              onPressed: switchLanguage,
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size.square(AppTargets.minTouch),
                shape: const CircleBorder(),
              ),
              child: Text(shortName, style: Theme.of(context).textTheme.labelLarge),
            ),
          ),
        ),
      ),
    );
  }
}

/// Theme, language, motion and transparency in one panel. The toggles change
/// the real, persisted settings of this browser.
class DisplayOptionsPanel extends ConsumerWidget {
  const DisplayOptionsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppSettings settings = ref.watch(settingsProvider);
    final SettingsNotifier notifier = ref.read(settingsProvider.notifier);
    // The system preference alone (MediaQuery below the shell also carries
    // the in-app setting); follows changes to the system setting live.
    final bool systemReduces = SystemReducedMotion.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.themeLabel, style: text.labelLarge),
        const SizedBox(height: AppSpacing.sm),
        const ThemeSegmentedControl(),
        const SizedBox(height: AppSpacing.lg),
        Text(l10n.languageLabel, style: text.labelLarge),
        const SizedBox(height: AppSpacing.sm),
        const LanguageSegmentedControl(),
        const SizedBox(height: AppSpacing.lg),
        GlassSettingsTile.toggle(
          key: const ValueKey('toggle-reduce-motion'),
          icon: Icons.motion_photos_off_outlined,
          title: l10n.reduceMotionLabel,
          subtitle: l10n.reduceMotionHint,
          value: settings.reduceMotion || systemReduces,
          onChanged: systemReduces ? null : (value) => notifier.setReduceMotion(value: value),
        ),
        if (systemReduces) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.systemReducedMotion, style: text.bodySmall?.copyWith(color: MuseumColors.of(context).mutedText)),
        ],
        const SizedBox(height: AppSpacing.sm),
        GlassSettingsTile.toggle(
          key: const ValueKey('toggle-reduce-transparency'),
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

/// Opens [DisplayOptionsPanel] in a glass bottom sheet.
Future<void> showDisplayOptionsSheet(BuildContext context) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return showGlassBottomSheet<void>(
    context: context,
    title: l10n.displayOptions,
    builder: (sheetContext) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DisplayOptionsPanel(),
        const SizedBox(height: AppSpacing.lg),
        GlassButton(label: l10n.done, expand: true, onPressed: () => Navigator.of(sheetContext).pop()),
      ],
    ),
  );
}
