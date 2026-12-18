import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/museum_collection.dart';
import '../../providers/collection_providers.dart';
import '../../theme/app_tokens.dart';
import '../../theme/experience/experience_profile.dart';
import '../../widgets/collection/collection_view.dart';
import '../../widgets/motion/reveal_on_scroll.dart';
import '../public/widgets/public_page.dart';
import 'widgets/home_categories.dart';
import 'widgets/home_cinematic.dart';
import 'widgets/home_closing.dart';
import 'widgets/home_discovery.dart';
import 'widgets/home_featured.dart';
import 'widgets/home_gallery_wall.dart';
import 'widgets/home_hero.dart';
import 'widgets/home_museums.dart';
import 'widgets/home_statistics.dart';
import 'widgets/home_story.dart';

/// The public home page (spec §11, Part 6). Its composition follows the
/// visitor's experience mode ([ExperienceProfile.homeLayout]):
///
/// * Classic ([HomeLayout.editorial]): a full-bleed hero, the collection in
///   numbers, an editorial selection, the proposed categories, how the
///   website presents the catalogue, the holding museums and a closing call.
/// * Cinematic ([HomeLayout.cinematicStage]): a dark full-bleed stage with
///   one dominant artifact at a time, a glass caption and previous / next.
/// * Gallery ([HomeLayout.imageWall]): a wall of very large image frames
///   with minimal text.
/// * Explore ([HomeLayout.discovery]): search first, categories and museums
///   as quick filters, and a dense informative grid of every artifact.
///
/// Every figure is computed from the loaded collection. Sections that need
/// data wait for it, with the shared loading and error states.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MuseumCollection? collection = ref.watch(collectionProvider).value;
    final ExperienceProfile profile = ref.watch(experienceProfileProvider);
    final bool wide = WindowClass.of(context).isWide;
    final double spacing = wide ? AppSpacing.section : AppSpacing.xxxl;

    // Loading indicator, or the error with a retry.
    final Widget waiting = CollectionView(builder: (context, collection) => const SizedBox.shrink());

    final Widget page = switch (profile.homeLayout) {
      HomeLayout.editorial => PublicPage(
        topPadding: false,
        spacing: spacing,
        sections: [
          const PageSection(fullBleed: true, child: HomeHero()),
          if (collection == null)
            waiting
          else ...[
            RevealOnScroll(child: HomeStatisticsBand(collection: collection)),
            HomeFeatured(collection: collection),
            HomeCategories(collection: collection),
            HomeStory(collection: collection),
            RevealOnScroll(child: HomeMuseums(collection: collection)),
            const RevealOnScroll(child: HomeClosing()),
          ],
        ],
      ),
      HomeLayout.cinematicStage => PublicPage(
        topPadding: false,
        spacing: AppSpacing.xl,
        sections: [
          if (collection == null) ...[
            SizedBox(height: MediaQuery.paddingOf(context).top),
            waiting,
          ] else ...[
            PageSection(
              fullBleed: true,
              child: HomeCinematicStage(collection: collection, heightFraction: profile.heroImageHeightFraction),
            ),
            const HomeCinematicLinks(),
          ],
        ],
      ),
      HomeLayout.imageWall => PublicPage(
        spacing: spacing,
        sections: [
          if (collection == null)
            waiting
          else ...[
            HomeGalleryWall(collection: collection),
            const RevealOnScroll(child: HomeClosing()),
          ],
        ],
      ),
      HomeLayout.discovery => PublicPage(
        spacing: spacing,
        sections: [if (collection == null) waiting else HomeDiscovery(collection: collection)],
      ),
    };

    return KeyedSubtree(key: ValueKey('home-layout-${profile.homeLayout.name}'), child: page);
  }
}
