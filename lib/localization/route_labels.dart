import '../routing/app_routes.dart';
import 'generated/app_localizations.dart';

/// Localised page names for [AppRoute]s.
extension RouteLabels on AppLocalizations {
  String pageTitle(AppRoute route) => switch (route) {
        AppRoute.splash || AppRoute.onboarding || AppRoute.home => appTitle,
        AppRoute.designSystem || AppRoute.designSystemSection => dsTitle,
        AppRoute.collection => pageCollection,
        AppRoute.artifact => pageArtifact,
        AppRoute.categories => pageCategories,
        AppRoute.search => pageSearch,
        AppRoute.favorites => pageFavorites,
        AppRoute.about => pageAbout,
        AppRoute.explore || AppRoute.exploreArtwork => pageExplore,
        AppRoute.settings => pageSettings,
        AppRoute.compare => pageCompare,
        AppRoute.artifactGallery => pageGallery,
        AppRoute.artifactReading => pageReading,
        AppRoute.appearance => pageAppearance,
        AppRoute.adminSignIn => adminSignInTitle,
        AppRoute.adminDashboard => adminDashboardTitle,
        AppRoute.adminArtifacts => adminManageArtifacts,
        AppRoute.adminArtifactNew => adminAddArtifact,
        AppRoute.adminArtifactEdit => adminEditArtifact,
      };
}
