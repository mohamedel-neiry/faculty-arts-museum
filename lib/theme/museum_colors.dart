import 'package:material_ui/material_ui.dart';

/// Museum-specific colour roles that [ColorScheme] does not cover.
/// Read with [MuseumColors.of].
@immutable
class MuseumColors extends ThemeExtension<MuseumColors> {
  const MuseumColors({
    required this.accentGold,
    required this.mutedText,
    required this.hairline,
    required this.focusRing,
    required this.success,
    required this.warning,
    required this.skeletonBase,
    required this.skeletonHighlight,
  });

  /// Gold accent for eyebrows, hairline ornaments, small icons and the
  /// developer credit. Darkened towards brown on light themes so that small
  /// text keeps at least 4.5:1 contrast.
  final Color accentGold;

  /// Secondary text with at least 4.5:1 contrast on the page and on glass.
  final Color mutedText;

  /// Hairline rules and dividers.
  final Color hairline;

  /// Keyboard focus ring (always visible, never decorative).
  final Color focusRing;

  /// Success state (functional only).
  final Color success;

  /// Warning state (functional only).
  final Color warning;

  /// Resting colour of loading skeletons.
  final Color skeletonBase;

  /// The slow sheen that crosses a loading skeleton.
  final Color skeletonHighlight;

  static MuseumColors of(BuildContext context) => Theme.of(context).extension<MuseumColors>()!;

  @override
  MuseumColors copyWith({
    Color? accentGold,
    Color? mutedText,
    Color? hairline,
    Color? focusRing,
    Color? success,
    Color? warning,
    Color? skeletonBase,
    Color? skeletonHighlight,
  }) {
    return MuseumColors(
      accentGold: accentGold ?? this.accentGold,
      mutedText: mutedText ?? this.mutedText,
      hairline: hairline ?? this.hairline,
      focusRing: focusRing ?? this.focusRing,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      skeletonBase: skeletonBase ?? this.skeletonBase,
      skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
    );
  }

  @override
  MuseumColors lerp(MuseumColors? other, double t) {
    if (other == null) return this;
    return MuseumColors(
      accentGold: Color.lerp(accentGold, other.accentGold, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      focusRing: Color.lerp(focusRing, other.focusRing, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      skeletonBase: Color.lerp(skeletonBase, other.skeletonBase, t)!,
      skeletonHighlight: Color.lerp(skeletonHighlight, other.skeletonHighlight, t)!,
    );
  }
}
