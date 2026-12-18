/// Named routes of the application.
///
/// [Enum.name] is the go_router route name.
enum AppRoute {
  /// Brand splash. The initial location when the app opens at `/`;
  /// deep links (QR codes) skip it.
  splash('/splash'),

  /// First-visit introduction (Phase 2). Once finished, it opens only when
  /// asked for from inside the app or with [replayParam].
  onboarding('/welcome'),

  /// Design system preview for the Phase 2 review. Redirects to the first
  /// section. Kept until Phase 8, where it is removed or restricted.
  designSystem('/design-system'),
  designSystemSection('/design-system/:$sectionParam'),

  home('/'),
  collection('/collection'),
  artifact('/artifacts/:$artifactIdParam'),
  categories('/categories'),
  search('/search'),
  favorites('/favorites'),
  about('/about'),

  /// "Explore more": Egyptian objects of The Met, loaded from its public API
  /// with dio. External content, kept apart from the museum's catalogue.
  explore('/explore'),

  /// One Met object (`/explore/545821`), opened from [explore].
  exploreArtwork('/explore/:$objectIdParam'),
  settings('/settings'),

  /// Side-by-side comparison (`/compare?ids=ART-0001,ART-0003`), inside the
  /// public shell. Without [idsParam] it shows the visitor's saved selection.
  compare('/compare'),

  /// Fullscreen gallery of an artifact's photographs
  /// (`/artifacts/ART-0001/gallery?image=2`), outside the shell.
  artifactGallery('/artifacts/:$artifactIdParam/gallery'),

  /// Reading mode of an artifact (`/artifacts/ART-0001/read`), outside the shell.
  artifactReading('/artifacts/:$artifactIdParam/read'),

  /// Appearance customisation, inside the shell.
  appearance('/settings/appearance'),

  /// Administrator sign-in (Phase 4). Ungated: a signed-out visitor must be
  /// able to reach it.
  adminSignIn('/admin/sign-in'),

  /// Dashboard home: stats and shortcuts. Behind [AdminGuard].
  adminDashboard('/admin'),

  /// Artifact list: search, filter, publish/unpublish, delete. Behind [AdminGuard].
  adminArtifacts('/admin/artifacts'),

  /// New-artifact form. Behind [AdminGuard].
  adminArtifactNew('/admin/artifacts/new'),

  /// Edit-artifact form (`/admin/artifacts/:artifactId/edit`). Behind [AdminGuard].
  adminArtifactEdit('/admin/artifacts/:$artifactIdParam/edit');

  const AppRoute(this.path);

  /// Path parameter carrying the permanent artifact ID (the QR code target).
  static const String artifactIdParam = 'artifactId';

  /// Path parameter carrying a Met object ID (digits only).
  static const String objectIdParam = 'objectId';

  /// Query parameter of [adminSignIn]: the admin address the visitor asked
  /// for before being sent to sign in; opened again after signing in.
  static const String fromParam = 'from';

  /// Path parameter carrying a [DesignSystemSection] slug.
  static const String sectionParam = 'section';

  /// Query parameter of [onboarding] that shows the introduction even when
  /// the visitor has already finished it (`/welcome?replay=1`). Without it,
  /// a finished introduction reached through the browser history or a fresh
  /// page load redirects to [home].
  static const String replayParam = 'replay';

  /// Query parameter of [compare]: comma-separated permanent IDs, in order.
  static const String idsParam = 'ids';

  /// Query parameter of [artifactGallery]: the 1-based image to open.
  static const String imageParam = 'image';

  final String path;
}

/// Sections of the design system preview; [Enum.name] is the URL slug.
enum DesignSystemSection {
  foundations,
  components,
  motion;

  /// Null for unknown slugs (the router shows the not-found page).
  static DesignSystemSection? fromSlug(String? slug) {
    for (final DesignSystemSection section in values) {
      if (section.name == slug) return section;
    }
    return null;
  }
}
