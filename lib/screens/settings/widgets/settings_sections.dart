import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/bidi.dart';
import '../../../localization/generated/app_localizations.dart';
import '../../../models/app_settings.dart';
import '../../../models/museum_collection.dart';
import '../../../providers/collection_providers.dart';
import '../../../providers/core_providers.dart';
import '../../../providers/settings_provider.dart';
import '../../../routing/app_routes.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/experience/experience_mode_selector.dart';
import '../../../widgets/glass/glass_button.dart';
import '../../../widgets/glass/glass_card.dart';
import '../../../widgets/glass/glass_dialog.dart';
import '../../../widgets/glass/glass_settings_tile.dart';
import '../../../widgets/motion/system_reduced_motion.dart';
import '../../../widgets/settings/display_options.dart';
import '../../../widgets/settings/preference_controls.dart';

/// Version shown in "Application information".
const String appVersion = '1.0.0';

/// A titled glass panel of the Settings page (and of the Appearance Studio).
class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key, required this.icon, required this.title, required this.child, this.hint});

  final IconData icon;
  final String title;

  /// One line under the title explaining the group.
  final String? hint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final MuseumColors colors = MuseumColors.of(context);
    return GlassCard(
      padding: EdgeInsets.all(WindowClass.of(context).isMobile ? AppSpacing.md : AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              ExcludeSemantics(child: Icon(icon, size: 22, color: colors.accentGold)),
              const SizedBox(width: AppSpacing.smd),
              Expanded(
                child: Semantics(header: true, child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
              ),
            ],
          ),
          if (hint != null) ...[const SizedBox(height: AppSpacing.xs), _Hint(hint!)],
          const SizedBox(height: AppSpacing.smd),
          Container(height: 1, color: colors.hairline),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: MuseumColors.of(context).mutedText));
}

/// The four experience modes (applied at once, persisted).
class ExperienceSettingsSection extends StatelessWidget {
  const ExperienceSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsSection(
      key: const ValueKey('settings-experience'),
      icon: Icons.auto_awesome_motion_outlined,
      title: l10n.modeLabel,
      hint: l10n.stgExperienceHint,
      child: const ExperienceModeSelector(),
    );
  }
}

/// The saved appearance at a glance and the link to the Appearance Studio.
class AppearanceSettingsSection extends StatelessWidget {
  const AppearanceSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsSection(
      key: const ValueKey('settings-appearance'),
      icon: Icons.palette_outlined,
      title: l10n.appearanceTitle,
      hint: l10n.stgAppearanceHint,
      child: const AppearanceSummary(),
    );
  }
}

/// System / Light / Dark / Midnight, with the explanation when the style or
/// the mode keeps the museum dark.
class ThemeSettingsSection extends StatelessWidget {
  const ThemeSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsSection(
      key: const ValueKey('settings-theme'),
      icon: Icons.contrast_outlined,
      title: l10n.themeLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const ThemeSegmentedControl(),
          const SizedBox(height: AppSpacing.xs),
          _Hint(l10n.settingsThemeHint),
          const ForcedDarkNote(),
        ],
      ),
    );
  }
}

/// Arabic / English.
class LanguageSettingsSection extends StatelessWidget {
  const LanguageSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsSection(
      key: const ValueKey('settings-language'),
      icon: Icons.translate,
      title: l10n.languageLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const LanguageSegmentedControl(),
          const SizedBox(height: AppSpacing.xs),
          _Hint(l10n.settingsLanguageHint),
        ],
      ),
    );
  }
}

/// Large editorial / very large artifact imagery.
class ImageSettingsSection extends StatelessWidget {
  const ImageSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsSection(
      key: const ValueKey('settings-images'),
      icon: Icons.photo_size_select_large_outlined,
      title: l10n.imagePresentationLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const ImagePresentationControl(),
          const SizedBox(height: AppSpacing.sm),
          _Hint(l10n.stgImagesNote),
        ],
      ),
    );
  }
}

/// App-wide text size.
class TextSizeSettingsSection extends StatelessWidget {
  const TextSizeSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsSection(
      key: const ValueKey('settings-text-size'),
      icon: Icons.format_size,
      title: l10n.textSizeLabel,
      hint: l10n.stgTextSizeHint,
      child: const TextSizeControl(),
    );
  }
}

/// Reading mode's text scale and line spacing.
class ReadingSettingsSection extends StatelessWidget {
  const ReadingSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsSection(
      key: const ValueKey('settings-reading'),
      icon: Icons.chrome_reader_mode_outlined,
      title: l10n.stgReadingTitle,
      hint: l10n.stgReadingHint,
      child: const ReadingPreferencesPanel(),
    );
  }
}

/// Reduce motion, reduce transparency and high-contrast text (persisted).
class AccessibilitySettingsSection extends ConsumerWidget {
  const AccessibilitySettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppSettings settings = ref.watch(settingsProvider);
    final SettingsNotifier notifier = ref.read(settingsProvider.notifier);
    // The system preference alone; when it is on, the in-app switch is
    // shown on and locked.
    final bool systemReduces = SystemReducedMotion.of(context);
    return SettingsSection(
      key: const ValueKey('settings-accessibility'),
      icon: Icons.accessibility_new_outlined,
      title: l10n.settingsComfortSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassSettingsTile.toggle(
            key: const ValueKey('toggle-reduce-motion'),
            icon: Icons.motion_photos_off_outlined,
            title: l10n.reduceMotionLabel,
            subtitle: l10n.reduceMotionHint,
            value: settings.reduceMotion || systemReduces,
            onChanged: systemReduces ? null : (value) => notifier.setReduceMotion(value: value),
          ),
          if (systemReduces) ...[const SizedBox(height: AppSpacing.xs), _Hint(l10n.systemReducedMotion)],
          const SizedBox(height: AppSpacing.sm),
          GlassSettingsTile.toggle(
            key: const ValueKey('toggle-reduce-transparency'),
            icon: Icons.blur_off_outlined,
            title: l10n.reduceTransparencyLabel,
            subtitle: l10n.reduceTransparencyHint,
            value: settings.reduceTransparency,
            onChanged: (value) => notifier.setReduceTransparency(value: value),
          ),
          const SizedBox(height: AppSpacing.sm),
          const HighContrastTextToggle(),
        ],
      ),
    );
  }
}

/// Every visitor preference except the language back to its default.
Future<void> restoreDefaultPreferences(SettingsNotifier settings) async {
  const AppSettings defaults = AppSettings();
  await settings.setExperienceMode(defaults.experienceMode);
  await settings.setAppearance(defaults.appearance);
  await settings.setThemePreference(defaults.themePreference);
  await settings.setImagePresentation(defaults.imagePresentation);
  await settings.setTextSize(defaults.textSize);
  await settings.setReadingTextScale(defaults.readingTextScale);
  await settings.setReadingLineSpacing(defaults.readingLineSpacing);
  await settings.setReduceMotion(value: defaults.reduceMotion);
  await settings.setReduceTransparency(value: defaults.reduceTransparency);
}

/// "Restore default preferences", after a confirmation.
class RestoreDefaultsButton extends ConsumerWidget {
  const RestoreDefaultsButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppSettings settings = ref.watch(settingsProvider);
    final bool isDefault = settings == AppSettings(language: settings.language);
    return GlassButton(
      key: const ValueKey('restore-default-preferences'),
      label: l10n.stgRestoreDefaults,
      icon: Icons.restart_alt,
      variant: GlassButtonVariant.secondary,
      onPressed: isDefault
          ? null
          : () async {
              final SettingsNotifier notifier = ref.read(settingsProvider.notifier);
              final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(context);
              final bool confirmed = await showGlassConfirmDialog(
                context: context,
                title: l10n.stgRestoreDefaultsTitle,
                message: l10n.stgRestoreDefaultsBody,
                confirmLabel: l10n.stgRestoreDefaultsConfirm,
                icon: Icons.restart_alt,
              );
              if (!confirmed) return;
              await restoreDefaultPreferences(notifier);
              messenger
                ?..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(l10n.stgRestoreDefaultsDone)));
            },
    );
  }
}

/// An honest note: there is no sign-in yet (no button that would pretend).
class AccountSettingsSection extends StatelessWidget {
  const AccountSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return SettingsSection(
      key: const ValueKey('settings-account'),
      icon: Icons.person_outline,
      title: l10n.settingsAccountSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.settingsAccountTitle, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.settingsAccountBody,
            style: theme.textTheme.bodyMedium?.copyWith(color: MuseumColors.of(context).mutedText),
          ),
        ],
      ),
    );
  }
}

/// Name, version, runtime mode and data source of the application.
class AppInfoSettingsSection extends ConsumerWidget {
  const AppInfoSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<MuseumCollection> collection = ref.watch(collectionProvider);
    final String? catalogue = collection.whenOrNull(data: (data) => l10n.artifactCount(data.artifacts.length));
    final bool firebaseConfigured = ref.watch(appEnvironmentProvider).isFirebaseConfigured;
    return SettingsSection(
      key: const ValueKey('settings-app-info'),
      icon: Icons.info_outline,
      title: l10n.settingsAppInfoSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _InfoRow(label: l10n.settingsAppNameLabel, value: l10n.siteFullName),
          _InfoRow(
            key: const ValueKey('settings-version'),
            label: l10n.settingsVersionLabel,
            value: Bidi.isolateLtr(appVersion),
          ),
          _InfoRow(
            key: const ValueKey('settings-mode'),
            label: l10n.settingsModeLabel,
            value: firebaseConfigured ? l10n.settingsModeValueConnected : l10n.settingsModeValue,
          ),
          _InfoRow(label: l10n.settingsDataSourceLabel, value: l10n.settingsDataSourceValue),
          if (catalogue != null)
            _InfoRow(key: const ValueKey('settings-catalogue'), label: l10n.settingsCatalogueLabel, value: catalogue),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: colors.mutedText)),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              flex: 3,
              child: Text(value, style: AppTypography.withWeight(theme.textTheme.bodyMedium!, FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

/// The Phase 2 review tools: the design system preview and the
/// introduction (onboarding) replay.
class ReviewToolsSection extends StatelessWidget {
  const ReviewToolsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsSection(
      key: const ValueKey('settings-review-tools'),
      icon: Icons.design_services_outlined,
      title: l10n.reviewToolsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Hint(l10n.reviewToolsBody),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.smd,
            runSpacing: AppSpacing.smd,
            children: [
              GlassButton(
                key: const ValueKey('open-design-system'),
                label: l10n.openDesignSystem,
                icon: Icons.palette_outlined,
                onPressed: () => context.goNamed(AppRoute.designSystem.name),
              ),
              GlassButton(
                key: const ValueKey('replay-introduction'),
                label: l10n.replayIntroduction,
                icon: Icons.replay,
                variant: GlassButtonVariant.secondary,
                onPressed: () => context.goNamed(AppRoute.onboarding.name),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The developer credit: two small, centred, muted gold lines, shown
/// exactly as specified (fixed Arabic in both languages), only here.
class DeveloperCredit extends StatelessWidget {
  const DeveloperCredit({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextStyle style = Theme.of(context).textTheme.bodySmall!.copyWith(
      color: MuseumColors.of(context).accentGold,
      fontFamily: AppFontFamilies.ibmPlexSansArabic,
      height: 1.6,
    );
    return Semantics(
      container: true,
      child: Center(
        child: Column(
          key: const ValueKey('developer-credit'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.settingsCreditRole, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: style),
            Text(l10n.settingsCreditName, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: style),
          ],
        ),
      ),
    );
  }
}
