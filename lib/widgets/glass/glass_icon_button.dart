import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../theme/glass_theme.dart';
import '../motion/spring_press.dart';
import 'focus_ring.dart';
import 'glass_container.dart';

/// A circular glass icon button (48 × 48 touch target).
///
/// Drawn in [GlassMaterial.crystal] by default (small controls over imagery
/// and the page); pass [material] for another one, e.g.
/// [GlassMaterial.floating] for floating gallery controls. Hover and keyboard
/// focus move the glass towards the next material up, a press springs the
/// button down ([SpringPress], still when motion is reduced).
///
/// [tooltip] is required: it is both the hover hint and the accessible name.
/// With [selected] set it acts as a toggle (e.g. auto-rotate on/off) and
/// reports its state to assistive technology.
class GlassIconButton extends StatefulWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected,
    this.selectedIcon,
    this.size = AppTargets.minTouch,
    this.level = GlassLevel.subtle,
    this.material,
    this.glass = true,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  /// Null for a plain button; true/false for a toggle.
  final bool? selected;
  final IconData? selectedIcon;
  final double size;
  final GlassLevel level;

  /// The glass material; defaults to [level]'s material (crystal).
  final GlassMaterial? material;

  /// False draws no glass of its own (inside an existing glass bar).
  final bool glass;

  @override
  State<GlassIconButton> createState() => _GlassIconButtonState();
}

class _GlassIconButtonState extends State<GlassIconButton> {
  late final WidgetStatesController _states = WidgetStatesController()..addListener(_onStates);

  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  /// Rebuilds only when a state this widget draws (hover, focus, press) changes.
  /// The inner IconButton also reports "selected" and "disabled", partly
  /// while it is being built, when a rebuild here is not allowed.
  void _onStates() {
    final Set<WidgetState> states = _states.value;
    final bool hovered = states.contains(WidgetState.hovered);
    final bool focused = states.contains(WidgetState.focused);
    final bool pressed = states.contains(WidgetState.pressed);
    if (hovered == _hovered && focused == _focused && pressed == _pressed) return;
    _hovered = hovered;
    _focused = focused;
    _pressed = pressed;
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    } else if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _states
      ..removeListener(_onStates)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool selected = widget.selected ?? false;
    final BorderRadius radius = BorderRadius.circular(AppRadii.pill);

    Widget button = IconButton(
      icon: Icon(widget.icon),
      selectedIcon: widget.selectedIcon == null ? null : Icon(widget.selectedIcon),
      isSelected: widget.selected,
      tooltip: widget.tooltip,
      onPressed: widget.onPressed,
      statesController: _states,
      color: selected ? scheme.primary : null,
      iconSize: 20,
      constraints: BoxConstraints.tight(Size.square(widget.size)),
      padding: EdgeInsets.zero,
    );

    if (widget.glass) {
      final bool enabled = widget.onPressed != null;
      button = GlassContainer(
        level: widget.level,
        material: widget.material,
        borderRadius: radius,
        fill: selected ? scheme.primary.withValues(alpha: 0.16) : null,
        edgeColor: selected ? scheme.primary.withValues(alpha: 0.45) : null,
        emphasis: !enabled
            ? 0
            : _pressed
            ? 1
            : (_hovered || _focused ? 0.6 : 0),
        child: button,
      );
    }
    return FocusRing(
      focused: _focused,
      borderRadius: radius,
      child: SpringPress(pressed: _pressed, child: button),
    );
  }
}
