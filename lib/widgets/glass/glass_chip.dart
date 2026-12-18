import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import '../motion/spring_press.dart';
import 'focus_ring.dart';
import 'glass_container.dart';

/// A pill-shaped liquid-glass chip: a filter or choice that can be on or off
/// ([selected]), or a plain action chip when [selected] is null.
///
/// Drawn in [GlassMaterial.crystal] while off (it sits in rows over the
/// page) and as a tinted liquid pane while on. Hover and keyboard focus move
/// the glass towards the next material up, a press springs it down
/// ([SpringPress], still when motion is reduced) and keyboard focus draws the
/// [FocusRing]. The whole chip is at least [AppTargets.minTouch] tall.
///
/// For assistive technology it is a button, announced as selected or not
/// when it is a toggle; [onDeleted] adds a separate, labelled remove button.
class GlassChip extends StatefulWidget {
  const GlassChip({
    super.key,
    required this.label,
    required this.onPressed,
    this.selected,
    this.icon,
    this.onDeleted,
    this.deleteTooltip,
    this.semanticLabel,
  }) : assert(onDeleted == null || deleteTooltip != null, 'A remove button needs an accessible name');

  final String label;

  /// Null disables the chip.
  final VoidCallback? onPressed;

  /// Null for an action chip; true/false for a filter or choice chip.
  final bool? selected;
  final IconData? icon;

  /// Shows a small remove button at the end (active-filter chips).
  final VoidCallback? onDeleted;

  /// Accessible name and tooltip of the remove button.
  final String? deleteTooltip;

  /// Replaces [label] for screen readers when the chip needs more context.
  final String? semanticLabel;

  @override
  State<GlassChip> createState() => _GlassChipState();
}

class _GlassChipState extends State<GlassChip> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final MuseumColors colors = MuseumColors.of(context);
    final bool selected = widget.selected ?? false;
    final bool enabled = widget.onPressed != null;
    final BorderRadius radius = BorderRadius.circular(AppRadii.pill);
    final Color foreground = !enabled
        ? colors.mutedText.withValues(alpha: 0.7)
        : selected
        ? scheme.onSurface
        : colors.mutedText;

    final Widget label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (selected)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
            child: Icon(Icons.check, size: 16, color: scheme.primary),
          )
        else if (widget.icon != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
            child: Icon(widget.icon, size: 16, color: foreground),
          ),
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelLarge?.copyWith(
              color: foreground,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );

    final Widget tappable = Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onPressed,
          onHover: (value) => setState(() => _hovered = value),
          onFocusChange: (value) => setState(() => _focused = value),
          onHighlightChanged: (value) => setState(() => _pressed = value),
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppTargets.minTouch),
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: AppSpacing.md,
                end: widget.onDeleted == null ? AppSpacing.md : AppSpacing.xs,
              ),
              child: Center(widthFactor: 1, child: label),
            ),
          ),
        ),
      ),
    );

    final Widget body = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: tappable),
        if (widget.onDeleted != null)
          IconButton(
            onPressed: widget.onDeleted,
            tooltip: widget.deleteTooltip,
            icon: Icon(Icons.close, size: 16, color: foreground),
            constraints: BoxConstraints.tight(const Size.square(AppTargets.minTouch)),
            padding: EdgeInsets.zero,
          ),
      ],
    );

    return FocusRing(
      focused: _focused,
      borderRadius: radius,
      child: SpringPress(
        pressed: _pressed,
        child: GlassContainer(
          key: const ValueKey('glass-chip-surface'),
          material: selected ? GlassMaterial.liquid : GlassMaterial.crystal,
          borderRadius: radius,
          showShadow: false,
          fill: selected ? scheme.primary.withValues(alpha: scheme.brightness == Brightness.dark ? 0.24 : 0.14) : null,
          edgeColor: selected ? scheme.primary.withValues(alpha: 0.45) : null,
          emphasis: !enabled
              ? 0
              : _pressed
              ? 1
              : (_hovered || _focused ? 0.6 : 0),
          child: body,
        ),
      ),
    );
  }
}
