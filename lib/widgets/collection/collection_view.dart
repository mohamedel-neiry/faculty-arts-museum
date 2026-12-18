import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../models/museum_collection.dart';
import '../../providers/collection_providers.dart';
import '../../repositories/artifact_repository.dart';
import '../../theme/app_tokens.dart';
import '../../theme/museum_colors.dart';
import '../glass/glass_card.dart';
import '../glass/glass_loading_indicator.dart';
import '../glass/glass_states.dart';

/// Builds [builder] once the collection is loaded, with shared loading and
/// error states (retry reloads the collection).
class CollectionView extends ConsumerWidget {
  const CollectionView({super.key, required this.builder, this.loading});

  final Widget Function(BuildContext context, MuseumCollection collection) builder;

  /// Replaces the default loading indicator (e.g. a skeleton layout).
  final Widget? loading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<MuseumCollection> collection = ref.watch(collectionProvider);
    return collection.when(
      data: (data) => builder(context, data),
      loading: () => loading ?? const CollectionLoading(),
      error: (error, _) => CollectionError(error: error, onRetry: () => ref.invalidate(collectionProvider)),
    );
  }
}

class CollectionLoading extends StatelessWidget {
  const CollectionLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xxxl),
      child: Center(child: GlassLoadingIndicator()),
    );
  }
}

class CollectionError extends StatelessWidget {
  const CollectionError({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool integrity = error is SeedIntegrityException;
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl, horizontal: AppSpacing.lg),
      child: GlassErrorState(
        title: l10n.collectionLoadErrorTitle,
        message: integrity ? l10n.collectionIntegrityError : l10n.collectionLoadErrorBody,
        // A failed integrity check will not pass on retry.
        onRetry: integrity ? null : onRetry,
      ),
    );
  }
}

/// Notice shown in the English interface when an artifact has no approved
/// English text: the Arabic original is shown instead (spec §6).
class EnglishNotice extends StatelessWidget {
  const EnglishNotice({super.key, this.detailed = false});

  final bool detailed;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final ThemeData theme = Theme.of(context);
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.smd),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(color: colors.accentGold.withValues(alpha: 0.45)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.translate, size: 18, color: colors.accentGold),
            const SizedBox(width: AppSpacing.smd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.englishNotAvailable, style: theme.textTheme.titleSmall),
                  if (detailed) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(l10n.englishNotAvailableBody, style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
