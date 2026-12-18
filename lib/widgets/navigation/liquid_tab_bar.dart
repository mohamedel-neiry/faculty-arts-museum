import 'dart:async';

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_motion.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_typography.dart';
import '../../theme/museum_colors.dart';
import '../glass/focus_ring.dart';
import 'liquid_lens.dart';

/// One item of a [LiquidTabBar].
@immutable
class LiquidTabItemData {
  const LiquidTabItemData({required this.icon, required this.label, this.selectedIcon, this.key});

  final IconData icon;
  final IconData? selectedIcon;
  final String label;

  /// Key given to the item's tap target (tests and analytics-free lookup).
  final Key? key;
}

/// How the items of a [LiquidTabBar] arrange icon and label.
enum LiquidTabLayout {
  /// Icon above label (phone bottom bar).
  stacked,

  /// Icon beside label (tablet bottom bar, desktop top bar).
  inline,
}

/// The spring the lens rides on: a short, slightly under-damped spring
/// (about 2 % overshoot, settled in roughly a third of a second), close to
/// the feel of iOS's interactive springs.
final SpringDescription liquidTabSpring = SpringDescription.withDampingRatio(mass: 1, stiffness: 380, ratio: 0.8);

/// A row of navigation items with a liquid-glass lens under the selected one
/// (spec Part 9).
///
/// Motion:
/// * the lens rides a spring ([liquidTabSpring]); a new selection while it is
///   still moving retargets the same spring from its current position *and
///   velocity*, so rapid taps never queue animations or jump;
/// * while it travels the lens stretches slightly along its path and settles
///   back to a capsule;
/// * an item scales down a little on touch-down and springs back on release;
///   the selected icon cross-fades to its filled form;
/// * the selection follows a tap at once (optimistic); the bar ignores
///   intermediate [selectedIndex] values reported while navigation catches
///   up, so the lens never bounces back to a page passed on the way;
/// * with reduced motion the lens moves instantly and icons only cross-fade.
///
/// A null [selectedIndex] (the current page is not one of the items) fades
/// the lens out.
///
/// Keyboard: Tab focuses the items (visible focus ring), Left / Right move
/// between them in visual order (mirrored in right-to-left layouts), Home /
/// End jump to the first / last item, Enter / Space activate.
class LiquidTabBar extends StatefulWidget {
  const LiquidTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.layout = LiquidTabLayout.stacked,
    this.semanticLabel,
  });

  final List<LiquidTabItemData> items;
  final int? selectedIndex;
  final ValueChanged<int> onSelected;
  final LiquidTabLayout layout;

  /// Accessible name of the whole group (e.g. "Main navigation").
  final String? semanticLabel;

  /// How long a tapped item waits for [selectedIndex] to follow before the
  /// bar gives up and shows [selectedIndex] again (e.g. a cancelled
  /// navigation).
  static const Duration pendingTimeout = Duration(milliseconds: 900);

  /// Minimum height of a stacked item (above the 48 px touch minimum).
  static const double stackedItemHeight = 60;

  @override
  State<LiquidTabBar> createState() => LiquidTabBarState();
}

/// State of [LiquidTabBar]; public so tests can read the lens position.
class LiquidTabBarState extends State<LiquidTabBar> with TickerProviderStateMixin {
  /// Lens position in item units (0 = first item); unbounded so the spring
  /// may overshoot.
  late final AnimationController _position = AnimationController.unbounded(
    vsync: this,
    value: (widget.selectedIndex ?? 0).toDouble(),
  );
  late final AnimationController _visibility = AnimationController(
    vsync: this,
    duration: AppMotion.fast,
    value: widget.selectedIndex == null ? 0 : 1,
  );

  late List<FocusNode> _focusNodes = _createNodes(widget.items.length);

  /// The item the lens is heading to (the selection as drawn).
  int? _target;

  /// The item tapped last, until [LiquidTabBar.selectedIndex] reaches it.
  int? _pending;
  Timer? _pendingTimer;
  int? _pressed;
  bool _reduced = false;

  /// The item activated while it had keyboard focus, until its page arrives.
  int? _keepFocus;

  /// The lens's current position in item units (for tests).
  double get lensPosition => _position.value;

  /// The item the bar currently shows as selected (for tests).
  int? get shownIndex => _target;

  /// Whether the lens is still moving.
  bool get isAnimating => _position.isAnimating;

  List<FocusNode> _createNodes(int count) => [
    for (int i = 0; i < count; i++) FocusNode(debugLabel: 'LiquidTabBar item $i'),
  ];

  @override
  void initState() {
    super.initState();
    _target = widget.selectedIndex;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = AppMotion.reduced(context);
    _visibility.duration = _reduced ? AppMotion.reducedFade : AppMotion.fast;
  }

  @override
  void didUpdateWidget(LiquidTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length) {
      for (final FocusNode node in _focusNodes) {
        node.dispose();
      }
      _focusNodes = _createNodes(widget.items.length);
    }
    final int? selected = widget.selectedIndex;
    if (_keepFocus != null && selected == _keepFocus) _restoreFocus(_keepFocus!);
    if (_pending != null) {
      // Navigation is catching up with a tap: only the tapped item counts.
      if (selected == _pending) _clearPending();
      return;
    }
    if (selected != _target) _moveTo(selected);
  }

  @override
  void dispose() {
    _pendingTimer?.cancel();
    _position.dispose();
    _visibility.dispose();
    for (final FocusNode node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  /// Keeps keyboard focus on the item that was activated from the keyboard
  /// once its page has arrived: the new page's route would otherwise take
  /// focus, and keyboard users would lose their place in the navigation.
  void _restoreFocus(int index) {
    _keepFocus = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // After the navigator's own focus request (a microtask of this frame).
      scheduleMicrotask(() {
        if (!mounted || index >= _focusNodes.length) return;
        if (!_focusNodes[index].hasFocus) _focusNodes[index].requestFocus();
      });
    });
  }

  void _clearPending() {
    _pendingTimer?.cancel();
    _pendingTimer = null;
    _pending = null;
  }

  void _moveTo(int? index) {
    final int? previous = _target;
    setState(() => _target = index);
    if (index == null) {
      _visibility.reverse();
      return;
    }
    if (previous == null || _visibility.value == 0) {
      // Appearing: no slide from a stale place, just fade in where it belongs.
      _position.value = index.toDouble();
      _visibility.forward();
      return;
    }
    _visibility.forward();
    if (_reduced) {
      _position.value = index.toDouble();
      return;
    }
    // Retarget from wherever the lens is, keeping its momentum.
    _position.animateWith(SpringSimulation(liquidTabSpring, _position.value, index.toDouble(), _position.velocity));
  }

  void _activate(int index) {
    if (index == _pending) return; // already on its way: no duplicate navigation
    _keepFocus = index < _focusNodes.length && _focusNodes[index].hasFocus ? index : null;
    _pending = index;
    _pendingTimer?.cancel();
    _pendingTimer = Timer(LiquidTabBar.pendingTimeout, () {
      if (!mounted) return;
      _pending = null;
      _pendingTimer = null;
      if (widget.selectedIndex != _target) _moveTo(widget.selectedIndex);
    });
    if (widget.selectedIndex == index && _target == index) {
      // Re-selecting the current item navigates (e.g. back to the page's
      // root) but needs no lens movement; nothing is pending afterwards.
      _clearPending();
    } else {
      _moveTo(index);
    }
    widget.onSelected(index);
  }

  void _moveFocus(int visualDelta) {
    final int count = widget.items.length;
    if (count == 0) return;
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final int delta = rtl ? -visualDelta : visualDelta;
    int current = _focusNodes.indexWhere((node) => node.hasFocus);
    if (current < 0) current = _target ?? 0;
    _focusNodes[(current + delta) % count].requestFocus();
  }

  void _focusEdge({required bool first}) {
    if (_focusNodes.isEmpty) return;
    (first ? _focusNodes.first : _focusNodes.last).requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final int count = widget.items.length;
    final bool stacked = widget.layout == LiquidTabLayout.stacked;
    final TextDirection direction = Directionality.of(context);
    final double radius = stacked ? AppRadii.lg : AppRadii.pill;

    final Widget items = Row(
      children: [
        for (int i = 0; i < count; i++)
          Expanded(
            child: LiquidTabItem(
              data: widget.items[i],
              selected: i == _target,
              pressed: i == _pressed,
              layout: widget.layout,
              focusNode: _focusNodes[i],
              reduced: _reduced,
              onPressedChanged: (value) => setState(() => _pressed = value ? i : (_pressed == i ? null : _pressed)),
              onActivate: () => _activate(i),
            ),
          ),
      ],
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: Shortcuts(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.arrowLeft): _MoveFocusIntent(-1),
          SingleActivator(LogicalKeyboardKey.arrowRight): _MoveFocusIntent(1),
          SingleActivator(LogicalKeyboardKey.home): _EdgeFocusIntent(first: true),
          SingleActivator(LogicalKeyboardKey.end): _EdgeFocusIntent(first: false),
        },
        child: Actions(
          actions: {
            _MoveFocusIntent: CallbackAction<_MoveFocusIntent>(onInvoke: (intent) => _moveFocus(intent.visualDelta)),
            _EdgeFocusIntent: CallbackAction<_EdgeFocusIntent>(onInvoke: (intent) => _focusEdge(first: intent.first)),
          },
          child: FocusTraversalGroup(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final double itemWidth = count == 0 ? 0 : constraints.maxWidth / count;
                return Stack(
                  children: [
                    Positioned(
                      top: 0,
                      bottom: 0,
                      left: 0,
                      width: itemWidth,
                      child: IgnorePointer(
                        child: FadeTransition(
                          opacity: _visibility,
                          child: AnimatedBuilder(
                            animation: _position,
                            builder: (context, child) {
                              final double position = _position.value;
                              final double visualIndex = direction == TextDirection.rtl
                                  ? (count - 1) - position
                                  : position;
                              // Stretch along the path while travelling (velocity
                              // in items per second), never while resting.
                              final double stretch = _reduced ? 0 : (_position.velocity.abs() * 0.03).clamp(0.0, 0.14);
                              return Transform(
                                alignment: Alignment.center,
                                transform: Matrix4.translationValues(visualIndex * itemWidth, 0, 0)
                                  ..multiply(Matrix4.diagonal3Values(1 + stretch, 1 - stretch * 0.35, 1)),
                                child: child,
                              );
                            },
                            child: Padding(
                              padding: EdgeInsets.all(stacked ? 3 : 2),
                              child: LiquidLens(
                                key: const ValueKey('liquid-tab-lens'),
                                borderRadius: BorderRadius.circular(radius),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    items,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _MoveFocusIntent extends Intent {
  const _MoveFocusIntent(this.visualDelta);

  /// -1 = the item to the left on screen, 1 = to the right.
  final int visualDelta;
}

class _EdgeFocusIntent extends Intent {
  const _EdgeFocusIntent({required this.first});

  final bool first;
}

/// One item of a [LiquidTabBar]: icon and label with press feedback, focus
/// ring and its own accessibility node (button, selected state, label).
class LiquidTabItem extends StatefulWidget {
  const LiquidTabItem({
    super.key,
    required this.data,
    required this.selected,
    required this.pressed,
    required this.layout,
    required this.focusNode,
    required this.reduced,
    required this.onPressedChanged,
    required this.onActivate,
  });

  final LiquidTabItemData data;
  final bool selected;
  final bool pressed;
  final LiquidTabLayout layout;
  final FocusNode focusNode;
  final bool reduced;
  final ValueChanged<bool> onPressedChanged;
  final VoidCallback onActivate;

  @override
  State<LiquidTabItem> createState() => _LiquidTabItemState();
}

class _LiquidTabItemState extends State<LiquidTabItem> {
  bool _focused = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final MuseumColors colors = MuseumColors.of(context);
    final bool selected = widget.selected;
    final bool stacked = widget.layout == LiquidTabLayout.stacked;
    final bool reduced = widget.reduced;
    final Duration fade = reduced ? AppMotion.reducedFade : AppMotion.fast;
    final Color iconColor = selected ? scheme.primary : (_hovered ? scheme.onSurface : colors.mutedText);
    final Color labelColor = selected ? scheme.onSurface : (_hovered ? scheme.onSurface : colors.mutedText);
    final BorderRadius radius = BorderRadius.circular(stacked ? AppRadii.lg : AppRadii.pill);

    final Widget icon = AnimatedSwitcher(
      duration: fade,
      switchInCurve: AppMotion.emphasizedDecelerate,
      switchOutCurve: AppMotion.emphasizedAccelerate,
      transitionBuilder: (child, animation) => reduced
          ? FadeTransition(opacity: animation, child: child)
          : FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: Tween<double>(begin: 0.8, end: 1).animate(animation), child: child),
            ),
      child: Icon(
        selected ? (widget.data.selectedIcon ?? widget.data.icon) : widget.data.icon,
        key: ValueKey(selected),
        size: stacked ? 24 : 20,
        color: iconColor,
      ),
    );
    final Widget label = AnimatedDefaultTextStyle(
      duration: fade,
      curve: AppMotion.standard,
      style: AppTypography.withWeight(
        (stacked ? theme.textTheme.labelMedium : theme.textTheme.labelLarge)!,
        selected ? FontWeight.w700 : FontWeight.w500,
      ).copyWith(color: labelColor, height: 1.2),
      child: Text(widget.data.label, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
    );

    final Widget content = stacked
        ? Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [icon, const SizedBox(height: 3), label],
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              const SizedBox(width: AppSpacing.sm),
              Flexible(child: label),
            ],
          );

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: widget.data.label,
      onTap: widget.onActivate,
      child: FocusRing(
        focused: _focused,
        borderRadius: radius,
        gap: 1,
        child: FocusableActionDetector(
          focusNode: widget.focusNode,
          mouseCursor: SystemMouseCursors.click,
          onShowFocusHighlight: (value) => setState(() => _focused = value),
          onShowHoverHighlight: (value) => setState(() => _hovered = value),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onActivate()),
            ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: (_) => widget.onActivate()),
          },
          child: ExcludeSemantics(
            child: GestureDetector(
              key: widget.data.key,
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) => widget.onPressedChanged(true),
              onTapUp: (_) => widget.onPressedChanged(false),
              onTapCancel: () => widget.onPressedChanged(false),
              onTap: widget.onActivate,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: stacked ? LiquidTabBar.stackedItemHeight : AppTargets.minTouch),
                child: AnimatedScale(
                  scale: widget.pressed && !reduced ? 0.9 : 1,
                  duration: widget.pressed ? AppMotion.micro : AppMotion.medium,
                  curve: widget.pressed ? Curves.easeOutCubic : Curves.easeOutBack,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: stacked ? AppSpacing.xs : AppSpacing.md),
                    child: Center(heightFactor: 1, child: content),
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
