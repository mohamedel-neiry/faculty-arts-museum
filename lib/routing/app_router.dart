import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../models/artifact.dart';
import '../models/met_artwork.dart';
import '../providers/auth_providers.dart';
import '../providers/onboarding_provider.dart';
import '../screens/about/about_screen.dart';
import '../screens/admin/admin_artifact_editor_screen.dart';
import '../screens/admin/admin_artifacts_list_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';
import '../screens/admin/admin_sign_in_screen.dart';
import '../screens/appearance/appearance_studio_screen.dart';
import '../screens/artifact/artifact_details_screen.dart';
import '../screens/categories/categories_screen.dart';
import '../screens/collection/collection_screen.dart';
import '../screens/compare/compare_screen.dart';
import '../screens/design_system/design_system_shell.dart';
import '../screens/explore/explore_artwork_screen.dart';
import '../screens/explore/explore_screen.dart';
import '../screens/favorites/favorites_screen.dart';
import '../screens/gallery/fullscreen_gallery_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/not_found/not_found_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/public/public_shell.dart';
import '../screens/reading/reading_mode_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../services/collection_search.dart';
import '../theme/app_motion.dart';
import '../theme/museum_page_transitions.dart';
import '../widgets/admin/admin_guard.dart';
import '../widgets/navigation/nav_destinations.dart';
import 'app_routes.dart';

/// Where the app starts when the browser opens its root address.
///
/// go_router uses this only when the platform's initial route is `/`; any
/// other address (a QR code, a bookmark, a refresh) opens directly, without
/// the splash or the introduction. Tests override it to start elsewhere.
final initialLocationProvider = Provider<String>((ref) => AppRoute.splash.path);

/// The application router.
///
/// Two route guards use go_router's `redirect`: a finished introduction is
/// not shown again from the browser history ([_introductionRedirect]), and a
/// signed-out visitor cannot open an admin page ([_adminRedirect]).
final appRouterProvider = Provider<GoRouter>((ref) {
  // An artifact opened from a list is pushed on top of it (the list keeps
  // its scroll and search underneath). The address bar must still show the
  // artifact's own permanent address, so that reloading, bookmarking or
  // copying the link opens that artifact, not the list. Every pushed route
  // here (/artifacts/ART-NNNN) is a valid deep link.
  GoRouter.optionURLReflectsImperativeAPIs = true;
  // Remembers where in the navigation order the page on screen sits, so the
  // next page knows which way to slide (spec Part 9.3).
  final PageMoveTracker moves = PageMoveTracker();
  final _AdminSession session = _AdminSession(ref);
  late final GoRouter router;
  router = GoRouter(
    initialLocation: ref.read(initialLocationProvider),
    refreshListenable: session,
    routes: [
      GoRoute(
        name: AppRoute.splash.name,
        path: AppRoute.splash.path,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        name: AppRoute.onboarding.name,
        path: AppRoute.onboarding.path,
        redirect: (context, state) => _introductionRedirect(ref, router, state),
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        name: AppRoute.designSystem.name,
        path: AppRoute.designSystem.path,
        redirect: (context, state) => '${AppRoute.designSystem.path}/${DesignSystemSection.foundations.name}',
      ),
      ShellRoute(
        builder: (context, state, child) {
          final DesignSystemSection? section = DesignSystemSection.fromSlug(
            state.pathParameters[AppRoute.sectionParam],
          );
          if (section == null) return NotFoundScreen(path: state.uri.path);
          return DesignSystemShell(section: section, child: child);
        },
        routes: [
          GoRoute(
            name: AppRoute.designSystemSection.name,
            path: AppRoute.designSystemSection.path,
            builder: (context, state) {
              final DesignSystemSection? section = DesignSystemSection.fromSlug(
                state.pathParameters[AppRoute.sectionParam],
              );
              // Unknown sections are answered by the shell's not-found page.
              if (section == null) return const SizedBox.shrink();
              return DesignSystemSectionView(section: section);
            },
          ),
        ],
      ),
      // The public site (Phase 3): every page shares the museum shell. Its
      // pages move in the direction of the navigation order (spec Part 9.3).
      ShellRoute(
        builder: (context, state, child) => PublicShell(location: state.uri.toString(), child: child),
        routes: [
          GoRoute(
            name: AppRoute.home.name,
            path: AppRoute.home.path,
            pageBuilder: (context, state) => _tabPage(context, state, moves, AppRoute.home, const HomeScreen()),
          ),
          GoRoute(
            name: AppRoute.collection.name,
            path: AppRoute.collection.path,
            // Filters live in the query (/collection?category=deities&q=...),
            // so filtered views can be bookmarked and shared.
            pageBuilder: (context, state) => _tabPage(
              context,
              state,
              moves,
              AppRoute.collection,
              CollectionScreen(query: CollectionQuery.fromQueryParameters(state.uri.queryParameters)),
            ),
          ),
          GoRoute(
            name: AppRoute.artifact.name,
            path: AppRoute.artifact.path,
            pageBuilder: (context, state) => _detailPage(context, state, moves, () {
              final String artifactId = state.pathParameters[AppRoute.artifactIdParam]!;
              // Only permanent IDs (ART-NNNN) are valid artifact addresses.
              if (!AppConstants.isValidArtifactId(artifactId)) {
                return NotFoundScreen(path: state.uri.path);
              }
              final Object? extra = state.extra;
              return ArtifactDetailsScreen(
                key: ValueKey(artifactId),
                artifactId: artifactId,
                initial: extra is Artifact && extra.id == artifactId ? extra : null,
              );
            }()),
          ),
          GoRoute(
            name: AppRoute.categories.name,
            path: AppRoute.categories.path,
            pageBuilder: (context, state) =>
                _tabPage(context, state, moves, AppRoute.categories, const CategoriesScreen()),
          ),
          GoRoute(
            name: AppRoute.search.name,
            path: AppRoute.search.path,
            pageBuilder: (context, state) => _tabPage(
              context,
              state,
              moves,
              AppRoute.search,
              SearchScreen(initialText: state.uri.queryParameters[CollectionQuery.textParam] ?? ''),
            ),
          ),
          GoRoute(
            name: AppRoute.favorites.name,
            path: AppRoute.favorites.path,
            pageBuilder: (context, state) =>
                _tabPage(context, state, moves, AppRoute.favorites, const FavoritesScreen()),
          ),
          GoRoute(
            name: AppRoute.about.name,
            path: AppRoute.about.path,
            pageBuilder: (context, state) => _tabPage(context, state, moves, AppRoute.about, const AboutScreen()),
          ),
          GoRoute(
            name: AppRoute.settings.name,
            path: AppRoute.settings.path,
            pageBuilder: (context, state) => _tabPage(context, state, moves, AppRoute.settings, const SettingsScreen()),
          ),
          GoRoute(
            name: AppRoute.appearance.name,
            path: AppRoute.appearance.path,
            pageBuilder: (context, state) =>
                _tabPage(context, state, moves, AppRoute.appearance, const AppearanceStudioScreen()),
          ),
          GoRoute(
            name: AppRoute.compare.name,
            path: AppRoute.compare.path,
            pageBuilder: (context, state) => _tabPage(
              context,
              state,
              moves,
              AppRoute.compare,
              CompareScreen(ids: CompareScreen.parseIds(state.uri.queryParameters[AppRoute.idsParam])),
            ),
          ),
          GoRoute(
            name: AppRoute.explore.name,
            path: AppRoute.explore.path,
            pageBuilder: (context, state) => _tabPage(context, state, moves, AppRoute.explore, const ExploreScreen()),
          ),
          GoRoute(
            name: AppRoute.exploreArtwork.name,
            path: AppRoute.exploreArtwork.path,
            // From the list the object arrives in `extra` and shows at once;
            // from an address it is fetched by its ID.
            pageBuilder: (context, state) => _detailPage(context, state, moves, () {
              final int? objectId = int.tryParse(state.pathParameters[AppRoute.objectIdParam]!);
              if (objectId == null || objectId <= 0) return NotFoundScreen(path: state.uri.path);
              final Object? extra = state.extra;
              return ExploreArtworkScreen(
                key: ValueKey('met-$objectId'),
                objectId: objectId,
                initial: extra is MetArtwork && extra.id == objectId ? extra : null,
              );
            }()),
          ),
        ],
      ),
      // Fullscreen artifact views, outside the shell. Only permanent IDs
      // (ART-NNNN) are valid; anything else is not found, as on the artifact page.
      GoRoute(
        name: AppRoute.artifactGallery.name,
        path: AppRoute.artifactGallery.path,
        pageBuilder: (context, state) => _fullscreenPage(context, state, () {
          final String artifactId = state.pathParameters[AppRoute.artifactIdParam]!;
          if (!AppConstants.isValidArtifactId(artifactId)) return NotFoundScreen(path: state.uri.path);
          return FullscreenGalleryScreen(
            key: ValueKey('gallery-$artifactId'),
            artifactId: artifactId,
            initialImage: FullscreenGalleryScreen.parseImage(state.uri.queryParameters[AppRoute.imageParam]),
          );
        }()),
      ),
      GoRoute(
        name: AppRoute.artifactReading.name,
        path: AppRoute.artifactReading.path,
        pageBuilder: (context, state) => _fullscreenPage(context, state, () {
          final String artifactId = state.pathParameters[AppRoute.artifactIdParam]!;
          if (!AppConstants.isValidArtifactId(artifactId)) return NotFoundScreen(path: state.uri.path);
          return ReadingModeScreen(key: ValueKey('reading-$artifactId'), artifactId: artifactId);
        }()),
      ),
      // Administrator area (Phase 4): its own routes, outside the visitor
      // shell. Sign-in is ungated. Every other route is guarded twice: its
      // redirect sends a signed-out visitor to sign in, and AdminGuard
      // renders nothing without a verified admins/{uid} document, so
      // dashboard content never shows from sign-in alone.
      GoRoute(
        name: AppRoute.adminSignIn.name,
        path: AppRoute.adminSignIn.path,
        builder: (context, state) => AdminSignInScreen(from: state.uri.queryParameters[AppRoute.fromParam]),
      ),
      GoRoute(
        name: AppRoute.adminDashboard.name,
        path: AppRoute.adminDashboard.path,
        redirect: (context, state) => _adminRedirect(session, state),
        builder: (context, state) => AdminGuard(
          onSignIn: () => context.go(AppRoute.adminSignIn.path),
          child: const AdminDashboardScreen(),
        ),
      ),
      GoRoute(
        name: AppRoute.adminArtifacts.name,
        path: AppRoute.adminArtifacts.path,
        redirect: (context, state) => _adminRedirect(session, state),
        builder: (context, state) => AdminGuard(
          onSignIn: () => context.go(AppRoute.adminSignIn.path),
          child: const AdminArtifactsListScreen(),
        ),
      ),
      GoRoute(
        name: AppRoute.adminArtifactNew.name,
        path: AppRoute.adminArtifactNew.path,
        redirect: (context, state) => _adminRedirect(session, state),
        builder: (context, state) => AdminGuard(
          onSignIn: () => context.go(AppRoute.adminSignIn.path),
          child: const AdminArtifactEditorScreen(),
        ),
      ),
      GoRoute(
        name: AppRoute.adminArtifactEdit.name,
        path: AppRoute.adminArtifactEdit.path,
        redirect: (context, state) => _adminRedirect(session, state),
        builder: (context, state) => AdminGuard(
          onSignIn: () => context.go(AppRoute.adminSignIn.path),
          child: AdminArtifactEditorScreen(artifactId: state.pathParameters[AppRoute.artifactIdParam]!),
        ),
      ),
    ],
    errorBuilder: (context, state) => NotFoundScreen(path: state.uri.path),
  );
  ref.onDispose(() {
    router.dispose();
    session.dispose();
  });
  return router;
});

/// The Firebase session as the router sees it.
///
/// Visitors never load Firebase: nothing here subscribes until an admin page
/// is first opened. From then on, every change of the session (signing in or
/// out, Firebase finishing its start) notifies the router, which runs the
/// redirects again for the page on screen.
class _AdminSession extends ChangeNotifier {
  _AdminSession(this._ref);

  final Ref _ref;
  ProviderSubscription<AsyncValue<User?>>? _subscription;

  AsyncValue<User?> read() =>
      (_subscription ??= _ref.listen(authStateProvider, (previous, next) => notifyListeners())).read();

  @override
  void dispose() {
    _subscription?.close();
    super.dispose();
  }
}

/// Sends a signed-out visitor who opens an admin page to the sign-in page,
/// keeping the requested address in [AppRoute.fromParam] so signing in leads
/// back to it.
///
/// While Firebase is starting or the session is not known yet the page opens
/// and its AdminGuard shows progress (or the error, with Retry); the router
/// asks again as soon as the session is known. Signed-in users pass, and
/// AdminGuard then checks the administrator role.
String? _adminRedirect(_AdminSession session, GoRouterState state) {
  final AsyncValue<User?> auth = session.read();
  if (!auth.hasValue || auth.value != null) return null;
  return Uri(
    path: AppRoute.adminSignIn.path,
    queryParameters: {AppRoute.fromParam: state.uri.toString()},
  ).toString();
}

/// A page of the public site's navigation: slides in from the side its
/// place in [MuseumNavigation.order] suggests (later pages from the end
/// side, earlier ones from the start side; mirrored in right-to-left
/// layouts) while fading in; the page it covers drifts the other way and
/// fades. With reduced motion it is a short cross-fade.
Page<void> _tabPage(BuildContext context, GoRouterState state, PageMoveTracker moves, AppRoute route, Widget child) {
  final int direction = moves.enter(state.pageKey, MuseumNavigation.orderOf(route));
  return _museumPage(context, state, moves, MuseumPageKind.tab, direction, SpringCurve.page.duration, child);
}

/// A detail page (an artifact): pushed like an iOS detail page.
Page<void> _detailPage(BuildContext context, GoRouterState state, PageMoveTracker moves, Widget child) {
  moves.enterDetail(state.pageKey);
  return _museumPage(context, state, moves, MuseumPageKind.detail, 1, SpringCurve.push.duration, child);
}

/// A fullscreen view (gallery, reading mode): fades in while settling from a
/// slightly smaller scale.
Page<void> _fullscreenPage(BuildContext context, GoRouterState state, Widget child) =>
    _museumPage(context, state, null, MuseumPageKind.fullscreen, 0, SpringCurve.page.duration, child);

Page<void> _museumPage(
  BuildContext context,
  GoRouterState state,
  PageMoveTracker? moves,
  MuseumPageKind kind,
  int direction,
  double seconds,
  Widget child,
) {
  final Duration duration = AppMotion.reduced(context)
      ? AppMotion.reducedFade
      : Duration(milliseconds: (seconds * 1000).round());
  return CustomTransitionPage<void>(
    key: state.pageKey,
    name: state.name ?? state.uri.path,
    restorationId: state.pageKey.value,
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) => MuseumRouteTransition(
      kind: kind,
      direction: direction,
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      coveredDirection: moves == null ? null : () => moves.moveDirection,
      child: child,
    ),
  );
}

/// Sends a visitor who has already finished the introduction to the start
/// page when the introduction is reached through the browser history (Back
/// or Forward) or by opening its address in a new page load, so Back from
/// the start page never lands on a finished introduction.
///
/// The introduction still opens when it is asked for explicitly:
/// * from inside the app (the start page's "Replay the introduction"
///   button navigates to it with [GoRouter.goNamed]);
/// * with the [AppRoute.replayParam] query parameter (`/welcome?replay=1`).
String? _introductionRedirect(Ref ref, GoRouter router, GoRouterState state) {
  if (!ref.read(onboardingProvider)) return null;
  if (state.uri.queryParameters.containsKey(AppRoute.replayParam)) return null;
  if (_isInAppNavigation(router)) return null;
  // Reached through the browser history: the start page must *replace* that
  // history entry. Reported as a new entry (the default for a redirect), the
  // /welcome entry would stay right behind the start page, so every Back
  // would land on it again and be sent forward: a Back-button trap. (On a
  // fresh page load nothing is shown yet and the first report replaces.)
  final BuildContext? shown = router.routerDelegate.navigatorKey.currentContext;
  if (shown != null && shown.mounted) Router.neglect(shown, () {});
  return AppRoute.home.path;
}

/// Whether the navigation being resolved was started by the app itself
/// (`go`, `push`...) while a page is already shown.
///
/// go_router marks those with a [RouteInformationState]; the browser history
/// hands back the encoded route that was reported for that entry instead,
/// and the very first navigation of a page load has nothing shown yet.
bool _isInAppNavigation(GoRouter router) {
  final Object? navigation = router.routeInformationProvider.value.state;
  return navigation is RouteInformationState && router.routerDelegate.currentConfiguration.isNotEmpty;
}
