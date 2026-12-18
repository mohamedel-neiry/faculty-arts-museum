import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../providers/compare_provider.dart';
import '../../routing/app_routes.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_tokens.dart';
import '../../theme/glass_theme.dart';
import '../glass/glass_button.dart';
import '../glass/glass_container.dart';
import '../glass/glass_icon_button.dart';

/// A small floating glass summary of the comparison selection: how many
/// artifacts are selected (with one slot per possible artifact), a button
/// to open the comparison and one to clear it. Renders nothing when the
/// selection is empty, and nothing on the comparison page itself (it would
/// only repeat the page). Positioning is up to the caller (the public shell
/// places it above the navigation).
class CompareTray extends ConsumerWidget {
  const CompareTray({super.key});

  /// The comparison address for [ids] (`/compare?ids=ART-0001,ART-0003`).
  static String locationFor(List<String> ids) => Uri(
    path: AppRoute.compare.path,
    queryParameters: ids.isEmpty ? null : {AppRoute.idsParam: ids.join(',')},
  ).toString();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GoRouter? router = GoRouter.maybeOf(context);
    if (router == null) return const _TrayContent(onComparePage: false);
    return ListenableBuilder(
      listenable: router.routeInformationProvider,
      builder: (context, _) =>
          _TrayContent(onComparePage: router.routeInformationProvider.value.uri.path == AppRoute.compare.path),
    );
  }
}

class _TrayContent extends ConsumerWidget {
  const _TrayContent({required this.onComparePage});

  final bool onComparePage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<String> ids = ref.watch(compareSelectionProvider);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final Widget content = ids.isEmpty || onComparePage
        ? const SizedBox.shrink(key: ValueKey('compare-tray-empty'))
        : Semantics(
            key: const ValueKey('compare-tray'),
            container: true,
            liveRegion: true,
            child: GlassContainer(
              material: GlassMaterial.floating,
              borderRadius: BorderRadius.circular(AppRadii.pill),
              padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.md, AppSpacing.xs, AppSpacing.xs, AppSpacing.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.compare_outlined, size: 20, color: theme.colorScheme.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.compareTrayCount(ids.length),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(height: 3),
                        Semantics(
                          label: l10n.cmpTraySlots(ids.length, maxCompareArtifacts),
                          excludeSemantics: true,
                          child: _Slots(filled: ids.length),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.smd),
                  GlassButton(
                    key: const ValueKey('compare-tray-open'),
                    label: l10n.compareTrayOpen,
                    onPressed: () => context.go(CompareTray.locationFor(ids)),
                  ),
                  GlassIconButton(
                    key: const ValueKey('compare-tray-clear'),
                    icon: Icons.close,
                    tooltip: l10n.compareTrayClear,
                    glass: false,
                    onPressed: () => ref.read(compareSelectionProvider.notifier).clear(),
                  ),
                ],
              ),
            ),
          );
    return AnimatedSwitcher(
      duration: AppMotion.reduced(context) ? AppMotion.reducedFade : AppMotion.medium,
      switchInCurve: AppMotion.gentle,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: AppMotion.reduced(context)
            ? child
            : ScaleTransition(scale: Tween<double>(begin: 0.94, end: 1).animate(animation), child: child),
      ),
      child: content,
    );
  }
}

/// One small bar per comparable artifact; the selected ones are filled.
class _Slots extends StatelessWidget {
  const _Slots({required this.filled});

  final int filled;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < maxCompareArtifacts; i++) ...[
          if (i > 0) const SizedBox(width: 3),
          AnimatedContainer(
            duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.fast,
            width: 14,
            height: 4,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.pill),
              color: i < filled ? theme.colorScheme.primary : theme.colorScheme.onSurface.withValues(alpha: 0.18),
            ),
          ),
        ],
      ],
    );
  }
}
