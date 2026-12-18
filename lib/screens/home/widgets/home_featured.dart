import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../models/app_settings.dart';
import '../../../models/artifact.dart';
import '../../../models/museum_collection.dart';
import '../../../routing/app_routes.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/experience/experience_profile.dart';
import '../../../widgets/collection/artifact_card.dart';
import '../../../widgets/collection/collection_view.dart';
import '../../../widgets/glass/glass_button.dart';
import '../../../widgets/motion/reveal_on_scroll.dart';
import '../../public/widgets/public_page.dart';
import 'home_data.dart';

/// "Selected from the collection": the editorial selection in
/// [homeFeaturedArtifactIds]. A staggered three-column salon hang on
/// tablets and larger, a snapping carousel on phones. With very large /
/// dominant imagery the hang has two wider columns and the carousel shows
/// taller, wider vitrines.
class HomeFeatured extends ConsumerWidget {
  const HomeFeatured({super.key, required this.collection});

  final MuseumCollection collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool mobile = WindowClass.of(context).isMobile;
    final bool dominant = ref.watch(effectiveImagePresentationProvider) == ImagePresentation.dominant;
    final bool englishUi = Localizations.localeOf(context).languageCode == 'en';
    final List<Artifact> artifacts = homeFeaturedArtifacts(collection);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EditorialHeading(
          eyebrow: l10n.homeFeaturedEyebrow,
          title: l10n.homeFeaturedTitle,
          lead: l10n.homeFeaturedLead,
          trailing: GlassButton(
            key: const ValueKey('home-featured-view-all'),
            label: l10n.viewAll,
            trailingIcon: Icons.arrow_forward,
            variant: GlassButtonVariant.secondary,
            onPressed: () => context.goNamed(AppRoute.collection.name),
          ),
        ),
        if (englishUi) ...[const SizedBox(height: AppSpacing.lg), const EnglishNotice(detailed: true)],
        SizedBox(height: mobile ? AppSpacing.lg : AppSpacing.xl),
        if (mobile)
          _FeaturedCarousel(key: ValueKey(dominant), artifacts: artifacts, collection: collection, dominant: dominant)
        else
          _SalonHang(artifacts: artifacts, collection: collection, columns: dominant ? 2 : 3),
      ],
    );
  }
}

/// Columns with every odd one dropped by a step, like a salon hang.
class _SalonHang extends StatelessWidget {
  const _SalonHang({required this.artifacts, required this.collection, required this.columns});

  final List<Artifact> artifacts;
  final MuseumCollection collection;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final bool wide = WindowClass.of(context).isWide;
    final double gap = wide ? AppSpacing.lg : AppSpacing.md;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int c = 0; c < columns; c++) ...[
          if (c > 0) SizedBox(width: gap),
          Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(top: c.isOdd ? AppSpacing.xxxl : 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = c; i < artifacts.length; i += columns) ...[
                    if (i >= columns) SizedBox(height: gap),
                    RevealOnScroll(
                      index: c,
                      child: ArtifactCard(
                        artifact: artifacts[i],
                        collection: collection,
                        // Alternate tall and squarer vitrines down each column.
                        imageAspectRatio: (i ~/ columns + c).isEven ? 4 / 5 : 1,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _FeaturedCarousel extends StatefulWidget {
  const _FeaturedCarousel({super.key, required this.artifacts, required this.collection, required this.dominant});

  final List<Artifact> artifacts;
  final MuseumCollection collection;
  final bool dominant;

  @override
  State<_FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<_FeaturedCarousel> {
  late final double _fraction = widget.dominant ? 0.9 : 0.8;
  late final PageController _controller = PageController(viewportFraction: _fraction);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double cardWidth = constraints.maxWidth * _fraction - AppSpacing.smd;
        // The vitrine (square, or 4:5 with dominant imagery) plus room for
        // the eyebrow, two lines of name and the museum line.
        final double aspect = widget.dominant ? 4 / 5 : 1;
        final double height = cardWidth / aspect + 132 * MediaQuery.textScalerOf(context).scale(1);
        return SizedBox(
          height: height,
          child: PageView.builder(
            key: const ValueKey('home-featured-carousel'),
            controller: _controller,
            padEnds: false,
            itemCount: widget.artifacts.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.smd),
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: ArtifactCard(
                  artifact: widget.artifacts[index],
                  collection: widget.collection,
                  imageAspectRatio: aspect,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
