import 'package:shared_preferences/shared_preferences.dart';

/// Keys stored in the browser's local storage.
///
/// Every key must be listed in [all]: [SharedPreferencesWithCache] only
/// reads and writes allow-listed keys.
abstract final class PreferenceKeys {
  static const String language = 'settings.language';
  static const String themePreference = 'settings.themePreference';
  static const String reduceMotion = 'settings.reduceMotion';
  static const String reduceTransparency = 'settings.reduceTransparency';
  static const String onboardingCompleted = 'onboarding.completed';

  /// Saved artifacts: permanent IDs in the order they were added (Phase 3).
  static const String favorites = 'favorites.artifactIds';

  /// Last collection sort order and grid/list layout (Phase 3).
  static const String collectionSort = 'collection.sort';
  static const String collectionLayout = 'collection.layout';

  // ---- Appearance (expanded Phase 3) ----
  static const String appearanceStyle = 'appearance.style';
  static const String appearanceDirection = 'appearance.direction';
  static const String appearanceAccent = 'appearance.accent';
  static const String appearanceBackground = 'appearance.background';
  static const String appearanceSurface = 'appearance.surface';
  static const String glassClarity = 'appearance.glassClarity';
  static const String glassIntensity = 'appearance.glassIntensity';
  static const String highContrastText = 'appearance.highContrastText';

  // ---- Experience and display (expanded Phase 3) ----
  static const String experienceMode = 'experience.mode';
  static const String imagePresentation = 'display.imagePresentation';
  static const String textSize = 'display.textSize';

  // ---- Reading mode (expanded Phase 3) ----
  static const String readingTextScale = 'reading.textScale';
  static const String readingLineSpacing = 'reading.lineSpacing';

  /// Artifacts selected for comparison: permanent IDs in selection order.
  static const String compareArtifactIds = 'compare.artifactIds';

  static const Set<String> all = {
    language,
    themePreference,
    reduceMotion,
    reduceTransparency,
    onboardingCompleted,
    favorites,
    collectionSort,
    collectionLayout,
    appearanceStyle,
    appearanceDirection,
    appearanceAccent,
    appearanceBackground,
    appearanceSurface,
    glassClarity,
    glassIntensity,
    highContrastText,
    experienceMode,
    imagePresentation,
    textSize,
    readingTextScale,
    readingLineSpacing,
    compareArtifactIds,
  };
}

/// Thin wrapper around [SharedPreferencesWithCache].
///
/// It is created once before the app starts (see `main.dart`) so the first
/// frame already uses the saved language and theme.
class PreferencesService {
  PreferencesService(this._preferences);

  final SharedPreferencesWithCache _preferences;

  static Future<PreferencesService> create() async {
    final preferences = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(allowList: PreferenceKeys.all),
    );
    return PreferencesService(preferences);
  }

  /// Reads a string; a value of another type counts as absent.
  String? getString(String key) {
    final Object? value = _preferences.get(key);
    return value is String ? value : null;
  }

  Future<void> setString(String key, String value) => _preferences.setString(key, value);

  /// Reads a boolean. A value of another type (e.g. edited by hand in the
  /// browser) is treated as absent rather than crashing the app.
  bool? getBool(String key) {
    final Object? value = _preferences.get(key);
    return value is bool ? value : null;
  }

  Future<void> setBool(String key, {required bool value}) => _preferences.setBool(key, value);

  /// Reads a number. Integers are accepted (storage may round-trip 1.0 as
  /// 1); any other type counts as absent.
  double? getDouble(String key) {
    final Object? value = _preferences.get(key);
    return value is num ? value.toDouble() : null;
  }

  Future<void> setDouble(String key, double value) => _preferences.setDouble(key, value);

  /// Reads a list of strings; a value of another type counts as absent.
  List<String>? getStringList(String key) {
    final Object? value = _preferences.get(key);
    return value is List ? [for (final Object? v in value) if (v is String) v] : null;
  }

  Future<void> setStringList(String key, List<String> value) => _preferences.setStringList(key, value);

  Future<void> remove(String key) => _preferences.remove(key);
}
