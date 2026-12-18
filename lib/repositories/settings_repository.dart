import '../models/app_settings.dart';
import '../services/preferences_service.dart';

/// Reads and writes [AppSettings] through [PreferencesService].
///
/// Every value is stored under its own key (see [PreferenceKeys]), so
/// saving one preference never touches another. Unknown or mistyped stored
/// values fall back to the defaults.
class SettingsRepository {
  SettingsRepository(this._preferences);

  final PreferencesService _preferences;

  AppSettings load() {
    String? text(String key) => _preferences.getString(key);
    return AppSettings(
      language: AppLanguage.fromCode(text(PreferenceKeys.language)),
      themePreference: AppThemePreference.fromName(text(PreferenceKeys.themePreference)),
      reduceMotion: _preferences.getBool(PreferenceKeys.reduceMotion) ?? false,
      reduceTransparency: _preferences.getBool(PreferenceKeys.reduceTransparency) ?? false,
      appearance: loadAppearance(),
      experienceMode: ExperienceMode.fromName(text(PreferenceKeys.experienceMode)),
      imagePresentation: ImagePresentation.fromName(text(PreferenceKeys.imagePresentation)),
      textSize: TextSizePreference.fromName(text(PreferenceKeys.textSize)),
      readingTextScale: AppSettings.sanitizeReadingTextScale(_preferences.getDouble(PreferenceKeys.readingTextScale)),
      readingLineSpacing: ReadingLineSpacing.fromName(text(PreferenceKeys.readingLineSpacing)),
    );
  }

  AppearanceSettings loadAppearance() {
    String? text(String key) => _preferences.getString(key);
    return AppearanceSettings(
      style: AppearanceStyle.fromName(text(PreferenceKeys.appearanceStyle)),
      direction: ColorDirection.fromName(text(PreferenceKeys.appearanceDirection)),
      accent: AccentPreset.fromName(text(PreferenceKeys.appearanceAccent)),
      background: BackgroundTone.fromName(text(PreferenceKeys.appearanceBackground)),
      surface: SurfaceTone.fromName(text(PreferenceKeys.appearanceSurface)),
      clarity: GlassClarity.fromName(text(PreferenceKeys.glassClarity)),
      intensity: GlassIntensity.fromName(text(PreferenceKeys.glassIntensity)),
      highContrastText: _preferences.getBool(PreferenceKeys.highContrastText) ?? false,
    );
  }

  Future<void> saveLanguage(AppLanguage language) => _preferences.setString(PreferenceKeys.language, language.code);

  Future<void> saveThemePreference(AppThemePreference preference) =>
      _preferences.setString(PreferenceKeys.themePreference, preference.name);

  Future<void> saveReduceMotion({required bool value}) =>
      _preferences.setBool(PreferenceKeys.reduceMotion, value: value);

  Future<void> saveReduceTransparency({required bool value}) =>
      _preferences.setBool(PreferenceKeys.reduceTransparency, value: value);

  /// Saves every appearance value (only the appearance keys are written).
  Future<void> saveAppearance(AppearanceSettings appearance) async {
    await Future.wait([
      _preferences.setString(PreferenceKeys.appearanceStyle, appearance.style.name),
      _preferences.setString(PreferenceKeys.appearanceDirection, appearance.direction.name),
      _preferences.setString(PreferenceKeys.appearanceAccent, appearance.accent.name),
      _preferences.setString(PreferenceKeys.appearanceBackground, appearance.background.name),
      _preferences.setString(PreferenceKeys.appearanceSurface, appearance.surface.name),
      _preferences.setString(PreferenceKeys.glassClarity, appearance.clarity.name),
      _preferences.setString(PreferenceKeys.glassIntensity, appearance.intensity.name),
      _preferences.setBool(PreferenceKeys.highContrastText, value: appearance.highContrastText),
    ]);
  }

  Future<void> saveExperienceMode(ExperienceMode mode) =>
      _preferences.setString(PreferenceKeys.experienceMode, mode.name);

  Future<void> saveImagePresentation(ImagePresentation presentation) =>
      _preferences.setString(PreferenceKeys.imagePresentation, presentation.name);

  Future<void> saveTextSize(TextSizePreference size) => _preferences.setString(PreferenceKeys.textSize, size.name);

  Future<void> saveReadingTextScale(double scale) => _preferences.setDouble(PreferenceKeys.readingTextScale, scale);

  Future<void> saveReadingLineSpacing(ReadingLineSpacing spacing) =>
      _preferences.setString(PreferenceKeys.readingLineSpacing, spacing.name);
}
