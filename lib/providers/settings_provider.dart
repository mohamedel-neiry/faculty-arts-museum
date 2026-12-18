import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_settings.dart';
import 'core_providers.dart';

/// Interface settings, loaded synchronously at startup and persisted on change.
///
/// Each setter changes exactly one preference (or, for [SettingsNotifier.setAppearance],
/// the appearance group as one unit) and persists only that, so no setter
/// ever overwrites another preference.
final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(settingsRepositoryProvider).load();

  Future<void> setLanguage(AppLanguage language) async {
    if (state.language == language) return;
    state = state.copyWith(language: language);
    await ref.read(settingsRepositoryProvider).saveLanguage(language);
  }

  Future<void> setThemePreference(AppThemePreference preference) async {
    if (state.themePreference == preference) return;
    state = state.copyWith(themePreference: preference);
    await ref.read(settingsRepositoryProvider).saveThemePreference(preference);
  }

  Future<void> setReduceMotion({required bool value}) async {
    if (state.reduceMotion == value) return;
    state = state.copyWith(reduceMotion: value);
    await ref.read(settingsRepositoryProvider).saveReduceMotion(value: value);
  }

  Future<void> setReduceTransparency({required bool value}) async {
    if (state.reduceTransparency == value) return;
    state = state.copyWith(reduceTransparency: value);
    await ref.read(settingsRepositoryProvider).saveReduceTransparency(value: value);
  }

  /// Applies a whole appearance in one commit (the Appearance Studio's
  /// Apply): one state change, so the theme animates once.
  Future<void> setAppearance(AppearanceSettings appearance) async {
    if (state.appearance == appearance) return;
    state = state.copyWith(appearance: appearance);
    await ref.read(settingsRepositoryProvider).saveAppearance(appearance);
  }

  /// Restores [AppearanceSettings.recommended]. The theme preference,
  /// experience mode and every other setting stay as they are.
  Future<void> resetAppearance() => setAppearance(AppearanceSettings.recommended);

  Future<void> setExperienceMode(ExperienceMode mode) async {
    if (state.experienceMode == mode) return;
    state = state.copyWith(experienceMode: mode);
    await ref.read(settingsRepositoryProvider).saveExperienceMode(mode);
  }

  Future<void> setImagePresentation(ImagePresentation presentation) async {
    if (state.imagePresentation == presentation) return;
    state = state.copyWith(imagePresentation: presentation);
    await ref.read(settingsRepositoryProvider).saveImagePresentation(presentation);
  }

  Future<void> setTextSize(TextSizePreference size) async {
    if (state.textSize == size) return;
    state = state.copyWith(textSize: size);
    await ref.read(settingsRepositoryProvider).saveTextSize(size);
  }

  /// Reading mode's text scale, clamped to 0.85–1.6.
  Future<void> setReadingTextScale(double scale) async {
    final double value = AppSettings.sanitizeReadingTextScale(scale);
    if (state.readingTextScale == value) return;
    state = state.copyWith(readingTextScale: value);
    await ref.read(settingsRepositoryProvider).saveReadingTextScale(value);
  }

  Future<void> setReadingLineSpacing(ReadingLineSpacing spacing) async {
    if (state.readingLineSpacing == spacing) return;
    state = state.copyWith(readingLineSpacing: spacing);
    await ref.read(settingsRepositoryProvider).saveReadingLineSpacing(spacing);
  }
}
