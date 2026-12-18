import 'package:material_ui/material_ui.dart';

import '../../core/platform/audio_playback.dart';
import '../../core/utils/bidi.dart';
import '../../localization/generated/app_localizations.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_typography.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import 'glass_button.dart';
import 'glass_container.dart';
import 'glass_icon_button.dart';
import 'glass_loading_indicator.dart';

/// An audio-guide player on a subtle glass strip (DESIGN_SYSTEM.md, Phase 3).
///
/// Play / pause, a seek slider, elapsed and total time, a loading state and
/// an error state with retry. The play button and the slider are ordinary
/// focusable controls: Enter / Space toggles playback, the arrow keys seek.
///
/// The player is only built for a recording that exists. Where there is no
/// recording, show a plain "not available" line instead: never this player
/// with nothing to play.
class GlassAudioPlayer extends StatefulWidget {
  const GlassAudioPlayer({
    super.key,
    required this.url,
    required this.service,
    required this.title,
    this.label,
    this.leadingIcon = Icons.headphones_outlined,
  });

  /// The recording (URL or asset path).
  final String url;

  /// Opens the recording; the browser's audio element in the app.
  final AudioPlaybackService service;

  /// Name of the recording in the button and slider labels
  /// ("Play Arabic recording").
  final String title;

  /// Visible label of the strip; defaults to [title].
  final String? label;
  final IconData? leadingIcon;

  /// `m:ss` (or `h:mm:ss`) in Latin digits.
  static String formatDuration(Duration? duration) {
    if (duration == null) return '--:--';
    final int seconds = duration.inSeconds;
    final int h = seconds ~/ 3600;
    final int m = (seconds % 3600) ~/ 60;
    final String s = (seconds % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
  }

  @override
  State<GlassAudioPlayer> createState() => _GlassAudioPlayerState();
}

class _GlassAudioPlayerState extends State<GlassAudioPlayer> {
  late AudioPlayback _playback;

  /// The slider's value while it is being dragged (seconds).
  double? _dragValue;

  @override
  void initState() {
    super.initState();
    _playback = widget.service.open(widget.url);
  }

  @override
  void didUpdateWidget(GlassAudioPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url || oldWidget.service != widget.service) {
      _playback.dispose();
      _playback = widget.service.open(widget.url);
      _dragValue = null;
    }
  }

  @override
  void dispose() {
    _playback.dispose();
    super.dispose();
  }

  void _toggle() {
    final AudioPlaybackState state = _playback.value;
    if (state.isPlaying || state.isLoading) {
      _playback.pause();
    } else {
      _playback.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      level: GlassLevel.subtle,
      showShadow: false,
      borderRadius: BorderRadius.circular(AppRadii.md),
      padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.sm, AppSpacing.xs, AppSpacing.md, AppSpacing.xs),
      child: ValueListenableBuilder<AudioPlaybackState>(
        valueListenable: _playback,
        builder: (context, state, _) => state.hasError ? _buildError(context) : _buildPlayer(context, state),
      ),
    );
  }

  Widget _buildPlayer(BuildContext context, AudioPlaybackState state) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);

    final Duration? total = state.duration;
    final double max = total == null ? 0 : total.inMilliseconds / 1000;
    final bool canSeek = max > 0;
    final double position = (state.position.inMilliseconds / 1000).clamp(0, canSeek ? max : 0).toDouble();
    final double sliderValue = (_dragValue ?? position).clamp(0, canSeek ? max : 0).toDouble();
    final String elapsedText = GlassAudioPlayer.formatDuration(Duration(milliseconds: (sliderValue * 1000).round()));
    final String totalText = GlassAudioPlayer.formatDuration(total);

    // While loading or buffering the button stays a pause button (the
    // visitor can always stop the recording), ringed by the loading arc.
    final bool active = state.isPlaying || state.isLoading;
    final Widget playPause = GlassIconButton(
      key: const ValueKey('audio-play-pause'),
      icon: active ? Icons.pause : Icons.play_arrow,
      tooltip: active ? l10n.artifactAudioPause(widget.title) : l10n.artifactAudioPlay(widget.title),
      level: GlassLevel.regular,
      onPressed: _toggle,
    );
    final Widget button = state.isLoading
        ? Stack(
            alignment: Alignment.center,
            children: [
              playPause,
              IgnorePointer(
                child: GlassLoadingIndicator(
                  key: const ValueKey('audio-loading'),
                  size: AppTargets.minTouch + 6,
                  semanticsLabel: l10n.artifactAudioLoading,
                ),
              ),
            ],
          )
        : playPause;

    final Widget time = Semantics(
      label: l10n.artifactAudioTime(elapsedText, totalText),
      excludeSemantics: true,
      child: Text(
        Bidi.isolateLtr('$elapsedText / $totalText'),
        key: const ValueKey('audio-time'),
        style: AppTypography.tabular(theme.textTheme.labelMedium!.copyWith(color: colors.mutedText)),
      ),
    );

    return Row(
      children: [
        button,
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
                child: Row(
                  children: [
                    if (widget.leadingIcon != null) ...[
                      Icon(widget.leadingIcon, size: 16, color: colors.accentGold),
                      const SizedBox(width: AppSpacing.xs + 2),
                    ],
                    Expanded(
                      flex: 3,
                      child: Text(
                        widget.label ?? widget.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    // Pinned to the row's end; shrinks rather than overflows
                    // when a large text scale and a long label leave it too
                    // little room (narrow phones, 1.5x+ accessibility text).
                    Flexible(
                      flex: 2,
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: FittedBox(fit: BoxFit.scaleDown, child: time),
                      ),
                    ),
                  ],
                ),
              ),
              Slider(
                key: const ValueKey('audio-seek'),
                value: sliderValue,
                max: canSeek ? max : 1,
                semanticFormatterCallback: (value) =>
                    '${l10n.artifactAudioSeek(widget.title)}: '
                    '${l10n.artifactAudioTime(GlassAudioPlayer.formatDuration(Duration(milliseconds: (value * 1000).round())), totalText)}',
                onChangeStart: canSeek ? (value) => setState(() => _dragValue = value) : null,
                onChanged: canSeek ? (value) => setState(() => _dragValue = value) : null,
                onChangeEnd: canSeek
                    ? (value) {
                        setState(() => _dragValue = null);
                        _playback.seek(Duration(milliseconds: (value * 1000).round()));
                      }
                    : null,
              ),
            ],
          ),
        ),
        // Always present (so the row never shifts), enabled once there is
        // something to stop: playing, loading, or paused part-way through.
        GlassIconButton(
          key: const ValueKey('audio-stop'),
          icon: Icons.stop,
          tooltip: l10n.artifactAudioStop(widget.title),
          onPressed: active || state.position > Duration.zero ? _playback.stop : null,
        ),
      ],
    );
  }

  Widget _buildError(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      container: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: AppSpacing.sm),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.smd,
          runSpacing: AppSpacing.xs,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, size: 20, color: theme.colorScheme.error),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    '${widget.label ?? widget.title} — ${l10n.artifactAudioError}',
                    key: const ValueKey('audio-error'),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            GlassButton(
              key: const ValueKey('audio-retry'),
              label: l10n.retry,
              icon: Icons.refresh,
              variant: GlassButtonVariant.quiet,
              onPressed: _playback.play,
            ),
          ],
        ),
      ),
    );
  }
}
