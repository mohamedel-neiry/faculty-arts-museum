import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../localization/preference_labels.dart';
import '../../models/app_settings.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_tokens.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import '../glass/focus_ring.dart';
import '../glass/glass_bottom_sheet.dart';
import '../glass/glass_container.dart';
import '../glass/glass_icon_button.dart';

/// The icon of each experience mode.
IconData experienceModeIcon(ExperienceMode mode) => switch (mode) {
  ExperienceMode.cinematic => Icons.movie_filter_outlined,
  ExperienceMode.classic => Icons.account_balance_outlined,
  ExperienceMode.gallery => Icons.photo_library_outlined,
  ExperienceMode.explore => Icons.travel_explore_outlined,
};

/// The four experience modes as selectable glass tiles (name, icon, one-line
/// description), bound to [settingsProvider]. Selecting a tile switches the
/// mode at once (persisted); the visitor's place in the app is kept.
/// [onSelected] runs after a selection (the sheet closes itself with it).
class ExperienceModeSelector extends ConsumerWidget {
  const ExperienceModeSelector({super.key, this.onSelected});

  final ValueChanged<ExperienceMode>? onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ExperienceMode selected = ref.watch(settingsProvider.select((s) => s.experienceMode));
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.modeLabel,
      container: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final int columns = constraints.maxWidth >= 560 ? 2 : 1;
          const double gap = AppSpacing.smd;
          final double width = (constraints.maxWidth - gap * (columns - 1)) / columns;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final ExperienceMode mode in ExperienceMode.values)
                SizedBox(
                  width: width,
                  child: _ModeTile(
                    mode: mode,
                    selected: mode == selected,
                    onTap: () {
                      ref.read(settingsProvider.notifier).setExperienceMode(mode);
                      onSelected?.call(mode);
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ModeTile extends StatefulWidget {
  const _ModeTile({required this.mode, required this.selected, required this.onTap});

  final ExperienceMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_ModeTile> createState() => _ModeTileState();
}

class _ModeTileState extends State<_ModeTile> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final bool selected = widget.selected;
    return Semantics(
      selected: selected,
      button: true,
      inMutuallyExclusiveGroup: true,
      child: FocusRing(
        focused: _focused,
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: FocusableActionDetector(
          onShowFocusHighlight: (value) => setState(() => _focused = value),
          onShowHoverHighlight: (value) => setState(() => _hovered = value),
          mouseCursor: SystemMouseCursors.click,
          actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap())},
          child: GestureDetector(
            key: ValueKey('mode-${widget.mode.name}'),
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: GlassContainer(
              material: GlassMaterial.liquid,
              borderRadius: BorderRadius.circular(AppRadii.md),
              emphasis: _hovered || _focused ? 0.5 : 0,
              fill: selected ? theme.colorScheme.primary.withValues(alpha: 0.14) : null,
              edgeColor: selected ? theme.colorScheme.primary.withValues(alpha: 0.6) : null,
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      experienceModeIcon(widget.mode),
                      color: selected ? theme.colorScheme.primary : colors.accentGold,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.experienceModeName(widget.mode), style: theme.textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          l10n.experienceModeHint(widget.mode),
                          style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText),
                        ),
                      ],
                    ),
                  ),
                  if (selected) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Icon(Icons.check_circle, color: theme.colorScheme.primary, semanticLabel: l10n.modeSelected),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the experience mode selector in a glass bottom sheet; it closes
/// when a mode is chosen. Returns the chosen mode, or null when dismissed.
Future<ExperienceMode?> showExperienceModeSheet(BuildContext context) {
  final AppLocalizations l10n = AppLocalizations.of(context);
  return showGlassBottomSheet<ExperienceMode>(
    context: context,
    title: l10n.modeSheetTitle,
    builder: (sheetContext) => ExperienceModeSelector(onSelected: (mode) => Navigator.of(sheetContext).pop(mode)),
  );
}

/// A round glass button showing the current mode's icon; opens
/// [showExperienceModeSheet].
class ExperienceModeButton extends ConsumerWidget {
  const ExperienceModeButton({super.key, this.glass = true});

  /// False draws no glass of its own (inside an existing glass bar).
  final bool glass;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ExperienceMode mode = ref.watch(settingsProvider.select((s) => s.experienceMode));
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GlassIconButton(
      key: const ValueKey('experience-mode-button'),
      icon: experienceModeIcon(mode),
      tooltip: l10n.modeButtonTooltip(l10n.experienceModeName(mode)),
      glass: glass,
      onPressed: () => showExperienceModeSheet(context),
    );
  }
}
