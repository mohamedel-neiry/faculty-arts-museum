import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import 'museum_colors.dart';

/// Font family names as declared in pubspec.yaml.
abstract final class AppFontFamilies {
  static const String cairo = 'Cairo';
  static const String ibmPlexSansArabic = 'IBMPlexSansArabic';
  static const String inter = 'Inter';
  static const String manrope = 'Manrope';
}

/// Typography for both languages.
///
/// Arabic: Cairo (display) + IBM Plex Sans Arabic (text).
/// English: Manrope (display) + Inter (text).
/// Each language falls back to the other's text font so that Arabic inside
/// English pages (and Latin inside Arabic pages) is always covered by a
/// bundled font.
abstract final class AppTypography {
  static TextTheme textTheme(AppLanguage language) {
    final bool arabic = language == AppLanguage.arabic;
    final String display = arabic ? AppFontFamilies.cairo : AppFontFamilies.manrope;
    final String text = arabic ? AppFontFamilies.ibmPlexSansArabic : AppFontFamilies.inter;
    final List<String> fallback = arabic
        ? const [AppFontFamilies.inter]
        : const [AppFontFamilies.ibmPlexSansArabic];
    // Arabic script needs more vertical room for diacritics.
    final double bodyHeight = arabic ? 1.7 : 1.5;
    final double headingHeight = arabic ? 1.45 : 1.25;

    TextStyle style(String family, double size, FontWeight weight, double height) {
      return withWeight(
        TextStyle(
          fontFamily: family,
          fontFamilyFallback: fallback,
          fontSize: size,
          height: height,
        ),
        weight,
      );
    }

    return TextTheme(
      displayLarge: style(display, 56, FontWeight.w700, headingHeight),
      displayMedium: style(display, 44, FontWeight.w700, headingHeight),
      displaySmall: style(display, 36, FontWeight.w600, headingHeight),
      headlineLarge: style(display, 32, FontWeight.w600, headingHeight),
      headlineMedium: style(display, 28, FontWeight.w600, headingHeight),
      headlineSmall: style(display, 24, FontWeight.w600, headingHeight),
      titleLarge: style(display, 22, FontWeight.w600, headingHeight),
      titleMedium: style(text, 16, FontWeight.w600, bodyHeight),
      titleSmall: style(text, 14, FontWeight.w600, bodyHeight),
      bodyLarge: style(text, 16, FontWeight.w400, bodyHeight),
      bodyMedium: style(text, 14, FontWeight.w400, bodyHeight),
      bodySmall: style(text, 12, FontWeight.w400, bodyHeight),
      labelLarge: style(text, 14, FontWeight.w500, bodyHeight),
      labelMedium: style(text, 12, FontWeight.w500, bodyHeight),
      labelSmall: style(text, 11, FontWeight.w500, bodyHeight),
    );
  }

  /// Applies [weight] both as [TextStyle.fontWeight] (static fonts) and as
  /// the variable-font `wght` axis (Cairo, Inter, Manrope are variable fonts).
  /// Use this instead of `copyWith(fontWeight: ...)`.
  static TextStyle withWeight(TextStyle style, FontWeight weight) {
    return style.copyWith(
      fontWeight: weight,
      fontVariations: [FontVariation.weight(weight.value.toDouble())],
    );
  }

  /// The small label above section titles (gold, semibold).
  ///
  /// English eyebrows are tracked out; Arabic is never letter-spaced, because
  /// spacing breaks the joins between Arabic letters.
  static TextStyle eyebrow(BuildContext context, {Color? color}) {
    final ThemeData theme = Theme.of(context);
    final bool arabic = Localizations.localeOf(context).languageCode == AppLanguage.arabic.code;
    final TextStyle base = withWeight(theme.textTheme.labelMedium!, FontWeight.w600).copyWith(
      color: color ?? MuseumColors.of(context).accentGold,
    );
    return arabic ? base : base.copyWith(letterSpacing: 1.2);
  }

  /// Digits of equal width, for counters and values that change in place.
  static TextStyle tabular(TextStyle style) =>
      style.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
