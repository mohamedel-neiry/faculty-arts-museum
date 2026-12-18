import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../providers/onboarding_provider.dart';
import '../../routing/app_routes.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_tokens.dart';
import '../../theme/glass_theme.dart';
import '../../widgets/brand/museum_emblem.dart';
import '../../widgets/glass/glass_button.dart';
import '../../widgets/glass/glass_container.dart';

/// Brand splash shown when the app opens at its root address: the museum's
/// hero photograph is shown in full (never cropped), with a slow cinematic
/// entrance and ambient drift, while the emblem and title settle onto a
/// glass caption.
///
/// The splash never dismisses itself: there is no timer-driven navigation
/// and no tap-anywhere or keyboard shortcut to skip it. The visitor leaves
/// only by pressing the visible, labelled Enter Museum button, which then
/// continues to the introduction (first visit) or the start page. Deep
/// links such as QR codes never pass through the splash, and leaving it
/// replaces its browser-history entry.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  /// Full entrance; with reduced motion the splash only fades.
  static const Duration entrance = Duration(milliseconds: 1900);
  static const Duration reducedEntrance = Duration(milliseconds: 600);

  /// How long the fade to the next page takes once it is time to leave.
  static const Duration exit = Duration(milliseconds: 220);

  /// One slow Ken Burns drift cycle of the hero photograph.
  static const Duration ambientDrift = Duration(seconds: 14);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(vsync: this);
  late final AnimationController _ambient = AnimationController(vsync: this, duration: SplashScreen.ambientDrift);
  bool _started = false;
  bool _left = false;
  bool _leaving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final bool reduced = AppMotion.reduced(context);
    _entrance.duration = reduced ? SplashScreen.reducedEntrance : SplashScreen.entrance;
    if (reduced) {
      _ambient.value = 0.5; // A still, centred frame: no drift to replace with a fade.
    } else {
      _ambient.repeat(reverse: true);
    }
    unawaited(_run());
  }

  /// Plays the cinematic entrance. It never navigates on its own: the splash
  /// stays until the visitor presses the Enter Museum button (see [_leave]).
  Future<void> _run() async {
    unawaited(_entrance.forward().orCancel.catchError((Object _) {}));
  }

  /// Leaves the splash. Only ever called by the visitor pressing the Enter
  /// Museum button — never by a timer.
  void _leave() {
    if (_left || !mounted) return;
    _left = true;
    // The fade (purely cosmetic, over the outgoing page transition) and the
    // navigation start together: the page transition itself is the "leave",
    // so nothing here should delay reaching the next page.
    if (!AppMotion.reduced(context)) setState(() => _leaving = true);
    final bool onboarded = ref.read(onboardingProvider);
    // Replace the splash's browser-history entry instead of adding one:
    // Back must not return to the splash (which would only move forward
    // again).
    Router.neglect(context, () => context.goNamed(onboarded ? AppRoute.home.name : AppRoute.onboarding.name));
  }

  @override
  void dispose() {
    _entrance.dispose();
    _ambient.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool reduced = AppMotion.reduced(context);
    final Size size = MediaQuery.sizeOf(context);
    // Landscape windows (desktop, laptop, landscape tablets and phones) get
    // the two-column composition: the mask on the left, the card on the
    // right. Portrait windows stack a compact card under the photograph.
    final bool wide = size.width >= 600 && size.aspectRatio >= 1.2;
    // Short landscape windows (phones on their side) need a compact card.
    final bool short = size.height < 560;
    // Small portrait phones (e.g. 320x640) need the tightest card, so the
    // photograph keeps most of the screen.
    final bool tight = !wide && size.height < 700;

    Animation<double> interval(double begin, double end, [Curve curve = Curves.easeOutCubic]) =>
        _entrance.drive(CurveTween(curve: Interval(begin, end, curve: curve)));

    // The photograph arrives first (a slow cinematic reveal), the glass
    // caption and its text settle in afterwards.
    final Animation<double> hero = interval(0, 0.62, AppMotion.emphasizedDecelerate);

    final Widget card = _SplashCard(
      emblem: interval(0.2, 0.74, Curves.easeInOutCubic),
      title: interval(0.42, 0.86),
      details: interval(0.55, 1),
      reduced: reduced,
      roomy: wide && !short,
      tight: tight,
      onEnter: _leave,
    );

    final double gutter = AppSpacing.pagePadding(WindowClass.fromWidth(size.width));
    final Widget layout = wide
        ? _WideLayout(gutter: gutter, card: card)
        : _StackedLayout(gutter: gutter, hero: hero, ambient: _ambient, reduced: reduced, card: card);

    // The splash never dismisses itself: it stays indefinitely until the
    // visitor presses the Enter Museum button (no timer, no tap-anywhere,
    // no keyboard shortcut navigates on its own).
    return Scaffold(
      backgroundColor: Colors.black,
      body: AnimatedOpacity(
        opacity: _leaving ? 0 : 1,
        duration: reduced ? Duration.zero : SplashScreen.exit,
        curve: AppMotion.emphasizedAccelerate,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (wide) _HeroPhotograph(reveal: hero, ambient: _ambient, reduced: reduced, wide: true),
            const _Scrim(),
            if (!reduced) _LightSweep(ambient: _ambient),
            SafeArea(child: layout),
          ],
        ),
      ),
    );
  }
}

/// Two columns: the left one is the photograph's own mask (shown through,
/// never covered); the card sits centred in the right one. The row is laid
/// out left-to-right in both languages so the card stays on the right in
/// Arabic too; the card's own text still follows the page direction.
class _WideLayout extends StatelessWidget {
  const _WideLayout({required this.gutter, required this.card});

  final double gutter;
  final Widget card;

  @override
  Widget build(BuildContext context) {
    return Row(
      textDirection: TextDirection.ltr,
      children: [
        const Spacer(flex: 11),
        Expanded(
          flex: 9,
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: gutter, vertical: AppSpacing.md),
              child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 400), child: card),
            ),
          ),
        ),
      ],
    );
  }
}

/// Stacked: the whole photograph above, a compact card below it, so the card
/// never covers the mask's face.
class _StackedLayout extends StatelessWidget {
  const _StackedLayout({
    required this.gutter,
    required this.hero,
    required this.ambient,
    required this.reduced,
    required this.card,
  });

  final double gutter;
  final Animation<double> hero;
  final Animation<double> ambient;
  final bool reduced;
  final Widget card;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ClipRect(
            child: _HeroPhotograph(reveal: hero, ambient: ambient, reduced: reduced, wide: false),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(gutter, AppSpacing.sm, gutter, gutter),
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: card),
        ),
      ],
    );
  }
}

/// The glass caption: emblem, title, institution lines and the Enter Museum button.
class _SplashCard extends StatelessWidget {
  const _SplashCard({
    required this.emblem,
    required this.title,
    required this.details,
    required this.reduced,
    required this.roomy,
    required this.tight,
    required this.onEnter,
  });

  final Animation<double> emblem;
  final Animation<double> title;
  final Animation<double> details;
  final bool reduced;
  final bool roomy;
  final bool tight;
  final VoidCallback onEnter;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final double emblemSize = roomy ? 64 : (tight ? 40 : 48);
    return GlassContainer(
      material: GlassMaterial.liquid,
      padding: roomy
          ? const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg)
          : const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: emblem,
            builder: (context, _) => Opacity(
              opacity: reduced ? emblem.value : 1,
              child: MuseumEmblem(size: emblemSize, progress: reduced ? 1 : emblem.value),
            ),
          ),
          SizedBox(height: roomy ? AppSpacing.md : (tight ? AppSpacing.xs : AppSpacing.sm)),
          _FadeRise(
            animation: title,
            reduced: reduced,
            child: Semantics(
              header: true,
              child: Text(
                l10n.appTitle,
                textAlign: TextAlign.center,
                style:
                    (roomy
                            ? theme.textTheme.headlineLarge
                            : tight
                            ? theme.textTheme.titleLarge
                            : theme.textTheme.headlineSmall)
                        ?.copyWith(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          _FadeRise(
            animation: details,
            reduced: reduced,
            child: Column(
              children: [
                Text(
                  l10n.institutionName,
                  textAlign: TextAlign.center,
                  style: (roomy ? theme.textTheme.titleMedium : theme.textTheme.titleSmall)?.copyWith(
                    color: Colors.white.withValues(alpha: 0.82),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.splashSecondaryLine,
                  textAlign: TextAlign.center,
                  style: (roomy ? theme.textTheme.labelMedium : theme.textTheme.labelSmall)?.copyWith(
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
                SizedBox(height: roomy ? AppSpacing.lg : (tight ? AppSpacing.smd : AppSpacing.md)),
                // The visitor's only way to leave the splash.
                GlassButton(
                  key: const ValueKey('splash-enter'),
                  label: l10n.enterMuseum,
                  trailingIcon: Icons.arrow_forward,
                  large: roomy,
                  expand: true,
                  magnetic: true,
                  onPressed: onEnter,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Fades [child] in while it rises into place (no rise when motion is reduced).
class _FadeRise extends StatelessWidget {
  const _FadeRise({required this.animation, required this.reduced, required this.child});

  final Animation<double> animation;
  final bool reduced;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => Opacity(
        opacity: animation.value,
        child: Transform.translate(
          offset: Offset(0, reduced ? 0 : (1 - animation.value) * AppMotion.entranceRise * 0.6),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// The hero photograph: a cinematic fade + scale entrance, then (full
/// motion only) a very slow continuous Ken Burns drift. [ambient] runs
/// 0..1..0 on a loop; at rest (reduced motion) it is pinned at 0.5, its
/// centred, undistorted frame.
class _HeroPhotograph extends StatelessWidget {
  const _HeroPhotograph({required this.reveal, required this.ambient, required this.reduced, required this.wide});

  final Animation<double> reveal;
  final Animation<double> ambient;
  final bool reduced;

  /// The landscape photograph (mask on its left) for the two-column
  /// layout; the portrait one for the stacked layout.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final String name = wide ? 'splash_hero_desktop' : 'splash_hero_mobile';
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([reveal, ambient]),
        builder: (context, child) {
          // Entrance: a gentle zoom-out from 1.08x as the image fades in.
          final double entranceScale = reduced ? 1 : 1.08 - 0.08 * reveal.value;
          // Ambient drift: a near-imperceptible extra zoom and drift, so the
          // frame never looks frozen once the entrance has settled.
          final double driftScale = 1 + 0.025 * ambient.value;
          final double driftShift = (ambient.value - 0.5) * 2 * AppMotion.parallaxMax;
          return Opacity(
            opacity: reduced ? 1 : reveal.value,
            child: Transform.scale(
              scale: entranceScale * driftScale,
              child: Transform.translate(offset: Offset(0, -driftShift), child: child),
            ),
          );
        },
        child: Image.asset(
          'assets/images/brand/$name.webp',
          fit: BoxFit.contain,
          alignment: Alignment.center,
          excludeFromSemantics: true,
          // Falls back to the original JPEG if WebP decoding is ever
          // unavailable on some platform; same photograph, just a far
          // smaller, re-encoded file normally.
          errorBuilder: (context, error, stackTrace) => Image.asset(
            'assets/images/brand/$name.jpg',
            fit: BoxFit.contain,
            alignment: Alignment.center,
            excludeFromSemantics: true,
          ),
        ),
      ),
    );
  }
}

/// A gradient so the glass caption and the Skip button stay legible over
/// whatever the photograph shows beneath them.
class _Scrim extends StatelessWidget {
  const _Scrim();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.45),
            Colors.black.withValues(alpha: 0.05),
            Colors.black.withValues(alpha: 0.05),
            Colors.black.withValues(alpha: 0.78),
          ],
          stops: const [0, 0.22, 0.55, 1],
        ),
      ),
    );
  }
}

/// A soft, slow-moving highlight that sweeps across the photograph: a
/// restrained stand-in for a moving gallery spotlight. Cheap (one radial
/// gradient, no blur or shader), and skipped entirely when motion is
/// reduced.
class _LightSweep extends StatelessWidget {
  const _LightSweep({required this.ambient});

  final Animation<double> ambient;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: ambient,
        builder: (context, _) {
          final double t = ambient.value;
          return Align(
            alignment: Alignment(math.cos(t * math.pi) * 0.6, -0.5 + t * 0.4),
            child: FractionallySizedBox(
              widthFactor: 0.9,
              heightFactor: 0.6,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [Colors.white.withValues(alpha: 0.08), Colors.white.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

