import 'package:material_ui/material_ui.dart';

import '../../theme/app_motion.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_typography.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import 'focus_ring.dart';
import 'glass_container.dart';

/// One destination of [GlassNavigationBar] / [GlassNavigationRail].
@immutable
class GlassNavigationDestination {
  const GlassNavigationDestination({required this.icon, required this.label, this.selectedIcon});

  final IconData icon;
  final IconData? selectedIcon;
  final String label;
}

/// Mobile navigation: a floating glass bar at the bottom of the screen.
class GlassNavigationBar extends StatelessWidget {
  const GlassNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final List<GlassNavigationDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(AppSpacing.smd, 0, AppSpacing.smd, AppSpacing.smd),
      child: GlassContainer(
        level: GlassLevel.elevated,
        padding: const EdgeInsets.all(AppSpacing.xs + 2),
        child: FocusTraversalGroup(
          child: Row(
            children: [
              for (int i = 0; i < destinations.length; i++)
                Expanded(
                  child: _NavigationItem(
                    destination: destinations[i],
                    selected: i == selectedIndex,
                    onTap: () => onDestinationSelected(i),
                    layout: _ItemLayout.stacked,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tablet and desktop navigation: a glass rail on the start side
/// (right in Arabic). [extended] shows labels beside the icons.
class GlassNavigationRail extends StatelessWidget {
  const GlassNavigationRail({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.extended = false,
    this.header,
    this.footer,
  });

  final List<GlassNavigationDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final bool extended;
  final Widget? header;
  final Widget? footer;

  static const double compactWidth = 96;
  static const double extendedWidth = 248;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      level: GlassLevel.elevated,
      padding: const EdgeInsets.all(AppSpacing.smd),
      child: SizedBox(
        width: (extended ? extendedWidth : compactWidth) - AppSpacing.smd * 2,
        child: FocusTraversalGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (header != null) ...[header!, const SizedBox(height: AppSpacing.lg)],
              for (int i = 0; i < destinations.length; i++) ...[
                _NavigationItem(
                  destination: destinations[i],
                  selected: i == selectedIndex,
                  onTap: () => onDestinationSelected(i),
                  layout: extended ? _ItemLayout.row : _ItemLayout.stacked,
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
              const Spacer(),
              ?footer,
            ],
          ),
        ),
      ),
    );
  }
}

enum _ItemLayout { stacked, row }

class _NavigationItem extends StatefulWidget {
  const _NavigationItem({
    required this.destination,
    required this.selected,
    required this.onTap,
    required this.layout,
  });

  final GlassNavigationDestination destination;
  final bool selected;
  final VoidCallback onTap;
  final _ItemLayout layout;

  @override
  State<_NavigationItem> createState() => _NavigationItemState();
}

class _NavigationItemState extends State<_NavigationItem> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final MuseumColors colors = MuseumColors.of(context);
    final bool selected = widget.selected;
    final Duration duration = AppMotion.reduced(context) ? Duration.zero : AppMotion.medium;
    final Color foreground = selected ? scheme.onSurface : colors.mutedText;
    final Color indicator = scheme.primary.withValues(alpha: theme.brightness == Brightness.dark ? 0.18 : 0.10);
    final BorderRadius radius = BorderRadius.circular(AppRadii.md);
    final Icon icon = Icon(
      selected ? (widget.destination.selectedIcon ?? widget.destination.icon) : widget.destination.icon,
      color: selected ? scheme.primary : colors.mutedText,
      size: 22,
    );
    final TextStyle label = AppTypography.withWeight(
      (widget.layout == _ItemLayout.row ? theme.textTheme.labelLarge : theme.textTheme.labelSmall)!,
      selected ? FontWeight.w600 : FontWeight.w500,
    ).copyWith(color: foreground);

    final Widget content = switch (widget.layout) {
      // `min`: as a Scaffold.bottomNavigationBar the bar receives loose
      // constraints up to the full window height; a `max` column would
      // stretch the bar over the whole page.
      _ItemLayout.stacked => Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: duration,
              curve: AppMotion.standard,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                color: selected ? indicator : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadii.pill),
              ),
              child: icon,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              widget.destination.label,
              style: label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      _ItemLayout.row => AnimatedContainer(
          duration: duration,
          curve: AppMotion.standard,
          decoration: BoxDecoration(
            color: selected ? indicator : Colors.transparent,
            borderRadius: radius,
            border: BorderDirectional(
              start: BorderSide(
                color: selected ? colors.accentGold : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            children: [
              icon,
              const SizedBox(width: AppSpacing.smd),
              Expanded(
                child: Text(widget.destination.label, style: label, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
    };

    return FocusRing(
      focused: _focused,
      borderRadius: radius,
      gap: 1,
      child: Semantics(
        selected: selected,
        button: true,
        inMutuallyExclusiveGroup: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            onFocusChange: (value) => setState(() => _focused = value),
            borderRadius: radius,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: widget.layout == _ItemLayout.row ? AppTargets.minTouch : 60,
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
