import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/providers/core_providers.dart';
import 'package:kfs_digital_museum/providers/settings_provider.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';

import '../helpers/test_app.dart';

Future<ProviderContainer> createContainer() async {
  final preferences = await PreferencesService.create();
  final container = ProviderContainer(
    overrides: [preferencesServiceProvider.overrideWithValue(preferences)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  setUp(useInMemoryPreferences);

  test('starts with Arabic and the system theme when nothing is saved', () async {
    final container = await createContainer();
    expect(container.read(settingsProvider), const AppSettings());
  });

  test('language and theme survive a reload', () async {
    final first = await createContainer();
    await first.read(settingsProvider.notifier).setLanguage(AppLanguage.english);
    await first.read(settingsProvider.notifier).setThemePreference(AppThemePreference.midnight);

    // A new service and container read the same storage, like a page reload.
    final reloaded = await createContainer();
    expect(
      reloaded.read(settingsProvider),
      const AppSettings(
        language: AppLanguage.english,
        themePreference: AppThemePreference.midnight,
      ),
    );
  });

  test('reads values saved by an earlier session', () async {
    useInMemoryPreferences({
      PreferenceKeys.language: 'en',
      PreferenceKeys.themePreference: 'dark',
    });
    final container = await createContainer();
    expect(container.read(settingsProvider).language, AppLanguage.english);
    expect(container.read(settingsProvider).themePreference, AppThemePreference.dark);
  });

  test('ignores corrupted stored values', () async {
    useInMemoryPreferences({
      PreferenceKeys.language: 'xx',
      PreferenceKeys.themePreference: 'unknown',
    });
    final container = await createContainer();
    expect(container.read(settingsProvider), const AppSettings());
  });
}
