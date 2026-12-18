import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import 'focus_ring.dart';

/// A settings row: an icon in a small glass tile, a title and subtitle, and
/// on the end side either a value with a chevron ([GlassSettingsTile.new])
/// or a switch ([GlassSettingsTile.toggle]).
///
/// The whole row is the touch target. A toggle row is announced as a single
/// switch with its title, and Enter / Space flip it.
class GlassSettingsTile extends StatefulWidget {
  const GlassSettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.onTap,
    this.trailing,
  })  : toggled = null,
        onToggle = null;

  const GlassSettingsTile.toggle({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required bool value,
    required ValueChanged<bool>? onChanged,
  })  : toggled = value,
        onToggle = onChanged,
        value = null,
        onTap = null,
        trailing = null;

  final IconData icon;
  final String title;
  final String? subtitle;

  /// Current value shown on the end side (navigation tiles).
  final String? value;
  final VoidCallback? onTap;

  /// Replaces the value and chevron.
  final Widget? trailing;

  final bool? toggled;
  final ValueChanged<bool>? onToggle;

  @override
  State<GlassSettingsTile> createState() => _GlassSettingsTileState();
}

class _GlassSettingsTileState extends State<GlassSettingsTile> {
  bool _focused = false;

  bool get _isToggle => widget.toggled != null;

  VoidCallback? get _action {
    if (_isToggle) {
      return widget.onToggle == null ? null : () => widget.onToggle!(!widget.toggled!);
    }
    return widget.onTap;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final GlassTheme glass = GlassTheme.of(context);
    final BorderRadius radius = BorderRadius.circular(AppRadii.md);

    final Widget? trailing = _isToggle
        ? ExcludeFocus(child: Switch(value: widget.toggled!, onChanged: widget.onToggle))
        : widget.trailing ??
            (widget.onTap == null && widget.value == null
                ? null
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.value != null)
                        Flexible(
                          child: Text(
                            widget.value!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(color: colors.accentGold),
                          ),
                        ),
                      if (widget.onTap != null) ...[
                        const SizedBox(width: AppSpacing.xs),
                        Icon(Icons.chevron_right, color: colors.mutedText, size: 20),
                      ],
                    ],
                  ));

    final Widget row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.smd, vertical: AppSpacing.smd),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: glass.fillFor(GlassLevel.subtle),
              borderRadius: BorderRadius.circular(AppRadii.smd),
              border: Border.all(color: glass.edge),
            ),
            child: SizedBox.square(
              dimension: 40,
              child: ExcludeSemantics(child: Icon(widget.icon, size: 20, color: colors.accentGold)),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.title, style: theme.textTheme.titleSmall),
                if (widget.subtitle != null)
                  Text(
                    widget.subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.smd),
            ConstrainedBox(constraints: const BoxConstraints(maxWidth: 200), child: trailing),
          ],
        ],
      ),
    );

    final Widget tile = FocusRing(
      focused: _focused,
      borderRadius: radius,
      gap: 1,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: _action,
          onFocusChange: (value) => setState(() => _focused = value),
          borderRadius: radius,
          child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 64), child: row),
        ),
      ),
    );
    return _isToggle ? MergeSemantics(child: tile) : Semantics(button: _action != null, child: tile);
  }
}
