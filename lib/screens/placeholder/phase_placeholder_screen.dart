import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/bidi.dart';
import '../../localization/generated/app_localizations.dart';
import '../../localization/route_labels.dart';
import '../../routing/app_routes.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/common/content_scaffold.dart';
import '../../widgets/glass/glass_button.dart';
import '../../widgets/glass/glass_card.dart';
import '../../widgets/glass/glass_states.dart';

/// Honest placeholder for a page that a later phase builds.
/// It contains no fake actions: only a way back to the start screen.
class PhasePlaceholderScreen extends StatelessWidget {
  const PhasePlaceholderScreen({super.key, required this.route, this.artifactId});

  final AppRoute route;

  /// The permanent artifact ID from the route parameter (artifact route only).
  final String? artifactId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String body = l10n.placeholderBody(route.plannedPhase ?? 1);
    return ContentScaffold(
      title: l10n.pageTitle(route),
      children: [
        GlassCard(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl, horizontal: AppSpacing.lg),
          child: GlassEmptyState(
            icon: Icons.construction_outlined,
            // Isolate the Latin ID so it keeps its order inside Arabic text.
            title: artifactId != null ? l10n.artifactIdValue(Bidi.isolateLtr(artifactId!)) : l10n.pageTitle(route),
            message: body,
            action: GlassButton(
              label: l10n.backToStart,
              icon: Icons.home_outlined,
              onPressed: () => context.goNamed(AppRoute.home.name),
            ),
          ),
        ),
      ],
    );
  }
}
