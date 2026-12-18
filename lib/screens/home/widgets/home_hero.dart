import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../routing/app_routes.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/glass/glass_button.dart';
import '../../../widgets/motion/entrance.dart';
import '../../public/public_shell.dart';
import 'faculty_building_photo.dart';

/// Full-bleed opening of the home page: eyebrow, the museum's name in large
/// display type, the faculty and university, a short description of the
/// website, two calls to action and the architectural composition.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key});

  @override
  Widget build(BuildContext context) {
    final WindowClass window = WindowClass.of(context);
    final Size screen = MediaQuery.sizeOf(context);
    final double top = MediaQuery.paddingOf(context).top + PublicShell.topBarHeight;
    final double horizontal = AppSpacing.pagePadding(window);

    final Widget content;
    if (window.isWide) {
      final double height = (screen.height * 0.82).clamp(560.0, 820.0);
      // The composition sets the hero's height; the text column is centred
      // beside it and may grow taller (short laptop windows, large text)
      // instead of overflowing a fixed box.
      content = Row(
        children: [
          const Expanded(flex: 7, child: _HeroText()),
          const SizedBox(width: AppSpacing.xxl),
          Expanded(
            flex: 5,
            child: SizedBox(
              height: height,
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: Entrance(index: 3, child: FacultyBuildingPhoto()),
              ),
            ),
          ),
        ],
      );
    } else {
      final double artHeight = window.isMobile ? (screen.width * 0.82).clamp(260.0, 340.0) : 400;
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AppSpacing.xl),
          const _HeroText(),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            height: artHeight,
            child: const Entrance(index: 4, child: FacultyBuildingPhoto()),
          ),
        ],
      );
    }

    return Padding(
      padding: EdgeInsetsDirectional.only(top: top, start: horizontal, end: horizontal),
      child: Align(
        alignment: AlignmentDirectional.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppBreakpoints.maxContentWidth),
          child: content,
        ),
      ),
    );
  }
}

class _HeroText extends StatelessWidget {
  const _HeroText();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WindowClass window = WindowClass.of(context);
    final double displaySize = switch (window) {
      WindowClass.mobile => 32,
      WindowClass.tablet => 54,
      WindowClass.laptop => 64,
      WindowClass.desktop => 76,
    };
    final TextStyle display = AppTypography.withWeight(
      theme.textTheme.displayLarge!,
      FontWeight.w700,
    ).copyWith(fontSize: displaySize, height: 1.15, color: theme.colorScheme.onSurface);

    void explore() => context.goNamed(AppRoute.collection.name);
    void search() => context.goNamed(AppRoute.search.name);

    final Widget actions = window.isMobile
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GlassButton(
                key: const ValueKey('home-hero-explore'),
                label: l10n.exploreCollection,
                trailingIcon: Icons.arrow_forward,
                large: true,
                expand: true,
                onPressed: explore,
              ),
              const SizedBox(height: AppSpacing.smd),
              GlassButton(
                key: const ValueKey('home-hero-search'),
                label: l10n.homeSearchArtifacts,
                icon: Icons.search,
                variant: GlassButtonVariant.secondary,
                large: true,
                expand: true,
                onPressed: search,
              ),
            ],
          )
        : Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.smd,
            children: [
              GlassButton(
                key: const ValueKey('home-hero-explore'),
                label: l10n.exploreCollection,
                trailingIcon: Icons.arrow_forward,
                large: true,
                magnetic: true,
                onPressed: explore,
              ),
              GlassButton(
                key: const ValueKey('home-hero-search'),
                label: l10n.homeSearchArtifacts,
                icon: Icons.search,
                variant: GlassButtonVariant.secondary,
                large: true,
                onPressed: search,
              ),
            ],
          );

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Entrance(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 36, height: 1, color: colors.accentGold),
              const SizedBox(width: AppSpacing.smd),
              Flexible(child: Text(l10n.homeHeroEyebrow, style: AppTypography.eyebrow(context))),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Entrance(
          index: 1,
          child: Semantics(
            header: true,
            child: Text(l10n.siteFullName, maxLines: 4, overflow: TextOverflow.ellipsis, style: display),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Entrance(
          index: 1,
          child: Text(
            '${l10n.facultyName} · ${l10n.universityName}',
            style: (window.isMobile ? theme.textTheme.titleMedium : theme.textTheme.titleLarge)?.copyWith(
              color: colors.mutedText,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Entrance(
          index: 2,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Text(l10n.homeHeroLead, style: theme.textTheme.bodyLarge?.copyWith(color: colors.mutedText)),
          ),
        ),
        SizedBox(height: window.isMobile ? AppSpacing.lg : AppSpacing.xl),
        Entrance(index: 3, child: actions),
      ],
    );
  }
}
