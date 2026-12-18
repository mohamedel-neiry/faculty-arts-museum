import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';

void main() {
  group('AppLanguage', () {
    test('defaults to Arabic for unknown or missing codes', () {
      expect(AppLanguage.fromCode(null), AppLanguage.arabic);
      expect(AppLanguage.fromCode('fr'), AppLanguage.arabic);
      expect(AppLanguage.fromCode('en'), AppLanguage.english);
    });

    test('Arabic is right-to-left, English is left-to-right', () {
      expect(AppLanguage.arabic.isRightToLeft, isTrue);
      expect(AppLanguage.english.isRightToLeft, isFalse);
      expect(AppLanguage.arabic.locale.languageCode, 'ar');
    });
  });

  group('AppThemePreference', () {
    test('defaults to system for unknown or missing names', () {
      expect(AppThemePreference.fromName(null), AppThemePreference.system);
      expect(AppThemePreference.fromName('neon'), AppThemePreference.system);
      expect(AppThemePreference.fromName('midnight'), AppThemePreference.midnight);
    });
  });

  test('AppSettings value equality and copyWith', () {
    const settings = AppSettings();
    expect(settings.language, AppLanguage.arabic);
    expect(settings.themePreference, AppThemePreference.system);
    expect(
      settings.copyWith(language: AppLanguage.english),
      const AppSettings(language: AppLanguage.english),
    );
  });
}
