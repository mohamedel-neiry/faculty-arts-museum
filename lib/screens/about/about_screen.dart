import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../widgets/collection/collection_view.dart';
import '../../widgets/motion/entrance.dart';
import '../../widgets/motion/reveal_on_scroll.dart';
import '../public/widgets/public_page.dart';
import 'widgets/about_sections.dart';

/// About the museum (spec §11, R11).
///
/// The four chapters (introduction, mission, educational importance,
/// faculty and university) show the official text supplied by the Faculty
/// of Arts. The pull quote above them is still awaiting a quotation from
/// the faculty, so it remains a clearly marked placeholder. The other
/// sections state only verifiable facts about this website, with figures
/// counted from the loaded collection. Nothing is said about whether the
/// objects are originals or replicas, or about what the faculty holds
/// (decision D5 is open).
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool mobile = WindowClass.of(context).isMobile;
    return PublicPage(
      spacing: mobile ? AppSpacing.xxxl : AppSpacing.section,
      sections: [
        const Entrance(child: AboutHero()),
        const PageSection(maxWidth: 920, child: RevealOnScroll(child: PullQuotePlaceholder())),
        const RevealOnScroll(child: AboutChapters()),
        RevealOnScroll(
          child: CollectionView(builder: (context, collection) => AboutFacts(collection: collection)),
        ),
        const RevealOnScroll(child: AboutPrinciples()),
        RevealOnScroll(
          child: CollectionView(builder: (context, collection) => AboutHowTo(collection: collection)),
        ),
        const RevealOnScroll(child: AboutClosing()),
      ],
      footerTrailing: const AdminLoginLink(),
    );
  }
}
