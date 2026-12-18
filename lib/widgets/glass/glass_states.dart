import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../theme/app_tokens.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import '../motion/entrance.dart';
import 'glass_button.dart';
import 'glass_container.dart';

/// Nothing to show yet (an empty search, an empty list of favorites).
class GlassEmptyState extends StatelessWidget {
  const GlassEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.inventory_2_outlined,
    this.action,
  });

  final String title;
  final String? message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return _GlassStatusView(
      icon: icon,
      color: MuseumColors.of(context).accentGold,
      title: title,
      message: message,
      action: action,
    );
  }
}

/// Something failed; offers a retry when [onRetry] is given.
class GlassErrorState extends StatelessWidget {
  const GlassErrorState({
    super.key,
    required this.title,
    this.message,
    this.onRetry,
    this.retryLabel,
    this.icon = Icons.error_outline,
  });

  final String title;
  final String? message;
  final VoidCallback? onRetry;

  /// Defaults to the localised "Try again".
  final String? retryLabel;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return _GlassStatusView(
      icon: icon,
      color: Theme.of(context).colorScheme.error,
      title: title,
      message: message,
      liveRegion: true,
      action: onRetry == null
          ? null
          : GlassButton(
              label: retryLabel ?? AppLocalizations.of(context).retry,
              icon: Icons.refresh,
              variant: GlassButtonVariant.secondary,
              onPressed: onRetry,
            ),
    );
  }
}

/// An action completed.
class GlassSuccessState extends StatelessWidget {
  const GlassSuccessState({
    super.key,
    required this.title,
    this.message,
    this.icon = Icons.check_circle_outline,
    this.action,
  });

  final String title;
  final String? message;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return _GlassStatusView(
      icon: icon,
      color: MuseumColors.of(context).success,
      title: title,
      message: message,
      action: action,
      liveRegion: true,
    );
  }
}

/// Shared layout of the three status views: a tinted crystal-glass icon
/// disc (rim light and highlight, no blur), a title, an optional message
/// and action. It draws no glass panel of its own, so it can sit inside a
/// card without stacking surfaces.
class _GlassStatusView extends StatelessWidget {
  const _GlassStatusView({
    required this.icon,
    required this.color,
    required this.title,
    this.message,
    this.action,
    this.liveRegion = false,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? message;
  final Widget? action;
  final bool liveRegion;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      liveRegion: liveRegion,
      child: Entrance(
        rise: 8,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppBreakpoints.readableWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlassContainer(
                key: const ValueKey('glass-status-disc'),
                material: GlassMaterial.crystal,
                borderRadius: BorderRadius.circular(AppRadii.pill),
                fill: color.withValues(alpha: 0.10),
                edgeColor: color.withValues(alpha: 0.35),
                showShadow: false,
                blurBackdrop: false,
                child: SizedBox.square(
                  dimension: 64,
                  child: ExcludeSemantics(child: Icon(icon, color: color, size: 28)),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(title, style: textTheme.titleLarge, textAlign: TextAlign.center),
              if (message != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  message!,
                  style: textTheme.bodyMedium?.copyWith(color: MuseumColors.of(context).mutedText),
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...[const SizedBox(height: AppSpacing.lg), action!],
            ],
          ),
        ),
      ),
    );
  }
}
