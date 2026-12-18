import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_tokens.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import 'glass_button.dart';
import 'glass_container.dart';

/// Shows [builder]'s dialog over the theme's softly tinted barrier.
///
/// The dialog settles in with a fade and a spring-like 4 % scale (a plain
/// fade when motion is reduced). Escape and a tap on the barrier dismiss it.
///
/// There is no full-screen blur behind the dialog (spec Part 12: no
/// expensive full-screen blur; on the web it would be redone on every frame
/// while anything moves). The dialog's own surface is soft frosted glass
/// ([GlassMaterial.frosted]), which blurs only the area it covers, so its text
/// stays readable over any page. [blurBackground] is kept for compatibility
/// and only matters when set to true explicitly: it adds a light barrier blur
/// for a caller that really needs one. [barrierColor] defaults to the theme's
/// barrier; dialogs over content that repaints every frame pass a denser one.
Future<T?> showGlassDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool blurBackground = false,
  Color? barrierColor,
}) {
  final GlassTheme glass = GlassTheme.of(context);
  final bool reduced = AppMotion.reduced(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: barrierColor ?? glass.barrier,
    transitionDuration: reduced ? AppMotion.reducedFade : AppMotion.medium,
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      final Animation<double> curved = animation.drive(CurveTween(curve: AppMotion.emphasizedDecelerate));
      return Stack(
        children: [
          if (blurBackground && !glass.reduceTransparency)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: curved,
                  builder: (context, _) {
                    final double sigma = 4 * curved.value;
                    return BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                      child: const SizedBox.expand(),
                    );
                  },
                ),
              ),
            ),
          SafeArea(
            child: FadeTransition(
              opacity: curved,
              child: reduced
                  ? Builder(builder: builder)
                  : ScaleTransition(
                      scale: curved.drive(Tween<double>(begin: 0.96, end: 1)),
                      child: Builder(builder: builder),
                    ),
            ),
          ),
        ],
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) => child,
  );
}

/// A glass dialog: optional icon, title, content and actions, on soft
/// frosted glass ([GlassMaterial.frosted]: dense text over unknown content
/// stays readable whatever the visitor's glass clarity).
/// Actions stack vertically when the dialog is too narrow for one row.
class GlassDialog extends StatelessWidget {
  const GlassDialog({
    super.key,
    required this.title,
    this.icon,
    this.iconColor,
    this.content,
    this.actions = const [],
    this.maxWidth = 480,
  });

  final String title;
  final IconData? icon;
  final Color? iconColor;
  final Widget? content;
  final List<Widget> actions;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final MuseumColors colors = MuseumColors.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Material(
            type: MaterialType.transparency,
            child: GlassContainer(
              material: GlassMaterial.frosted,
              borderRadius: BorderRadius.circular(AppRadii.xl),
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Semantics(
                scopesRoute: true,
                namesRoute: true,
                explicitChildNodes: true,
                label: title,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, color: iconColor ?? colors.accentGold, size: 28),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      Text(title, style: textTheme.headlineSmall),
                      if (content != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        DefaultTextStyle.merge(
                          style: textTheme.bodyLarge?.copyWith(color: colors.mutedText),
                          child: content!,
                        ),
                      ],
                      if (actions.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.lg),
                        OverflowBar(
                          alignment: MainAxisAlignment.end,
                          overflowAlignment: OverflowBarAlignment.end,
                          spacing: AppSpacing.sm,
                          overflowSpacing: AppSpacing.sm,
                          children: actions,
                        ),
                      ],
                    ],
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

/// A yes/no question. Pops `true` when confirmed and `false` when cancelled.
/// Focus starts on Cancel, so pressing Enter never confirms by accident.
class GlassConfirmDialog extends StatelessWidget {
  const GlassConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel,
    this.destructive = false,
    this.icon,
  });

  final String title;
  final String message;
  final String confirmLabel;

  /// Defaults to the localised "Cancel".
  final String? cancelLabel;

  /// Shows the confirm action in the error colour (deleting, resetting).
  final bool destructive;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return GlassDialog(
      title: title,
      icon: icon ?? (destructive ? Icons.warning_amber_rounded : Icons.help_outline),
      iconColor: destructive ? Theme.of(context).colorScheme.error : null,
      content: Text(message),
      actions: [
        GlassButton(
          label: cancelLabel ?? AppLocalizations.of(context).cancel,
          variant: GlassButtonVariant.quiet,
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        GlassButton(label: confirmLabel, destructive: destructive, onPressed: () => Navigator.of(context).pop(true)),
      ],
    );
  }
}

/// Asks a yes/no question; resolves to false when dismissed.
Future<bool> showGlassConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = false,
  IconData? icon,
}) async {
  final bool? confirmed = await showGlassDialog<bool>(
    context: context,
    builder: (context) => GlassConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      destructive: destructive,
      icon: icon,
    ),
  );
  return confirmed ?? false;
}
