import 'dart:ui' show Brightness;

import '../../models/app_settings.dart';

/// The three visual theme variants of the museum (DESIGN_SYSTEM.md §4).
enum AppThemeVariant {
  /// The gallery in daylight.
  light,

  /// The evening gallery.
  dark,

  /// The night exhibition.
  midnight;

  bool get isDark => this != AppThemeVariant.light;
}

/// Why a dark variant is shown although the stored theme preference would
/// give a light one (the UI explains it; the preference is never changed).
enum ForcedDarkReason {
  /// Nothing forces dark.
  none,

  /// The Midnight Calm appearance style is dark-only.
  midnightCalmStyle,

  /// The Cinematic experience mode is an immersive dark presentation.
  cinematicMode,
}

/// The variant to render. Pure: the same inputs always give the same result.
///
/// * [AppThemePreference.midnight] gives [AppThemeVariant.midnight] and
///   [AppThemePreference.dark] gives [AppThemeVariant.dark].
/// * [AppThemePreference.light] gives light; [AppThemePreference.system]
///   follows [platformBrightness].
/// * The Midnight Calm style and the Cinematic mode turn a light result into
///   [AppThemeVariant.dark] (never changing [preference]).
AppThemeVariant resolveThemeVariant({
  required AppThemePreference preference,
  required Brightness platformBrightness,
  AppearanceStyle style = AppearanceStyle.naturalCalm,
  ExperienceMode mode = ExperienceMode.classic,
}) {
  final AppThemeVariant chosen = switch (preference) {
    AppThemePreference.midnight => AppThemeVariant.midnight,
    AppThemePreference.dark => AppThemeVariant.dark,
    AppThemePreference.light => AppThemeVariant.light,
    AppThemePreference.system =>
      platformBrightness == Brightness.dark ? AppThemeVariant.dark : AppThemeVariant.light,
  };
  if (chosen == AppThemeVariant.light && (style.isDarkOnly || mode.forcesDark)) return AppThemeVariant.dark;
  return chosen;
}

/// Why [resolveThemeVariant] renders dark against a light preference, or
/// [ForcedDarkReason.none]. The style wins when both apply.
ForcedDarkReason forcedDarkReason({
  required AppThemePreference preference,
  required Brightness platformBrightness,
  AppearanceStyle style = AppearanceStyle.naturalCalm,
  ExperienceMode mode = ExperienceMode.classic,
}) {
  final AppThemeVariant natural =
      resolveThemeVariant(preference: preference, platformBrightness: platformBrightness);
  if (natural != AppThemeVariant.light) return ForcedDarkReason.none;
  if (style.isDarkOnly) return ForcedDarkReason.midnightCalmStyle;
  if (mode.forcesDark) return ForcedDarkReason.cinematicMode;
  return ForcedDarkReason.none;
}
