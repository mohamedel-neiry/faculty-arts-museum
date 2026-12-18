import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../models/admin_artifact.dart';
import '../../models/artifact.dart';
import '../../providers/admin_artifact_providers.dart';
import '../../routing/app_routes.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/glass/glass_card.dart';
import '../../widgets/glass/glass_chip.dart';
import '../../widgets/glass/glass_dialog.dart';
import '../../widgets/glass/glass_icon_button.dart';
import '../../widgets/glass/glass_loading_indicator.dart';
import '../../widgets/glass/glass_scaffold.dart';
import '../../widgets/glass/glass_search_field.dart';
import '../../widgets/glass/glass_states.dart';

enum _PublishedFilter { all, published, draft }

class AdminArtifactsListScreen extends ConsumerStatefulWidget {
  const AdminArtifactsListScreen({super.key});

  @override
  ConsumerState<AdminArtifactsListScreen> createState() => _AdminArtifactsListScreenState();
}

class _AdminArtifactsListScreenState extends ConsumerState<AdminArtifactsListScreen> {
  String _query = '';
  _PublishedFilter _filter = _PublishedFilter.all;

  List<AdminArtifact> _apply(List<AdminArtifact> artifacts) {
    final String q = _query.trim().toLowerCase();
    return [
      for (final AdminArtifact artifact in artifacts)
        if (_matchesFilter(artifact) && _matchesQuery(artifact, q)) artifact,
    ];
  }

  bool _matchesFilter(AdminArtifact artifact) => switch (_filter) {
        _PublishedFilter.all => true,
        _PublishedFilter.published => artifact.published,
        _PublishedFilter.draft => !artifact.published,
      };

  bool _matchesQuery(AdminArtifact artifact, String q) {
    if (q.isEmpty) return true;
    final String ar = (artifact.ar[ArtifactField.name] ?? '').toLowerCase();
    final String en = (artifact.en[ArtifactField.name] ?? '').toLowerCase();
    final String period = (artifact.ar[ArtifactField.periodDynasty] ?? '').toLowerCase();
    final String category = (artifact.categoryId ?? '').toLowerCase();
    return ar.contains(q) || en.contains(q) || period.contains(q) || category.contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<List<AdminArtifact>> artifacts = ref.watch(adminArtifactsProvider);

    return GlassScaffold(
      title: Text(l10n.adminManageArtifacts),
      actions: [
        GlassIconButton(
          icon: Icons.add,
          tooltip: l10n.adminAddArtifact,
          glass: false,
          onPressed: () => context.go(AppRoute.adminArtifactNew.path),
        ),
      ],
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GlassSearchField(
              hintText: l10n.adminSearchArtifacts,
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                GlassChip(
                  label: l10n.adminFilterAll,
                  selected: _filter == _PublishedFilter.all,
                  onPressed: () => setState(() => _filter = _PublishedFilter.all),
                ),
                GlassChip(
                  label: l10n.adminFilterPublished,
                  selected: _filter == _PublishedFilter.published,
                  onPressed: () => setState(() => _filter = _PublishedFilter.published),
                ),
                GlassChip(
                  label: l10n.adminFilterDrafts,
                  selected: _filter == _PublishedFilter.draft,
                  onPressed: () => setState(() => _filter = _PublishedFilter.draft),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: artifacts.when(
                data: (list) {
                  final List<AdminArtifact> filtered = _apply(list);
                  if (filtered.isEmpty) {
                    return GlassEmptyState(
                      title: l10n.adminNoArtifactsYet,
                      message: l10n.adminNoArtifactsYetMessage,
                    );
                  }
                  return ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) => _ArtifactRow(artifact: filtered[index]),
                  );
                },
                loading: () => const Center(child: GlassLoadingIndicator()),
                error: (error, _) => GlassErrorState(
                  title: l10n.adminDashboardStatsError,
                  onRetry: () => ref.invalidate(adminArtifactsProvider),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArtifactRow extends ConsumerWidget {
  const _ArtifactRow({required this.artifact});

  final AdminArtifact artifact;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, AppLocalizations l10n) async {
    final bool confirmed = await showGlassConfirmDialog(
      context: context,
      title: l10n.adminDeleteConfirmTitle,
      message: l10n.adminDeleteConfirmMessage(artifact.nameAr),
      confirmLabel: l10n.adminDeleteConfirmAction,
      destructive: true,
    );
    if (!confirmed) return;
    await ref.read(adminArtifactRepositoryProvider).delete(artifact.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GlassCard(
      onTap: () => context.go(
        AppRoute.adminArtifactEdit.path.replaceFirst(':${AppRoute.artifactIdParam}', artifact.id),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(artifact.nameAr, style: Theme.of(context).textTheme.titleMedium),
                if ((artifact.ar[ArtifactField.periodDynasty] ?? '').isNotEmpty)
                  Text(
                    artifact.ar[ArtifactField.periodDynasty]!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          GlassChip(
            label: artifact.published ? l10n.adminFilterPublished : l10n.adminFilterDrafts,
            selected: artifact.published,
            onPressed: () => ref.read(adminArtifactRepositoryProvider).setPublished(artifact.id, !artifact.published),
          ),
          const SizedBox(width: AppSpacing.sm),
          GlassIconButton(
            icon: Icons.delete_outline,
            tooltip: l10n.adminDeleteConfirmAction,
            glass: false,
            onPressed: () => _confirmDelete(context, ref, l10n),
          ),
        ],
      ),
    );
  }
}
