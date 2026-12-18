import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../localization/route_labels.dart';
import '../../routing/app_routes.dart';

/// The information architecture of the public site's navigation (spec
/// Part 9).
///
/// Exactly three primary destinations appear in the navigation bar on every
/// window size. Every other public page stays one tap away in the "More"
/// menu (and Search also has its own button in the top bar); no route is
/// removed.
abstract final class MuseumNavigation {
  /// The three primary destinations, in navigation order.
  static const List<AppRoute> primary = [AppRoute.home, AppRoute.collection, AppRoute.favorites];

  /// The pages of the "More" menu, in menu order.
  static const List<AppRoute> more = [
    AppRoute.search,
    AppRoute.categories,
    AppRoute.compare,
    AppRoute.explore,
    AppRoute.about,
    AppRoute.settings,
    AppRoute.appearance,
  ];

  /// Pages reached through the "More" menu that explore the collection.
  static const List<AppRoute> moreExplore = [
    AppRoute.search,
    AppRoute.categories,
    AppRoute.compare,
    AppRoute.explore,
    AppRoute.about,
  ];

  /// Pages reached through the "More" menu that personalise the visit.
  static const List<AppRoute> morePersonalize = [AppRoute.settings, AppRoute.appearance];

  /// Every public page in a stable order: primary destinations first, then
  /// the "More" pages. Page transitions use this order to decide whether a
  /// move goes "forward" (later) or "back" (earlier).
  static const List<AppRoute> order = [...primary, ...more];

  /// The public page [location] belongs to, or null for addresses outside
  /// the public site. Nested addresses count as their parent page: an
  /// artifact (`/artifacts/ART-0001`) belongs to the collection, the
  /// appearance studio (`/settings/appearance`) is its own page.
  static AppRoute? sectionOf(String location) {
    final String path = Uri.parse(location).path;
    if (path == '/' || path.isEmpty) return AppRoute.home;
    if (path == AppRoute.appearance.path || path.startsWith('${AppRoute.appearance.path}/')) {
      return AppRoute.appearance;
    }
    if (path.startsWith('/artifacts/')) return AppRoute.collection;
    for (final AppRoute route in order) {
      if (route == AppRoute.home || route == AppRoute.appearance) continue;
      if (path == route.path || path.startsWith('${route.path}/')) return route;
    }
    return null;
  }

  /// Index of [location]'s section in [primary], or null when the location
  /// is not one of the three primary destinations.
  static int? primaryIndexOf(String location) {
    final AppRoute? section = sectionOf(location);
    if (section == null) return null;
    final int index = primary.indexOf(section);
    return index < 0 ? null : index;
  }

  /// Position of [route] in [order] (used for direction-aware page
  /// transitions); pages outside the public site sort last.
  static int orderOf(AppRoute route) {
    final int index = order.indexOf(route);
    return index < 0 ? order.length : index;
  }

  /// Whether [location] is a page of the "More" menu.
  static bool isMorePage(String location) {
    final AppRoute? section = sectionOf(location);
    return section != null && more.contains(section);
  }

  /// The navigation icon of [route] (filled when [selected]).
  static IconData iconOf(AppRoute route, {bool selected = false}) => switch (route) {
    AppRoute.home => selected ? Icons.account_balance : Icons.account_balance_outlined,
    AppRoute.collection => selected ? Icons.auto_stories : Icons.auto_stories_outlined,
    AppRoute.favorites => selected ? Icons.favorite : Icons.favorite_border,
    AppRoute.categories => selected ? Icons.category : Icons.category_outlined,
    AppRoute.search => selected ? Icons.saved_search : Icons.search,
    AppRoute.compare => selected ? Icons.compare : Icons.compare_outlined,
    AppRoute.explore => selected ? Icons.travel_explore : Icons.travel_explore_outlined,
    AppRoute.about => selected ? Icons.info : Icons.info_outline,
    AppRoute.settings => selected ? Icons.settings : Icons.settings_outlined,
    AppRoute.appearance => selected ? Icons.palette : Icons.palette_outlined,
    _ => Icons.circle_outlined,
  };

  /// The navigation label of [route].
  static String labelOf(AppLocalizations l10n, AppRoute route) =>
      route == AppRoute.home ? l10n.navHomePublic : l10n.pageTitle(route);
}
