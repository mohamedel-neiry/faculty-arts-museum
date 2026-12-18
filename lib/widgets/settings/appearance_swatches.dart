import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../localization/preference_labels.dart';
import '../../models/app_settings.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_typography.dart';
import '../../theme/appearance/appearance_token_builder.dart';
import '../../theme/appearance/museum_tokens.dart';
import '../../theme/appearance/theme_variant.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import '../glass/focus_ring.dart';
import '../glass/glass_container.dart';

/// The resolved tokens of [appearance] in [variant] (contrast-enforced, the
/// same values the real theme uses), for swatches.
MuseumTokens swatchTokens(AppThemeVariant variant, AppearanceSettings appearance) =>
    AppearanceTokenBuilder.resolve(variant, appearance).tokens;

/// A selectable glass tile of a radio group: one button with a selected
/// state for screen readers, keyboard activation (Enter / Space), a visible
/// focus ring, hover emphasis and a 48 px minimum touch target.
class SelectableGlassTile extends StatefulWidget {
  const SelectableGlassTile({
    super.key,
    required this.selected,
    required this.semanticLabel,
    required this.onTap,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.smd),
    this.borderRadius = AppRadii.md,
    this.tooltip,
  });

  final bool selected;
  final String semanticLabel;
  final VoidCallback onTap;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final String? tooltip;

  @override
  State<SelectableGlassTile> createState() => _SelectableGlassTileState();
}

class _SelectableGlassTileState extends State<SelectableGlassTile> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool selected = widget.selected;
    final BorderRadius radius = BorderRadius.circular(widget.borderRadius);
    Widget tile = Semantics(
      container: true,
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: widget.semanticLabel,
      onTap: widget.onTap,
      excludeSemantics: true,
      child: FocusRing(
        focused: _focused,
        borderRadius: radius,
        child: FocusableActionDetector(
          onShowFocusHighlight: (value) => setState(() => _focused = value),
          onShowHoverHighlight: (value) => setState(() => _hovered = value),
          mouseCursor: SystemMouseCursors.click,
          actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap())},
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppTargets.minTouch, minWidth: AppTargets.minTouch),
              child: GlassContainer(
                material: GlassMaterial.liquid,
                borderRadius: radius,
                emphasis: _hovered || _focused ? 0.5 : 0,
                fill: selected ? theme.colorScheme.primary.withValues(alpha: 0.10) : null,
                edgeColor: selected ? theme.colorScheme.primary : null,
                padding: widget.padding,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
    if (widget.tooltip != null) {
      tile = Tooltip(message: widget.tooltip, excludeFromSemantics: true, child: tile);
    }
    return tile;
  }
}

/// The check mark of a selected tile.
class _SelectedMark extends StatelessWidget {
  const _SelectedMark({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return AnimatedOpacity(
      opacity: selected ? 1 : 0,
      duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.fast,
      child: Icon(Icons.check_circle, size: 20, color: theme.colorScheme.primary),
    );
  }
}

/// A miniature of a style: its real wall, a crystal panel with text lines
/// and its accent, all taken from [tokens].
class StyleMiniature extends StatelessWidget {
  const StyleMiniature({super.key, required this.tokens, this.height = 76});

  final MuseumTokens tokens;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.smd),
          border: Border.all(color: tokens.border),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [tokens.background, tokens.backgroundSecondary],
          ),
        ),
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Container(
                width: 26,
                height: 6,
                decoration: BoxDecoration(
                  color: tokens.accentPrimary,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Color.alphaBlend(tokens.glassTint, tokens.background),
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  border: Border.all(color: tokens.glassEdge),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.alphaBlend(tokens.glassHighlight, Color.alphaBlend(tokens.glassTint, tokens.background)),
                      Color.alphaBlend(tokens.glassTint, tokens.background),
                    ],
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FractionallySizedBox(widthFactor: 0.7, child: _Line(color: tokens.textPrimary)),
                    const SizedBox(height: 4),
                    FractionallySizedBox(widthFactor: 0.45, child: _Line(color: tokens.textMuted)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    height: 4,
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
  );
}

/// One appearance style as a real swatch card: a miniature drawn from the
/// style's resolved tokens, its name and a one-line description.
class StyleSwatchCard extends StatelessWidget {
  const StyleSwatchCard({
    super.key,
    required this.style,
    required this.tokens,
    required this.selected,
    required this.onTap,
  });

  final AppearanceStyle style;
  final MuseumTokens tokens;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final String name = l10n.appearanceStyleName(style);
    final String hint = l10n.appearanceStyleHint(style);
    return SelectableGlassTile(
      key: ValueKey('appearance-style-${style.name}'),
      selected: selected,
      semanticLabel: '$name. $hint',
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          StyleMiniature(tokens: tokens),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(name, style: AppTypography.withWeight(theme.textTheme.titleSmall!, FontWeight.w600)),
              ),
              _SelectedMark(selected: selected),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            hint,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText),
          ),
        ],
      ),
    );
  }
}

/// One colour direction as a swatch card: a strip of the colours it gives
/// the current style (resolved tokens), its name and selection.
class DirectionSwatchCard extends StatelessWidget {
  const DirectionSwatchCard({
    super.key,
    required this.direction,
    required this.tokens,
    required this.selected,
    required this.onTap,
  });

  final ColorDirection direction;
  final MuseumTokens tokens;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final String name = l10n.colorDirectionName(direction);
    final List<Color> strip = [
      tokens.background,
      tokens.backgroundSecondary,
      tokens.textPrimary,
      tokens.accentPrimary,
      tokens.accentSecondary,
    ];
    return SelectableGlassTile(
      key: ValueKey('appearance-direction-${direction.name}'),
      selected: selected,
      semanticLabel: name,
      onTap: onTap,
      child: Row(
        children: [
          ExcludeSemantics(
            child: Container(
              height: 36,
              width: 5 * 18,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.sm),
                border: Border.all(color: tokens.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [for (final Color color in strip) Expanded(child: ColoredBox(color: color))],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.smd),
          Expanded(child: Text(name, style: AppTypography.withWeight(theme.textTheme.titleSmall!, FontWeight.w600))),
          _SelectedMark(selected: selected),
        ],
      ),
    );
  }
}

/// The curated accent presets as round swatches (48 px targets). Each
/// swatch shows the accent the theme will really use (after contrast
/// enforcement), not a nominal colour.
class AccentSwatchPicker extends StatelessWidget {
  const AccentSwatchPicker({super.key, required this.selected, required this.colorOf, required this.onChanged});

  final AccentPreset selected;

  /// The resolved accent colour for a preset.
  final Color Function(AccentPreset preset) colorOf;
  final ValueChanged<AccentPreset> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Semantics(
      container: true,
      label: l10n.accentLabel,
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final AccentPreset preset in AccentPreset.values)
            _AccentSwatch(
              key: ValueKey('appearance-accent-${preset.name}'),
              color: colorOf(preset),
              label: l10n.accentPresetName(preset),
              auto: preset == AccentPreset.auto,
              selected: preset == selected,
              ringColor: theme.colorScheme.primary,
              onTap: () => onChanged(preset),
            ),
        ],
      ),
    );
  }
}

class _AccentSwatch extends StatefulWidget {
  const _AccentSwatch({
    super.key,
    required this.color,
    required this.label,
    required this.auto,
    required this.selected,
    required this.ringColor,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool auto;
  final bool selected;
  final Color ringColor;
  final VoidCallback onTap;

  @override
  State<_AccentSwatch> createState() => _AccentSwatchState();
}

class _AccentSwatchState extends State<_AccentSwatch> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final bool selected = widget.selected;
    final Color on = ThemeData.estimateBrightnessForColor(widget.color) == Brightness.dark
        ? Colors.white
        : Colors.black;
    final Duration duration = AppMotion.reduced(context) ? Duration.zero : AppMotion.fast;
    return Tooltip(
      message: widget.label,
      excludeFromSemantics: true,
      child: Semantics(
        container: true,
        button: true,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        label: widget.label,
        onTap: widget.onTap,
        excludeSemantics: true,
        child: FocusRing(
          focused: _focused,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          child: FocusableActionDetector(
            onShowFocusHighlight: (value) => setState(() => _focused = value),
            mouseCursor: SystemMouseCursors.click,
            actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap())},
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onTap,
              child: SizedBox.square(
                dimension: AppTargets.minTouch,
                child: AnimatedContainer(
                  duration: duration,
                  curve: AppMotion.standard,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: selected ? widget.ringColor : Colors.transparent, width: 2),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.color,
                      border: Border.all(color: on.withValues(alpha: 0.18)),
                    ),
                    child: Center(
                      child: widget.auto
                          ? Icon(Icons.auto_awesome_outlined, size: 16, color: on)
                          : (selected ? Icon(Icons.check, size: 18, color: on) : null),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
