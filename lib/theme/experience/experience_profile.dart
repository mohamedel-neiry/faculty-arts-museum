import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/app_settings.dart';
import '../../providers/settings_provider.dart';

/// How the home page is composed in a mode.
enum HomeLayout {
  /// Warm editorial sections: hero, story, featured, categories (Classic).
  editorial,

  /// A dark, full-bleed stage with one dominant artifact at a time (Cinematic).
  cinematicStage,

  /// A wall of very large images with minimal text (Gallery).
  imageWall,

  /// Dense discovery: search first, categories and rich grids (Explore).
  discovery,
}

/// How artifact cards look in collection grids.
enum ArtifactCardStyle {
  /// Image above an editorial text block (Classic).
  editorial,

  /// Image-only card; the title appears in a floating glass caption (Cinematic, Gallery).
  imageOnly,

  /// Image with a compact metadata panel (Explore).
  informative,
}

/// How the artifact page is composed.
enum ArtifactLayout {
  /// Image and text side by side, balanced (Classic).
  editorial,

  /// A full-bleed dark stage with floating glass controls (Cinematic).
  cinematic,

  /// The image dominates; text is reached by scrolling or a sheet (Gallery).
  dominantImage,

  /// Image plus an information-rich side panel with every field (Explore).
  infoRich,
}

/// Concrete layout parameters of one experience mode (spec Part 6). Screens
/// read these instead of switching on [ExperienceMode] themselves, so every
/// mode changes the actual presentation consistently.
@immutable
class ExperienceProfile {
  const ExperienceProfile({
    required this.mode,
    required this.homeLayout,
    required this.cardStyle,
    required this.gridMinTileWidth,
    required this.gridAspectRatio,
    required this.gridSpacing,
    required this.artifactLayout,
    required this.showFilterSidebar,
    required this.forcesDark,
    required this.prefersDominantImages,
    required this.showCardMetadata,
    required this.maxCardTextLines,
    required this.heroImageHeightFraction,
  });

  final ExperienceMode mode;

  /// Composition of the home page.
  final HomeLayout homeLayout;

  /// Look of artifact cards in grids.
  final ArtifactCardStyle cardStyle;

  /// Minimum width (logical px) of one grid tile before another column is
  /// added; larger values give fewer, larger images.
  final double gridMinTileWidth;

  /// Width / height of a grid tile (below 1 = portrait tiles).
  final double gridAspectRatio;

  /// Gap between grid tiles (logical px).
  final double gridSpacing;

  /// Composition of the artifact page.
  final ArtifactLayout artifactLayout;

  /// Whether wide layouts show a persistent filter sidebar on the collection page.
  final bool showFilterSidebar;

  /// Whether the mode renders with a dark theme variant (without changing
  /// the stored theme preference; see `resolveThemeVariant`).
  final bool forcesDark;

  /// Whether the mode prefers dominant (very large) imagery even when the
  /// visitor's image presentation is editorial. Screens combine it with
  /// [ImagePresentation] through [effectiveImagePresentation].
  final bool prefersDominantImages;

  /// Whether cards show metadata (category, period, number) under the title.
  final bool showCardMetadata;

  /// Maximum lines of descriptive text on a card (0 = title only).
  final int maxCardTextLines;

  /// Height of the home/artifact hero image as a fraction of the viewport height.
  final double heroImageHeightFraction;

  /// The image presentation to use given the visitor's [preference].
  ImagePresentation effectiveImagePresentation(ImagePresentation preference) =>
      prefersDominantImages ? ImagePresentation.dominant : preference;

  static const ExperienceProfile cinematic = ExperienceProfile(
    mode: ExperienceMode.cinematic,
    homeLayout: HomeLayout.cinematicStage,
    cardStyle: ArtifactCardStyle.imageOnly,
    gridMinTileWidth: 360,
    gridAspectRatio: 0.8,
    gridSpacing: 20,
    artifactLayout: ArtifactLayout.cinematic,
    showFilterSidebar: false,
    forcesDark: true,
    prefersDominantImages: true,
    showCardMetadata: false,
    maxCardTextLines: 0,
    heroImageHeightFraction: 0.82,
  );

  static const ExperienceProfile classic = ExperienceProfile(
    mode: ExperienceMode.classic,
    homeLayout: HomeLayout.editorial,
    cardStyle: ArtifactCardStyle.editorial,
    gridMinTileWidth: 260,
    gridAspectRatio: 0.72,
    gridSpacing: 24,
    artifactLayout: ArtifactLayout.editorial,
    showFilterSidebar: false,
    forcesDark: false,
    prefersDominantImages: false,
    showCardMetadata: true,
    maxCardTextLines: 2,
    heroImageHeightFraction: 0.6,
  );

  static const ExperienceProfile gallery = ExperienceProfile(
    mode: ExperienceMode.gallery,
    homeLayout: HomeLayout.imageWall,
    cardStyle: ArtifactCardStyle.imageOnly,
    gridMinTileWidth: 420,
    gridAspectRatio: 0.85,
    gridSpacing: 16,
    artifactLayout: ArtifactLayout.dominantImage,
    showFilterSidebar: false,
    forcesDark: false,
    prefersDominantImages: true,
    showCardMetadata: false,
    maxCardTextLines: 0,
    heroImageHeightFraction: 0.86,
  );

  static const ExperienceProfile explore = ExperienceProfile(
    mode: ExperienceMode.explore,
    homeLayout: HomeLayout.discovery,
    cardStyle: ArtifactCardStyle.informative,
    gridMinTileWidth: 220,
    gridAspectRatio: 0.68,
    gridSpacing: 16,
    artifactLayout: ArtifactLayout.infoRich,
    showFilterSidebar: true,
    forcesDark: false,
    prefersDominantImages: false,
    showCardMetadata: true,
    maxCardTextLines: 3,
    heroImageHeightFraction: 0.45,
  );

  /// The profile of [mode].
  static ExperienceProfile of(ExperienceMode mode) => switch (mode) {
        ExperienceMode.cinematic => cinematic,
        ExperienceMode.classic => classic,
        ExperienceMode.gallery => gallery,
        ExperienceMode.explore => explore,
      };
}

/// The profile of the visitor's current experience mode.
final experienceProfileProvider = Provider<ExperienceProfile>((ref) {
  final ExperienceMode mode = ref.watch(settingsProvider.select((settings) => settings.experienceMode));
  return ExperienceProfile.of(mode);
});

/// The image presentation screens should use: the visitor's preference,
/// upgraded to dominant in modes that prefer it (Cinematic, Gallery).
final effectiveImagePresentationProvider = Provider<ImagePresentation>((ref) {
  final ImagePresentation preference = ref.watch(settingsProvider.select((s) => s.imagePresentation));
  return ref.watch(experienceProfileProvider).effectiveImagePresentation(preference);
});
