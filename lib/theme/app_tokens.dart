import 'package:material_ui/material_ui.dart';

/// Layout design tokens (DESIGN_SYSTEM.md §5). Widgets use these tokens
/// instead of literal numbers.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double smd = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double xxxl = 64;

  /// Vertical rhythm between major sections on large screens.
  static const double section = 96;

  /// Horizontal page padding for each window class.
  static double pagePadding(WindowClass windowClass) => switch (windowClass) {
        WindowClass.mobile => md,
        WindowClass.tablet => lg,
        WindowClass.laptop => xl,
        WindowClass.desktop => xxl,
      };
}

abstract final class AppRadii {
  static const double xs = 4;

  /// Inputs, chips, small controls.
  static const double sm = 8;

  /// Icon tiles inside rows.
  static const double smd = 12;

  /// Buttons, small cards, tiles.
  static const double md = 16;

  /// Cards and panels.
  static const double lg = 24;

  /// Hero panels, sheets, the 3D stage.
  static const double xl = 32;

  /// Pills and circular controls.
  static const double pill = 999;
}

/// Minimum interactive sizes (WCAG 2.2 target size; Material guidance).
abstract final class AppTargets {
  /// Minimum touch target edge for any interactive control.
  static const double minTouch = 48;

  /// Compact controls on pointer-only layouts never go below this.
  static const double minPointer = 40;
}

/// Responsive breakpoints (logical pixels).
abstract final class AppBreakpoints {
  /// At or above this width: tablet layout. Below: mobile.
  static const double tablet = 600;

  /// At or above this width: laptop layout.
  static const double laptop = 1024;

  /// At or above this width: desktop layout.
  static const double desktop = 1440;

  /// Maximum width of page content.
  static const double maxContentWidth = 1200;

  /// Maximum width of a readable text column (about 70 characters).
  static const double readableWidth = 680;
}

/// The four window classes the design system lays out for.
enum WindowClass {
  mobile,
  tablet,
  laptop,
  desktop;

  static WindowClass fromWidth(double width) {
    if (width >= AppBreakpoints.desktop) return WindowClass.desktop;
    if (width >= AppBreakpoints.laptop) return WindowClass.laptop;
    if (width >= AppBreakpoints.tablet) return WindowClass.tablet;
    return WindowClass.mobile;
  }

  /// The window class of the current screen. Rebuilds only when the size changes.
  static WindowClass of(BuildContext context) => fromWidth(MediaQuery.sizeOf(context).width);

  bool get isMobile => this == WindowClass.mobile;

  /// Laptop or desktop: room for side navigation and multi-column layouts.
  bool get isWide => index >= WindowClass.laptop.index;
}
