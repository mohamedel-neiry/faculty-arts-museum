import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart' show immutable;

import 'appearance_settings.dart';

export 'appearance_settings.dart';

/// Interface languages. Arabic is the default and authoritative language.
enum AppLanguage {
  arabic('ar'),
  english('en');

  const AppLanguage(this.code);

  /// ISO 639-1 code, also the persisted value.
  final String code;

  Locale get locale => Locale(code);

  bool get isRightToLeft => this == AppLanguage.arabic;

  /// Unknown or missing codes fall back to Arabic.
  static AppLanguage fromCode(String? code) => AppLanguage.values.firstWhere(
        (language) => language.code == code,
        orElse: () => AppLanguage.arabic,
      );
}

/// Theme choice persisted per browser.
///
/// The variant actually shown also depends on the appearance style and the
/// experience mode (Midnight Calm and Cinematic always render dark); see
/// `resolveThemeVariant`. Those never change this stored preference.
enum AppThemePreference {
  system,
  light,
  dark,
  midnight;

  /// Unknown or missing names fall back to [AppThemePreference.system].
  static AppThemePreference fromName(String? name) => AppThemePreference.values.firstWhere(
        (preference) => preference.name == name,
        orElse: () => AppThemePreference.system,
      );
}

/// Locally persisted user interface settings.
@immutable
class AppSettings {
  const AppSettings({
    this.language = AppLanguage.arabic,
    this.themePreference = AppThemePreference.system,
    this.reduceMotion = false,
    this.reduceTransparency = false,
    this.appearance = AppearanceSettings.recommended,
    this.experienceMode = ExperienceMode.classic,
    this.imagePresentation = ImagePresentation.editorial,
    this.textSize = TextSizePreference.standard,
    this.readingTextScale = defaultReadingTextScale,
    this.readingLineSpacing = ReadingLineSpacing.comfortable,
  });

  /// Bounds and default of [readingTextScale].
  static const double minReadingTextScale = 0.85;
  static const double maxReadingTextScale = 1.6;
  static const double defaultReadingTextScale = 1;

  /// A stored reading scale, clamped to the allowed range; null, NaN or
  /// infinite values give the default.
  static double sanitizeReadingTextScale(double? value) {
    if (value == null || !value.isFinite) return defaultReadingTextScale;
    return value.clamp(minReadingTextScale, maxReadingTextScale);
  }

  final AppLanguage language;
  final AppThemePreference themePreference;

  /// Replace movement with short fades. The operating system's
  /// reduced-motion preference is always honoured as well; this setting can
  /// only add to it, never override it.
  final bool reduceMotion;

  /// Draw glass without blur, with near-opaque fills (also the lighter
  /// path for low-power devices). Always wins over the glass preferences.
  final bool reduceTransparency;

  /// Style, colour direction, curated colours and glass preferences.
  final AppearanceSettings appearance;

  /// How the museum is presented (layouts and interaction), independent of
  /// [appearance].
  final ExperienceMode experienceMode;

  /// Large editorial or very large / dominant artifact imagery.
  final ImagePresentation imagePresentation;

  /// App-wide text size, combined with the operating system's text scale.
  final TextSizePreference textSize;

  /// Reading mode's own text scale (0.85–1.6), on top of [textSize].
  final double readingTextScale;

  /// Reading mode's line spacing.
  final ReadingLineSpacing readingLineSpacing;

  AppSettings copyWith({
    AppLanguage? language,
    AppThemePreference? themePreference,
    bool? reduceMotion,
    bool? reduceTransparency,
    AppearanceSettings? appearance,
    ExperienceMode? experienceMode,
    ImagePresentation? imagePresentation,
    TextSizePreference? textSize,
    double? readingTextScale,
    ReadingLineSpacing? readingLineSpacing,
  }) {
    return AppSettings(
      language: language ?? this.language,
      themePreference: themePreference ?? this.themePreference,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      reduceTransparency: reduceTransparency ?? this.reduceTransparency,
      appearance: appearance ?? this.appearance,
      experienceMode: experienceMode ?? this.experienceMode,
      imagePresentation: imagePresentation ?? this.imagePresentation,
      textSize: textSize ?? this.textSize,
      readingTextScale: readingTextScale ?? this.readingTextScale,
      readingLineSpacing: readingLineSpacing ?? this.readingLineSpacing,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.language == language &&
      other.themePreference == themePreference &&
      other.reduceMotion == reduceMotion &&
      other.reduceTransparency == reduceTransparency &&
      other.appearance == appearance &&
      other.experienceMode == experienceMode &&
      other.imagePresentation == imagePresentation &&
      other.textSize == textSize &&
      other.readingTextScale == readingTextScale &&
      other.readingLineSpacing == readingLineSpacing;

  @override
  int get hashCode => Object.hash(
        language,
        themePreference,
        reduceMotion,
        reduceTransparency,
        appearance,
        experienceMode,
        imagePresentation,
        textSize,
        readingTextScale,
        readingLineSpacing,
      );

  @override
  String toString() => 'AppSettings(language: ${language.code}, theme: ${themePreference.name}, '
      'reduceMotion: $reduceMotion, reduceTransparency: $reduceTransparency, $appearance, '
      'mode: ${experienceMode.name}, images: ${imagePresentation.name}, textSize: ${textSize.name}, '
      'readingTextScale: $readingTextScale, readingLineSpacing: ${readingLineSpacing.name})';
}
