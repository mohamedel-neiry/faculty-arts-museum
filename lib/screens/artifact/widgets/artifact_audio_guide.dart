import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/audio_playback.dart';
import '../../../localization/generated/app_localizations.dart';
import '../../../models/artifact.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/glass_theme.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/glass/glass_audio_player.dart';
import '../../../widgets/glass/glass_container.dart';
import '../../public/widgets/public_page.dart';
import '../artifact_providers.dart';

/// The two independent audio-guide recordings. Each is playable whatever
/// the interface language (spec A5); a missing recording is a plain line,
/// never a control.
class ArtifactAudioGuide extends ConsumerWidget {
  const ArtifactAudioGuide({super.key, required this.artifact});

  final Artifact artifact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AudioPlaybackService service = ref.watch(audioPlaybackServiceProvider);

    Widget row(String key, String language, String recording, String? url) => url == null
        ? _UnavailableRecording(key: ValueKey('audio-unavailable-$key'), language: language)
        : GlassAudioPlayer(
            key: ValueKey('audio-player-$key'),
            url: url,
            service: service,
            title: recording,
            label: language,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        EditorialHeading(
          title: l10n.artifactAudioTitle,
          // Never says recordings exist when the artifact has none.
          lead: artifact.media.audioAr == null && artifact.media.audioEn == null
              ? l10n.artifactAudioLeadPending
              : l10n.artifactAudioLead,
        ),
        const SizedBox(height: AppSpacing.lg),
        row('ar', l10n.artifactAudioArabic, l10n.artifactAudioArabicRecording, artifact.media.audioAr),
        const SizedBox(height: AppSpacing.smd),
        row('en', l10n.artifactAudioEnglish, l10n.artifactAudioEnglishRecording, artifact.media.audioEn),
      ],
    );
  }
}

class _UnavailableRecording extends StatelessWidget {
  const _UnavailableRecording({super.key, required this.language});

  final String language;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    return MergeSemantics(
      child: GlassContainer(
        level: GlassLevel.subtle,
        showShadow: false,
        borderRadius: BorderRadius.circular(AppRadii.md),
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.smd),
        child: Row(
          children: [
            Icon(Icons.headphones_outlined, size: 20, color: colors.mutedText),
            const SizedBox(width: AppSpacing.smd),
            Text(language, style: theme.textTheme.titleSmall),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                l10n.artifactAudioUnavailable,
                textAlign: TextAlign.end,
                style: theme.textTheme.bodyMedium?.copyWith(color: colors.mutedText, fontStyle: FontStyle.italic),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
