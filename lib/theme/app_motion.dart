import 'package:material_ui/material_ui.dart';

/// Motion tokens (DESIGN_SYSTEM.md §9).
///
/// Every animation in the app takes its duration and curve from here, and
/// checks [AppMotion.reduced] first. Reduced motion is on when the operating
/// system asks for it or when the visitor turns it on in the app (the app
/// folds both into [MediaQueryData.disableAnimations], see `MuseumApp`).
abstract final class AppMotion {
  /// Hover and press feedback.
  static const Duration micro = Duration(milliseconds: 120);

  /// Small state changes (icons, chips, toggles).
  static const Duration fast = Duration(milliseconds: 180);

  /// Standard component transitions.
  static const Duration medium = Duration(milliseconds: 320);

  /// Page transitions and emphasised changes.
  static const Duration emphasis = Duration(milliseconds: 560);

  /// Cinematic entrances (splash, onboarding illustrations).
  static const Duration cinematic = Duration(milliseconds: 900);

  /// Theme cross-fade when the visitor changes the theme.
  static const Duration themeChange = Duration(milliseconds: 420);

  /// Delay between items of a staggered entrance.
  static const Duration staggerStep = Duration(milliseconds: 70);

  /// The longest a stagger may take in total, however many items there are.
  static const Duration staggerMax = Duration(milliseconds: 420);

  /// The replacement for movement when motion is reduced: a short fade.
  static const Duration reducedFade = Duration(milliseconds: 150);

  /// Standard easing for most transitions.
  static const Curve standard = Cubic(0.2, 0, 0, 1);

  /// Entrances: fast start, long gentle settle.
  static const Curve emphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1);

  /// Exits: gentle start, quick finish.
  static const Curve emphasizedAccelerate = Cubic(0.3, 0, 0.8, 0.15);

  /// Symmetric easing for loops and camera moves.
  static const Curve gentle = Curves.easeInOutCubic;

  /// Distance content rises during an entrance (logical pixels).
  static const double entranceRise = 18;

  /// Maximum parallax shift of background layers (logical pixels).
  static const double parallaxMax = 12;

  /// Whether movement should be replaced by short fades.
  static bool reduced(BuildContext context) => MediaQuery.disableAnimationsOf(context);

  /// [duration], or [reducedFade] when motion is reduced.
  static Duration resolve(BuildContext context, Duration duration) =>
      reduced(context) ? reducedFade : duration;

  /// Delay for the item at [index] of a staggered entrance, capped at [staggerMax].
  static Duration staggerDelay(int index) {
    final int ms = staggerStep.inMilliseconds * index;
    return Duration(milliseconds: ms.clamp(0, staggerMax.inMilliseconds));
  }
}
