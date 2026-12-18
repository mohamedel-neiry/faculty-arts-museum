import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../localization/generated/app_localizations.dart';
import '../models/app_settings.dart';
import '../providers/settings_provider.dart';
import '../routing/app_router.dart';
import '../theme/app_motion.dart';
import '../theme/app_theme.dart';
import 'document_language_sync.dart';
import 'museum_app_shell.dart';

/// Root widget: router, themes and localisation, all driven by Riverpod.
class MuseumApp extends ConsumerWidget {
  const MuseumApp({super.key});

  /// The theme request for [settings] when the platform is [brightness].
  static AppThemeRequest themeRequestFor(AppSettings settings, Brightness brightness) {
    return AppThemeRequest(
      variant: resolveThemeVariant(
        preference: settings.themePreference,
        platformBrightness: brightness,
        style: settings.appearance.style,
        mode: settings.experienceMode,
      ),
      language: settings.language,
      appearance: settings.appearance,
      reduceTransparency: settings.reduceTransparency,
      textSize: settings.textSize,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppSettings settings = ref.watch(settingsProvider);
    // Theme changes are a colour cross-fade, not movement, so they stay
    // (shorter) when motion is reduced. The system preference comes from the
    // MediaQuery of the root View (above MaterialApp), which rebuilds this
    // widget when the operating-system setting changes.
    final bool reduceMotion = settings.reduceMotion || (MediaQuery.maybeDisableAnimationsOf(context) ?? false);

    // Both sides of the platform brightness are resolved with the one pure
    // function (resolveThemeVariant); MaterialApp picks the side that
    // matches the platform. A light/dark/midnight preference, the dark-only
    // Midnight Calm style and the Cinematic mode give the same variant on
    // both sides. The stored theme preference is never changed here.
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(appRouterProvider),
      // Locale drives Directionality: Arabic -> RTL, English -> LTR.
      locale: settings.language.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: AppTheme.build(themeRequestFor(settings, Brightness.light)),
      darkTheme: AppTheme.build(themeRequestFor(settings, Brightness.dark)),
      themeMode: ThemeMode.system,
      themeAnimationStyle: AnimationStyle(
        duration: reduceMotion ? AppMotion.reducedFade : AppMotion.themeChange,
        curve: AppMotion.gentle,
      ),
      // Below Localizations: keeps <html lang dir> in step on the web.
      builder: (context, child) => DocumentLanguageSync(child: MuseumAppShell(child: child)),
    );
  }
}
