import '../services/preferences_service.dart';

/// Remembers, per browser, whether the visitor has finished or skipped the
/// onboarding introduction (specification §11-B: shown once).
class OnboardingRepository {
  OnboardingRepository(this._preferences);

  final PreferencesService _preferences;

  bool isCompleted() => _preferences.getBool(PreferenceKeys.onboardingCompleted) ?? false;

  Future<void> markCompleted() =>
      _preferences.setBool(PreferenceKeys.onboardingCompleted, value: true);

  /// Forgets the completion so the introduction is shown again at the next start.
  Future<void> reset() => _preferences.remove(PreferenceKeys.onboardingCompleted);
}
