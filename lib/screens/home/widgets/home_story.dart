import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/bidi.dart';
import '../../../localization/generated/app_localizations.dart';
import '../../../models/museum_collection.dart';
import '../../../routing/app_routes.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/glass_theme.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/glass/glass_container.dart';
import '../../../widgets/motion/reveal_on_scroll.dart';
import '../../public/widgets/public_page.dart';
import 'home_ornaments.dart';

/// Editorial split section: what this website does with the catalogue
/// (facts about the software only), and a clearly marked placeholder for
/// the museum's own introduction, which the faculty has not supplied yet.
class HomeStory extends StatelessWidget {
  const HomeStory({super.key, required this.collection});

  final MuseumCollection collection;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WindowClass window = WindowClass.of(context);
    final String exampleId = collection.artifacts.isEmpty ? '' : collection.artifacts.first.id;

    final List<_Point> points = [
      _Point(Icons.format_quote_outlined, l10n.homeStoryVerbatimTitle, l10n.homeStoryVerbatimBody),
      if (exampleId.isNotEmpty)
        _Point(Icons.qr_code_2, l10n.homeStoryIdsTitle, l10n.homeStoryIdsBody(Bidi.isolateLtr(exampleId))),
      _Point(Icons.category_outlined, l10n.homeStoryCategoriesTitle, l10n.homeStoryCategoriesBody),
      _Point(Icons.translate, l10n.homeStoryLanguagesTitle, l10n.homeStoryLanguagesBody),
      _Point(Icons.photo_camera_outlined, l10n.homeStoryMediaTitle, l10n.homeStoryMediaBody),
    ];

    final Widget heading = EditorialHeading(
      eyebrow: l10n.homeStoryEyebrow,
      title: l10n.homeStoryTitle,
      lead: l10n.homeStoryLead,
      large: true,
    );
    final Widget list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < points.length; i++)
          RevealOnScroll(
            index: i,
            child: _PointRow(point: points[i], first: i == 0),
          ),
      ],
    );

    if (!window.isWide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading,
          const SizedBox(height: AppSpacing.xl),
          list,
          const SizedBox(height: AppSpacing.xl),
          const _IntroPlaceholder(),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading,
              const SizedBox(height: AppSpacing.xxl),
              const _IntroPlaceholder(),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.xxxl),
        Expanded(flex: 6, child: list),
      ],
    );
  }
}

class _Point {
  const _Point(this.icon, this.title, this.body);

  final IconData icon;
  final String title;
  final String body;
}

class _PointRow extends StatelessWidget {
  const _PointRow({required this.point, required this.first});

  final _Point point;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        decoration: BoxDecoration(
          border: Border(top: first ? BorderSide.none : BorderSide(color: colors.hairline)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: colors.accentGold.withValues(alpha: 0.4)),
              ),
              child: Icon(point.icon, size: 20, color: colors.accentGold),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(point.title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(point.body, style: theme.textTheme.bodyMedium?.copyWith(color: colors.mutedText)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Where the faculty's own text will go. Marked as a placeholder; nothing
/// is written in its place.
class _IntroPlaceholder extends StatelessWidget {
  const _IntroPlaceholder();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      child: GlassContainer(
        key: const ValueKey('home-intro-placeholder'),
        level: GlassLevel.subtle,
        showShadow: false,
        edgeColor: colors.accentGold.withValues(alpha: 0.35),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProposedTag(label: l10n.homeIntroPlaceholderTag, icon: Icons.edit_note),
                  const SizedBox(height: AppSpacing.md),
                  Text(l10n.homeIntroPlaceholderTitle, style: theme.textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.homeIntroPlaceholderBody,
                    style: theme.textTheme.bodyMedium?.copyWith(color: colors.mutedText, fontStyle: FontStyle.italic),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton.icon(
                    key: const ValueKey('home-intro-about'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, AppTargets.minTouch),
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                      foregroundColor: theme.colorScheme.onSurface,
                    ),
                    onPressed: () => context.goNamed(AppRoute.about.name),
                    icon: const Icon(Icons.arrow_forward, size: 18),
                    iconAlignment: IconAlignment.end,
                    label: Text(l10n.pageAbout),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            ArchOutline(width: 56, height: 80, color: colors.accentGold.withValues(alpha: 0.3), steps: 2),
          ],
        ),
      ),
    );
  }
}
