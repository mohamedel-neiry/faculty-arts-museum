import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../routing/app_routes.dart';
import '../../theme/app_tokens.dart';
import '../../theme/museum_colors.dart';
import '../../widgets/brand/museum_emblem.dart';
import '../../widgets/glass/glass_button.dart';
import '../../widgets/glass/glass_icon_button.dart';
import '../../widgets/glass/glass_navigation.dart';
import '../../widgets/glass/glass_scaffold.dart';
import '../../widgets/settings/display_options.dart';
import 'sections/components_section.dart';
import 'sections/foundations_section.dart';
import 'sections/motion_section.dart';

/// Frame of the design system preview: adaptive navigation (bottom bar on
/// mobile, rail on tablets, extended rail on computers), theme, language and
/// display options. The section content changes with a page transition while
/// the frame stays.
class DesignSystemShell extends StatelessWidget {
  const DesignSystemShell({super.key, required this.section, required this.child});

  final DesignSystemSection section;
  final Widget child;

  static String sectionLabel(AppLocalizations l10n, DesignSystemSection section) => switch (section) {
        DesignSystemSection.foundations => l10n.dsSectionFoundations,
        DesignSystemSection.components => l10n.dsSectionComponents,
        DesignSystemSection.motion => l10n.dsSectionMotion,
      };

  static void open(BuildContext context, DesignSystemSection section) {
    context.goNamed(
      AppRoute.designSystemSection.name,
      pathParameters: {AppRoute.sectionParam: section.name},
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WindowClass window = WindowClass.of(context);
    final TextTheme text = Theme.of(context).textTheme;

    const Map<DesignSystemSection, (IconData, IconData)> icons = {
      DesignSystemSection.foundations: (Icons.palette_outlined, Icons.palette),
      DesignSystemSection.components: (Icons.widgets_outlined, Icons.widgets),
      DesignSystemSection.motion: (Icons.animation_outlined, Icons.animation),
    };

    return GlassScaffold(
      title: Text(window.isWide ? l10n.dsTitle : sectionLabel(l10n, section)),
      leading: GlassIconButton(
        key: const ValueKey('ds-home'),
        icon: Icons.home_outlined,
        tooltip: l10n.backToStart,
        onPressed: () => context.goNamed(AppRoute.home.name),
      ),
      actions: [
        if (window.isWide) ...[
          ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: const ThemeSegmentedControl()),
          const SizedBox(width: AppSpacing.sm),
        ],
        const LanguageSwitchButton(),
        const SizedBox(width: AppSpacing.sm),
        GlassIconButton(
          key: const ValueKey('ds-display-options'),
          icon: Icons.tune,
          tooltip: l10n.displayOptions,
          onPressed: () => showDisplayOptionsSheet(context),
        ),
      ],
      destinations: [
        for (final DesignSystemSection item in DesignSystemSection.values)
          GlassNavigationDestination(
            icon: icons[item]!.$1,
            selectedIcon: icons[item]!.$2,
            label: sectionLabel(l10n, item),
          ),
      ],
      selectedIndex: section.index,
      onDestinationSelected: (index) => open(context, DesignSystemSection.values[index]),
      railHeader: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.lg),
        child: Row(
          children: [
            const MuseumEmblem(size: 36),
            const SizedBox(width: AppSpacing.smd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.appTitle, style: text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(
                    l10n.dsVersion,
                    style: text.labelMedium?.copyWith(color: MuseumColors.of(context).mutedText),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      railFooter: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: GlassButton(
          label: l10n.backToStart,
          icon: Icons.arrow_back,
          variant: GlassButtonVariant.quiet,
          expand: true,
          onPressed: () => context.goNamed(AppRoute.home.name),
        ),
      ),
      body: child,
    );
  }
}

/// The content of one design system section (a route inside the shell).
class DesignSystemSectionView extends StatelessWidget {
  const DesignSystemSectionView({super.key, required this.section});

  final DesignSystemSection section;

  @override
  Widget build(BuildContext context) => switch (section) {
        DesignSystemSection.foundations => const FoundationsSection(),
        DesignSystemSection.components => const ComponentsSection(),
        DesignSystemSection.motion => const MotionSection(),
      };
}
