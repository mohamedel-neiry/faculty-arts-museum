import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import 'app_tokens.dart';
import 'app_typography.dart';
import 'appearance/appearance_token_builder.dart';
import 'appearance/museum_tokens.dart';
import 'appearance/style_palette.dart';
import 'appearance/theme_variant.dart';
import 'glass_theme.dart';
import 'museum_colors.dart';
import 'museum_page_transitions.dart';

export 'appearance/theme_variant.dart';

/// Everything a theme depends on. Value object: equal requests give the
/// identical cached [ThemeData] (see [AppTheme.build]).
@immutable
class AppThemeRequest {
  const AppThemeRequest({
    required this.variant,
    this.language = AppLanguage.arabic,
    this.appearance = AppearanceSettings.recommended,
    this.reduceTransparency = false,
    this.textSize = TextSizePreference.standard,
  });

  /// A request for the Phase 2 museum identity (Warm Heritage + classic,
  /// balanced glass): exactly the Phase 2 themes.
  const AppThemeRequest.identity({
    required this.variant,
    this.language = AppLanguage.arabic,
    this.reduceTransparency = false,
    this.textSize = TextSizePreference.standard,
  }) : appearance = AppearanceSettings.phase2Identity;

  /// The resolved variant (see `resolveThemeVariant`).
  final AppThemeVariant variant;
  final AppLanguage language;
  final AppearanceSettings appearance;

  /// Glass without blur and with near-opaque fills; wins over the glass
  /// clarity preference.
  final bool reduceTransparency;

  /// App-wide text size. Text is scaled through [MediaQueryData.textScaler]
  /// by `MuseumAppShell` (combined with the operating-system scale), not by
  /// changing font sizes here; the theme carries it so that a preview built
  /// from a request (Appearance Studio) can apply the same scale with
  /// [AppTheme.textScalerFor].
  final TextSizePreference textSize;

  AppThemeRequest copyWith({
    AppThemeVariant? variant,
    AppLanguage? language,
    AppearanceSettings? appearance,
    bool? reduceTransparency,
    TextSizePreference? textSize,
  }) {
    return AppThemeRequest(
      variant: variant ?? this.variant,
      language: language ?? this.language,
      appearance: appearance ?? this.appearance,
      reduceTransparency: reduceTransparency ?? this.reduceTransparency,
      textSize: textSize ?? this.textSize,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppThemeRequest &&
      other.variant == variant &&
      other.language == language &&
      other.appearance == appearance &&
      other.reduceTransparency == reduceTransparency &&
      other.textSize == textSize;

  @override
  int get hashCode => Object.hash(variant, language, appearance, reduceTransparency, textSize);

  @override
  String toString() => 'AppThemeRequest(${variant.name}, ${language.code}, $appearance, '
      'reduceTransparency: $reduceTransparency, textSize: ${textSize.name})';
}

/// Builds [ThemeData] for a [AppThemeRequest]. Every colour a widget uses
/// comes from the resolved appearance ([AppearanceTokenBuilder]): the
/// [ColorScheme], [MuseumColors], [GlassTheme] and [MuseumTokens] of a theme
/// all come from the same resolved palette.
abstract final class AppTheme {
  static final Map<AppThemeRequest, ThemeData> _cache = {};

  /// The theme for [request]. Results are cached: equal requests always
  /// return the same instance, so rebuilding the app never makes
  /// [MaterialApp] animate between two identical themes.
  static ThemeData build(AppThemeRequest request) {
    if (_cache.length > 96) _cache.clear();
    return _cache.putIfAbsent(request, () => _build(request));
  }

  /// [request]'s text size combined with the [ambient] (operating-system) scaler.
  static TextScaler textScalerFor(TextSizePreference textSize, TextScaler ambient) {
    if (textSize == TextSizePreference.standard) return ambient;
    return _CombinedTextScaler(ambient, textSize.scale);
  }

  static ThemeData _build(AppThemeRequest request) {
    final ResolvedAppearance resolved = AppearanceTokenBuilder.resolve(request.variant, request.appearance);
    final StylePalette palette = resolved.palette;
    final ColorScheme scheme = palette.scheme;
    final MuseumColors museum = palette.museum;
    final GlassTheme glass = palette.glass.copyWith(reduceTransparency: request.reduceTransparency);
    final ThemeChrome chrome = palette.chrome;
    final MuseumTokens tokens = resolved.tokens;
    final TextTheme textTheme = AppTypography.textTheme(request.language).apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    final bool dark = scheme.brightness == Brightness.dark;
    final BorderRadius controlRadius = BorderRadius.circular(AppRadii.md);
    final RoundedRectangleBorder controlShape = RoundedRectangleBorder(borderRadius: controlRadius);
    final TextStyle buttonLabel = AppTypography.withWeight(textTheme.labelLarge!, FontWeight.w600);
    final Color inputFill = chrome.inputFill;
    OutlineInputBorder inputBorder(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: controlRadius,
          borderSide: BorderSide(color: color, width: width),
        );

    final InputDecorationThemeData inputTheme = InputDecorationThemeData(
      filled: true,
      fillColor: inputFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 14),
      border: inputBorder(glass.edge),
      enabledBorder: inputBorder(glass.edge),
      focusedBorder: inputBorder(scheme.primary, 1.5),
      errorBorder: inputBorder(scheme.error),
      focusedErrorBorder: inputBorder(scheme.error, 1.5),
      disabledBorder: inputBorder(glass.edge.withValues(alpha: glass.edge.a * 0.5)),
      hintStyle: textTheme.bodyMedium?.copyWith(color: museum.mutedText),
      helperStyle: textTheme.bodySmall?.copyWith(color: museum.mutedText),
      errorStyle: textTheme.bodySmall?.copyWith(color: scheme.error),
      prefixIconColor: museum.mutedText,
      suffixIconColor: museum.mutedText,
    );

    WidgetStateProperty<Color?> overlay(Color base) => WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) return base.withValues(alpha: 0.12);
          if (states.contains(WidgetState.hovered)) return base.withValues(alpha: 0.06);
          if (states.contains(WidgetState.focused)) return base.withValues(alpha: 0.10);
          return null;
        });

    final Color disabledForeground = scheme.onSurface.withValues(alpha: 0.38);
    final Color disabledBackground = scheme.onSurface.withValues(alpha: 0.10);

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      // Pages are transparent: the gallery backdrop behind the navigator shows
      // through, and the glass surfaces blur it (see MuseumAppShell).
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: scheme.surface,
      textTheme: textTheme,
      extensions: [museum, glass, tokens],
      splashFactory: InkRipple.splashFactory,
      splashColor: scheme.onSurface.withValues(alpha: 0.06),
      highlightColor: Colors.transparent,
      hoverColor: scheme.onSurface.withValues(alpha: 0.04),
      focusColor: scheme.primary.withValues(alpha: 0.10),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      iconTheme: IconThemeData(color: scheme.onSurface, size: 22),
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final TargetPlatform platform in TargetPlatform.values)
            platform: const MuseumPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: glass.fillFor(GlassLevel.regular),
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: BorderSide(color: glass.edge),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(64, AppTargets.minTouch)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.smd),
          ),
          shape: WidgetStatePropertyAll(controlShape),
          textStyle: WidgetStatePropertyAll(buttonLabel),
          elevation: const WidgetStatePropertyAll(0),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled) ? disabledBackground : scheme.primary,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled) ? disabledForeground : scheme.onPrimary,
          ),
          overlayColor: overlay(scheme.onPrimary),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(64, AppTargets.minTouch)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.smd),
          ),
          shape: WidgetStatePropertyAll(controlShape),
          textStyle: WidgetStatePropertyAll(buttonLabel),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled) ? disabledForeground : scheme.onSurface,
          ),
          side: WidgetStateProperty.resolveWith(
            (states) => BorderSide(
              color: states.contains(WidgetState.disabled)
                  ? glass.edge.withValues(alpha: glass.edge.a * 0.5)
                  : glass.edge,
            ),
          ),
          overlayColor: overlay(scheme.onSurface),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(48, AppTargets.minTouch)),
          padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: AppSpacing.md)),
          shape: WidgetStatePropertyAll(controlShape),
          textStyle: WidgetStatePropertyAll(buttonLabel),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled) ? disabledForeground : scheme.primary,
          ),
          overlayColor: overlay(scheme.primary),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size.square(AppTargets.minTouch)),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled) ? disabledForeground : scheme.onSurface,
          ),
          overlayColor: overlay(scheme.onSurface),
        ),
      ),
      inputDecorationTheme: inputTheme,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.primary.withValues(alpha: 0.24),
        selectionHandleColor: scheme.primary,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return disabledForeground;
          return states.contains(WidgetState.selected) ? scheme.onPrimary : museum.mutedText;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return disabledBackground;
          return states.contains(WidgetState.selected) ? scheme.primary : inputFill;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? Colors.transparent : glass.edge,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? scheme.primary : Colors.transparent,
        ),
        checkColor: WidgetStatePropertyAll(scheme.onPrimary),
        side: BorderSide(color: museum.mutedText, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.xs)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? scheme.primary : museum.mutedText,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: museum.hairline,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(48, AppTargets.minTouch)),
          textStyle: WidgetStatePropertyAll(AppTypography.withWeight(textTheme.labelLarge!, FontWeight.w500)),
          side: WidgetStatePropertyAll(BorderSide(color: glass.edge)),
          shape: WidgetStatePropertyAll(controlShape),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.primary.withValues(alpha: dark ? 0.18 : 0.10)
                : Colors.transparent,
          ),
          foregroundColor: WidgetStatePropertyAll(scheme.onSurface),
          overlayColor: overlay(scheme.onSurface),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 400),
        textStyle: textTheme.bodySmall?.copyWith(color: chrome.tooltipForeground),
        decoration: BoxDecoration(
          color: chrome.tooltipBackground,
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        backgroundColor: chrome.snackBackground,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: chrome.snackForeground,
        ),
        actionTextColor: chrome.snackAction,
        shape: RoundedRectangleBorder(borderRadius: controlRadius),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        barrierColor: glass.barrier,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        modalBackgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        modalBarrierColor: glass.barrier,
      ),
      menuTheme: MenuThemeData(style: _menuStyle(glass)),
      dropdownMenuTheme: DropdownMenuThemeData(
        inputDecorationTheme: inputTheme,
        menuStyle: _menuStyle(glass),
        textStyle: textTheme.bodyLarge,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: museum.accentGold,
        linearTrackColor: museum.hairline,
        circularTrackColor: Colors.transparent,
      ),
      dividerTheme: DividerThemeData(color: museum.hairline, thickness: 1, space: AppSpacing.lg),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(scheme.onSurface.withValues(alpha: 0.18)),
        radius: const Radius.circular(AppRadii.pill),
        thickness: const WidgetStatePropertyAll(6),
      ),
      listTileTheme: ListTileThemeData(
        shape: controlShape,
        iconColor: museum.accentGold,
        textColor: scheme.onSurface,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: glass.fillFor(GlassLevel.subtle),
        side: BorderSide(color: glass.edge),
        shape: const StadiumBorder(),
        labelStyle: textTheme.labelMedium,
      ),
    );
  }

  static MenuStyle _menuStyle(GlassTheme glass) {
    // Menus carry dense text over unknown content, so they use the near-opaque
    // fill rather than translucent glass.
    return MenuStyle(
      backgroundColor: WidgetStatePropertyAll(glass.elevated.fallbackFill),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      elevation: const WidgetStatePropertyAll(10),
      shadowColor: WidgetStatePropertyAll(glass.elevated.shadows.first.color),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: AppSpacing.sm)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          side: BorderSide(color: glass.edge),
        ),
      ),
    );
  }

}

/// The operating-system scale multiplied by the visitor's text size.
class _CombinedTextScaler extends TextScaler {
  const _CombinedTextScaler(this.ambient, this.factor);

  final TextScaler ambient;
  final double factor;

  @override
  double scale(double fontSize) => ambient.scale(fontSize) * factor;

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => ambient.textScaleFactor * factor;

  @override
  bool operator ==(Object other) => other is _CombinedTextScaler && other.ambient == ambient && other.factor == factor;

  @override
  int get hashCode => Object.hash(ambient, factor);
}

/// Maps the persisted theme preference to what [MaterialApp] needs when no
/// style or mode forces a dark variant (see `resolveThemeVariant`).
extension AppThemePreferenceTheme on AppThemePreference {
  ThemeMode get themeMode => switch (this) {
        AppThemePreference.system => ThemeMode.system,
        AppThemePreference.light => ThemeMode.light,
        AppThemePreference.dark || AppThemePreference.midnight => ThemeMode.dark,
      };

  /// The dark-side variant: Midnight when chosen, otherwise Dark.
  AppThemeVariant get darkVariant =>
      this == AppThemePreference.midnight ? AppThemeVariant.midnight : AppThemeVariant.dark;
}
