import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../models/artifact.dart';
import '../../../models/museum_collection.dart';
import '../../../routing/app_routes.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/experience/experience_profile.dart';
import '../../../theme/glass_theme.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/collection/artifact_card.dart';
import '../../../widgets/glass/glass_button.dart';
import '../../../widgets/glass/glass_card.dart';
import '../../../widgets/glass/glass_container.dart';
import '../../../widgets/motion/entrance.dart';
import '../../about/widgets/editorial_widgets.dart';

/// The most grid columns for saved artifacts in [window].
int favoritesColumns(WindowClass window) => switch (window) {
  WindowClass.mobile => 2,
  WindowClass.tablet => 3,
  WindowClass.laptop => 4,
  WindowClass.desktop => 4,
};

/// Grid columns for saved artifacts in [width]: as many tiles of the
/// experience mode's minimum tile width ([ExperienceProfile.gridMinTileWidth])
/// as fit, so Gallery and Cinematic show fewer, larger images and Explore
/// more; at least one and at most [favoritesColumns] for the window.
int favoritesColumnsFor(double width, ExperienceProfile profile, WindowClass window) {
  final double spacing = favoritesSpacing(profile, window);
  final int fit = ((width + spacing) / (profile.gridMinTileWidth + spacing)).floor();
  return fit.clamp(1, favoritesColumns(window));
}

/// Gap between saved artifacts: the mode's grid spacing, tighter on phones.
double favoritesSpacing(ExperienceProfile profile, WindowClass window) =>
    window.isMobile ? AppSpacing.smd : profile.gridSpacing;

/// The saved artifacts as the collection's shared [ArtifactCard]s (which
/// follow the experience mode and image presentation), in the given order.
class FavoritesGrid extends ConsumerWidget {
  const FavoritesGrid({super.key, required this.artifacts, required this.collection});

  final List<Artifact> artifacts;
  final MuseumCollection collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final WindowClass window = WindowClass.of(context);
    final ExperienceProfile profile = ref.watch(experienceProfileProvider);
    return LayoutBuilder(
      builder: (context, constraints) => EditorialGrid(
        key: const ValueKey('favorites-grid'),
        columns: favoritesColumnsFor(constraints.maxWidth, profile, window),
        spacing: favoritesSpacing(profile, window),
        children: [
          for (int i = 0; i < artifacts.length; i++)
            Entrance(
              key: ValueKey('favorite-entry-${artifacts[i].id}'),
              index: i,
              child: ArtifactCard(artifact: artifacts[i], collection: collection),
            ),
        ],
      ),
    );
  }
}

/// A quiet line of text with a leading icon (local storage, notices).
class FavoritesNote extends StatelessWidget {
  const FavoritesNote({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final MuseumColors colors = MuseumColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: ExcludeSemantics(child: Icon(icon, size: 18, color: colors.accentGold)),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.mutedText)),
        ),
      ],
    );
  }
}

/// Nothing saved yet: an empty arched niche (no illustration) holding a
/// small crystal-glass disc with the heart, a short explanation and a way
/// into the collection, on one liquid-glass panel.
class FavoritesEmptyState extends StatelessWidget {
  const FavoritesEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WindowClass window = WindowClass.of(context);
    final Widget niche = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: window.isMobile ? 150 : 220),
      child: ArchedNiche(
        child: GlassContainer(
          material: GlassMaterial.crystal,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          showShadow: false,
          blurBackdrop: false,
          child: SizedBox.square(
            dimension: window.isMobile ? 52 : 68,
            child: Icon(Icons.favorite_border, size: window.isMobile ? 24 : 30, color: colors.accentGold),
          ),
        ),
      ),
    );
    final Widget text = Column(
      crossAxisAlignment: window.isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.favoritesEmptyTitle,
            textAlign: window.isMobile ? TextAlign.center : TextAlign.start,
            style: window.isMobile ? theme.textTheme.headlineSmall : theme.textTheme.headlineMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.favoritesEmptyBody,
          textAlign: window.isMobile ? TextAlign.center : TextAlign.start,
          style: theme.textTheme.bodyLarge?.copyWith(color: colors.mutedText),
        ),
        const SizedBox(height: AppSpacing.lg),
        GlassButton(
          key: const ValueKey('favorites-explore'),
          label: l10n.exploreCollection,
          icon: Icons.grid_view_rounded,
          trailingIcon: Icons.arrow_forward,
          onPressed: () => context.goNamed(AppRoute.collection.name),
        ),
      ],
    );
    return GlassCard(
      key: const ValueKey('favorites-empty'),
      padding: EdgeInsets.all(window.isMobile ? AppSpacing.lg : AppSpacing.xxl),
      child: window.isMobile
          ? Column(
              children: [
                niche,
                const SizedBox(height: AppSpacing.lg),
                text,
              ],
            )
          : Row(
              children: [
                niche,
                const SizedBox(width: AppSpacing.xxl),
                Expanded(child: text),
              ],
            ),
    );
  }
}
