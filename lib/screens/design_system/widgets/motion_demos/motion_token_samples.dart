import 'package:material_ui/material_ui.dart';

import '../../../../localization/generated/app_localizations.dart';
import '../../../../theme/app_motion.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../theme/app_typography.dart';
import '../../../../theme/museum_colors.dart';
import '../../../../widgets/glass/glass_icon_button.dart';

/// The motion duration tokens of [AppMotion], each with the curve the
/// design system pairs it with.
enum MotionTokenSample {
  micro(AppMotion.micro),
  fast(AppMotion.fast),
  medium(AppMotion.medium),
  emphasis(AppMotion.emphasis, emphasized: true),
  cinematic(AppMotion.cinematic, emphasized: true);

  const MotionTokenSample(this.duration, {this.emphasized = false});

  final Duration duration;

  /// Entrances and page-level changes decelerate strongly; the rest use the
  /// standard curve.
  final bool emphasized;

  Curve get curve => emphasized ? AppMotion.emphasizedDecelerate : AppMotion.standard;

  String label(AppLocalizations l10n) => switch (this) {
        MotionTokenSample.micro => l10n.tokenMicro,
        MotionTokenSample.fast => l10n.tokenFast,
        MotionTokenSample.medium => l10n.tokenMedium,
        MotionTokenSample.emphasis => l10n.tokenEmphasis,
        MotionTokenSample.cinematic => l10n.tokenCinematic,
      };

  String curveName(AppLocalizations l10n) => emphasized ? l10n.motionCurveEmphasized : l10n.motionCurveStandard;

  /// The curve's control points in CSS notation, read from the token itself.
  String get curveValues {
    final Curve value = curve;
    if (value is! Cubic) return '';
    String number(double n) => n == n.truncateToDouble() ? n.toInt().toString() : n.toString();
    return 'cubic-bezier(${number(value.a)}, ${number(value.b)}, ${number(value.c)}, ${number(value.d)})';
  }
}

/// One row per motion token, separated by hairlines.
class MotionTokenSamples extends StatelessWidget {
  const MotionTokenSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final Color hairline = MuseumColors.of(context).hairline;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final MotionTokenSample sample in MotionTokenSample.values) ...[
          if (sample.index > 0) SizedBox(height: 1, child: ColoredBox(color: hairline)),
          MotionTokenRow(key: ValueKey('motion-token-${sample.name}'), sample: sample),
        ],
      ],
    );
  }
}

/// A motion token: its name, curve and duration, and a play control that
/// moves a small gold marker along a hairline track with exactly that
/// duration and curve, in the reading direction.
///
/// With reduced motion the marker does not travel: it fades in at the end
/// of the track with [AppMotion.reducedFade].
class MotionTokenRow extends StatefulWidget {
  const MotionTokenRow({super.key, required this.sample});

  final MotionTokenSample sample;

  /// Key of the marker's [Align] (its alignment is the marker position).
  static ValueKey<String> markerKey(MotionTokenSample sample) => ValueKey('motion-marker-${sample.name}');

  /// Key of the play / replay button.
  static ValueKey<String> playKey(MotionTokenSample sample) => ValueKey('motion-play-${sample.name}');

  @override
  State<MotionTokenRow> createState() => _MotionTokenRowState();
}

class _MotionTokenRowState extends State<MotionTokenRow> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: widget.sample.duration);
  late final CurvedAnimation _curved = CurvedAnimation(parent: _controller, curve: widget.sample.curve);

  /// Whether the sample has been played at least once (the button then
  /// offers a replay and the marker rests at the end).
  bool _played = false;

  /// Whether the last run was the reduced-motion fade.
  bool _faded = false;

  void _play() {
    final bool reduced = AppMotion.reduced(context);
    setState(() {
      _played = true;
      _faded = reduced;
    });
    _controller
      ..duration = reduced ? AppMotion.reducedFade : widget.sample.duration
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final MotionTokenSample sample = widget.sample;
    final bool reduced = AppMotion.reduced(context);
    final String label = sample.label(l10n);
    final int milliseconds = sample.duration.inMilliseconds;
    final TextStyle muted = theme.textTheme.bodySmall!.copyWith(color: colors.mutedText);

    final Widget description = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: theme.textTheme.titleSmall),
        Text(sample.curveName(l10n), style: muted),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(sample.curveValues, style: AppTypography.tabular(muted)),
        ),
      ],
    );

    final Widget duration = Semantics(
      label: l10n.motionDurationSemantics(milliseconds),
      excludeSemantics: true,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Text('$milliseconds ms', style: AppTypography.tabular(theme.textTheme.titleSmall!)),
      ),
    );

    final Widget button = GlassIconButton(
      key: MotionTokenRow.playKey(sample),
      icon: _played ? Icons.replay : Icons.play_arrow,
      tooltip: '${_played ? l10n.replay : l10n.play}: $label',
      onPressed: _play,
    );

    final Widget track = ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _curved,
        builder: (context, _) {
          double position = 0;
          double opacity = 1;
          if (_played && _faded) {
            position = 1;
            opacity = _controller.value;
          } else if (_played) {
            // Motion reduced while the marker was travelling: it settles at once.
            position = reduced ? 1 : _curved.value;
          }
          return _MotionTrack(markerKey: MotionTokenRow.markerKey(sample), position: position, opacity: opacity);
        },
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.smd),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 560) {
            return Row(
              children: [
                Expanded(flex: 4, child: description),
                const SizedBox(width: AppSpacing.md),
                SizedBox(
                  width: 72,
                  child: Align(alignment: AlignmentDirectional.centerStart, child: duration),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(flex: 5, child: track),
                const SizedBox(width: AppSpacing.md),
                button,
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: description),
                  const SizedBox(width: AppSpacing.sm),
                  duration,
                  const SizedBox(width: AppSpacing.sm),
                  button,
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              track,
            ],
          );
        },
      ),
    );
  }
}

/// A hairline track from the reading start to the reading end, with a
/// small gold marker at [position] (0 = start, 1 = end).
class _MotionTrack extends StatelessWidget {
  const _MotionTrack({required this.markerKey, required this.position, required this.opacity});

  final Key markerKey;
  final double position;
  final double opacity;

  static const double _marker = 10;

  @override
  Widget build(BuildContext context) {
    final MuseumColors colors = MuseumColors.of(context);
    Widget tick() => SizedBox(width: 1, height: AppSpacing.smd, child: ColoredBox(color: colors.hairline));
    return SizedBox(
      height: AppSpacing.xl,
      child: Stack(
        alignment: AlignmentDirectional.center,
        children: [
          SizedBox(height: 1, width: double.infinity, child: ColoredBox(color: colors.hairline)),
          Align(alignment: AlignmentDirectional.centerStart, child: tick()),
          Align(alignment: AlignmentDirectional.centerEnd, child: tick()),
          // The part of the track already travelled.
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: position,
              child: Opacity(
                opacity: opacity,
                child: SizedBox(
                  height: 1,
                  child: ColoredBox(color: colors.accentGold.withValues(alpha: 0.45)),
                ),
              ),
            ),
          ),
          Align(
            key: markerKey,
            alignment: AlignmentDirectional(position * 2 - 1, 0),
            child: Opacity(
              opacity: opacity,
              child: SizedBox.square(
                dimension: _marker,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: colors.accentGold, shape: BoxShape.circle),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
