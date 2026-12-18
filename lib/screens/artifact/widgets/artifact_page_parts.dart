import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/bidi.dart';
import '../../../localization/generated/app_localizations.dart';
import '../../../routing/app_routes.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/collection/source_text.dart';
import '../../../widgets/glass/glass_button.dart';
import '../../../widgets/glass/glass_card.dart';
import '../../../widgets/glass/glass_icon_button.dart';
import '../../../widgets/glass/glass_skeleton.dart';
import '../../../widgets/glass/glass_states.dart';

/// Back to the previous page, or to the collection after a deep link.
void leaveArtifactPage(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.goNamed(AppRoute.collection.name);
  }
}

/// Opens the fullscreen gallery of [artifactId] at the 1-based [image]
/// (`/artifacts/ART-NNNN/gallery?image=N`). Completes when it is closed.
Future<void> openArtifactGallery(BuildContext context, String artifactId, {int image = 1}) {
  return context.pushNamed<void>(
    AppRoute.artifactGallery.name,
    pathParameters: {AppRoute.artifactIdParam: artifactId},
    queryParameters: {AppRoute.imageParam: '$image'},
  );
}

/// Opens the reading mode of [artifactId] (`/artifacts/ART-NNNN/read`).
/// Completes when it is closed.
Future<void> openArtifactReading(BuildContext context, String artifactId) {
  return context.pushNamed<void>(AppRoute.artifactReading.name, pathParameters: {AppRoute.artifactIdParam: artifactId});
}

/// Leaves a fullscreen view of [artifactId] (gallery, reading mode): back
/// to the page that opened it, or to the artifact page after a deep link.
void closeArtifactView(BuildContext context, String artifactId) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.goNamed(AppRoute.artifact.name, pathParameters: {AppRoute.artifactIdParam: artifactId});
  }
}

/// Back button and the breadcrumb trail "Collection / name".
class ArtifactBreadcrumb extends StatelessWidget {
  const ArtifactBreadcrumb({super.key, this.name});

  /// The artifact's name as written, or null when unknown.
  final String? name;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Row(
      children: [
        GlassIconButton(
          key: const ValueKey('artifact-back'),
          icon: Icons.arrow_back,
          tooltip: l10n.artifactBack,
          onPressed: () => leaveArtifactPage(context),
        ),
        const SizedBox(width: AppSpacing.smd),
        Expanded(
          child: Semantics(
            container: true,
            label: l10n.artifactBreadcrumbLabel,
            child: Row(
              children: [
                TextButton(
                  key: const ValueKey('artifact-breadcrumb-collection'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, AppTargets.minTouch),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                    foregroundColor: colors.mutedText,
                  ),
                  onPressed: () => context.goNamed(AppRoute.collection.name),
                  child: Text(l10n.pageCollection),
                ),
                if (name != null) ...[
                  ExcludeSemantics(
                    child: Text('/', style: theme.textTheme.bodyMedium?.copyWith(color: colors.mutedText)),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: SourceText(
                      name!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: Directionality.of(context) == TextDirection.ltr ? TextAlign.left : TextAlign.right,
                      style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Unknown permanent ID: says so and leads back to the collection.
class ArtifactNotFound extends StatelessWidget {
  const ArtifactNotFound({super.key, required this.artifactId});

  final String artifactId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GlassCard(
      key: const ValueKey('artifact-not-found'),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl, horizontal: AppSpacing.lg),
      child: GlassEmptyState(
        icon: Icons.search_off,
        title: l10n.artifactNotFoundTitle,
        message: l10n.artifactNotFoundBody(Bidi.isolateLtr(artifactId)),
        action: GlassButton(
          key: const ValueKey('artifact-browse-collection'),
          label: l10n.artifactBrowseCollection,
          icon: Icons.grid_view_outlined,
          onPressed: () => context.goNamed(AppRoute.collection.name),
        ),
      ),
    );
  }
}

/// The page's layout in skeleton form while the collection loads.
class ArtifactDetailsSkeleton extends StatelessWidget {
  const ArtifactDetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final bool wide = WindowClass.of(context).isWide;
    final AppLocalizations l10n = AppLocalizations.of(context);
    const Widget info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassSkeleton(width: 160),
        SizedBox(height: AppSpacing.md),
        GlassSkeleton(width: 320, height: 44, radius: AppRadii.md),
        SizedBox(height: AppSpacing.lg),
        GlassSkeleton(width: 260, height: 48, radius: AppRadii.pill),
        SizedBox(height: AppSpacing.xxl),
        GlassSkeleton(height: 300, radius: AppRadii.lg),
      ],
    );
    return Semantics(
      label: l10n.loadingLabel,
      container: true,
      child: GlassSkeletonGroup(
        child: ExcludeSemantics(
          child: wide
              ? const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 11, child: GlassSkeleton(height: 640, radius: AppRadii.xl)),
                    SizedBox(width: AppSpacing.xxl),
                    Expanded(flex: 10, child: info),
                  ],
                )
              : const Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GlassSkeleton(height: 420, radius: AppRadii.xl),
                    SizedBox(height: AppSpacing.xl),
                    info,
                  ],
                ),
        ),
      ),
    );
  }
}
