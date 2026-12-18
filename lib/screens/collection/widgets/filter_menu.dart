import 'package:material_ui/material_ui.dart';

import '../../../theme/app_motion.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/glass_theme.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/collection/source_text.dart';
import '../../../widgets/glass/focus_ring.dart';
import '../../../widgets/glass/glass_container.dart';

/// One entry of a [FilterMenu]. A null [value] is the "All" entry.
class FilterMenuEntry {
  const FilterMenuEntry({required this.value, required this.label, this.count, this.source = false});

  final String? value;
  final String label;
  final int? count;

  /// Verbatim Arabic catalogue text, laid out with [SourceText].
  final bool source;
}

/// A compact glass filter button of the collection toolbar: a small label
/// above the current choice, opening a menu of [entries].
///
/// Unlike `GlassDropdown`, entries can be verbatim Arabic catalogue text
/// (museum and city names keep their right-to-left layout in English) and
/// carry the number of artifacts they hold.
class FilterMenu extends StatefulWidget {
  const FilterMenu({
    super.key,
    required this.id,
    required this.label,
    required this.entries,
    required this.value,
    required this.onChanged,
  });

  /// Stable name used in widget keys (`filter-museum`, `filter-option-museum-m01`).
  final String id;
  final String label;
  final List<FilterMenuEntry> entries;
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  State<FilterMenu> createState() => _FilterMenuState();
}

class _FilterMenuState extends State<FilterMenu> {
  final MenuController _menu = MenuController();
  final FocusNode _focusNode = FocusNode(debugLabel: 'FilterMenu');
  bool _open = false;
  bool _focused = false;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  FilterMenuEntry? get _selected {
    for (final FilterMenuEntry entry in widget.entries) {
      if (entry.value == widget.value) return entry;
    }
    return null;
  }

  Widget _entryLabel(FilterMenuEntry entry, TextStyle? style) => entry.source
      ? SourceText(entry.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: style)
      : Text(entry.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: style);

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final FilterMenuEntry? selected = _selected;
    final BorderRadius radius = BorderRadius.circular(AppRadii.md);
    final bool active = widget.value != null && widget.entries.first.value == null;

    return LayoutBuilder(
      builder: (context, constraints) => MenuAnchor(
        controller: _menu,
        childFocusNode: _focusNode,
        onOpen: () => setState(() => _open = true),
        onClose: () => setState(() => _open = false),
        alignmentOffset: const Offset(0, AppSpacing.xs),
        style: MenuStyle(
          minimumSize: WidgetStatePropertyAll(Size(constraints.maxWidth, 0)),
          maximumSize: WidgetStatePropertyAll(Size(constraints.maxWidth.clamp(240, 420), 400)),
        ),
        menuChildren: [
          for (final FilterMenuEntry entry in widget.entries)
            MenuItemButton(
              key: ValueKey('filter-option-${widget.id}-${entry.value ?? 'all'}'),
              onPressed: () => widget.onChanged(entry.value),
              leadingIcon: SizedBox(
                width: 20,
                child: entry.value == widget.value
                    ? Icon(Icons.check, size: 18, color: theme.colorScheme.primary)
                    : null,
              ),
              trailingIcon: entry.count == null
                  ? null
                  : Text(
                      '${entry.count}',
                      style: AppTypography.tabular(theme.textTheme.labelMedium!).copyWith(color: colors.mutedText),
                    ),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: (constraints.maxWidth.clamp(240, 420)) - 120),
                child: _entryLabel(entry, theme.textTheme.bodyMedium),
              ),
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
              level: GlassLevel.subtle,
              borderRadius: radius,
              edgeColor: _open || active ? theme.colorScheme.primary.withValues(alpha: 0.6) : null,
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  key: ValueKey('filter-${widget.id}'),
                  focusNode: _focusNode,
                  onTap: () => _menu.isOpen ? _menu.close() : _menu.open(),
                  onFocusChange: (value) => setState(() => _focused = value),
                  borderRadius: radius,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 56),
                    // The label above already names this control; its visible content is
                    // hidden from screen readers here, inside the InkWell, so the tap and focus
                    // actions stay on the node.
                    child: ExcludeSemantics(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(color: colors.mutedText, height: 1.4),
                                  ),
                                  if (selected != null)
                                    _entryLabel(
                                      selected,
                                      AppTypography.withWeight(
                                        theme.textTheme.bodyMedium!,
                                        FontWeight.w600,
                                      ).copyWith(height: 1.4),
                                    ),
                                ],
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
    );
  }
}
