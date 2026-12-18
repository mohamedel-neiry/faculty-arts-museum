import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../localization/route_labels.dart';
import '../../../routing/app_routes.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/brand/museum_emblem.dart';
import '../public_shell.dart';

/// One block of a public page. By default it is centred and limited to
/// [maxWidth] with the page's side padding; [fullBleed] lets it span the
/// whole window (heroes, bands).
class PageSection extends StatelessWidget {
  const PageSection({
    super.key,
    required this.child,
    this.maxWidth = AppBreakpoints.maxContentWidth,
    this.fullBleed = false,
  });

  final Widget child;
  final double maxWidth;
  final bool fullBleed;

  @override
  Widget build(BuildContext context) {
    if (fullBleed) return child;
    final double horizontal = AppSpacing.pagePadding(WindowClass.of(context));
    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth + horizontal * 2),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontal),
          child: child,
        ),
      ),
    );
  }
}

/// Scrolling body of a public page: padding for the shell's bars, the
/// [sections] separated by [spacing], and the museum footer.
///
/// Children that are not [PageSection]s are wrapped in one.
class PublicPage extends StatelessWidget {
  const PublicPage({
    super.key,
    required this.sections,
    this.spacing = AppSpacing.xxxl,
    this.controller,
    this.topPadding = true,
    this.footerTrailing,
  });

  final List<Widget> sections;

  /// Shown last, inside the footer below its links: the very bottom of the
  /// page (Settings puts the developer credit here).
  final Widget? footerTrailing;
  final double spacing;
  final ScrollController? controller;

  /// False lets the first section start under the top bar (a full-bleed
  /// hero that pads itself).
  final bool topPadding;

  @override
  Widget build(BuildContext context) {
    final EdgeInsets safe = MediaQuery.paddingOf(context);
    final List<Widget> items = [
      for (final Widget section in sections) section is PageSection ? section : PageSection(child: section),
    ];
    return BackdropGroup(
      child: CustomScrollView(
        controller: controller,
        slivers: [
          if (topPadding) SliverToBoxAdapter(child: SizedBox(height: safe.top + AppSpacing.xl)),
          SliverList.separated(
            itemCount: items.length,
            itemBuilder: (context, index) => items[index],
            separatorBuilder: (context, index) => SizedBox(height: spacing),
          ),
          SliverToBoxAdapter(child: SizedBox(height: spacing)),
          SliverToBoxAdapter(
            child: MuseumFooter(bottomInset: safe.bottom, trailing: footerTrailing),
          ),
        ],
      ),
    );
  }
}

/// Editorial section heading: a gold eyebrow with a hairline, a display
/// title and an optional lead paragraph and trailing action.
class EditorialHeading extends StatelessWidget {
  const EditorialHeading({super.key, required this.title, this.eyebrow, this.lead, this.trailing, this.large = false});

  final String title;
  final String? eyebrow;
  final String? lead;
  final Widget? trailing;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final bool mobile = WindowClass.of(context).isMobile;
    final TextStyle? titleStyle = large
        ? (mobile ? theme.textTheme.displaySmall : theme.textTheme.displayMedium)
        : (mobile ? theme.textTheme.headlineMedium : theme.textTheme.headlineLarge);
    final Widget text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (eyebrow != null) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 28, height: 1, color: colors.accentGold),
              const SizedBox(width: AppSpacing.smd),
              Flexible(child: Text(eyebrow!, style: AppTypography.eyebrow(context))),
            ],
          ),
          const SizedBox(height: AppSpacing.smd),
        ],
        Semantics(header: true, child: Text(title, style: titleStyle)),
        if (lead != null) ...[
          const SizedBox(height: AppSpacing.smd),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppBreakpoints.readableWidth),
            child: Text(lead!, style: theme.textTheme.bodyLarge?.copyWith(color: colors.mutedText)),
          ),
        ],
      ],
    );
    if (trailing == null) return text;
    if (mobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          text,
          const SizedBox(height: AppSpacing.md),
          trailing!,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: text),
        const SizedBox(width: AppSpacing.lg),
        trailing!,
      ],
    );
  }
}

/// The site footer: identity, page links and the content-integrity notes.
/// (The developer credit is NOT shown here; it appears only in Settings.)
class MuseumFooter extends StatelessWidget {
  const MuseumFooter({super.key, this.bottomInset = 0, this.trailing});

  final double bottomInset;

  /// Placed last, centred below the identity and links.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WindowClass window = WindowClass.of(context);
    final double horizontal = AppSpacing.pagePadding(window);
    final bool dark = theme.brightness == Brightness.dark;

    final Widget identity = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            MuseumEmblem(size: 40, color: colors.accentGold),
            const SizedBox(width: AppSpacing.smd),
            Flexible(
              child: Text(l10n.siteFullName, style: window.isMobile ? theme.textTheme.titleSmall : theme.textTheme.titleLarge),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.smd),
        Text(
          '${l10n.facultyName} — ${l10n.universityName}',
          style: theme.textTheme.bodyMedium?.copyWith(color: colors.mutedText),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(l10n.footerSourceNote, style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText)),
        const SizedBox(height: AppSpacing.xxs),
        Text(l10n.footerPreviewNote, style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText)),
      ],
    );

    Widget links(String title, List<AppRoute> routes) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: AppTypography.eyebrow(context)),
        const SizedBox(height: AppSpacing.sm),
        for (final AppRoute route in routes)
          TextButton(
            key: ValueKey('footer-${route.name}'),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: AppSpacing.xs),
              minimumSize: const Size(0, AppTargets.minTouch - 8),
              foregroundColor: theme.colorScheme.onSurface,
              alignment: AlignmentDirectional.centerStart,
            ),
            onPressed: () => context.goNamed(route.name),
            child: Text(route == AppRoute.home ? l10n.navHomePublic : l10n.pageTitle(route)),
          ),
      ],
    );

    final Widget columns = Wrap(
      spacing: AppSpacing.xxl,
      runSpacing: AppSpacing.lg,
      children: [
        links(l10n.footerNavigationTitle, const [
          AppRoute.home,
          AppRoute.collection,
          AppRoute.categories,
          AppRoute.search,
        ]),
        links(l10n.footerAboutTitle, const [AppRoute.favorites, AppRoute.about, AppRoute.settings]),
      ],
    );

    return Semantics(
      container: true,
      child: Container(
        decoration: BoxDecoration(
          color: dark ? const Color(0x33000000) : const Color(0x0F0B302B),
          border: Border(top: BorderSide(color: colors.hairline)),
        ),
        padding: EdgeInsets.fromLTRB(horizontal, AppSpacing.xxl, horizontal, AppSpacing.xl + bottomInset),
        child: Align(
          alignment: AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppBreakpoints.maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (window.isMobile)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      identity,
                      const SizedBox(height: AppSpacing.xl),
                      columns,
                    ],
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: identity),
                      const SizedBox(width: AppSpacing.xxl),
                      Expanded(flex: 2, child: columns),
                    ],
                  ),
                if (trailing != null) ...[const SizedBox(height: AppSpacing.xl), trailing!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Used by pages to know which navigation entry they belong to.
AppRoute? currentPublicSection(BuildContext context) => publicSectionOf(GoRouterState.of(context).uri.toString());
