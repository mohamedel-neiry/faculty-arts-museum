import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../localization/preference_labels.dart';
import '../../models/app_settings.dart';
import '../../providers/settings_provider.dart';
import '../../routing/app_routes.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_tokens.dart';
import '../../theme/glass_theme.dart';
import '../../widgets/glass/glass_button.dart';
import '../../widgets/glass/glass_container.dart';
import '../../widgets/glass/glass_icon_button.dart';
import '../../widgets/glass/glass_segmented_control.dart';
import '../../widgets/glass/glass_settings_tile.dart';
import '../../widgets/motion/entrance.dart';
import '../../widgets/settings/appearance_preview.dart';
import '../../widgets/settings/appearance_swatches.dart';
import '../../widgets/settings/preference_controls.dart';
import '../../widgets/settings/sticky_side_by_side.dart';
import '../public/widgets/public_page.dart';
import '../settings/widgets/settings_sections.dart';

/// The Appearance Studio (`/settings/appearance`, spec Part 4).
///
/// Every control edits a DRAFT [AppearanceSettings]: the live preview
/// ([AppearancePreview], real components under `AppTheme.build(draft)`)
/// changes at once, the museum itself does not. Then:
/// * **Apply** saves the whole draft in one commit
///   ([SettingsNotifier.setAppearance]);
/// * **Discard changes** returns the draft to the saved appearance;
/// * **Restore recommended** applies [AppearanceSettings.recommended] at once.
///
/// The preview can be shown light, dark or midnight (preview only; the theme
/// itself is chosen in Settings). When the draft's Midnight Calm style or
/// the Cinematic experience mode renders dark against a light theme
/// preference, the studio says so; the stored preference is never changed.
///
/// Layout: on laptops and desktops the controls and a sticky preview sit
/// side by side; on phones and tablets the preview comes first and can be
/// collapsed, and Apply / Discard are repeated after the controls.
class AppearanceStudioScreen extends ConsumerStatefulWidget {
  const AppearanceStudioScreen({super.key});

  /// Width of the sticky preview column on wide windows.
  static const double previewWidth = 520;

  @override
  ConsumerState<AppearanceStudioScreen> createState() => _AppearanceStudioScreenState();
}

class _AppearanceStudioScreenState extends ConsumerState<AppearanceStudioScreen> {
  /// The visitor's unapplied edits; null when the draft is the saved look.
  AppearanceSettings? _draft;

  /// The variant the visitor chose for the preview; null follows the app.
  AppThemeVariant? _previewVariant;

  bool _previewOpen = true;

  AppearanceSettings get _saved => ref.read(settingsProvider).appearance;

  void _edit(AppearanceSettings next) {
    setState(() => _draft = next == _saved ? null : next);
  }

  void _discard() => setState(() => _draft = null);

  Future<void> _apply() async {
    final AppearanceSettings? draft = _draft;
    if (draft == null) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(context);
    final Future<void> saving = ref.read(settingsProvider.notifier).setAppearance(draft);
    setState(() => _draft = null);
    await saving;
    _announce(messenger, l10n.apStudioApplied);
  }

  Future<void> _restore() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(context);
    final Future<void> saving = ref.read(settingsProvider.notifier).resetAppearance();
    setState(() => _draft = null);
    await saving;
    _announce(messenger, l10n.apStudioRestored);
  }

  void _announce(ScaffoldMessengerState? messenger, String message) {
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 3)));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final (AppearanceSettings, AppThemePreference, ExperienceMode, bool) settingsSlice =
        ref.watch(settingsProvider.select((s) => (s.appearance, s.themePreference, s.experienceMode, s.reduceTransparency)));
    final AppearanceSettings saved = settingsSlice.$1;
    final AppThemePreference themePreference = settingsSlice.$2;
    final ExperienceMode experienceMode = settingsSlice.$3;
    final bool reduceTransparency = settingsSlice.$4;
    final AppearanceSettings draft = _draft ?? saved;
    final bool dirty = draft != saved;
    final Brightness platform = MediaQuery.platformBrightnessOf(context);

    final AppThemeVariant appVariant = resolveThemeVariant(
      preference: themePreference,
      platformBrightness: platform,
      style: draft.style,
      mode: experienceMode,
    );
    AppThemeVariant variant = _previewVariant ?? appVariant;
    if (draft.style.isDarkOnly && variant == AppThemeVariant.light) variant = AppThemeVariant.dark;
    final String? forcedDark = forcedDarkText(
      l10n,
      forcedDarkReason(
        preference: themePreference,
        platformBrightness: platform,
        style: draft.style,
        mode: experienceMode,
      ),
    );

    final WindowClass window = WindowClass.of(context);
    final bool wide = window.isWide;

    final _StudioActions actions = _StudioActions(
      dirty: dirty,
      canRestore: dirty || saved != AppearanceSettings.recommended,
      onApply: _apply,
      onDiscard: _discard,
      onRestore: _restore,
    );

    final Widget previewPanel = _PreviewPanel(
      draft: draft,
      variant: variant,
      collapsible: !wide,
      open: wide || _previewOpen,
      onToggle: () => setState(() => _previewOpen = !_previewOpen),
      onVariantChanged: (value) => setState(() => _previewVariant = value),
      forcedDarkText: forcedDark,
      actions: actions,
    );

    final Widget controls = _StudioControls(
      draft: draft,
      variant: variant,
      reduceTransparency: reduceTransparency,
      onChanged: _edit,
    );

    final Widget body = wide
        ? StickySideBySide(
            key: const ValueKey('appearance-studio-columns'),
            main: controls,
            side: previewPanel,
            sideWidth: AppearanceStudioScreen.previewWidth,
            gap: AppSpacing.xl,
            topInset: MediaQuery.paddingOf(context).top + AppSpacing.md,
            bottomInset: MediaQuery.paddingOf(context).bottom + AppSpacing.md,
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              previewPanel,
              const SizedBox(height: AppSpacing.lg),
              controls,
              const SizedBox(height: AppSpacing.lg),
              // The quietest material (`crystal`, "inline panels, grouped
              // controls") for this repeated action strip: the preview panel
              // above is already a full `floating` glass surface (reserved
              // for navigation/dialogs/sheets), and this screen is
              // specifically about glass rendering, so a second heavy blur
              // pass right under it would read as excessive rather than calm
              // (DESIGN_SYSTEM.md §1, §6).
              GlassContainer(
                material: GlassMaterial.crystal,
                borderRadius: BorderRadius.circular(AppRadii.lg),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: actions.build(context, suffix: '-end', includeRestore: false),
              ),
            ],
          );

    return PublicPage(
      spacing: AppSpacing.xl,
      sections: [
        Entrance(
          child: EditorialHeading(
            large: true,
            eyebrow: l10n.apStudioEyebrow,
            title: l10n.appearanceTitle,
            lead: l10n.apStudioLead,
            trailing: GlassButton(
              key: const ValueKey('appearance-back-settings'),
              label: l10n.apStudioBackToSettings,
              icon: Icons.tune,
              variant: GlassButtonVariant.secondary,
              onPressed: () => context.goNamed(AppRoute.settings.name),
            ),
          ),
        ),
        Entrance(index: 1, child: body),
      ],
    );
  }
}

/// Apply / Discard / Restore, with the draft status line.
class _StudioActions {
  const _StudioActions({
    required this.dirty,
    required this.canRestore,
    required this.onApply,
    required this.onDiscard,
    required this.onRestore,
  });

  final bool dirty;
  final bool canRestore;
  final VoidCallback onApply;
  final VoidCallback onDiscard;
  final VoidCallback onRestore;

  Widget build(BuildContext context, {String suffix = '', bool includeRestore = true}) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          child: Row(
            children: [
              ExcludeSemantics(
                child: Icon(
                  dirty ? Icons.edit_note : Icons.check_circle_outline,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  dirty ? l10n.apStudioUnsaved : l10n.apStudioSaved,
                  key: ValueKey('appearance-status$suffix'),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.smd),
        Row(
          children: [
            Expanded(
              child: GlassButton(
                key: ValueKey('appearance-apply$suffix'),
                label: l10n.apStudioApply,
                icon: Icons.check,
                expand: true,
                onPressed: dirty ? onApply : null,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: GlassButton(
                key: ValueKey('appearance-discard$suffix'),
                label: l10n.apStudioDiscard,
                icon: Icons.undo,
                variant: GlassButtonVariant.secondary,
                expand: true,
                onPressed: dirty ? onDiscard : null,
              ),
            ),
          ],
        ),
        if (includeRestore) ...[
          const SizedBox(height: AppSpacing.xs),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: GlassButton(
              key: const ValueKey('appearance-restore'),
              label: l10n.appearanceRestoreRecommended,
              icon: Icons.restart_alt,
              variant: GlassButtonVariant.quiet,
              onPressed: canRestore ? onRestore : null,
            ),
          ),
          PreferenceHint(l10n.apStudioRestoreHint),
        ],
      ],
    );
  }
}

/// The preview column: title, the preview-only variant switch, the
/// forced-dark explanation, the live preview and the actions.
class _PreviewPanel extends StatelessWidget {
  const _PreviewPanel({
    required this.draft,
    required this.variant,
    required this.collapsible,
    required this.open,
    required this.onToggle,
    required this.onVariantChanged,
    required this.forcedDarkText,
    required this.actions,
  });

  final AppearanceSettings draft;
  final AppThemeVariant variant;
  final bool collapsible;
  final bool open;
  final VoidCallback onToggle;
  final ValueChanged<AppThemeVariant> onVariantChanged;
  final String? forcedDarkText;
  final _StudioActions actions;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final bool mobile = WindowClass.of(context).isMobile;
    final Duration duration = AppMotion.reduced(context) ? Duration.zero : AppMotion.medium;
    final Widget variantSwitch = GlassSegmentedControl<AppThemeVariant>(
      key: const ValueKey('appearance-preview-variant'),
      semanticLabel: l10n.apStudioPreviewVariantLabel,
      selected: variant,
      onChanged: onVariantChanged,
      segments: [
        if (!draft.style.isDarkOnly)
          GlassSegment(value: AppThemeVariant.light, label: l10n.themeShortLight, icon: Icons.light_mode_outlined),
        GlassSegment(value: AppThemeVariant.dark, label: l10n.themeShortDark, icon: Icons.dark_mode_outlined),
        GlassSegment(value: AppThemeVariant.midnight, label: l10n.themeShortMidnight, icon: Icons.nights_stay_outlined),
      ],
    );
    return GlassContainer(
      key: const ValueKey('appearance-preview-panel'),
      material: GlassMaterial.floating,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      padding: EdgeInsets.all(mobile ? AppSpacing.md : AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(header: true, child: Text(l10n.apStudioPreviewTitle, style: theme.textTheme.titleLarge)),
                    const SizedBox(height: AppSpacing.xxs),
                    PreferenceHint(l10n.apStudioPreviewHint),
                  ],
                ),
              ),
              if (collapsible)
                GlassIconButton(
                  key: const ValueKey('appearance-preview-toggle'),
                  icon: open ? Icons.expand_less : Icons.expand_more,
                  tooltip: open ? l10n.apStudioHidePreview : l10n.apStudioShowPreview,
                  onPressed: onToggle,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.smd),
          AnimatedSize(
            duration: duration,
            curve: AppMotion.standard,
            alignment: AlignmentDirectional.topCenter,
            child: open
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      variantSwitch,
                      const SizedBox(height: AppSpacing.xs),
                      PreferenceHint(l10n.apStudioThemeNote),
                      if (forcedDarkText != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        PreferenceNote(
                          key: const ValueKey('appearance-forced-dark'),
                          text: forcedDarkText!,
                          icon: Icons.dark_mode_outlined,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.smd),
                      AppearancePreview(appearance: draft, variant: variant),
                      const SizedBox(height: AppSpacing.md),
                    ],
                  )
                : const SizedBox(width: double.infinity),
          ),
          actions.build(context),
        ],
      ),
    );
  }
}

/// All draft controls, in titled glass panels.
class _StudioControls extends StatelessWidget {
  const _StudioControls({
    required this.draft,
    required this.variant,
    required this.reduceTransparency,
    required this.onChanged,
  });

  final AppearanceSettings draft;
  final AppThemeVariant variant;
  final bool reduceTransparency;
  final ValueChanged<AppearanceSettings> onChanged;

  @override
  Widget build(BuildContext context) {
    const double gap = AppSpacing.lg;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StyleSection(draft: draft, variant: variant, onChanged: onChanged),
        const SizedBox(height: gap),
        _DirectionSection(draft: draft, variant: variant, onChanged: onChanged),
        const SizedBox(height: gap),
        _ColoursSection(draft: draft, variant: variant, onChanged: onChanged),
        const SizedBox(height: gap),
        _GlassSection(draft: draft, reduceTransparency: reduceTransparency, onChanged: onChanged),
      ],
    );
  }
}

/// The style swatch grid.
class _StyleSection extends StatelessWidget {
  const _StyleSection({required this.draft, required this.variant, required this.onChanged});

  final AppearanceSettings draft;
  final AppThemeVariant variant;
  final ValueChanged<AppearanceSettings> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsSection(
      key: const ValueKey('appearance-style-panel'),
      icon: Icons.style_outlined,
      title: l10n.appearanceStyleLabel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const double spacing = AppSpacing.smd;
          // Allow a single, full-width column on the narrowest phones (320 px):
          // forcing a 2-column minimum there squeezed each card to ~120 px,
          // crowding the miniature, name and hint text (DESIGN_SYSTEM.md §5/§11).
          final int columns = ((constraints.maxWidth + spacing) / (170 + spacing)).floor().clamp(1, 5);
          final double width = (constraints.maxWidth - spacing * (columns - 1)) / columns;
          return Semantics(
            container: true,
            label: l10n.appearanceStyleLabel,
            child: Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final AppearanceStyle style in AppearanceStyle.values)
                  SizedBox(
                    width: width,
                    child: StyleSwatchCard(
                      style: style,
                      tokens: swatchTokens(variant, draft.copyWith(style: style)),
                      selected: draft.style == style,
                      onTap: () => onChanged(draft.copyWith(style: style)),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The two colour-direction cards, side by side when there is room.
class _DirectionSection extends StatelessWidget {
  const _DirectionSection({required this.draft, required this.variant, required this.onChanged});

  final AppearanceSettings draft;
  final AppThemeVariant variant;
  final ValueChanged<AppearanceSettings> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsSection(
      key: const ValueKey('appearance-direction-panel'),
      icon: Icons.palette_outlined,
      title: l10n.appearanceDirectionLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final List<Widget> cards = [
                for (final ColorDirection direction in ColorDirection.values)
                  DirectionSwatchCard(
                    direction: direction,
                    tokens: swatchTokens(variant, draft.copyWith(direction: direction)),
                    selected: draft.direction == direction,
                    onTap: () => onChanged(draft.copyWith(direction: direction)),
                  ),
              ];
              final Widget group = constraints.maxWidth >= 480
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: cards[0]),
                        const SizedBox(width: AppSpacing.smd),
                        Expanded(child: cards[1]),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        cards[0],
                        const SizedBox(height: AppSpacing.smd),
                        cards[1],
                      ],
                    );
              return Semantics(container: true, label: l10n.appearanceDirectionLabel, child: group);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          PreferenceHint(l10n.apStudioDirectionHint),
        ],
      ),
    );
  }
}

/// Accent, background and surface tones, and high-contrast text.
class _ColoursSection extends StatelessWidget {
  const _ColoursSection({required this.draft, required this.variant, required this.onChanged});

  final AppearanceSettings draft;
  final AppThemeVariant variant;
  final ValueChanged<AppearanceSettings> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsSection(
      key: const ValueKey('appearance-colours-panel'),
      icon: Icons.format_color_fill_outlined,
      title: l10n.apStudioCustomiseTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          PreferenceHint(l10n.apStudioCustomiseHint),
          const SizedBox(height: AppSpacing.md),
          PreferenceLabel(l10n.accentLabel),
          AccentSwatchPicker(
            selected: draft.accent,
            colorOf: (preset) => swatchTokens(variant, draft.copyWith(accent: preset)).accentPrimary,
            onChanged: (preset) => onChanged(draft.copyWith(accent: preset)),
          ),
          const SizedBox(height: AppSpacing.xs),
          PreferenceHint(l10n.accentPresetName(draft.accent)),
          const SizedBox(height: AppSpacing.lg),
          PreferenceLabel(l10n.backgroundToneLabel),
          GlassSegmentedControl<BackgroundTone>(
            key: const ValueKey('appearance-background'),
            semanticLabel: l10n.backgroundToneLabel,
            selected: draft.background,
            onChanged: (value) => onChanged(draft.copyWith(background: value)),
            segments: [
              for (final BackgroundTone value in BackgroundTone.values)
                GlassSegment(value: value, label: l10n.backgroundToneName(value)),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          PreferenceLabel(l10n.surfaceToneLabel),
          GlassSegmentedControl<SurfaceTone>(
            key: const ValueKey('appearance-surface'),
            semanticLabel: l10n.surfaceToneLabel,
            selected: draft.surface,
            onChanged: (value) => onChanged(draft.copyWith(surface: value)),
            segments: [
              for (final SurfaceTone value in SurfaceTone.values)
                GlassSegment(value: value, label: l10n.surfaceToneName(value)),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          GlassSettingsTile.toggle(
            key: const ValueKey('appearance-high-contrast'),
            icon: Icons.contrast,
            title: l10n.highContrastTextLabel,
            subtitle: l10n.highContrastTextHint,
            value: draft.highContrastText,
            onChanged: (value) => onChanged(draft.copyWith(highContrastText: value)),
          ),
        ],
      ),
    );
  }
}

/// Glass clarity and intensity, with the reduce-transparency note.
class _GlassSection extends StatelessWidget {
  const _GlassSection({required this.draft, required this.reduceTransparency, required this.onChanged});

  final AppearanceSettings draft;
  final bool reduceTransparency;
  final ValueChanged<AppearanceSettings> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SettingsSection(
      key: const ValueKey('appearance-glass-panel'),
      icon: Icons.water_drop_outlined,
      title: l10n.apStudioGlassTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (reduceTransparency) ...[
            PreferenceNote(
              key: const ValueKey('appearance-reduce-transparency-note'),
              text: l10n.apStudioReduceTransparencyNote,
              icon: Icons.blur_off_outlined,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          PreferenceLabel(l10n.glassClarityLabel),
          GlassSegmentedControl<GlassClarity>(
            key: const ValueKey('appearance-clarity'),
            semanticLabel: l10n.glassClarityLabel,
            selected: draft.clarity,
            onChanged: (value) => onChanged(draft.copyWith(clarity: value)),
            segments: [
              for (final GlassClarity value in GlassClarity.values)
                GlassSegment(value: value, label: l10n.glassClarityName(value)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          PreferenceHint(l10n.apStudioClarityHint),
          const SizedBox(height: AppSpacing.lg),
          PreferenceLabel(l10n.glassIntensityLabel),
          GlassSegmentedControl<GlassIntensity>(
            key: const ValueKey('appearance-intensity'),
            semanticLabel: l10n.glassIntensityLabel,
            selected: draft.intensity,
            onChanged: (value) => onChanged(draft.copyWith(intensity: value)),
            segments: [
              for (final GlassIntensity value in GlassIntensity.values)
                GlassSegment(value: value, label: l10n.glassIntensityName(value)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          PreferenceHint(l10n.apStudioIntensityHint),
        ],
      ),
    );
  }
}
