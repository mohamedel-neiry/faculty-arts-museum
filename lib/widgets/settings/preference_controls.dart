import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../localization/preference_labels.dart';
import '../../models/app_settings.dart';
import '../../providers/settings_provider.dart';
import '../../routing/app_routes.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_typography.dart';
import '../../theme/appearance/museum_tokens.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import '../glass/glass_button.dart';
import '../glass/glass_container.dart';
import '../glass/glass_icon_button.dart';
import '../glass/glass_segmented_control.dart';
import '../glass/glass_settings_tile.dart';
import 'appearance_swatches.dart';

/// A small muted hint line.
class PreferenceHint extends StatelessWidget {
  const PreferenceHint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: MuseumColors.of(context).mutedText));
}

/// A label above a control.
class PreferenceLabel extends StatelessWidget {
  const PreferenceLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Text(text, style: Theme.of(context).textTheme.labelLarge),
  );
}

/// The localised explanation of a [ForcedDarkReason], or null for none.
String? forcedDarkText(AppLocalizations l10n, ForcedDarkReason reason) => switch (reason) {
  ForcedDarkReason.none => null,
  ForcedDarkReason.midnightCalmStyle => l10n.appearanceForcedDarkStyle,
  ForcedDarkReason.cinematicMode => l10n.appearanceForcedDarkMode,
};

/// An informative glass note (icon + text), announced politely when it
/// appears.
class PreferenceNote extends StatelessWidget {
  const PreferenceNote({super.key, required this.text, this.icon = Icons.info_outline});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      container: true,
      child: GlassContainer(
        material: GlassMaterial.frosted,
        borderRadius: BorderRadius.circular(AppRadii.md),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.smd),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(child: Icon(icon, size: 20, color: theme.colorScheme.primary)),
            const SizedBox(width: AppSpacing.smd),
            Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
          ],
        ),
      ),
    );
  }
}

/// Why the museum is dark although the theme preference says light, from
/// the saved settings (nothing when nothing forces dark).
class ForcedDarkNote extends ConsumerWidget {
  const ForcedDarkNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSettings settings = ref.watch(settingsProvider);
    final String? text = forcedDarkText(
      AppLocalizations.of(context),
      forcedDarkReason(
        preference: settings.themePreference,
        platformBrightness: MediaQuery.platformBrightnessOf(context),
        style: settings.appearance.style,
        mode: settings.experienceMode,
      ),
    );
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.smd),
      child: PreferenceNote(key: const ValueKey('settings-forced-dark'), text: text, icon: Icons.dark_mode_outlined),
    );
  }
}

/// Large editorial / very large image presentation, bound to [settingsProvider].
class ImagePresentationControl extends ConsumerWidget {
  const ImagePresentationControl({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ImagePresentation selected = ref.watch(settingsProvider.select((s) => s.imagePresentation));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassSegmentedControl<ImagePresentation>(
          key: const ValueKey('image-presentation-segmented'),
          semanticLabel: l10n.imagePresentationLabel,
          selected: selected,
          onChanged: (value) => ref.read(settingsProvider.notifier).setImagePresentation(value),
          segments: [
            GlassSegment(
              value: ImagePresentation.editorial,
              label: l10n.imagePresentationName(ImagePresentation.editorial),
              icon: Icons.view_agenda_outlined,
            ),
            GlassSegment(
              value: ImagePresentation.dominant,
              label: l10n.imagePresentationName(ImagePresentation.dominant),
              icon: Icons.crop_original,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        PreferenceHint(
          selected == ImagePresentation.editorial ? l10n.stgImagesHintEditorial : l10n.stgImagesHintDominant,
        ),
      ],
    );
  }
}

/// App-wide text size, bound to [settingsProvider].
class TextSizeControl extends ConsumerWidget {
  const TextSizeControl({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextSizePreference selected = ref.watch(settingsProvider.select((s) => s.textSize));
    return GlassSegmentedControl<TextSizePreference>(
      key: const ValueKey('text-size-segmented'),
      semanticLabel: l10n.textSizeLabel,
      selected: selected,
      onChanged: (value) => ref.read(settingsProvider.notifier).setTextSize(value),
      segments: [
        for (final TextSizePreference size in TextSizePreference.values)
          GlassSegment(value: size, label: l10n.textSizeName(size)),
      ],
    );
  }
}

/// Reading mode's text scale (slider and -/+ buttons, 0.85–1.6) and line
/// spacing, with a sample sentence that shows both. Bound to [settingsProvider].
class ReadingPreferencesPanel extends ConsumerWidget {
  const ReadingPreferencesPanel({super.key});

  static const double step = 0.05;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final double scale = ref.watch(settingsProvider.select((s) => s.readingTextScale));
    final ReadingLineSpacing spacing = ref.watch(settingsProvider.select((s) => s.readingLineSpacing));
    final SettingsNotifier notifier = ref.read(settingsProvider.notifier);
    final String percent = l10n.stgReadingScaleValue((scale * 100).round());
    double snap(double value) => (value / step).round() * step;
    const double min = AppSettings.minReadingTextScale;
    const double max = AppSettings.maxReadingTextScale;
    final TextStyle sample = theme.textTheme.bodyLarge!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.stgReadingScaleLabel, style: theme.textTheme.labelLarge)),
            Text(
              percent,
              key: const ValueKey('reading-scale-value'),
              style: AppTypography.withWeight(theme.textTheme.labelLarge!, FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            GlassIconButton(
              key: const ValueKey('reading-scale-smaller'),
              icon: Icons.text_decrease,
              tooltip: l10n.readingTextSmaller,
              onPressed: scale <= min + 1e-9 ? null : () => notifier.setReadingTextScale(snap(scale - step)),
            ),
            Expanded(
              child: Slider(
                key: const ValueKey('reading-scale-slider'),
                value: scale.clamp(min, max),
                min: min,
                max: max,
                divisions: ((max - min) / step).round(),
                label: percent,
                semanticFormatterCallback: (value) => l10n.stgReadingScaleValue((value * 100).round()),
                onChanged: (value) => notifier.setReadingTextScale(snap(value)),
              ),
            ),
            GlassIconButton(
              key: const ValueKey('reading-scale-larger'),
              icon: Icons.text_increase,
              tooltip: l10n.readingTextLarger,
              onPressed: scale >= max - 1e-9 ? null : () => notifier.setReadingTextScale(snap(scale + step)),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        PreferenceLabel(l10n.readingLineSpacingLabel),
        GlassSegmentedControl<ReadingLineSpacing>(
          key: const ValueKey('reading-spacing-segmented'),
          semanticLabel: l10n.readingLineSpacingLabel,
          selected: spacing,
          onChanged: notifier.setReadingLineSpacing,
          segments: [
            for (final ReadingLineSpacing value in ReadingLineSpacing.values)
              GlassSegment(value: value, label: l10n.readingLineSpacingName(value)),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        GlassContainer(
          material: GlassMaterial.crystal,
          borderRadius: BorderRadius.circular(AppRadii.md),
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Text(
            l10n.stgReadingSample,
            key: const ValueKey('reading-sample'),
            style: sample.copyWith(fontSize: (sample.fontSize ?? 16) * scale, height: spacing.height),
          ),
        ),
      ],
    );
  }
}

/// High-contrast text switch. Toggling it saves the whole appearance in one
/// commit with only this field changed (the rest of the appearance is kept).
class HighContrastTextToggle extends ConsumerWidget {
  const HighContrastTextToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool value = ref.watch(settingsProvider.select((s) => s.appearance.highContrastText));
    return GlassSettingsTile.toggle(
      key: const ValueKey('toggle-high-contrast'),
      icon: Icons.contrast,
      title: l10n.highContrastTextLabel,
      subtitle: l10n.stgHighContrastHint,
      value: value,
      onChanged: (next) {
        final SettingsNotifier notifier = ref.read(settingsProvider.notifier);
        notifier.setAppearance(ref.read(settingsProvider).appearance.copyWith(highContrastText: next));
      },
    );
  }
}

/// The saved appearance at a glance (a miniature drawn from the live theme's
/// tokens, the style, colour direction, accent and glass) and the way into
/// the Appearance Studio.
class AppearanceSummary extends ConsumerWidget {
  const AppearanceSummary({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final AppearanceSettings appearance = ref.watch(settingsProvider.select((s) => s.appearance));
    final MuseumTokens tokens = MuseumTokens.of(context);
    final bool narrow = WindowClass.of(context).isMobile;
    final Widget miniature = SizedBox(
      width: narrow ? double.infinity : 150,
      child: StyleMiniature(tokens: tokens),
    );
    final Widget details = Column(
      key: const ValueKey('appearance-summary'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.appearanceStyleName(appearance.style),
          style: AppTypography.withWeight(theme.textTheme.titleMedium!, FontWeight.w600),
        ),
        const SizedBox(height: AppSpacing.xxs),
        PreferenceHint(l10n.colorDirectionName(appearance.direction)),
        PreferenceHint(l10n.stgAppearanceAccent(l10n.accentPresetName(appearance.accent))),
        PreferenceHint(l10n.stgAppearanceGlass(l10n.glassClarityName(appearance.clarity))),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (narrow) ...[
          miniature,
          const SizedBox(height: AppSpacing.smd),
          details,
        ] else
          Row(
            children: [
              miniature,
              const SizedBox(width: AppSpacing.md),
              Expanded(child: details),
            ],
          ),
        const SizedBox(height: AppSpacing.md),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: GlassButton(
            key: const ValueKey('open-appearance-studio'),
            label: l10n.appearanceOpen,
            icon: Icons.palette_outlined,
            trailingIcon: Directionality.of(context) == TextDirection.rtl ? Icons.arrow_back : Icons.arrow_forward,
            onPressed: () => context.goNamed(AppRoute.appearance.name),
          ),
        ),
      ],
    );
  }
}
