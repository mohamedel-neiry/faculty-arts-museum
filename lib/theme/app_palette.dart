import 'dart:ui' show Color;

/// The owner's colour palette (MASTER_PROJECT_SPECIFICATION.md §10) and the
/// few supporting colours the design system needs (DESIGN_SYSTEM.md §3).
///
/// This is the only file where raw colour values are written. Widgets read
/// colours from the active [ThemeData] (`ColorScheme`, `MuseumColors`,
/// `GlassTheme`), never from here directly.
abstract final class AppPalette {
  // ---- Identity palette (fixed by the owner) ----
  static const Color deepMuseumGreen = Color(0xFF0B302B);
  static const Color darkGreen = Color(0xFF09231F);
  static const Color mutedGold = Color(0xFFC6A05E);
  static const Color warmBeige = Color(0xFFEAD7B9);
  static const Color museumIvory = Color(0xFFFAF3E8);
  static const Color historicalBrown = Color(0xFF49352A);

  // ---- Supporting colours (derived from the identity hues) ----

  /// Near-black green for the Midnight Glass theme: [darkGreen] taken
  /// further towards black, so it stays within the palette's hue.
  static const Color midnightGreen = Color(0xFF040F0D);

  /// The deepest shade, used only for shadows and vignettes in dark themes.
  static const Color midnightShadow = Color(0xFF010605);

  /// A warm white for the lit edge and the fill of light-theme glass.
  /// Pure white would look cold and plastic against the ivory gallery.
  static const Color glassWhite = Color(0xFFFFFDF8);

  // ---- Functional colours (states only, never decoration) ----
  static const Color errorOnLight = Color(0xFF9E2B25);
  static const Color errorOnDark = Color(0xFFF2B8B5);
  static const Color successOnLight = Color(0xFF2F6B4C);
  static const Color successOnDark = Color(0xFF8CC7A4);
  static const Color warningOnLight = Color(0xFF85561A);
  static const Color warningOnDark = Color(0xFFE6C17A);
}
