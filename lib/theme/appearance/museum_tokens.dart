import 'package:material_ui/material_ui.dart';

/// Semantic colour tokens of the active appearance (spec Part 4.3).
///
/// Every appearance style x colour direction x theme variant has a complete
/// mapping, after the visitor's curated customisations and contrast
/// enforcement (see `AppearanceTokenBuilder`). The Material [ColorScheme],
/// [MuseumColors] and [GlassTheme] of the same theme come from the same
/// resolved palette, so existing widgets and new token-based widgets agree.
///
/// Contrast guarantees (checked by test/theme/appearance_contrast_test.dart):
/// [textPrimary], [textSecondary], [textMuted] and [accentPrimary] reach
/// 4.5:1 (7:1 with high-contrast text) on [background], [surface] and every
/// text-bearing glass material over the backdrop; [onAccent] reaches 4.5:1
/// on [accentPrimary]; [focus] reaches 3:1.
@immutable
class MuseumTokens extends ThemeExtension<MuseumTokens> {
  const MuseumTokens({
    required this.background,
    required this.backgroundSecondary,
    required this.surface,
    required this.surfaceElevated,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accentPrimary,
    required this.accentSecondary,
    required this.onAccent,
    required this.border,
    required this.borderStrong,
    required this.glassTint,
    required this.glassHighlight,
    required this.glassEdge,
    required this.shadow,
    required this.hover,
    required this.pressed,
    required this.selected,
    required this.focus,
    required this.disabled,
    required this.disabledText,
    required this.success,
    required this.warning,
    required this.error,
  });

  /// Main page background (top of the gallery wall).
  final Color background;

  /// Secondary background (bottom of the wall, alternate bands).
  final Color backgroundSecondary;

  /// Opaque surface (menus, reduced-transparency panels).
  final Color surface;

  /// Elevated opaque surface.
  final Color surfaceElevated;

  /// Body and heading text.
  final Color textPrimary;

  /// Secondary text (leads, metadata).
  final Color textSecondary;

  /// Muted text (captions, hints). Still at least 4.5:1.
  final Color textMuted;

  /// Main accent: primary buttons, selected states, links.
  final Color accentPrimary;

  /// Secondary accent: eyebrows, small ornaments, icons.
  final Color accentSecondary;

  /// Text and icons on [accentPrimary].
  final Color onAccent;

  /// Hairline borders and dividers.
  final Color border;

  /// Stronger borders (inputs, outlined controls).
  final Color borderStrong;

  /// Tint of the glass fill (translucent).
  final Color glassTint;

  /// Specular highlight of the glass (translucent).
  final Color glassHighlight;

  /// Rim of the glass (translucent).
  final Color glassEdge;

  /// Shadow colour.
  final Color shadow;

  /// Hover overlay (translucent).
  final Color hover;

  /// Pressed overlay (translucent).
  final Color pressed;

  /// Selected-state fill (translucent).
  final Color selected;

  /// Keyboard focus ring.
  final Color focus;

  /// Disabled control fill (translucent).
  final Color disabled;

  /// Disabled text (translucent; disabled controls are exempt from WCAG).
  final Color disabledText;

  final Color success;
  final Color warning;
  final Color error;

  static MuseumTokens of(BuildContext context) => Theme.of(context).extension<MuseumTokens>()!;

  /// The tokens as a name -> colour map (tests, the design-system page).
  Map<String, Color> toMap() => {
        'background': background,
        'backgroundSecondary': backgroundSecondary,
        'surface': surface,
        'surfaceElevated': surfaceElevated,
        'textPrimary': textPrimary,
        'textSecondary': textSecondary,
        'textMuted': textMuted,
        'accentPrimary': accentPrimary,
        'accentSecondary': accentSecondary,
        'onAccent': onAccent,
        'border': border,
        'borderStrong': borderStrong,
        'glassTint': glassTint,
        'glassHighlight': glassHighlight,
        'glassEdge': glassEdge,
        'shadow': shadow,
        'hover': hover,
        'pressed': pressed,
        'selected': selected,
        'focus': focus,
        'disabled': disabled,
        'disabledText': disabledText,
        'success': success,
        'warning': warning,
        'error': error,
      };

  @override
  MuseumTokens copyWith({
    Color? background,
    Color? backgroundSecondary,
    Color? surface,
    Color? surfaceElevated,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accentPrimary,
    Color? accentSecondary,
    Color? onAccent,
    Color? border,
    Color? borderStrong,
    Color? glassTint,
    Color? glassHighlight,
    Color? glassEdge,
    Color? shadow,
    Color? hover,
    Color? pressed,
    Color? selected,
    Color? focus,
    Color? disabled,
    Color? disabledText,
    Color? success,
    Color? warning,
    Color? error,
  }) {
    return MuseumTokens(
      background: background ?? this.background,
      backgroundSecondary: backgroundSecondary ?? this.backgroundSecondary,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accentPrimary: accentPrimary ?? this.accentPrimary,
      accentSecondary: accentSecondary ?? this.accentSecondary,
      onAccent: onAccent ?? this.onAccent,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      glassTint: glassTint ?? this.glassTint,
      glassHighlight: glassHighlight ?? this.glassHighlight,
      glassEdge: glassEdge ?? this.glassEdge,
      shadow: shadow ?? this.shadow,
      hover: hover ?? this.hover,
      pressed: pressed ?? this.pressed,
      selected: selected ?? this.selected,
      focus: focus ?? this.focus,
      disabled: disabled ?? this.disabled,
      disabledText: disabledText ?? this.disabledText,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
    );
  }

  @override
  MuseumTokens lerp(MuseumTokens? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return MuseumTokens(
      background: l(background, other.background),
      backgroundSecondary: l(backgroundSecondary, other.backgroundSecondary),
      surface: l(surface, other.surface),
      surfaceElevated: l(surfaceElevated, other.surfaceElevated),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textMuted: l(textMuted, other.textMuted),
      accentPrimary: l(accentPrimary, other.accentPrimary),
      accentSecondary: l(accentSecondary, other.accentSecondary),
      onAccent: l(onAccent, other.onAccent),
      border: l(border, other.border),
      borderStrong: l(borderStrong, other.borderStrong),
      glassTint: l(glassTint, other.glassTint),
      glassHighlight: l(glassHighlight, other.glassHighlight),
      glassEdge: l(glassEdge, other.glassEdge),
      shadow: l(shadow, other.shadow),
      hover: l(hover, other.hover),
      pressed: l(pressed, other.pressed),
      selected: l(selected, other.selected),
      focus: l(focus, other.focus),
      disabled: l(disabled, other.disabled),
      disabledText: l(disabledText, other.disabledText),
      success: l(success, other.success),
      warning: l(warning, other.warning),
      error: l(error, other.error),
    );
  }
}
