import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../theme/app_tokens.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import 'glass_container.dart';

/// A pill-shaped liquid-glass search field ([GlassMaterial.liquid]) with a
/// leading search icon and a clear button that appears once something is
/// typed. Hover and focus move the glass towards the floating material and
/// focus tints the rim with the primary colour.
class GlassSearchField extends StatefulWidget {
  const GlassSearchField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
  });

  /// Created and disposed internally when null.
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Placeholder; also the field's accessible name.
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  @override
  State<GlassSearchField> createState() => _GlassSearchFieldState();
}

class _GlassSearchFieldState extends State<GlassSearchField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;
  bool _hovered = false;

  TextEditingController get _controller => widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focusNode => widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_rebuild);
    _focusNode.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(GlassSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownController)?.removeListener(_rebuild);
      _controller.addListener(_rebuild);
    }
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocusNode)?.removeListener(_rebuild);
      _focusNode.addListener(_rebuild);
    }
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _controller.removeListener(_rebuild);
    _focusNode.removeListener(_rebuild);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final bool focused = _focusNode.hasFocus;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GlassContainer(
        material: GlassMaterial.liquid,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        edgeColor: focused ? theme.colorScheme.primary : null,
        emphasis: focused ? 0.6 : (_hovered ? 0.35 : 0),
        showShadow: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTargets.minTouch),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(start: AppSpacing.md, end: AppSpacing.sm),
                child: ExcludeSemantics(child: Icon(Icons.search, color: colors.mutedText, size: 20)),
              ),
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  autofocus: widget.autofocus,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  textInputAction: TextInputAction.search,
                  style: theme.textTheme.bodyLarge,
                  decoration: InputDecoration(
                    hintText: widget.hintText,
                    filled: false,
                    isDense: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              if (_controller.text.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  tooltip: AppLocalizations.of(context).clearSearch,
                  onPressed: _clear,
                )
              else
                const SizedBox(width: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}
