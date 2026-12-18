import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import 'app_motion.dart';

/// The museum's default page transition (DESIGN_SYSTEM.md §9): a calm
/// fade-through, used for pages that are not part of the public site's
/// navigation (splash, introduction, design system, the public shell as a
/// whole).
///
/// The outgoing page fades out first; the incoming page then fades in while
/// rising a few pixels and settling from 98.5 % scale. The gallery backdrop
/// sits behind the navigator, so it stays still while pages change.
/// With reduced motion the transition is a plain cross-fade.
///
/// Pages of the public site use [MuseumRouteTransition] instead (direction
/// aware, see there).
class MuseumPageTransitionsBuilder extends PageTransitionsBuilder {
  const MuseumPageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppMotion.emphasis;

  @override
  Duration get reverseTransitionDuration => AppMotion.medium;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return MuseumPageTransition(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      child: child,
    );
  }
}

/// The transition itself; also usable directly, e.g. in nested navigators.
class MuseumPageTransition extends StatelessWidget {
  const MuseumPageTransition({
    super.key,
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  });

  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  static final Animatable<double> _fadeIn =
      CurveTween(curve: const Interval(0.3, 1, curve: AppMotion.emphasizedDecelerate));
  static final Animatable<double> _fadeOut =
      Tween<double>(begin: 1, end: 0).chain(CurveTween(curve: const Interval(0, 0.3)));
  static final Animatable<double> _scaleIn = Tween<double>(begin: 0.985, end: 1)
      .chain(CurveTween(curve: const Interval(0.3, 1, curve: AppMotion.emphasizedDecelerate)));
  static final Animatable<Offset> _riseIn = Tween<Offset>(begin: const Offset(0, 0.012), end: Offset.zero)
      .chain(CurveTween(curve: const Interval(0.3, 1, curve: AppMotion.emphasizedDecelerate)));

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) {
      return FadeTransition(opacity: animation, child: child);
    }
    return FadeTransition(
      opacity: secondaryAnimation.drive(_fadeOut),
      child: FadeTransition(
        opacity: animation.drive(_fadeIn),
        child: SlideTransition(
          position: animation.drive(_riseIn),
          child: ScaleTransition(scale: animation.drive(_scaleIn), child: child),
        ),
      ),
    );
  }
}

/// A [Curve] that follows a damped spring released from rest at 0 towards 1
/// (spec Part 9.3 "natural spring motion").
///
/// [response] is the spring's period in seconds (like SwiftUI's
/// `response`), [dampingRatio] below 1 lets it overshoot a little. The curve
/// maps the transition's progress onto [duration] seconds of the spring; the
/// spring must be (all but) settled by then, which holds for the presets
/// below. The end point is exact (Curve contract).
class SpringCurve extends Curve {
  const SpringCurve({this.response = 0.36, this.dampingRatio = 0.86, this.duration = 0.42});

  final double response;
  final double dampingRatio;
  final double duration;

  /// Page transitions: quick, settles without visible overshoot.
  static const SpringCurve page = SpringCurve();

  /// Pushed detail pages: a slightly longer, softer settle.
  static const SpringCurve push = SpringCurve(response: 0.4, dampingRatio: 0.9, duration: 0.48);

  @override
  double transformInternal(double t) {
    final double stiffness = math.pow(2 * math.pi / response, 2).toDouble();
    final SpringSimulation simulation = SpringSimulation(
      SpringDescription.withDampingRatio(mass: 1, stiffness: stiffness, ratio: dampingRatio),
      0,
      1,
      0,
    );
    return simulation.x(t * duration);
  }
}

/// How a page of the public site enters (spec Part 9.3).
enum MuseumPageKind {
  /// A page of the navigation (Home, Collection, Favorites and the "More"
  /// pages): slides in from the side its position in the navigation order
  /// suggests (later pages from the end side, earlier ones from the start
  /// side, mirrored in right-to-left layouts), with a fade.
  tab,

  /// A detail page (an artifact) pushed on top of a list: comes in from the
  /// end edge like an iOS push; the page beneath drifts back and fades.
  detail,

  /// A fullscreen view (gallery, reading mode): fades in while settling
  /// from a slightly smaller scale.
  fullscreen,
}

/// Remembers the navigation order of the page on screen so that the next
/// page knows whether it moves "forward" or "back" (spec Part 9.3).
///
/// One instance lives with the router. [enter] is called from a route's page
/// builder; go_router calls page builders again on every rebuild, so a page
/// key seen last keeps the direction it was given.
class PageMoveTracker {
  LocalKey? _currentKey;
  int? _currentOrder;
  int _currentDirection = 0;
  LocalKey? _detailKey;

  /// The direction of the move in progress: 1 forward, -1 back, 0 none.
  /// Pages being covered read it to drift the opposite way.
  int get moveDirection => _moveDirection;
  int _moveDirection = 0;

  /// The direction (1, -1 or 0) of the page with [key] at position [order]
  /// of the navigation, relative to the previous page.
  int enter(LocalKey key, int order) {
    if (key == _currentKey) return _currentDirection;
    final int? previous = _currentOrder;
    final int direction = previous == null ? 0 : (order > previous ? 1 : (order < previous ? -1 : 0));
    _currentKey = key;
    _currentOrder = order;
    _currentDirection = direction;
    _moveDirection = direction;
    return direction;
  }

  /// Notes a detail page with [key]: a new one is always a forward move.
  void enterDetail(LocalKey key) {
    if (key == _detailKey) return;
    _detailKey = key;
    _moveDirection = 1;
  }
}

/// The transition of [MuseumPageKind] pages, for both directions: the page
/// entering (driven by `animation`) and the page being covered (driven by
/// `secondaryAnimation`).
///
/// Pages of the public site are transparent over the museum wall, so the
/// covered page always fades while it drifts; otherwise both pages would
/// show through each other. Only opacity and transforms change: no layout,
/// no extra blur. With reduced motion both directions are plain fades.
class MuseumRouteTransition extends StatelessWidget {
  const MuseumRouteTransition({
    super.key,
    required this.kind,
    required this.direction,
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
    this.coveredDirection,
  });

  final MuseumPageKind kind;

  /// For [MuseumPageKind.tab]: 1 forward, -1 back, 0 no direction.
  final int direction;
  final Animation<double> animation;
  final Animation<double> secondaryAnimation;

  /// The direction of the move that covers this page (read when it happens);
  /// defaults to forward.
  final ValueGetter<int>? coveredDirection;
  final Widget child;

  static final Animatable<double> _fadeInTab = CurveTween(curve: const Interval(0, 0.55, curve: Curves.easeOut));
  static final Animatable<double> _fadeInDetail = CurveTween(curve: const Interval(0, 0.5, curve: Curves.easeOut));
  static final Animatable<double> _fadeOutCovered =
      Tween<double>(begin: 1, end: 0).chain(CurveTween(curve: const Interval(0, 0.4, curve: Curves.easeIn)));
  static final Animatable<double> _page = CurveTween(curve: SpringCurve.page);
  static final Animatable<double> _push = CurveTween(curve: SpringCurve.push);

  /// How far (fraction of the page width) a tab page travels.
  static const double tabTravel = 0.07;

  /// How far a pushed detail page travels.
  static const double detailTravel = 0.16;

  /// How far a covered page drifts.
  static const double coveredTravel = 0.05;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) {
      return FadeTransition(
        opacity: ReverseAnimation(secondaryAnimation),
        child: FadeTransition(opacity: animation, child: child),
      );
    }
    final double sign = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    final Widget incoming = switch (kind) {
      MuseumPageKind.tab when direction == 0 => FadeTransition(
          opacity: animation.drive(_fadeInTab),
          child: SlideTransition(
            position: animation.drive(_page).drive(Tween(begin: const Offset(0, 0.012), end: Offset.zero)),
            child: child,
          ),
        ),
      MuseumPageKind.tab => FadeTransition(
          opacity: animation.drive(_fadeInTab),
          child: SlideTransition(
            position: animation.drive(_page).drive(
                  Tween(begin: Offset(direction * tabTravel * sign, 0), end: Offset.zero),
                ),
            child: child,
          ),
        ),
      MuseumPageKind.detail => FadeTransition(
          opacity: animation.drive(_fadeInDetail),
          child: SlideTransition(
            position: animation.drive(_push).drive(Tween(begin: Offset(detailTravel * sign, 0), end: Offset.zero)),
            child: child,
          ),
        ),
      MuseumPageKind.fullscreen => FadeTransition(
          opacity: animation.drive(_fadeInTab),
          child: ScaleTransition(scale: animation.drive(_page).drive(Tween(begin: 0.94, end: 1)), child: child),
        ),
    };
    return AnimatedBuilder(
      animation: secondaryAnimation,
      builder: (context, child) {
        // The same widget structure at rest and in motion, so the page's
        // state is never rebuilt from scratch (opacity 1 paints directly).
        final double t = secondaryAnimation.value.clamp(0.0, 1.0);
        final int covering = t == 0 ? 1 : (coveredDirection?.call() ?? 1);
        final double shift = -(covering == 0 ? 1 : covering) * coveredTravel * sign * _page.transform(t);
        return Opacity(
          opacity: _fadeOutCovered.transform(t),
          child: FractionalTranslation(translation: Offset(shift, 0), child: child),
        );
      },
      child: incoming,
    );
  }
}
