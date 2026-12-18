import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/bidi.dart';
import '../../../localization/generated/app_localizations.dart';
import '../../../models/museum_collection.dart';
import '../../../routing/app_routes.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/glass_theme.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/brand/museum_emblem.dart';
import '../../../widgets/glass/glass_button.dart';
import '../../../widgets/glass/glass_card.dart';
import '../../../widgets/glass/glass_container.dart';
import '../../public/widgets/public_page.dart';
import 'editorial_widgets.dart';

/// Opening of the About page: eyebrow, large display title, a lead that
/// states only what this website does, and an empty arched niche.
class AboutHero extends StatelessWidget {
  const AboutHero({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WindowClass window = WindowClass.of(context);
    final TextStyle? titleStyle = switch (window) {
      WindowClass.mobile => theme.textTheme.displaySmall,
      WindowClass.tablet => theme.textTheme.displayMedium,
      _ => theme.textTheme.displayLarge,
    };

    final Widget text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Eyebrow(l10n.aboutEyebrow),
        const SizedBox(height: AppSpacing.md),
        Semantics(header: true, child: Text(l10n.siteFullName, style: titleStyle)),
        const SizedBox(height: AppSpacing.lg),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppBreakpoints.readableWidth),
          child: Text(
            l10n.aboutHeroLead,
            style: theme.textTheme.titleMedium?.copyWith(color: colors.mutedText, height: 1.7),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Container(width: 48, height: 1, color: colors.accentGold),
        const SizedBox(height: AppSpacing.smd),
        Text(
          '${l10n.facultyName} — ${l10n.universityName}',
          style: AppTypography.withWeight(theme.textTheme.titleSmall!, FontWeight.w600),
        ),
      ],
    );

    final Widget niche = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: window.isMobile ? 200 : 340),
      child: ArchedNiche(
        child: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xl),
          child: MuseumEmblem(size: window.isMobile ? 64 : 96, color: colors.accentGold),
        ),
      ),
    );

    if (window.isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          text,
          const SizedBox(height: AppSpacing.xl),
          Center(child: niche),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(flex: 3, child: text),
        const SizedBox(width: AppSpacing.xxl),
        Expanded(flex: 2, child: Center(child: niche)),
      ],
    );
  }
}

/// A quick overview of the museum: what it is, its founding idea, its
/// history, what it holds, where it is, and a note for visitors — the
/// official text supplied by the Faculty of Arts, shown where this section
/// used to hold an unsupplied placeholder quotation.
class MuseumOverview extends StatelessWidget {
  const MuseumOverview({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool mobile = WindowClass.of(context).isMobile;
    final List<(String title, String body)> facts = [
      (l10n.aboutOverviewIdeaTitle, l10n.aboutOverviewIdeaBody),
      (l10n.aboutOverviewHistoryTitle, l10n.aboutOverviewHistoryBody),
      (l10n.aboutOverviewContentTitle, l10n.aboutOverviewContentBody),
      (l10n.aboutOverviewLocationTitle, l10n.aboutOverviewLocationBody),
      (l10n.aboutOverviewNoteTitle, l10n.aboutOverviewNoteBody),
    ];
    return Semantics(
      container: true,
      child: Container(
        key: const ValueKey('about-overview'),
        padding: EdgeInsetsDirectional.only(
          start: mobile ? AppSpacing.lg : AppSpacing.xxl,
          top: AppSpacing.lg,
          bottom: AppSpacing.lg,
        ),
        decoration: BoxDecoration(
          border: BorderDirectional(start: BorderSide(color: colors.accentGold.withValues(alpha: 0.7))),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.aboutOverviewLead,
              style: (mobile ? theme.textTheme.headlineSmall : theme.textTheme.headlineMedium),
            ),
            const SizedBox(height: AppSpacing.lg),
            for (int i = 0; i < facts.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.md),
              Text(facts[i].$1, style: AppTypography.eyebrow(context, color: colors.accentGold)),
              const SizedBox(height: AppSpacing.xs),
              Text(facts[i].$2, style: theme.textTheme.bodyLarge?.copyWith(color: colors.mutedText, height: 1.6)),
            ],
          ],
        ),
      ),
    );
  }
}

/// One About chapter, showing its official text as supplied by the
/// Faculty of Arts.
class ChapterCard extends StatelessWidget {
  const ChapterCard({super.key, required this.number, required this.title, required this.body});

  final int number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GlassCard(
      key: ValueKey('about-chapter-$number'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.aboutChapterNumber(number), style: AppTypography.eyebrow(context)),
          const SizedBox(height: AppSpacing.md),
          Semantics(header: true, child: Text(title, style: theme.textTheme.headlineMedium)),
          const SizedBox(height: AppSpacing.md),
          Text(body, style: theme.textTheme.bodyLarge?.copyWith(color: colors.mutedText, height: 1.6)),
        ],
      ),
    );
  }
}

/// The four chapters (spec R11), with their official text as supplied by
/// the Faculty of Arts. Wide windows offset the second column.
class AboutChapters extends StatelessWidget {
  const AboutChapters({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WindowClass window = WindowClass.of(context);
    final List<String> titles = [
      l10n.aboutChapterIntroduction,
      l10n.aboutChapterMission,
      l10n.aboutChapterEducation,
      l10n.aboutChapterFaculty,
    ];
    final List<String> bodies = [
      l10n.aboutChapterIntroductionBody,
      l10n.aboutChapterMissionBody,
      l10n.aboutChapterEducationBody,
      l10n.aboutChapterFacultyBody,
    ];
    final List<Widget> cards = [
      for (int i = 0; i < titles.length; i++) ChapterCard(number: i + 1, title: titles[i], body: bodies[i]),
    ];
    final Widget heading = EditorialHeading(
      eyebrow: l10n.aboutChaptersEyebrow,
      title: l10n.aboutChaptersTitle,
      lead: l10n.aboutChaptersLead,
    );
    final Widget body;
    if (window.isMobile) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < cards.length; i++) ...[if (i > 0) const SizedBox(height: AppSpacing.md), cards[i]],
        ],
      );
    } else {
      Widget column(List<Widget> items) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < items.length; i++) ...[if (i > 0) const SizedBox(height: AppSpacing.lg), items[i]],
        ],
      );
      body = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: column([cards[0], cards[2]])),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: window.isWide ? AppSpacing.xxxl : AppSpacing.xl),
              child: column([cards[1], cards[3]]),
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        heading,
        const SizedBox(height: AppSpacing.xl),
        body,
      ],
    );
  }
}

/// Figures counted from the loaded collection (never typed in).
class AboutFacts extends StatelessWidget {
  const AboutFacts({super.key, required this.collection});

  final MuseumCollection collection;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WindowClass window = WindowClass.of(context);
    final List<(String, int, String)> stats = [
      ('artifacts', collection.artifacts.length, l10n.aboutStatArtifacts),
      ('museums', collection.museums.length, l10n.aboutStatMuseums),
      ('cities', collection.cities.length, l10n.aboutStatCities),
      ('categories', collection.categories.length, l10n.aboutStatCategories),
    ];
    Widget stat((String, int, String) item) => Semantics(
      container: true,
      child: Column(
        key: ValueKey('about-stat-${item.$1}'),
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(height: 1, color: colors.hairline),
          const SizedBox(height: AppSpacing.md),
          Text(
            '${item.$2}',
            style: AppTypography.tabular(
              (window.isMobile ? theme.textTheme.displaySmall : theme.textTheme.displayMedium)!,
            ).copyWith(color: colors.accentGold),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(item.$3, style: theme.textTheme.titleSmall?.copyWith(color: colors.mutedText)),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EditorialHeading(eyebrow: l10n.aboutFactsEyebrow, title: l10n.aboutFactsTitle, lead: l10n.aboutFactsLead),
        const SizedBox(height: AppSpacing.xl),
        // The figures sit on one band of crystal glass (the most transparent
        // material: a few large numbers, no dense text).
        GlassContainer(
          key: const ValueKey('about-facts-panel'),
          material: GlassMaterial.crystal,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          padding: EdgeInsets.all(window.isMobile ? AppSpacing.lg : AppSpacing.xl),
          child: EditorialGrid(
            columns: window.isMobile ? 2 : 4,
            spacing: window.isMobile ? AppSpacing.md : AppSpacing.xl,
            runSpacing: AppSpacing.lg,
            children: [for (final (String, int, String) item in stats) stat(item)],
          ),
        ),
      ],
    );
  }
}

/// Verifiable statements about how this website presents its content.
class AboutPrinciples extends StatelessWidget {
  const AboutPrinciples({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WindowClass window = WindowClass.of(context);
    final List<(IconData, String, String)> items = [
      (Icons.menu_book_outlined, l10n.aboutFactVerbatimTitle, l10n.aboutFactVerbatimBody),
      (Icons.category_outlined, l10n.aboutFactCategoriesTitle, l10n.aboutFactCategoriesBody),
      (Icons.photo_camera_outlined, l10n.aboutFactMediaTitle, l10n.aboutFactMediaBody),
      (Icons.translate_outlined, l10n.aboutFactEnglishTitle, l10n.aboutFactEnglishBody),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EditorialHeading(eyebrow: l10n.aboutPrinciplesEyebrow, title: l10n.aboutPrinciplesTitle),
        const SizedBox(height: AppSpacing.xl),
        EditorialGrid(
          columns: window.isMobile ? 1 : 2,
          spacing: window.isMobile ? AppSpacing.md : AppSpacing.lg,
          equalHeight: !window.isMobile,
          children: [
            for (final (IconData, String, String) item in items)
              _InfoCard(icon: item.$1, title: item.$2, body: item.$3),
          ],
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.title, required this.body, this.action});

  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    return GlassCard(
      material: GlassMaterial.crystal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Edge glass: only the reflective rim, framing the icon.
          GlassContainer(
            material: GlassMaterial.edge,
            borderRadius: BorderRadius.circular(AppRadii.md),
            child: SizedBox.square(
              dimension: 48,
              child: ExcludeSemantics(child: Icon(icon, color: colors.accentGold, size: 24)),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(header: true, child: Text(title, style: theme.textTheme.titleLarge)),
          const SizedBox(height: AppSpacing.sm),
          Text(body, style: theme.textTheme.bodyMedium?.copyWith(color: colors.mutedText, height: 1.7)),
          if (action != null) ...[const SizedBox(height: AppSpacing.md), action!],
        ],
      ),
    );
  }
}

/// "How to use this museum": browse, search, favorites and permanent links.
class AboutHowTo extends StatelessWidget {
  const AboutHowTo({super.key, required this.collection});

  final MuseumCollection collection;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WindowClass window = WindowClass.of(context);
    final String example = collection.artifacts.isEmpty ? '' : Bidi.isolateLtr(collection.artifacts.first.id);
    Widget link(String key, String label, AppRoute route) => GlassButton(
      key: ValueKey(key),
      label: label,
      variant: GlassButtonVariant.quiet,
      trailingIcon: Icons.arrow_forward,
      onPressed: () => context.goNamed(route.name),
    );
    final List<Widget> cards = [
      _InfoCard(
        icon: Icons.grid_view_outlined,
        title: l10n.aboutHowBrowseTitle,
        body: l10n.aboutHowBrowseBody,
        action: link('about-link-collection', l10n.exploreCollection, AppRoute.collection),
      ),
      _InfoCard(
        icon: Icons.search_outlined,
        title: l10n.aboutHowSearchTitle,
        body: l10n.aboutHowSearchBody,
        action: link('about-link-search', l10n.aboutOpenSearch, AppRoute.search),
      ),
      _InfoCard(
        icon: Icons.favorite_border,
        title: l10n.aboutHowFavoritesTitle,
        body: l10n.aboutHowFavoritesBody,
        action: link('about-link-favorites', l10n.aboutOpenFavorites, AppRoute.favorites),
      ),
      _InfoCard(icon: Icons.qr_code_2, title: l10n.aboutHowLinksTitle, body: l10n.aboutHowLinksBody(example)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EditorialHeading(eyebrow: l10n.aboutHowEyebrow, title: l10n.aboutHowTitle),
        const SizedBox(height: AppSpacing.xl),
        EditorialGrid(
          columns: switch (window) {
            WindowClass.mobile => 1,
            WindowClass.tablet => 2,
            _ => 4,
          },
          spacing: window.isMobile ? AppSpacing.md : AppSpacing.lg,
          equalHeight: !window.isMobile,
          children: cards,
        ),
      ],
    );
  }
}

/// Closing call to action: the collection and the categories.
class AboutClosing extends StatelessWidget {
  const AboutClosing({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool mobile = WindowClass.of(context).isMobile;
    return GlassCard(
      padding: EdgeInsets.all(mobile ? AppSpacing.lg : AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.aboutClosingTitle,
              textAlign: TextAlign.center,
              style: mobile ? theme.textTheme.headlineMedium : theme.textTheme.displaySmall,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.smd,
            runSpacing: AppSpacing.smd,
            children: [
              GlassButton(
                key: const ValueKey('about-cta-collection'),
                label: l10n.exploreCollection,
                icon: Icons.grid_view_rounded,
                large: !mobile,
                onPressed: () => context.goNamed(AppRoute.collection.name),
              ),
              GlassButton(
                key: const ValueKey('about-cta-categories'),
                label: l10n.aboutBrowseCategories,
                icon: Icons.category_outlined,
                large: !mobile,
                variant: GlassButtonVariant.secondary,
                onPressed: () => context.goNamed(AppRoute.categories.name),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A quiet link to the administrator sign-in screen, shown only at the very
/// bottom of the About page (below the site footer, like Settings' own
/// [PublicPage.footerTrailing]) — never promoted as a primary action, and
/// never shown on any other public page.
class AdminLoginLink extends StatelessWidget {
  const AdminLoginLink({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Center(
      child: GlassButton(
        key: const ValueKey('about-admin-login'),
        label: l10n.aboutAdminLoginLabel,
        icon: Icons.admin_panel_settings_outlined,
        variant: GlassButtonVariant.quiet,
        onPressed: () => context.go(AppRoute.adminSignIn.path),
      ),
    );
  }
}
