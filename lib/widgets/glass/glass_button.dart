import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_typography.dart';
import '../../theme/glass_theme.dart';
import '../motion/magnetic_hover.dart';
import '../motion/spring_press.dart';
import 'focus_ring.dart';
import 'glass_container.dart';
import 'glass_loading_indicator.dart';
import 'liquid_glass_painter.dart';

/// Visual weight of a [GlassButton].
enum GlassButtonVariant {
  /// The one main action of a view: filled with the theme's primary colour.
  primary,

  /// Secondary actions: a [GlassMaterial.liquid] surface with the liquid rim
  /// and highlight.
  secondary,

  /// Low-emphasis actions (skip, back): text only.
  quiet,
}

/// The design system's button (DESIGN_SYSTEM.md §7.3).
///
/// Built on Material's button primitives, so focus, keyboard activation
/// (Enter / Space), semantics and hover come for free. Adds the liquid-glass
/// surface (spec Part 3.3: buttons are [GlassMaterial.liquid]; the primary
/// action is a tinted pane with the same rim and specular highlight), a
/// visible keyboard focus ring, a loading state, a spring press
/// ([SpringPress], still when motion is reduced) and an optional desktop
/// "magnetic" hover.
///
/// States are consistent across the glass controls: hover moves the glass
/// part of the way to the next material up, press moves it all the way and
/// springs the control down to [GlassSprings.pressedScale], and keyboard
/// focus draws the [FocusRing].
class GlassButton extends StatefulWidget {
  const GlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = GlassButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.large = false,
    this.expand = false,
    this.magnetic = false,
    this.destructive = false,
    this.autofocus = false,
    this.focusNode,
  });

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final GlassButtonVariant variant;

  /// Leading icon. Directional icons (arrows, chevrons) mirror in RTL.
  final IconData? icon;
  final IconData? trailingIcon;

  /// Shows a progress indicator and ignores presses while true.
  final bool loading;

  /// 56 px tall with a larger label: hero and onboarding actions.
  final bool large;

  /// Fill the available width (mobile primary actions).
  final bool expand;

  /// Lean towards the mouse pointer on desktop.
  final bool magnetic;

  /// A primary action that deletes or resets something: uses the error colour.
  final bool destructive;
  final bool autofocus;
  final FocusNode? focusNode;

  /// How far a hovered or focused glass control moves towards the next
  /// material up ([GlassContainer.emphasis]); a pressed one moves all the way.
  static const double hoverEmphasis = 0.6;

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> {
  late final WidgetStatesController _states = WidgetStatesController()..addListener(_onStates);
  bool _pressed = false;
  bool _focused = false;
  bool _hovered = false;

  /// Rebuilds only when a state this widget draws (pressed, focused,
  /// hovered) changes. The inner Material button also reports "disabled",
  /// the latter while it is first built, when a rebuild here is not allowed.
  void _onStates() {
    final Set<WidgetState> states = _states.value;
    final bool pressed = states.contains(WidgetState.pressed);
    final bool focused = states.contains(WidgetState.focused);
    final bool hovered = states.contains(WidgetState.hovered);
    if (pressed == _pressed && focused == _focused && hovered == _hovered) return;
    _pressed = pressed;
    _focused = focused;
    _hovered = hovered;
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
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final GlassTheme glass = GlassTheme.of(context);
    final Set<WidgetState> states = _states.value;
    final bool pressed = states.contains(WidgetState.pressed);
    final bool focused = states.contains(WidgetState.focused);
    final bool hovered = states.contains(WidgetState.hovered);
    final BorderRadius radius = BorderRadius.circular(AppRadii.md);
    final VoidCallback? onPressed = widget.loading ? null : widget.onPressed;
    final bool enabled = widget.onPressed != null;

    ButtonStyle style = const ButtonStyle();
    if (widget.large) {
      style = style.copyWith(
        minimumSize: const WidgetStatePropertyAll(Size(64, 56)),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: AppSpacing.xl)),
        textStyle: WidgetStatePropertyAll(AppTypography.withWeight(theme.textTheme.titleMedium!, FontWeight.w600)),
      );
    }
    if (widget.destructive && widget.variant == GlassButtonVariant.primary) {
      style = style.copyWith(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? scheme.onSurface.withValues(alpha: 0.10) : scheme.error,
        ),
        foregroundColor: WidgetStatePropertyAll(scheme.onError),
      );
    }
    if (widget.loading && widget.variant == GlassButtonVariant.primary) {
      // Keep the enabled colours while busy: the action is in progress, not unavailable.
      style = style.copyWith(
        backgroundColor: WidgetStatePropertyAll(widget.destructive ? scheme.error : scheme.primary),
        foregroundColor: WidgetStatePropertyAll(widget.destructive ? scheme.onError : scheme.onPrimary),
      );
    }
    if (widget.variant == GlassButtonVariant.secondary && enabled) {
      // The glass surface draws the liquid rim (lit at the top), so the
      // outline's flat hairline is dropped; a disabled button keeps the
      // theme's faint outline.
      style = style.copyWith(side: const WidgetStatePropertyAll(BorderSide.none));
    }

    final Widget content = _ButtonContent(
      label: widget.label,
      icon: widget.icon,
      trailingIcon: widget.trailingIcon,
      loading: widget.loading,
    );

    Widget button = switch (widget.variant) {
      GlassButtonVariant.primary => LiquidGlassOverlay(
        // A tinted liquid pane: the rim light and specular highlight of the
        // glass around it. None when transparency is reduced (activeOptics)
        // or while disabled, when the pane is flat.
        borderRadius: radius,
        optics: enabled ? LiquidGlassPainter.tinted(glass.activeOptics) : LiquidGlassOptics.none,
        edge: const Color(0x00000000),
        edgeHighlight: glass.edgeHighlight,
        showStreak: false,
        child: FilledButton(
          onPressed: onPressed,
          style: style,
          statesController: _states,
          autofocus: widget.autofocus,
          focusNode: widget.focusNode,
          child: content,
        ),
      ),
      GlassButtonVariant.secondary => GlassContainer(
        material: GlassMaterial.liquid,
        borderRadius: radius,
        showEdge: enabled,
        showShadow: false,
        emphasis: !enabled
            ? 0
            : pressed
            ? 1
            : (hovered || focused ? GlassButton.hoverEmphasis : 0),
        child: OutlinedButton(
          onPressed: onPressed,
          style: style,
          statesController: _states,
          autofocus: widget.autofocus,
          focusNode: widget.focusNode,
          child: content,
        ),
      ),
      GlassButtonVariant.quiet => TextButton(
        onPressed: onPressed,
        style: style,
        statesController: _states,
        autofocus: widget.autofocus,
        focusNode: widget.focusNode,
        child: content,
      ),
    };

    if (widget.expand) button = SizedBox(width: double.infinity, child: button);
    button = SpringPress(pressed: pressed, child: button);
    button = FocusRing(focused: focused, borderRadius: radius, child: button);
    if (widget.magnetic) button = MagneticHover(child: button);
    return button;
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({required this.label, required this.icon, required this.trailingIcon, required this.loading});

  final String label;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final Color? foreground = IconTheme.of(context).color;
    final Widget? leading = loading
        ? GlassLoadingIndicator(size: 18, strokeWidth: 2, color: foreground)
        : (icon == null ? null : Icon(icon, size: 20));
    final Widget row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading != null) ...[leading, const SizedBox(width: AppSpacing.sm)],
        Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
        if (trailingIcon != null) ...[const SizedBox(width: AppSpacing.sm), Icon(trailingIcon, size: 20)],
      ],
    );
    if (!loading) return row;
    return Semantics(label: '$label, ${AppLocalizations.of(context).loadingLabel}', excludeSemantics: true, child: row);
  }
}
