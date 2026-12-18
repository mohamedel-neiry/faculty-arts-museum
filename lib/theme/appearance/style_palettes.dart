import 'package:material_ui/material_ui.dart';

import '../../models/app_settings.dart';
import '../app_palette.dart';
import 'style_palette.dart';
import 'theme_variant.dart';

/// The palettes of the five appearance styles in both colour directions
/// (spec Parts 4.1, 4.2 and 10). Raw colour values of the styles live here
/// and in [AppPalette] only.
///
/// * Natural direction: each style's own palette.
/// * Classic direction: the style blended with the museum identity
///   (deep forest green and muted gold as accents, ivory/beige/brown mixed
///   into the walls and text). Warm Heritage + classic *is* the identity:
///   exactly the Phase 2 themes.
/// * Midnight Calm is dark-only: asked for a light variant it returns its
///   dark palette.
abstract final class StylePalettes {
  static final Map<(AppearanceStyle, ColorDirection, AppThemeVariant), StylePalette> _cache = {};

  /// The base palette (before visitor customisations) of one combination.
  static StylePalette of(AppearanceStyle style, ColorDirection direction, AppThemeVariant variant) {
    final AppThemeVariant effective =
        style.isDarkOnly && variant == AppThemeVariant.light ? AppThemeVariant.dark : variant;
    return _cache.putIfAbsent((style, direction, effective), () => _build(style, direction, effective));
  }

  static StylePalette _build(AppearanceStyle style, ColorDirection direction, AppThemeVariant variant) {
    switch (variant) {
      case AppThemeVariant.light:
        return StylePalette.light(lightSeed(style, direction));
      case AppThemeVariant.dark:
        return StylePalette.dark(darkSeed(style, direction));
      case AppThemeVariant.midnight:
        return StylePalette.midnight(midnightSeed(style, direction));
    }
  }

  // ---------------------------------------------------------------------
  // The museum identity (Phase 2), exactly.

  static final LightPaletteSeed identityLight = LightPaletteSeed(
    primary: AppPalette.deepMuseumGreen,
    paper: AppPalette.museumIvory,
    tint: AppPalette.warmBeige,
    ink: AppPalette.darkGreen,
    earth: AppPalette.historicalBrown,
    accent: AppPalette.mutedGold,
    // Gold taken two thirds of the way to brown (a bronze), so small eyebrow
    // text keeps 4.5:1 also under the backdrop's beige pools of light.
    accentText: Color.lerp(AppPalette.mutedGold, AppPalette.historicalBrown, 0.65)!,
    glassWhite: AppPalette.glassWhite,
  );

  static const DarkPaletteSeed identityDark = DarkPaletteSeed(
    surface: AppPalette.darkGreen,
    container: AppPalette.deepMuseumGreen,
    onSurface: AppPalette.museumIvory,
    accent: AppPalette.mutedGold,
    accentSoft: AppPalette.warmBeige,
    earth: AppPalette.historicalBrown,
    light: AppPalette.museumIvory,
    ink: AppPalette.darkGreen,
    shadow: AppPalette.midnightShadow,
    snackAction: AppPalette.deepMuseumGreen,
  );

  static const DarkPaletteSeed identityMidnight = DarkPaletteSeed(
    surface: AppPalette.midnightGreen,
    container: AppPalette.darkGreen,
    onSurface: AppPalette.warmBeige,
    accent: AppPalette.mutedGold,
    accentSoft: AppPalette.warmBeige,
    earth: AppPalette.historicalBrown,
    light: AppPalette.museumIvory,
    ink: AppPalette.darkGreen,
    shadow: AppPalette.midnightShadow,
    snackAction: AppPalette.deepMuseumGreen,
  );

  // ---------------------------------------------------------------------
  // Natural direction.

  static const Map<AppearanceStyle, LightPaletteSeed> _naturalLight = {
    // Warm ivory, cream backgrounds and muted sage; gentle contrast.
    AppearanceStyle.naturalCalm: LightPaletteSeed(
      primary: Color(0xFF3D5B48),
      paper: Color(0xFFF8F4EB),
      tint: Color(0xFFE9E2D0),
      ink: Color(0xFF232E28),
      earth: Color(0xFF575548),
      accent: Color(0xFF93A88F),
      accentText: Color(0xFF4F6A51),
      glassWhite: Color(0xFFFFFEFA),
      success: Color(0xFF2F6B4C),
    ),
    // Warm off-white, soft grey and subtle beige; minimal noise.
    AppearanceStyle.softMinimal: LightPaletteSeed(
      primary: Color(0xFF3F4648),
      paper: Color(0xFFF7F6F2),
      tint: Color(0xFFE6E2DB),
      ink: Color(0xFF25292A),
      earth: Color(0xFF59564F),
      accent: Color(0xFFC6B597),
      accentText: Color(0xFF6A5D49),
      glassWhite: Color(0xFFFFFFFD),
    ),
    // Sage green, muted olive and soft earthy backgrounds.
    AppearanceStyle.botanical: LightPaletteSeed(
      primary: Color(0xFF3B5934),
      paper: Color(0xFFF3F2E7),
      tint: Color(0xFFDCE0C6),
      ink: Color(0xFF1E2A1B),
      earth: Color(0xFF55563A),
      accent: Color(0xFF8D9450),
      accentText: Color(0xFF5A6131),
      glassWhite: Color(0xFFFCFDF6),
    ),
    // Warm sand, beige and muted terracotta (clay).
    AppearanceStyle.warmHeritage: LightPaletteSeed(
      primary: Color(0xFF7A4532),
      paper: Color(0xFFF8F0E3),
      tint: Color(0xFFE9D6BB),
      ink: Color(0xFF38281F),
      earth: Color(0xFF5E4636),
      accent: Color(0xFFBE7556),
      accentText: Color(0xFF8A4A31),
      glassWhite: Color(0xFFFFFCF6),
    ),
  };

  static const Map<AppearanceStyle, DarkPaletteSeed> _naturalDark = {
    AppearanceStyle.naturalCalm: DarkPaletteSeed(
      surface: Color(0xFF18211D),
      container: Color(0xFF233029),
      onSurface: Color(0xFFEFEADF),
      accent: Color(0xFFAAC4A3),
      accentSoft: Color(0xFFDAD3C0),
      earth: Color(0xFF4D4A3C),
      light: Color(0xFFF4EFE4),
      ink: Color(0xFF16201B),
      shadow: Color(0xFF060A08),
      snackAction: Color(0xFF3D5B48),
    ),
    AppearanceStyle.softMinimal: DarkPaletteSeed(
      surface: Color(0xFF1C1E1F),
      container: Color(0xFF27292A),
      onSurface: Color(0xFFEDEBE6),
      accent: Color(0xFFD3C5AA),
      accentSoft: Color(0xFFDCD7CE),
      earth: Color(0xFF4A453E),
      light: Color(0xFFF3F1ED),
      ink: Color(0xFF1B1D1E),
      shadow: Color(0xFF080909),
      snackAction: Color(0xFF3F4648),
    ),
    AppearanceStyle.botanical: DarkPaletteSeed(
      surface: Color(0xFF17211A),
      container: Color(0xFF223025),
      onSurface: Color(0xFFEBEEDF),
      accent: Color(0xFFB5C89B),
      accentSoft: Color(0xFFD7DBBF),
      earth: Color(0xFF4F4E33),
      light: Color(0xFFF1F2E6),
      ink: Color(0xFF162017),
      shadow: Color(0xFF050A06),
      snackAction: Color(0xFF3B5934),
    ),
    AppearanceStyle.warmHeritage: DarkPaletteSeed(
      surface: Color(0xFF241A15),
      container: Color(0xFF32241C),
      onSurface: Color(0xFFF4E9DA),
      accent: Color(0xFFDDA585),
      accentSoft: Color(0xFFE9D6BB),
      earth: Color(0xFF63432F),
      light: Color(0xFFF7EEE1),
      ink: Color(0xFF221812),
      shadow: Color(0xFF0B0705),
      snackAction: Color(0xFF7A4532),
    ),
    // Deep forest green and soft charcoal; never pure black.
    AppearanceStyle.midnightCalm: DarkPaletteSeed(
      surface: Color(0xFF17201D),
      container: Color(0xFF212C28),
      onSurface: Color(0xFFE5E8E1),
      accent: Color(0xFFA3C2B1),
      accentSoft: Color(0xFFCFD8CF),
      earth: Color(0xFF3F4A44),
      light: Color(0xFFEEF1EA),
      ink: Color(0xFF151D1A),
      shadow: Color(0xFF050807),
      snackAction: Color(0xFF2F5546),
    ),
  };

  static const Map<AppearanceStyle, DarkPaletteSeed> _naturalMidnight = {
    AppearanceStyle.naturalCalm: DarkPaletteSeed(
      surface: Color(0xFF101814),
      container: Color(0xFF18221D),
      onSurface: Color(0xFFE2DCCB),
      accent: Color(0xFF9DB596),
      accentSoft: Color(0xFFE2DCCB),
      earth: Color(0xFF4D4A3C),
      light: Color(0xFFF4EFE4),
      ink: Color(0xFF16201B),
      shadow: Color(0xFF040705),
      snackAction: Color(0xFF3D5B48),
    ),
    AppearanceStyle.softMinimal: DarkPaletteSeed(
      surface: Color(0xFF131516),
      container: Color(0xFF1C1F20),
      onSurface: Color(0xFFDDD8CF),
      accent: Color(0xFFC9BA9E),
      accentSoft: Color(0xFFDDD8CF),
      earth: Color(0xFF4A453E),
      light: Color(0xFFF3F1ED),
      ink: Color(0xFF1B1D1E),
      shadow: Color(0xFF060707),
      snackAction: Color(0xFF3F4648),
    ),
    AppearanceStyle.botanical: DarkPaletteSeed(
      surface: Color(0xFF0F1711),
      container: Color(0xFF18231A),
      onSurface: Color(0xFFD8DCC0),
      accent: Color(0xFFA8BB8D),
      accentSoft: Color(0xFFD8DCC0),
      earth: Color(0xFF4F4E33),
      light: Color(0xFFF1F2E6),
      ink: Color(0xFF162017),
      shadow: Color(0xFF040804),
      snackAction: Color(0xFF3B5934),
    ),
    AppearanceStyle.warmHeritage: DarkPaletteSeed(
      surface: Color(0xFF19120F),
      container: Color(0xFF241A15),
      onSurface: Color(0xFFE9D6BB),
      accent: Color(0xFFD29A7A),
      accentSoft: Color(0xFFE9D6BB),
      earth: Color(0xFF63432F),
      light: Color(0xFFF7EEE1),
      ink: Color(0xFF221812),
      shadow: Color(0xFF080504),
      snackAction: Color(0xFF7A4532),
    ),
    AppearanceStyle.midnightCalm: DarkPaletteSeed(
      surface: Color(0xFF111916),
      container: Color(0xFF1A2420),
      onSurface: Color(0xFFD9DED6),
      accent: Color(0xFF98B6A6),
      accentSoft: Color(0xFFD9DED6),
      earth: Color(0xFF3F4A44),
      light: Color(0xFFEEF1EA),
      ink: Color(0xFF151D1A),
      shadow: Color(0xFF040606),
      snackAction: Color(0xFF2F5546),
    ),
  };

  // ---------------------------------------------------------------------
  // Seeds.

  /// The light seed of [style] in [direction]. Midnight Calm has no light
  /// palette (dark-only), so it is never asked for one.
  static LightPaletteSeed lightSeed(AppearanceStyle style, ColorDirection direction) {
    if (style == AppearanceStyle.warmHeritage && direction == ColorDirection.classic) return identityLight;
    final LightPaletteSeed natural = _naturalLight[style] ?? _naturalLight[AppearanceStyle.naturalCalm]!;
    if (direction == ColorDirection.natural) return natural;
    // Classic: the identity's green and gold lead; walls and text keep half
    // of the style's character.
    final LightPaletteSeed mixed = natural.blend(identityLight, 0.5);
    return LightPaletteSeed(
      primary: identityLight.primary,
      paper: mixed.paper,
      tint: mixed.tint,
      ink: Color.lerp(natural.ink, identityLight.ink, 0.75)!,
      earth: mixed.earth,
      accent: identityLight.accent,
      accentText: identityLight.accentText,
      glassWhite: mixed.glassWhite,
    );
  }

  static DarkPaletteSeed darkSeed(AppearanceStyle style, ColorDirection direction) {
    if (style == AppearanceStyle.warmHeritage && direction == ColorDirection.classic) return identityDark;
    return _classicDark(_naturalDark[style]!, identityDark, direction);
  }

  static DarkPaletteSeed midnightSeed(AppearanceStyle style, ColorDirection direction) {
    if (style == AppearanceStyle.warmHeritage && direction == ColorDirection.classic) return identityMidnight;
    return _classicDark(_naturalMidnight[style]!, identityMidnight, direction);
  }

  static DarkPaletteSeed _classicDark(DarkPaletteSeed natural, DarkPaletteSeed identity, ColorDirection direction) {
    if (direction == ColorDirection.natural) return natural;
    final DarkPaletteSeed mixed = natural.blend(identity, 0.55);
    return DarkPaletteSeed(
      surface: mixed.surface,
      container: mixed.container,
      onSurface: mixed.onSurface,
      accent: identity.accent,
      accentSoft: mixed.accentSoft,
      earth: identity.earth,
      light: mixed.light,
      ink: identity.ink,
      shadow: mixed.shadow,
      snackAction: identity.snackAction,
    );
  }
}
