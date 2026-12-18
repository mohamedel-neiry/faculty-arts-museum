import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/app/museum_app.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/providers/compare_provider.dart';
import 'package:kfs_digital_museum/providers/core_providers.dart';
import 'package:kfs_digital_museum/providers/settings_provider.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/theme/app_theme.dart';
import 'package:kfs_digital_museum/theme/experience/experience_profile.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

Future<ProviderContainer> createContainer() async {
  final PreferencesService preferences = await PreferencesService.create();
  final ProviderContainer container = ProviderContainer(
    overrides: [preferencesServiceProvider.overrideWithValue(preferences)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  setUp(useInMemoryPreferences);

  group('enums', () {
    test('every fromName round-trips its values and falls back to the default', () {
      for (final AppearanceStyle v in AppearanceStyle.values) {
        expect(AppearanceStyle.fromName(v.name), v);
      }
      for (final ExperienceMode v in ExperienceMode.values) {
        expect(ExperienceMode.fromName(v.name), v);
      }
      for (final String? bad in [null, '', 'unknown', 'NaturalCalm']) {
        expect(AppearanceStyle.fromName(bad), AppearanceStyle.naturalCalm);
        expect(ColorDirection.fromName(bad), ColorDirection.natural);
        expect(AccentPreset.fromName(bad), AccentPreset.auto);
        expect(BackgroundTone.fromName(bad), BackgroundTone.auto);
        expect(SurfaceTone.fromName(bad), SurfaceTone.clear);
        expect(GlassClarity.fromName(bad), GlassClarity.clear);
        expect(GlassIntensity.fromName(bad), GlassIntensity.standard);
        expect(TextSizePreference.fromName(bad), TextSizePreference.standard);
        expect(ExperienceMode.fromName(bad), ExperienceMode.classic);
        expect(ImagePresentation.fromName(bad), ImagePresentation.editorial);
        expect(ReadingLineSpacing.fromName(bad), ReadingLineSpacing.comfortable);
      }
    });

    test('text sizes scale 0.9 / 1 / 1.15 / 1.3', () {
      expect([for (final TextSizePreference s in TextSizePreference.values) s.scale], [0.9, 1, 1.15, 1.3]);
    });

    test('recommended appearance is Natural Calm, natural colours, clear glass', () {
      const AppearanceSettings r = AppearanceSettings.recommended;
      expect(r.style, AppearanceStyle.naturalCalm);
      expect(r.direction, ColorDirection.natural);
      expect(r.clarity, GlassClarity.clear);
      expect(r.intensity, GlassIntensity.standard);
      expect(r.highContrastText, isFalse);
      expect(const AppSettings().appearance, r);
      expect(const AppSettings().experienceMode, ExperienceMode.classic);
      expect(const AppSettings().readingTextScale, 1.0);
    });

    test('every new preference key is allow-listed', () {
      for (final String key in [
        'appearance.style',
        'appearance.direction',
        'appearance.accent',
        'appearance.background',
        'appearance.surface',
        'appearance.glassClarity',
        'appearance.glassIntensity',
        'appearance.highContrastText',
        'experience.mode',
        'display.imagePresentation',
        'display.textSize',
        'reading.textScale',
        'reading.lineSpacing',
        'compare.artifactIds',
      ]) {
        expect(PreferenceKeys.all, contains(key));
      }
    });
  });

  group('settings notifier', () {
    test('every new preference survives a reload', () async {
      final ProviderContainer first = await createContainer();
      final SettingsNotifier n = first.read(settingsProvider.notifier);
      const AppearanceSettings look = AppearanceSettings(
        style: AppearanceStyle.botanical,
        direction: ColorDirection.classic,
        accent: AccentPreset.olive,
        background: BackgroundTone.deep,
        surface: SurfaceTone.pearl,
        clarity: GlassClarity.frosted,
        intensity: GlassIntensity.rich,
        highContrastText: true,
      );
      await n.setAppearance(look);
      await n.setExperienceMode(ExperienceMode.gallery);
      await n.setImagePresentation(ImagePresentation.dominant);
      await n.setTextSize(TextSizePreference.large);
      await n.setReadingTextScale(1.3);
      await n.setReadingLineSpacing(ReadingLineSpacing.airy);

      final ProviderContainer reloaded = await createContainer();
      expect(
        reloaded.read(settingsProvider),
        const AppSettings(
          appearance: look,
          experienceMode: ExperienceMode.gallery,
          imagePresentation: ImagePresentation.dominant,
          textSize: TextSizePreference.large,
          readingTextScale: 1.3,
          readingLineSpacing: ReadingLineSpacing.airy,
        ),
      );
    });

    test('no setter overwrites another preference; reset keeps theme and mode', () async {
      final ProviderContainer c = await createContainer();
      final SettingsNotifier n = c.read(settingsProvider.notifier);
      await n.setLanguage(AppLanguage.english);
      await n.setThemePreference(AppThemePreference.light);
      await n.setExperienceMode(ExperienceMode.explore);
      await n.setAppearance(const AppearanceSettings(style: AppearanceStyle.softMinimal));
      await n.setTextSize(TextSizePreference.small);
      expect(c.read(settingsProvider).language, AppLanguage.english);
      expect(c.read(settingsProvider).themePreference, AppThemePreference.light);
      expect(c.read(settingsProvider).experienceMode, ExperienceMode.explore);

      await n.resetAppearance();
      final ProviderContainer reloaded = await createContainer();
      final AppSettings s = reloaded.read(settingsProvider);
      expect(s.appearance, AppearanceSettings.recommended);
      expect(s.themePreference, AppThemePreference.light);
      expect(s.experienceMode, ExperienceMode.explore);
      expect(s.language, AppLanguage.english);
      expect(s.textSize, TextSizePreference.small);
    });

    test('reading scale is clamped to 0.85-1.6', () async {
      final ProviderContainer c = await createContainer();
      await c.read(settingsProvider.notifier).setReadingTextScale(5);
      expect(c.read(settingsProvider).readingTextScale, 1.6);
      await c.read(settingsProvider.notifier).setReadingTextScale(0.1);
      expect(c.read(settingsProvider).readingTextScale, 0.85);
    });

    test('corrupted or mistyped stored values fall back to defaults', () async {
      useInMemoryPreferences({
        PreferenceKeys.appearanceStyle: 'neon',
        PreferenceKeys.glassClarity: 42,
        PreferenceKeys.experienceMode: 'vr',
        PreferenceKeys.textSize: true,
        PreferenceKeys.readingTextScale: 'big',
        PreferenceKeys.highContrastText: 'yes',
      });
      final ProviderContainer c = await createContainer();
      expect(c.read(settingsProvider), const AppSettings());
    });

    test('an out-of-range stored reading scale is clamped', () async {
      useInMemoryPreferences({PreferenceKeys.readingTextScale: 9.0});
      final ProviderContainer c = await createContainer();
      expect(c.read(settingsProvider).readingTextScale, 1.6);
    });
  });

  group('theme variant resolution', () {
    test('preference and platform brightness without forcing', () {
      for (final Brightness b in Brightness.values) {
        expect(resolveThemeVariant(preference: AppThemePreference.light, platformBrightness: b), AppThemeVariant.light);
        expect(resolveThemeVariant(preference: AppThemePreference.dark, platformBrightness: b), AppThemeVariant.dark);
        expect(
          resolveThemeVariant(preference: AppThemePreference.midnight, platformBrightness: b),
          AppThemeVariant.midnight,
        );
      }
      expect(
        resolveThemeVariant(preference: AppThemePreference.system, platformBrightness: Brightness.light),
        AppThemeVariant.light,
      );
      expect(
        resolveThemeVariant(preference: AppThemePreference.system, platformBrightness: Brightness.dark),
        AppThemeVariant.dark,
      );
    });

    test('Midnight Calm and Cinematic render dark, never light, and keep midnight', () {
      for (final AppThemePreference p in AppThemePreference.values) {
        for (final Brightness b in Brightness.values) {
          final AppThemeVariant plain = resolveThemeVariant(preference: p, platformBrightness: b);
          for (final AppThemeVariant forced in [
            resolveThemeVariant(preference: p, platformBrightness: b, style: AppearanceStyle.midnightCalm),
            resolveThemeVariant(preference: p, platformBrightness: b, mode: ExperienceMode.cinematic),
          ]) {
            expect(forced.isDark, isTrue, reason: '$p/$b');
            expect(forced, plain == AppThemeVariant.light ? AppThemeVariant.dark : plain, reason: '$p/$b');
          }
          // No other style or mode forces anything.
          for (final AppearanceStyle s in AppearanceStyle.values.where((s) => s != AppearanceStyle.midnightCalm)) {
            for (final ExperienceMode m in ExperienceMode.values.where((m) => m != ExperienceMode.cinematic)) {
              expect(resolveThemeVariant(preference: p, platformBrightness: b, style: s, mode: m), plain);
            }
          }
        }
      }
    });

    test('forcedDarkReason explains the forcing (style wins) and is none otherwise', () {
      ForcedDarkReason r({AppThemePreference p = AppThemePreference.light, AppearanceStyle? s, ExperienceMode? m}) =>
          forcedDarkReason(
            preference: p,
            platformBrightness: Brightness.light,
            style: s ?? AppearanceStyle.naturalCalm,
            mode: m ?? ExperienceMode.classic,
          );
      expect(r(), ForcedDarkReason.none);
      expect(r(s: AppearanceStyle.midnightCalm), ForcedDarkReason.midnightCalmStyle);
      expect(r(m: ExperienceMode.cinematic), ForcedDarkReason.cinematicMode);
      expect(r(s: AppearanceStyle.midnightCalm, m: ExperienceMode.cinematic), ForcedDarkReason.midnightCalmStyle);
      expect(r(p: AppThemePreference.dark, m: ExperienceMode.cinematic), ForcedDarkReason.none);
    });

    test('the app theme request follows the settings without changing the stored preference', () {
      const AppSettings settings = AppSettings(
        themePreference: AppThemePreference.light,
        experienceMode: ExperienceMode.cinematic,
        textSize: TextSizePreference.large,
      );
      final AppThemeRequest request = MuseumApp.themeRequestFor(settings, Brightness.light);
      expect(request.variant, AppThemeVariant.dark);
      expect(request.textSize, TextSizePreference.large);
      expect(request.appearance, AppearanceSettings.recommended);
      expect(settings.themePreference, AppThemePreference.light);
      expect(
        identical(AppTheme.build(request), AppTheme.build(MuseumApp.themeRequestFor(settings, Brightness.light))),
        isTrue,
      );
    });
  });

  group('experience profile', () {
    test('each mode has its own profile, Cinematic forces dark', () {
      for (final ExperienceMode m in ExperienceMode.values) {
        final ExperienceProfile p = ExperienceProfile.of(m);
        expect(p.mode, m);
        expect(p.forcesDark, m.forcesDark);
      }
      expect(ExperienceProfile.of(ExperienceMode.cinematic).forcesDark, isTrue);
      expect(ExperienceProfile.of(ExperienceMode.explore).showFilterSidebar, isTrue);
      expect(
        ExperienceProfile.of(ExperienceMode.gallery).effectiveImagePresentation(ImagePresentation.editorial),
        ImagePresentation.dominant,
      );
      expect(
        ExperienceProfile.of(ExperienceMode.classic).effectiveImagePresentation(ImagePresentation.editorial),
        ImagePresentation.editorial,
      );
    });

    test('the provider follows the stored mode', () async {
      final ProviderContainer c = await createContainer();
      expect(c.read(experienceProfileProvider).mode, ExperienceMode.classic);
      await c.read(settingsProvider.notifier).setExperienceMode(ExperienceMode.explore);
      expect(c.read(experienceProfileProvider).mode, ExperienceMode.explore);
    });
  });

  group('compare selection', () {
    test('ordered, unique, at most four, valid IDs only, persisted', () async {
      final ProviderContainer c = await createContainer();
      final CompareSelectionNotifier n = c.read(compareSelectionProvider.notifier);
      expect(n.add('ART-0003'), CompareAddResult.added);
      expect(n.add('ART-0001'), CompareAddResult.added);
      expect(n.add('ART-0003'), CompareAddResult.alreadySelected);
      expect(n.add('ART-5'), CompareAddResult.invalid);
      expect(n.add('ART-0002'), CompareAddResult.added);
      expect(n.add('ART-0004'), CompareAddResult.added);
      expect(n.add('ART-0005'), CompareAddResult.full);
      expect(c.read(compareSelectionProvider), ['ART-0003', 'ART-0001', 'ART-0002', 'ART-0004']);

      n.reorder(0, 3);
      n.remove('ART-0002');
      expect(c.read(compareSelectionProvider), ['ART-0001', 'ART-0004', 'ART-0003']);
      // Let the storage writes finish, then reload.
      await Future<void>.delayed(Duration.zero);
      final ProviderContainer reloaded = await createContainer();
      expect(reloaded.read(compareSelectionProvider), ['ART-0001', 'ART-0004', 'ART-0003']);
      expect(n.toggle('ART-0001'), isNull);
      expect(c.read(isComparedProvider('ART-0001')), isFalse);
      n.clear();
      expect(c.read(compareSelectionProvider), isEmpty);
    });

    test('hand-edited storage is cleaned on load', () async {
      useInMemoryPreferences({
        PreferenceKeys.compareArtifactIds: [
          'ART-0002',
          'bad',
          'ART-0002',
          'ART-0001',
          'ART-0003',
          'ART-0004',
          'ART-0005',
        ],
      });
      final ProviderContainer c = await createContainer();
      expect(c.read(compareSelectionProvider), ['ART-0002', 'ART-0001', 'ART-0003', 'ART-0004']);
    });
  });
}
