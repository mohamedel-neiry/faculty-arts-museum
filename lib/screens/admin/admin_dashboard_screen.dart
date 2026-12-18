import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../models/admin_artifact.dart';
import '../../providers/admin_artifact_providers.dart';
import '../../providers/auth_providers.dart';
import '../../routing/app_routes.dart';
import '../../theme/app_tokens.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import '../../widgets/glass/glass_button.dart';
import '../../widgets/glass/glass_card.dart';
import '../../widgets/glass/glass_dashboard_card.dart';
import '../../widgets/glass/glass_icon_button.dart';
import '../../widgets/glass/glass_loading_indicator.dart';
import '../../widgets/glass/glass_scaffold.dart';
import '../../widgets/glass/glass_section_header.dart';
import '../../widgets/glass/glass_states.dart';

/// Admin dashboard home: catalog stats, recently changed artifacts, and
/// shortcuts to the artifact management screens. Only ever reached through
/// [AdminGuard] (wrapped by the router) — this screen itself assumes it is
/// already talking to a verified administrator.
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<AdminDashboardStats> stats = ref.watch(adminDashboardStatsProvider);
    final WindowClass window = WindowClass.of(context);

    return GlassScaffold(
      title: Text(l10n.adminDashboardTitle),
      actions: [
        GlassIconButton(
          icon: Icons.logout,
          tooltip: l10n.adminSignOut,
          glass: false,
          onPressed: () => ref.read(authServiceProvider).signOut(),
        ),
      ],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GlassSectionHeader(title: l10n.adminDashboardTitle, subtitle: l10n.adminDashboardSubtitle),
            const SizedBox(height: AppSpacing.lg),
            stats.when(
              data: (value) => _StatsGrid(stats: value, wide: window.isWide),
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                child: Center(child: GlassLoadingIndicator()),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: GlassErrorState(
                  title: l10n.adminDashboardStatsError,
                  onRetry: () => ref.invalidate(adminArtifactsProvider),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                GlassButton(
                  icon: Icons.add,
                  label: l10n.adminAddArtifact,
                  onPressed: () => context.go(AppRoute.adminArtifactNew.path),
                ),
                GlassButton(
                  icon: Icons.inventory_2_outlined,
                  variant: GlassButtonVariant.secondary,
                  label: l10n.adminManageArtifacts,
                  onPressed: () => context.go(AppRoute.adminArtifacts.path),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            GlassSectionHeader(title: l10n.adminRecentlyUpdated),
            const SizedBox(height: AppSpacing.md),
            stats.when(
              data: (value) => value.recentlyUpdated.isEmpty
                  ? GlassEmptyState(title: l10n.adminNoArtifactsYet, message: l10n.adminNoArtifactsYetMessage)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final AdminArtifact artifact in value.recentlyUpdated) ...[
                          _RecentArtifactTile(artifact: artifact),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                      ],
                    ),
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats, required this.wide});

  final AdminDashboardStats stats;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Widget> cards = [
      GlassDashboardCard(
        icon: Icons.inventory_2_outlined,
        label: l10n.adminStatsTotal,
        value: '${stats.total}',
      ),
      GlassDashboardCard(
        icon: Icons.check_circle_outline,
        label: l10n.adminStatsPublished,
        value: '${stats.published}',
      ),
      GlassDashboardCard(
        icon: Icons.edit_note,
        label: l10n.adminStatsDrafts,
        value: '${stats.drafts}',
      ),
      GlassDashboardCard(
        icon: Icons.warning_amber_rounded,
        label: l10n.adminStatsNeedsAttention,
        value: '${stats.needsAttention}',
      ),
    ];
    if (!wide) {
      return Column(
        children: [
          for (final Widget card in cards) ...[card, const SizedBox(height: AppSpacing.sm)],
        ],
      );
    }
    return Row(
      children: [
        for (final Widget card in cards) ...[
          Expanded(child: card),
          if (card != cards.last) const SizedBox(width: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _RecentArtifactTile extends StatelessWidget {
  const _RecentArtifactTile({required this.artifact});

  final AdminArtifact artifact;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final GlassTheme glass = GlassTheme.of(context);
    final DateTime? updated = artifact.updatedAt;
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.smd),
      onTap: () => context.go(AppRoute.adminArtifactEdit.path.replaceFirst(':${AppRoute.artifactIdParam}', artifact.id)),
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
              child: ExcludeSemantics(
                child: Icon(
                  artifact.published ? Icons.check_circle_outline : Icons.edit_note,
                  size: 20,
                  color: colors.accentGold,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              artifact.nameAr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          if (updated != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Text(
              DateFormat.yMd(l10n.localeName).format(updated),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.mutedText),
            ),
          ],
        ],
      ),
    );
  }
}
