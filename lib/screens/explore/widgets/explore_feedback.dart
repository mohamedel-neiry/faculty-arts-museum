import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_failure.dart';
import '../../../localization/generated/app_localizations.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/glass/glass_states.dart';

/// A failed request, explained according to why it failed, with Retry.
class ExploreFailureView extends StatelessWidget {
  const ExploreFailureView({super.key, required this.failure, required this.onRetry});

  final ApiFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final (String title, String message, IconData icon) = switch (failure.kind) {
      ApiFailureKind.noConnection => (
        l10n.exploreErrorNoConnectionTitle,
        l10n.exploreErrorNoConnectionBody,
        Icons.wifi_off,
      ),
      ApiFailureKind.connectionTimeout => (
        l10n.exploreErrorConnectionTimeoutTitle,
        l10n.exploreErrorConnectionTimeoutBody,
        Icons.timer_off_outlined,
      ),
      ApiFailureKind.receiveTimeout => (
        l10n.exploreErrorReceiveTimeoutTitle,
        l10n.exploreErrorReceiveTimeoutBody,
        Icons.hourglass_bottom,
      ),
      ApiFailureKind.server when failure.isNotFound => (
        l10n.exploreErrorNotFoundTitle,
        l10n.exploreErrorNotFoundBody,
        Icons.search_off,
      ),
      ApiFailureKind.server => (
        l10n.exploreErrorServerTitle,
        l10n.exploreErrorServerBody('${failure.statusCode ?? '—'}'),
        Icons.cloud_off,
      ),
      ApiFailureKind.invalidData => (
        l10n.exploreErrorInvalidDataTitle,
        l10n.exploreErrorInvalidDataBody,
        Icons.data_object,
      ),
      ApiFailureKind.cancelled || ApiFailureKind.unexpected => (
        l10n.exploreErrorUnexpectedTitle,
        l10n.exploreErrorUnexpectedBody,
        Icons.error_outline,
      ),
    };
    return GlassErrorState(
      key: ValueKey('explore-error-${failure.kind.name}'),
      title: title,
      message: message,
      icon: icon,
      onRetry: onRetry,
    );
  }
}

/// States that the Explore content comes from an external source, not from
/// the faculty museum, and that it is in English.
class ExternalSourceNotice extends StatelessWidget {
  const ExternalSourceNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final ThemeData theme = Theme.of(context);
    return Semantics(
      container: true,
      child: DecoratedBox(
        key: const ValueKey('explore-source-notice'),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(color: colors.accentGold.withValues(alpha: 0.45)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.smd),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.public, size: 18, color: colors.accentGold),
              const SizedBox(width: AppSpacing.smd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.exploreSourceNotice, style: theme.textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      l10n.exploreEnglishOnlyNotice,
                      style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
