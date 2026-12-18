import 'dart:math' as math;
import 'dart:ui' show Color, ColorSpace;

/// Colour contrast helpers following WCAG 2.2 (success criteria 1.4.3,
/// 1.4.6 and 1.4.11). Pure functions: no theme, no widgets.
///
/// Colours are read as sRGB (colours in other colour spaces are converted
/// first). [relativeLuminance] and [contrastRatio] ignore alpha: composite a
/// translucent colour over what lies behind it with [compositeOver] first.

/// WCAG contrast thresholds.
abstract final class WcagContrast {
  /// Level AAA for normal text.
  static const double aaa = 7;

  /// Level AA for normal text (AAA for large text).
  static const double aa = 4.5;

  /// Level AA for large text (18 pt, or 14 pt bold) and for icons and
  /// other non-text graphics.
  static const double aaLarge = 3;
}

/// The WCAG level a contrast ratio reaches.
enum ContrastRating {
  /// At least 7:1.
  aaa,

  /// At least 4.5:1.
  aa,

  /// At least 3:1: enough only for large text, icons and graphics.
  aaLarge,

  /// Below 3:1.
  fail;

  /// Whether normal-size text may use this pair.
  bool get passesNormalText => this == aaa || this == aa;

  /// Whether large text, icons and graphics may use this pair.
  bool get passesLargeText => this != fail;
}

/// The rating of [ratio]. Ratios are never rounded up: 4.49:1 is not AA.
ContrastRating ratingFor(double ratio) {
  final double value = ratio + _epsilon;
  if (value >= WcagContrast.aaa) return ContrastRating.aaa;
  if (value >= WcagContrast.aa) return ContrastRating.aa;
  if (value >= WcagContrast.aaLarge) return ContrastRating.aaLarge;
  return ContrastRating.fail;
}

/// Absorbs floating-point noise only (e.g. 4.5 computed as 4.4999999999),
/// far below any visible difference. Shared by [ratingFor] and
/// [formatContrastValue] so the label and the number always agree.
const double _epsilon = 1e-9;

/// Relative luminance of [color] (0 = black, 1 = white), as defined by WCAG.
/// Alpha is ignored.
double relativeLuminance(Color color) {
  final Color c = _srgb(color);
  return 0.2126 * _linear(c.r) + 0.7152 * _linear(c.g) + 0.0722 * _linear(c.b);
}

/// Contrast ratio between [a] and [b], from 1 (identical) to 21 (black on
/// white). The order of the arguments does not matter. Alpha is ignored.
double contrastRatio(Color a, Color b) {
  final double la = relativeLuminance(a);
  final double lb = relativeLuminance(b);
  final double lighter = math.max(la, lb);
  final double darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}

/// [foreground] painted over [background] with source-over blending
/// (what the screen shows when a translucent colour lies on another one).
/// The result is opaque when [background] is opaque.
Color compositeOver(Color foreground, Color background) {
  final Color fg = _srgb(foreground);
  final Color bg = _srgb(background);
  final double alpha = fg.a + bg.a * (1 - fg.a);
  if (alpha <= 0) return const Color.from(alpha: 0, red: 0, green: 0, blue: 0);
  double channel(double f, double b) => ((f * fg.a + b * bg.a * (1 - fg.a)) / alpha).clamp(0.0, 1.0);
  return Color.from(
    alpha: alpha.clamp(0.0, 1.0),
    red: channel(fg.r, bg.r),
    green: channel(fg.g, bg.g),
    blue: channel(fg.b, bg.b),
  );
}

/// [ratio] as "x.xx:1". The value is truncated, not rounded, so a pair just
/// below a threshold never displays the threshold itself.
String formatContrastRatio(double ratio) => '${formatContrastValue(ratio)}:1';

/// [ratio] with two decimals, truncated (the "x.xx" of [formatContrastRatio]).
String formatContrastValue(double ratio) {
  final double truncated = ((ratio + _epsilon) * 100).floorToDouble() / 100;
  return truncated.toStringAsFixed(2);
}

/// "#RRGGBB" of [color] in upper case (alpha is not shown).
String hexOf(Color color) {
  final int rgb = _srgb(color).toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

Color _srgb(Color color) =>
    color.colorSpace == ColorSpace.sRGB ? color : color.withValues(colorSpace: ColorSpace.sRGB);

double _linear(double channel) => channel <= 0.04045
    ? channel / 12.92
    : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
