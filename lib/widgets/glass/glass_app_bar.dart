import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../theme/glass_theme.dart';
import 'glass_container.dart';
import 'glass_icon_button.dart';

/// The glass top bar ([GlassMaterial.floating]): page content scrolls
/// beneath it and is blurred (by the bar only, never the whole page).
///
/// A back button appears automatically when the route can be popped; its
/// arrow points right in Arabic (RTL) and left in English.
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GlassAppBar({
    super.key,
    this.title,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
  });

  static const double height = 64;

  final Widget? title;
  final Widget? leading;
  final List<Widget> actions;
  final bool automaticallyImplyLeading;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool canPop = ModalRoute.of(context)?.canPop ?? false;
    final Widget? lead =
        leading ??
        (automaticallyImplyLeading && canPop
            ? GlassIconButton(
                icon: Icons.arrow_back,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.maybePop(context),
                glass: false,
              )
            : null);
    final double padding = AppSpacing.pagePadding(WindowClass.of(context));

    return Semantics(
      container: true,
      child: GlassContainer(
        material: GlassMaterial.floating,
        borderRadius: BorderRadius.zero,
        showShadow: false,
        showEdge: false,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: GlassTheme.of(context).edge)),
          ),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: height,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: padding - AppSpacing.sm),
                child: Row(
                  children: [
                    if (lead != null) ...[lead, const SizedBox(width: AppSpacing.xs)],
                    if (lead == null) const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: DefaultTextStyle.merge(
                        style: theme.textTheme.titleLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        child: Semantics(header: true, child: title ?? const SizedBox.shrink()),
                      ),
                    ),
                    for (final Widget action in actions) ...[const SizedBox(width: AppSpacing.sm), action],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
