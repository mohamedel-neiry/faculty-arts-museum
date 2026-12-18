import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// How prominent a glass surface is (DESIGN_SYSTEM.md §6). Kept for the
/// existing API; each level maps to a [GlassMaterial] ([GlassLevelMaterial.material]).
///
/// Higher levels are slightly more opaque and cast a softer, longer shadow.
/// They never get brighter edges.
enum GlassLevel {
  /// Inline panels and grouped controls ([GlassMaterial.crystal]).
  subtle,

  /// Cards ([GlassMaterial.liquid]).
  regular,

  /// Navigation, dialogs, sheets and menus ([GlassMaterial.floating]).
  elevated,
}

/// The glass material hierarchy (spec Part 3.3). Choose by function and
/// readability, not by taste: not every element is equally transparent.
enum GlassMaterial {
  /// Highly transparent primary surfaces (inline panels, grouped controls,
  /// image overlays with little text).
  crystal,

  /// Refined interactive surfaces (cards, buttons, fields).
  liquid,

  /// Soft frosted glass: more diffusion and fill, for dense text over
  /// unknown content (menus, filter panels, long reading panels). Always
  /// frosted whatever the visitor's glass clarity.
  frosted,

  /// Elevated floating glass (navigation, dialogs, sheets, floating controls).
  floating,

  /// Edge glass: no fill and no blur, only the reflective rim and highlight
  /// (hairline frames, outlines, decorative borders over the page).
  edge,
}

extension GlassLevelMaterial on GlassLevel {
  /// The material that this level has always drawn.
  GlassMaterial get material => switch (this) {
        GlassLevel.subtle => GlassMaterial.crystal,
        GlassLevel.regular => GlassMaterial.liquid,
        GlassLevel.elevated => GlassMaterial.floating,
      };
}

/// Fill, blur and shadow of one glass material.
@immutable
class GlassLayerStyle {
  const GlassLayerStyle({
    required this.fill,
    required this.fallbackFill,
    required this.blurSigma,
    required this.shadows,
  });

  /// Translucent fill drawn over the (possibly blurred) backdrop.
  final Color fill;

  /// Fill used when transparency is reduced (no blur): nearly opaque, so
  /// text contrast never depends on what is behind the surface.
  final Color fallbackFill;

  /// Gaussian blur of the backdrop (standard deviation, logical pixels).
  /// Zero means no BackdropFilter at all (the cheapest path).
  final double blurSigma;

  /// Warm, diffuse shadows. They are painted outside the surface only, so
  /// they never darken the glass itself.
  final List<BoxShadow> shadows;

  GlassLayerStyle copyWith({Color? fill, Color? fallbackFill, double? blurSigma, List<BoxShadow>? shadows}) {
    return GlassLayerStyle(
      fill: fill ?? this.fill,
      fallbackFill: fallbackFill ?? this.fallbackFill,
      blurSigma: blurSigma ?? this.blurSigma,
      shadows: shadows ?? this.shadows,
    );
  }

  static GlassLayerStyle lerp(GlassLayerStyle a, GlassLayerStyle b, double t) {
    return GlassLayerStyle(
      fill: Color.lerp(a.fill, b.fill, t)!,
      fallbackFill: Color.lerp(a.fallbackFill, b.fallbackFill, t)!,
      blurSigma: lerpDouble(a.blurSigma, b.blurSigma, t)!,
      shadows: BoxShadow.lerpList(a.shadows, b.shadows, t) ?? const [],
    );
  }
}

/// Colours of the static optical approximation drawn on liquid glass by
/// `LiquidGlassPainter`: a rim gradient standing in for refraction at the
/// edge, a specular highlight near the top edge, a faint internal
/// reflection near the bottom and an optional soft light streak.
///
/// This is an approximation painted once (no shaders, no per-frame work),
/// not real-time refraction.
@immutable
class LiquidGlassOptics {
  const LiquidGlassOptics({
    required this.rimLight,
    required this.rimShade,
    required this.specular,
    required this.reflection,
    required this.streak,
  });

  /// No optical details (reduced transparency, or a plain surface).
  static const LiquidGlassOptics none = LiquidGlassOptics(
    rimLight: Color(0x00000000),
    rimShade: Color(0x00000000),
    specular: Color(0x00000000),
    reflection: Color(0x00000000),
    streak: Color(0x00000000),
  );

  /// The lit side of the rim (top, towards the light).
  final Color rimLight;

  /// The far side of the rim: a slightly darker refracted line at the bottom.
  final Color rimShade;

  /// The narrow specular band just inside the top edge.
  final Color specular;

  /// The faint internal reflection just inside the bottom edge.
  final Color reflection;

  /// A very soft diagonal light streak across the upper part (may be transparent).
  final Color streak;

  bool get isVisible =>
      rimLight.a > 0 || rimShade.a > 0 || specular.a > 0 || reflection.a > 0 || streak.a > 0;

  static LiquidGlassOptics lerp(LiquidGlassOptics a, LiquidGlassOptics b, double t) {
    return LiquidGlassOptics(
      rimLight: Color.lerp(a.rimLight, b.rimLight, t)!,
      rimShade: Color.lerp(a.rimShade, b.rimShade, t)!,
      specular: Color.lerp(a.specular, b.specular, t)!,
      reflection: Color.lerp(a.reflection, b.reflection, t)!,
      streak: Color.lerp(a.streak, b.streak, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LiquidGlassOptics &&
      other.rimLight == rimLight &&
      other.rimShade == rimShade &&
      other.specular == specular &&
      other.reflection == reflection &&
      other.streak == streak;

  @override
  int get hashCode => Object.hash(rimLight, rimShade, specular, reflection, streak);
}

/// Colours of the gallery atmosphere painted behind every page.
@immutable
class MuseumBackdropColors {
  const MuseumBackdropColors({
    required this.top,
    required this.bottom,
    required this.lightPool,
    required this.secondaryPool,
    required this.vignette,
    required this.ornament,
  });

  /// Wall colour at the top of the page.
  final Color top;

  /// Wall colour at the bottom of the page.
  final Color bottom;

  /// The main, warm pool of gallery light.
  final Color lightPool;

  /// A second, fainter pool that gives depth.
  final Color secondaryPool;

  /// Darkening towards the edges of the window.
  final Color vignette;

  /// Hairline architectural ornament (arches), barely visible.
  final Color ornament;

  MuseumBackdropColors copyWith({
    Color? top,
    Color? bottom,
    Color? lightPool,
    Color? secondaryPool,
    Color? vignette,
    Color? ornament,
  }) {
    return MuseumBackdropColors(
      top: top ?? this.top,
      bottom: bottom ?? this.bottom,
      lightPool: lightPool ?? this.lightPool,
      secondaryPool: secondaryPool ?? this.secondaryPool,
      vignette: vignette ?? this.vignette,
      ornament: ornament ?? this.ornament,
    );
  }

  static MuseumBackdropColors lerp(MuseumBackdropColors a, MuseumBackdropColors b, double t) {
    return MuseumBackdropColors(
      top: Color.lerp(a.top, b.top, t)!,
      bottom: Color.lerp(a.bottom, b.bottom, t)!,
      lightPool: Color.lerp(a.lightPool, b.lightPool, t)!,
      secondaryPool: Color.lerp(a.secondaryPool, b.secondaryPool, t)!,
      vignette: Color.lerp(a.vignette, b.vignette, t)!,
      ornament: Color.lerp(a.ornament, b.ornament, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is MuseumBackdropColors &&
      other.top == top &&
      other.bottom == bottom &&
      other.lightPool == lightPool &&
      other.secondaryPool == secondaryPool &&
      other.vignette == vignette &&
      other.ornament == ornament;

  @override
  int get hashCode => Object.hash(top, bottom, lightPool, secondaryPool, vignette, ornament);
}

/// Glass parameters of the active theme. Read with [GlassTheme.of].
///
/// [subtle], [regular] and [elevated] are the [GlassMaterial.crystal],
/// [GlassMaterial.liquid] and [GlassMaterial.floating] materials; [frosted]
/// is the soft frosted material. All are already adjusted for the visitor's
/// glass clarity and intensity (see `AppearanceTokenBuilder`).
@immutable
class GlassTheme extends ThemeExtension<GlassTheme> {
  const GlassTheme({
    required this.subtle,
    required this.regular,
    required this.elevated,
    required this.edge,
    required this.edgeHighlight,
    required this.sheen,
    required this.barrier,
    required this.backdrop,
    required this.reduceTransparency,
    this._frosted,
    this.optics = LiquidGlassOptics.none,
  });

  final GlassLayerStyle subtle;
  final GlassLayerStyle regular;
  final GlassLayerStyle elevated;
  final GlassLayerStyle? _frosted;

  /// Soft frosted material; defaults to [regular] with the [elevated] blur.
  GlassLayerStyle get frosted =>
      _frosted ?? regular.copyWith(blurSigma: elevated.blurSigma, fill: elevated.fill);

  /// Hairline border of glass surfaces.
  final Color edge;

  /// The edge where the gallery light catches the glass (top edge).
  final Color edgeHighlight;

  /// Very faint light falling on the upper part of the glass.
  final Color sheen;

  /// Modal barrier behind dialogs and sheets.
  final Color barrier;

  /// The gallery atmosphere behind the pages.
  final MuseumBackdropColors backdrop;

  /// Liquid-glass optical details (see [LiquidGlassOptics]).
  final LiquidGlassOptics optics;

  /// When true, glass draws no blur and uses near-opaque fills
  /// (the visitor's "reduce transparency" setting; also the low-power path).
  /// It always wins over the glass clarity preference.
  final bool reduceTransparency;

  static GlassTheme of(BuildContext context) => Theme.of(context).extension<GlassTheme>()!;

  /// Edge material: no fill, no blur, no shadow.
  static const GlassLayerStyle edgeOnly = GlassLayerStyle(
    fill: Color(0x00000000),
    fallbackFill: Color(0x00000000),
    blurSigma: 0,
    shadows: [],
  );

  GlassLayerStyle style(GlassLevel level) => switch (level) {
        GlassLevel.subtle => subtle,
        GlassLevel.regular => regular,
        GlassLevel.elevated => elevated,
      };

  /// The style of [material].
  GlassLayerStyle materialStyle(GlassMaterial material) => switch (material) {
        GlassMaterial.crystal => subtle,
        GlassMaterial.liquid => regular,
        GlassMaterial.frosted => frosted,
        GlassMaterial.floating => elevated,
        GlassMaterial.edge => edgeOnly,
      };

  /// The fill to paint for [level], honouring [reduceTransparency].
  Color fillFor(GlassLevel level) => reduceTransparency ? style(level).fallbackFill : style(level).fill;

  /// The backdrop blur for [level]; zero when transparency is reduced.
  double blurFor(GlassLevel level) => reduceTransparency ? 0 : style(level).blurSigma;

  /// The fill to paint for [material], honouring [reduceTransparency].
  Color fillForMaterial(GlassMaterial material) =>
      reduceTransparency ? materialStyle(material).fallbackFill : materialStyle(material).fill;

  /// The backdrop blur for [material]; zero when transparency is reduced.
  double blurForMaterial(GlassMaterial material) =>
      reduceTransparency ? 0 : materialStyle(material).blurSigma;

  /// The optics to paint; none when transparency is reduced.
  LiquidGlassOptics get activeOptics => reduceTransparency ? LiquidGlassOptics.none : optics;

  @override
  GlassTheme copyWith({
    GlassLayerStyle? subtle,
    GlassLayerStyle? regular,
    GlassLayerStyle? elevated,
    GlassLayerStyle? frosted,
    Color? edge,
    Color? edgeHighlight,
    Color? sheen,
    Color? barrier,
    MuseumBackdropColors? backdrop,
    LiquidGlassOptics? optics,
    bool? reduceTransparency,
  }) {
    return GlassTheme(
      subtle: subtle ?? this.subtle,
      regular: regular ?? this.regular,
      elevated: elevated ?? this.elevated,
      frosted: frosted ?? _frosted,
      edge: edge ?? this.edge,
      edgeHighlight: edgeHighlight ?? this.edgeHighlight,
      sheen: sheen ?? this.sheen,
      barrier: barrier ?? this.barrier,
      backdrop: backdrop ?? this.backdrop,
      optics: optics ?? this.optics,
      reduceTransparency: reduceTransparency ?? this.reduceTransparency,
    );
  }

  @override
  GlassTheme lerp(GlassTheme? other, double t) {
    if (other == null) return this;
    return GlassTheme(
      subtle: GlassLayerStyle.lerp(subtle, other.subtle, t),
      regular: GlassLayerStyle.lerp(regular, other.regular, t),
      elevated: GlassLayerStyle.lerp(elevated, other.elevated, t),
      frosted: GlassLayerStyle.lerp(frosted, other.frosted, t),
      edge: Color.lerp(edge, other.edge, t)!,
      edgeHighlight: Color.lerp(edgeHighlight, other.edgeHighlight, t)!,
      sheen: Color.lerp(sheen, other.sheen, t)!,
      barrier: Color.lerp(barrier, other.barrier, t)!,
      backdrop: MuseumBackdropColors.lerp(backdrop, other.backdrop, t),
      optics: LiquidGlassOptics.lerp(optics, other.optics, t),
      reduceTransparency: t < 0.5 ? reduceTransparency : other.reduceTransparency,
    );
  }
}
