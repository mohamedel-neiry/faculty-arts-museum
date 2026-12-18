import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../routing/app_routes.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_typography.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import '../../widgets/brand/museum_emblem.dart';
import '../../widgets/compare/compare_tray.dart';
import '../../widgets/experience/experience_mode_selector.dart';
import '../../widgets/glass/focus_ring.dart';
import '../../widgets/glass/glass_bottom_sheet.dart';
import '../../widgets/glass/glass_container.dart';
import '../../widgets/glass/glass_icon_button.dart';
import '../../widgets/navigation/liquid_tab_bar.dart';
import '../../widgets/navigation/nav_destinations.dart';
import '../../widgets/settings/display_options.dart';

/// Every page of the public site in navigation order: the three primary
/// destinations, then the pages of the "More" menu.
const List<AppRoute> publicNavigation = MuseumNavigation.order;

/// The public page a location belongs to (artifact pages count as the
/// collection, `/settings/appearance` is the Appearance page), or null.
AppRoute? publicSectionOf(String location) => MuseumNavigation.sectionOf(location);

/// Frame of every public page (spec §11 and Part 9).
///
/// The navigation has exactly three primary destinations (Home, Collection,
/// Favorites) on every window size, in a [LiquidTabBar] with its sliding
/// liquid-glass lens:
///
/// | Window | Navigation |
/// |---|---|
/// | laptop / desktop (≥ 1024) | glass top bar: brand, the three destinations in a glass capsule, search, experience mode, language, display options, settings, More |
/// | tablet (600–1023) | slim glass top bar (brand, search, mode, More) + floating bar with the three destinations side by side |
/// | mobile (< 600) | the same top bar + floating bottom bar, icons above labels |
///
/// Everything else (Search, Categories, Compare, About, Settings,
/// Appearance, the experience mode and display options) is in the "More"
/// sheet; no page or feature is removed. The comparison tray floats above
/// the navigation whenever artifacts are selected for comparison.
///
/// Pages draw their own scrolling content beneath the bars; [PublicPage]
/// adds the matching padding and the footer.
class PublicShell extends StatelessWidget {
  const PublicShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  /// Height of the glass top bar, below the safe-area inset. Pages that draw
  /// under the bar (the home hero) pad their content by this much.
  static const double topBarHeight = 72;

  /// Key of the primary navigation bar (one in every layout).
  static const Key primaryNavigationKey = ValueKey('primary-navigation');

  @override
  Widget build(BuildContext context) {
    final WindowClass window = WindowClass.of(context);
    final AppRoute? current = publicSectionOf(location);
    final bool wide = window.isWide;
    final Widget body = _ShellBody(child: child);

    if (wide) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: _PublicTopBar(current: current, location: location, wide: true),
        body: body,
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      extendBody: true,
      appBar: _PublicTopBar(current: current, location: location, wide: false),
      body: body,
      bottomNavigationBar: _BottomNavigation(location: location, tablet: window == WindowClass.tablet),
    );
  }

  /// Opens the "More" sheet: every public page that is not one of the three
  /// primary destinations, plus the experience mode and display options.
  static Future<void> showMoreSheet(BuildContext context, {AppRoute? current}) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return showGlassBottomSheet<void>(
      context: context,
      title: l10n.navMore,
      builder: (sheetContext) => _MoreSheetContent(
        current: current,
        onRoute: (route) {
          Navigator.of(sheetContext).pop();
          if (route != current) context.goNamed(route.name);
        },
        onExperienceMode: () {
          Navigator.of(sheetContext).pop();
          showExperienceModeSheet(context);
        },
        onDisplayOptions: () {
          Navigator.of(sheetContext).pop();
          showDisplayOptionsSheet(context);
        },
      ),
    );
  }
}

/// The three primary destinations as [LiquidTabItemData].
List<LiquidTabItemData> _primaryItems(AppLocalizations l10n) => [
  for (final AppRoute route in MuseumNavigation.primary)
    LiquidTabItemData(
      key: ValueKey('nav-${route.name}'),
      icon: MuseumNavigation.iconOf(route),
      selectedIcon: MuseumNavigation.iconOf(route, selected: true),
      label: MuseumNavigation.labelOf(l10n, route),
    ),
];

/// The primary [LiquidTabBar], following [location] (nested pages select
/// their parent: an artifact selects Collection).
class _PrimaryNavigation extends StatelessWidget {
  const _PrimaryNavigation({required this.location, required this.layout});

  final String location;
  final LiquidTabLayout layout;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return LiquidTabBar(
      key: PublicShell.primaryNavigationKey,
      items: _primaryItems(l10n),
      selectedIndex: MuseumNavigation.primaryIndexOf(location),
      layout: layout,
      semanticLabel: l10n.navPrimaryLabel,
      onSelected: (index) => context.goNamed(MuseumNavigation.primary[index].name),
    );
  }
}

/// The page with the comparison tray floating above the navigation (never
/// covering it: the tray sits above the bottom inset the bars reserve).
class _ShellBody extends StatelessWidget {
  const _ShellBody({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final double bottom = MediaQuery.paddingOf(context).bottom;
    return Stack(
      children: [
        Positioned.fill(child: child),
        PositionedDirectional(
          start: AppSpacing.md,
          end: AppSpacing.md,
          bottom: bottom + AppSpacing.smd,
          child: const Center(child: CompareTray()),
        ),
      ],
    );
  }
}

/// The floating glass bar of phones and tablets.
class _BottomNavigation extends StatelessWidget {
  const _BottomNavigation({required this.location, required this.tablet});

  final String location;
  final bool tablet;

  @override
  Widget build(BuildContext context) {
    final double side = tablet ? AppSpacing.lg : AppSpacing.md;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: AppSpacing.smd),
      child: Padding(
        padding: EdgeInsets.fromLTRB(side, 0, side, 0),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: tablet ? 520 : 440),
            child: GlassContainer(
              material: GlassMaterial.floating,
              borderRadius: BorderRadius.circular(tablet ? AppRadii.pill : AppRadii.xl),
              padding: const EdgeInsets.all(AppSpacing.xs),
              child: _PrimaryNavigation(
                location: location,
                layout: tablet ? LiquidTabLayout.inline : LiquidTabLayout.stacked,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PublicTopBar extends StatelessWidget implements PreferredSizeWidget {
  const _PublicTopBar({required this.current, required this.location, required this.wide});

  final AppRoute? current;
  final String location;
  final bool wide;

  static const double height = PublicShell.topBarHeight;

  /// Width of the desktop navigation capsule.
  static const double navigationWidth = 408;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final double padding = AppSpacing.pagePadding(WindowClass.of(context));
    final bool onMorePage = current != null && MuseumNavigation.more.contains(current);
    const Widget gap = SizedBox(width: AppSpacing.xs);

    final List<Widget> actions = [
      GlassIconButton(
        key: const ValueKey('open-search'),
        icon: Icons.search,
        selectedIcon: Icons.saved_search,
        selected: current == AppRoute.search,
        tooltip: l10n.navSearchTooltip,
        onPressed: () => context.goNamed(AppRoute.search.name),
      ),
      gap,
      const ExperienceModeButton(),
      if (wide) ...[
        gap,
        const LanguageSwitchButton(),
        gap,
        GlassIconButton(
          key: const ValueKey('open-display-options'),
          icon: Icons.tune,
          tooltip: l10n.displayOptions,
          onPressed: () => showDisplayOptionsSheet(context),
        ),
        gap,
        GlassIconButton(
          key: const ValueKey('open-settings'),
          icon: Icons.settings_outlined,
          selectedIcon: Icons.settings,
          selected: current == AppRoute.settings || current == AppRoute.appearance,
          tooltip: l10n.pageSettings,
          onPressed: () => context.goNamed(AppRoute.settings.name),
        ),
      ],
      gap,
      _MoreButton(current: current, onMorePage: onMorePage),
    ];

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: GlassContainer(
        level: GlassLevel.elevated,
        borderRadius: BorderRadius.zero,
        showShadow: false,
        showEdge: false,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: GlassTheme.of(context).edge)),
          ),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: height,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: padding),
                child: wide
                    ? Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: _Brand(onTap: () => context.goNamed(AppRoute.home.name)),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          SizedBox(
                            width: navigationWidth,
                            child: GlassContainer(
                              material: GlassMaterial.crystal,
                              borderRadius: BorderRadius.circular(AppRadii.pill),
                              showShadow: false,
                              padding: const EdgeInsets.all(3),
                              child: _PrimaryNavigation(location: location, layout: LiquidTabLayout.inline),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: AlignmentDirectional.centerEnd,
                                child: Row(mainAxisSize: MainAxisSize.min, children: actions),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          // On phones the brand takes the free space and its
                          // name ellipsizes instead of pushing the controls
                          // off-screen.
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: _Brand(onTap: () => context.goNamed(AppRoute.home.name)),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          ...actions,
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The top bar button that opens the "More" sheet. Shown selected while the
/// current page is one of the sheet's pages.
class _MoreButton extends StatelessWidget {
  const _MoreButton({required this.current, required this.onMorePage});

  final AppRoute? current;
  final bool onMorePage;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Widget button = GlassIconButton(
      key: const ValueKey('open-more'),
      icon: Icons.menu,
      selectedIcon: Icons.menu_open,
      selected: onMorePage,
      tooltip: l10n.navMoreTooltip,
      onPressed: () => PublicShell.showMoreSheet(context, current: current),
    );
    if (!onMorePage) return button;
    return Semantics(hint: l10n.navMoreCurrent(MuseumNavigation.labelOf(l10n, current!)), child: button);
  }
}

/// Contents of the "More" sheet: two groups of glass tiles.
class _MoreSheetContent extends StatelessWidget {
  const _MoreSheetContent({
    required this.current,
    required this.onRoute,
    required this.onExperienceMode,
    required this.onDisplayOptions,
  });

  final AppRoute? current;
  final ValueChanged<AppRoute> onRoute;
  final VoidCallback onExperienceMode;
  final VoidCallback onDisplayOptions;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    Widget routeTile(AppRoute route) => _MoreTile(
      key: ValueKey('more-${route.name}'),
      icon: MuseumNavigation.iconOf(route, selected: route == current),
      label: MuseumNavigation.labelOf(l10n, route),
      selected: route == current,
      onTap: () => onRoute(route),
    );
    return FocusTraversalGroup(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MoreGroup(
            title: l10n.navMoreExplore,
            tiles: [for (final AppRoute route in MuseumNavigation.moreExplore) routeTile(route)],
          ),
          const SizedBox(height: AppSpacing.lg),
          _MoreGroup(
            title: l10n.navMorePersonalize,
            tiles: [
              for (final AppRoute route in MuseumNavigation.morePersonalize) routeTile(route),
              _MoreTile(
                key: const ValueKey('more-experience-mode'),
                icon: Icons.auto_awesome_outlined,
                label: l10n.modeLabel,
                onTap: onExperienceMode,
              ),
              _MoreTile(
                key: const ValueKey('more-display-options'),
                icon: Icons.tune,
                label: l10n.displayOptions,
                onTap: onDisplayOptions,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}

class _MoreGroup extends StatelessWidget {
  const _MoreGroup({required this.title, required this.tiles});

  final String title;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs, bottom: AppSpacing.sm),
            child: Text(title, style: AppTypography.eyebrow(context)),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final int columns = constraints.maxWidth >= 440 ? 3 : 2;
            const double spacing = AppSpacing.sm;
            final double width = (constraints.maxWidth - spacing * (columns - 1)) / columns;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [for (final Widget tile in tiles) SizedBox(width: width, child: tile)],
            );
          },
        ),
      ],
    );
  }
}

/// One tile of the "More" sheet: icon and label on liquid glass, with
/// press feedback, hover, a visible focus ring and its selected state.
class _MoreTile extends StatefulWidget {
  const _MoreTile({super.key, required this.icon, required this.label, required this.onTap, this.selected = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  State<_MoreTile> createState() => _MoreTileState();
}

class _MoreTileState extends State<_MoreTile> {
  bool _focused = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final bool reduced = AppMotion.reduced(context);
    final BorderRadius radius = BorderRadius.circular(AppRadii.lg);
    final bool selected = widget.selected;
    return Semantics(
      button: true,
      selected: selected,
      child: FocusRing(
        focused: _focused,
        borderRadius: radius,
        child: AnimatedScale(
          scale: _pressed && !reduced ? 0.96 : 1,
          duration: _pressed ? AppMotion.micro : AppMotion.medium,
          curve: _pressed ? Curves.easeOutCubic : Curves.easeOutBack,
          child: GlassContainer(
            material: selected ? GlassMaterial.liquid : GlassMaterial.crystal,
            borderRadius: radius,
            showShadow: false,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: widget.onTap,
                onHighlightChanged: (value) => setState(() => _pressed = value),
                onFocusChange: (value) => setState(() => _focused = value),
                borderRadius: radius,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 72),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.smd, vertical: AppSpacing.smd),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(widget.icon, size: 22, color: selected ? theme.colorScheme.primary : colors.mutedText),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          widget.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.withWeight(
                            theme.textTheme.labelLarge!,
                            selected ? FontWeight.w700 : FontWeight.w500,
                          ).copyWith(color: theme.colorScheme.onSurface, height: 1.25),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final bool compact = WindowClass.of(context).isMobile;
    return Semantics(
      button: true,
      label: '${l10n.siteName} — ${l10n.navHomePublic}',
      child: InkWell(
        key: const ValueKey('brand-home'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.md),
        // The label above already names this control; its visible content is
        // hidden from screen readers here, inside the InkWell, so the tap and focus
        // actions stay on the node.
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs, horizontal: AppSpacing.xs),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                MuseumEmblem(size: compact ? 30 : 36, color: colors.accentGold),
                const SizedBox(width: AppSpacing.smd),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.siteName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge?.copyWith(fontSize: compact ? 18 : 20, height: 1.2),
                      ),
                      if (!compact)
                        Text(
                          l10n.facultyName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.eyebrow(context).copyWith(height: 1.3),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
