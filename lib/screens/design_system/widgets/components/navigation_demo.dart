import 'package:material_ui/material_ui.dart';

import '../../../../localization/generated/app_localizations.dart';
import '../../../../theme/app_motion.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../theme/glass_theme.dart';
import '../../../../theme/museum_colors.dart';
import '../../../../widgets/glass/glass_container.dart';
import '../../../../widgets/glass/glass_navigation.dart';

/// A [GlassNavigationBar] inside a small framed "screen". Choosing a
/// destination only changes this specimen's own selection; it does not
/// navigate anywhere.
class NavigationDemo extends StatefulWidget {
  const NavigationDemo({super.key});

  @override
  State<NavigationDemo> createState() => _NavigationDemoState();
}

class _NavigationDemoState extends State<NavigationDemo> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final MuseumColors colors = MuseumColors.of(context);
    final List<GlassNavigationDestination> destinations = [
      GlassNavigationDestination(icon: Icons.home_outlined, selectedIcon: Icons.home, label: l10n.navHome),
      GlassNavigationDestination(
        icon: Icons.collections_outlined,
        selectedIcon: Icons.collections,
        label: l10n.pageCollection,
      ),
      GlassNavigationDestination(icon: Icons.search, label: l10n.pageSearch),
      GlassNavigationDestination(
        icon: Icons.favorite_border,
        selectedIcon: Icons.favorite,
        label: l10n.pageFavorites,
      ),
    ];
    final GlassNavigationDestination current = destinations[_selected];

    return GlassContainer(
      key: const ValueKey('navigation-demo'),
      level: GlassLevel.subtle,
      borderRadius: BorderRadius.circular(AppRadii.xl),
      height: 248,
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: AnimatedSwitcher(
                duration: AppMotion.resolve(context, AppMotion.fast),
                child: Column(
                  key: ValueKey(_selected),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExcludeSemantics(
                      child: Icon(current.selectedIcon ?? current.icon, size: 32, color: colors.accentGold),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(current.label, style: text.titleMedium, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          ),
          // The page's own padding includes the real navigation bar on
          // phones; this framed specimen must not inherit it.
          MediaQuery.removePadding(
            context: context,
            removeLeft: true,
            removeRight: true,
            removeBottom: true,
            child: GlassNavigationBar(
              destinations: destinations,
              selectedIndex: _selected,
              onDestinationSelected: (index) => setState(() => _selected = index),
            ),
          ),
        ],
      ),
    );
  }
}
