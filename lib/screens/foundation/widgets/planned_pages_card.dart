import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../localization/route_labels.dart';
import '../../../routing/app_routes.dart';
import '../../../widgets/common/section_card.dart';

/// Navigates to every registered route (named navigation, path parameters).
class PlannedPagesCard extends StatelessWidget {
  const PlannedPagesCard({super.key});

  /// Example permanent ID used to demonstrate the artifact route parameter.
  static const String exampleArtifactId = 'ART-0001';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SectionCard(
      title: l10n.plannedPagesTitle,
      child: Column(
        children: [
          for (final route in AppRoute.values.where((route) => route.plannedPhase != null))
            ListTile(
              key: ValueKey('route-${route.name}'),
              title: Text(
                route == AppRoute.artifact
                    ? '${l10n.pageTitle(route)} · $exampleArtifactId'
                    : l10n.pageTitle(route),
              ),
              subtitle: Text(l10n.plannedInPhase(route.plannedPhase!)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.goNamed(
                route.name,
                pathParameters: route == AppRoute.artifact
                    ? const {AppRoute.artifactIdParam: exampleArtifactId}
                    : const {},
              ),
            ),
        ],
      ),
    );
  }
}
