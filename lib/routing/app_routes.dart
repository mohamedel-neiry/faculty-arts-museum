/// Named routes of the application.
///
/// [Enum.name] is the go_router route name. [plannedPhase] is the phase in
/// DEVELOPMENT_PHASES.md that builds the real page; until then the route shows
/// a clearly labelled placeholder. Authentication and dashboard routes are
/// added in the phases that build them (4, 5).
enum AppRoute {
  /// Brand splash. The initial location when the app opens at `/`;
  /// deep links (QR codes) skip it.
  splash('/splash', null),

  /// First-visit introduction (Phase 2). Once finished, it opens only when
  /// asked for from inside the app or with [replayParam].
  onboarding('/welcome', null),

  /// Design system preview for the Phase 2 review. Redirects to the first
  /// section. Kept until Phase 8, where it is removed or restricted.
  designSystem('/design-system', null),
  designSystemSection('/design-system/:$sectionParam', null),

  home('/', null),
  collection('/collection', null),
  artifact('/artifacts/:$artifactIdParam', null),
  categories('/categories', null),
  search('/search', null),
  favorites('/favorites', null),
  about('/about', null),
  explore('/explore', 6),
  settings('/settings', null),

  /// Side-by-side comparison (`/compare?ids=ART-0001,ART-0003`), inside the
  /// public shell. Without [idsParam] it shows the visitor's saved selection.
  compare('/compare', null),

  /// Fullscreen gallery of an artifact's photographs
  /// (`/artifacts/ART-0001/gallery?image=2`), outside the shell.
  artifactGallery('/artifacts/:$artifactIdParam/gallery', null),

  /// Reading mode of an artifact (`/artifacts/ART-0001/read`), outside the shell.
  artifactReading('/artifacts/:$artifactIdParam/read', null),

  /// Appearance customisation, inside the shell.
  appearance('/settings/appearance', null),

  /// Administrator sign-in (Phase 4). Ungated: a signed-out visitor must be
  /// able to reach it.
  adminSignIn('/admin/sign-in', null),

  /// Dashboard home: stats and shortcuts. Behind [AdminGuard].
  adminDashboard('/admin', null),

  /// Artifact list: search, filter, publish/unpublish, delete. Behind [AdminGuard].
  adminArtifacts('/admin/artifacts', null),

  /// New-artifact form. Behind [AdminGuard].
  adminArtifactNew('/admin/artifacts/new', null),

  /// Edit-artifact form (`/admin/artifacts/:artifactId/edit`). Behind [AdminGuard].
  adminArtifactEdit('/admin/artifacts/:$artifactIdParam/edit', null);

  const AppRoute(this.path, this.plannedPhase);

  /// Path parameter carrying the permanent artifact ID (the QR code target).
  static const String artifactIdParam = 'artifactId';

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
  final int? plannedPhase;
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
