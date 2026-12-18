import 'package:material_ui/material_ui.dart';

import '../../theme/app_motion.dart';
import '../../theme/app_tokens.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import 'focus_ring.dart';
import 'glass_container.dart';

/// One choice of a [GlassDropdown].
@immutable
class GlassDropdownItem<T> {
  const GlassDropdownItem({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// A liquid-glass select field ([GlassMaterial.liquid]) that opens a menu
/// of [items]. The menu itself uses the theme's menu style: a near-opaque
/// soft frosted panel, because it carries dense text over unknown content.
///
/// Built on [MenuAnchor]: the menu is keyboard navigable (arrow keys,
/// Enter, Escape) and the field reports its label, value and expanded
/// state to assistive technology.
class GlassDropdown<T> extends StatefulWidget {
  const GlassDropdown({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.label,
    this.hintText,
  });

  final List<GlassDropdownItem<T>> items;
  final T? value;

  /// Null disables the field.
  final ValueChanged<T>? onChanged;
  final String? label;
  final String? hintText;

  @override
  State<GlassDropdown<T>> createState() => _GlassDropdownState<T>();
}

class _GlassDropdownState<T> extends State<GlassDropdown<T>> {
  final MenuController _menu = MenuController();
  final FocusNode _focusNode = FocusNode(debugLabel: 'GlassDropdown');
  bool _open = false;
  bool _focused = false;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  GlassDropdownItem<T>? get _selected {
    for (final GlassDropdownItem<T> item in widget.items) {
      if (item.value == widget.value) return item;
    }
    return null;
  }

  void _toggle() => _menu.isOpen ? _menu.close() : _menu.open();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final GlassDropdownItem<T>? selected = _selected;
    final bool enabled = widget.onChanged != null;
    final BorderRadius radius = BorderRadius.circular(AppRadii.md);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          ExcludeSemantics(child: Text(widget.label!, style: theme.textTheme.labelLarge)),
          const SizedBox(height: AppSpacing.sm),
        ],
        LayoutBuilder(
          builder: (context, constraints) => MenuAnchor(
            controller: _menu,
            childFocusNode: _focusNode,
            onOpen: () => setState(() => _open = true),
            onClose: () => setState(() => _open = false),
            alignmentOffset: const Offset(0, AppSpacing.xs),
            style: MenuStyle(
              minimumSize: WidgetStatePropertyAll(Size(constraints.maxWidth, 0)),
              maximumSize: WidgetStatePropertyAll(Size(constraints.maxWidth, 360)),
            ),
            menuChildren: [
              for (final GlassDropdownItem<T> item in widget.items)
                MenuItemButton(
                  leadingIcon: item.icon == null ? null : Icon(item.icon, size: 20),
                  trailingIcon: item.value == widget.value
                      ? Icon(Icons.check, size: 18, color: theme.colorScheme.primary)
                      : null,
                  onPressed: enabled ? () => widget.onChanged!(item.value) : null,
                  child: Text(item.label),
                ),
            ],
            builder: (context, controller, child) => FocusRing(
              focused: _focused,
              borderRadius: radius,
              child: Semantics(
                button: true,
                expanded: _open,
                label: widget.label,
                value: selected?.label,
                child: GlassContainer(
                  material: GlassMaterial.liquid,
                  borderRadius: radius,
                  showShadow: false,
                  emphasis: _open || _focused ? 0.6 : 0,
                  edgeColor: _open ? theme.colorScheme.primary : null,
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      focusNode: _focusNode,
                      onTap: enabled ? _toggle : null,
                      onFocusChange: (value) => setState(() => _focused = value),
                      borderRadius: radius,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: AppTargets.minTouch),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.smd),
                          child: Row(
                            children: [
                              if (selected?.icon != null) ...[
                                Icon(selected!.icon, size: 20, color: colors.accentGold),
                                const SizedBox(width: AppSpacing.smd),
                              ],
                              Expanded(
                                child: ExcludeSemantics(
                                  child: Text(
                                    selected?.label ?? widget.hintText ?? '',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      color: selected == null ? colors.mutedText : null,
                                    ),
                                  ),
                                ),
                              ),
                              AnimatedRotation(
                                turns: _open ? 0.5 : 0,
                                duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.fast,
                                child: Icon(Icons.expand_more, color: colors.mutedText),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
