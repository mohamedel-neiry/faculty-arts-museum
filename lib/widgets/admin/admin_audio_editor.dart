import 'dart:async';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart' as audioplayers;
import 'package:cross_file/cross_file.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:record/record.dart';

import '../../localization/generated/app_localizations.dart';
import '../../providers/audio_providers.dart';
import '../../services/audio_storage_service.dart';
import '../../theme/app_tokens.dart';
import '../glass/glass_button.dart';
import '../glass/glass_card.dart';
import '../glass/glass_icon_button.dart';

/// Audio formats the admin may attach to an artifact (file upload path).
const List<String> _allowedExtensions = ['mp3', 'm4a', 'wav'];

/// Client-side size cap: well under Supabase Free's 50 MB/file limit, and
/// generous for a few minutes of spoken narration. No upload happens yet
/// (see [AudioStorageService]); this only keeps the staged clip reasonable.
const int _maxBytes = 20 * 1024 * 1024;

/// One language's audio-guide controls inside the artifact editor: record
/// from the microphone, or pick a file, preview either before saving, then
/// attach it to the artifact (via [onAttach]) or remove it (via [onDetach]).
///
/// Actual persistence goes through [audioStorageServiceProvider]; until the
/// user approves a real storage provider that is
/// [NotConfiguredAudioStorageService], so a save never actually completes
/// today — this widget still implements the full flow correctly so
/// swapping in a real provider later needs no UI change.
class AdminAudioEditor extends ConsumerStatefulWidget {
  const AdminAudioEditor({
    super.key,
    required this.languageLabel,
    required this.languageCode,
    required this.artifactId,
    required this.existingUrl,
    required this.onAttach,
    required this.onDetach,
  });

  final String languageLabel;

  /// `'ar'` or `'en'`.
  final String languageCode;

  /// Null for a brand-new artifact not yet saved once (callers disable this
  /// widget in that case rather than passing an empty id).
  final String artifactId;

  final String? existingUrl;
  final Future<void> Function(AudioUploadResult result) onAttach;
  final Future<void> Function() onDetach;

  @override
  ConsumerState<AdminAudioEditor> createState() => _AdminAudioEditorState();
}

enum _RecorderStatus { idle, recording, paused, stopped }

class _StagedClip {
  _StagedClip({required this.source, required this.label, this.duration});

  /// Playable/readable directly: a recorded clip's temp-file (or web blob)
  /// path, or a picked file's [PlatformFile.xFile].
  final XFile source;
  final String label;
  final Duration? duration;
}

class _AdminAudioEditorState extends ConsumerState<AdminAudioEditor> {
  final AudioRecorder _recorder = AudioRecorder();
  final audioplayers.AudioPlayer _previewPlayer = audioplayers.AudioPlayer();

  _RecorderStatus _recorderStatus = _RecorderStatus.idle;
  Duration _recordedDuration = Duration.zero;
  DateTime? _segmentStart;

  _StagedClip? _staged;
  bool _previewPlaying = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _recorder.dispose();
    _previewPlayer.dispose();
    super.dispose();
  }

  void _setError(String? message) {
    if (mounted) setState(() => _error = message);
  }

  Future<void> _startRecording() async {
    _setError(null);
    final AppLocalizations l10n = AppLocalizations.of(context);
    try {
      if (!await _recorder.hasPermission()) {
        _setError(l10n.adminAudioMicPermissionDenied);
        return;
      }
      await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: 'audio.m4a');
      setState(() {
        _recorderStatus = _RecorderStatus.recording;
        _recordedDuration = Duration.zero;
        _segmentStart = DateTime.now();
        _staged = null;
      });
    } catch (_) {
      _setError(l10n.adminAudioRecordingFailed);
    }
  }

  void _accumulateSegment() {
    final DateTime? start = _segmentStart;
    if (start == null) return;
    _recordedDuration += DateTime.now().difference(start);
    _segmentStart = null;
  }

  Future<void> _pauseRecording() async {
    await _recorder.pause();
    _accumulateSegment();
    if (mounted) setState(() => _recorderStatus = _RecorderStatus.paused);
  }

  Future<void> _resumeRecording() async {
    await _recorder.resume();
    if (mounted) {
      setState(() {
        _recorderStatus = _RecorderStatus.recording;
        _segmentStart = DateTime.now();
      });
    }
  }

  Future<void> _stopRecording() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String? path = await _recorder.stop();
    _accumulateSegment();
    if (path == null) {
      _setError(l10n.adminAudioRecordingFailed);
      if (mounted) setState(() => _recorderStatus = _RecorderStatus.idle);
      return;
    }
    if (!mounted) return;
    setState(() {
      _recorderStatus = _RecorderStatus.stopped;
      _staged = _StagedClip(source: XFile(path), label: l10n.adminAudioRecordedClip, duration: _recordedDuration);
    });
  }

  void _retake() {
    setState(() {
      _recorderStatus = _RecorderStatus.idle;
      _recordedDuration = Duration.zero;
      _staged = null;
    });
  }

  Future<void> _pickFile() async {
    _setError(null);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final PlatformFile? file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: _allowedExtensions);
    if (file == null) return;
    final int? size = file.lengthSync() ?? await file.length();
    if (size != null && size > _maxBytes) {
      _setError(l10n.adminAudioFileTooLarge);
      return;
    }
    final String extension = (file.extension ?? '').toLowerCase();
    if (!_allowedExtensions.contains(extension)) {
      _setError(l10n.adminAudioUnsupportedFormat);
      return;
    }
    if (!mounted) return;
    setState(() {
      _staged = _StagedClip(source: file.xFile, label: file.name);
      _recorderStatus = _RecorderStatus.idle;
    });
  }

  Future<void> _togglePreview() async {
    final _StagedClip? staged = _staged;
    if (staged == null) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (_previewPlaying) {
      await _previewPlayer.pause();
      if (mounted) setState(() => _previewPlaying = false);
      return;
    }
    try {
      await _previewPlayer.play(audioplayers.UrlSource(staged.source.path));
      if (mounted) setState(() => _previewPlaying = true);
      unawaited(
        _previewPlayer.onPlayerComplete.first.then((_) {
          if (mounted) setState(() => _previewPlaying = false);
        }),
      );
    } catch (_) {
      _setError(l10n.adminAudioPreviewFailed);
    }
  }

  Future<void> _save() async {
    final _StagedClip? staged = _staged;
    if (staged == null) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final Uint8List bytes = await staged.source.readAsBytes();
      final String extension = staged.source.name.contains('.') ? staged.source.name.split('.').last : 'm4a';
      final AudioUploadResult uploaded = await ref.read(audioStorageServiceProvider).upload(
            artifactId: widget.artifactId,
            language: widget.languageCode,
            bytes: bytes,
            fileExtension: extension,
          );
      await widget.onAttach(uploaded);
      if (mounted) setState(() => _staged = null);
    } on AudioStorageUnavailableException {
      _setError(l10n.adminAudioStorageNotConfigured);
    } catch (_) {
      _setError(l10n.adminAudioRecordingFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await widget.onDetach();
    } on AudioStorageUnavailableException {
      _setError(l10n.adminAudioStorageNotConfigured);
    } catch (_) {
      _setError(l10n.adminAudioRecordingFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.languageLabel, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          if (widget.existingUrl != null && _staged == null) _buildAttached(l10n),
          if (_staged != null) _buildStaged(l10n),
          if (widget.existingUrl == null && _staged == null) _buildRecorderControls(l10n),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Semantics(
              liveRegion: true,
              child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAttached(AppLocalizations l10n) {
    return Row(
      children: [
        const Icon(Icons.graphic_eq, size: 18),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(l10n.adminAudioAttached)),
        GlassButton(
          key: const ValueKey('admin-audio-delete'),
          label: l10n.adminAudioDelete,
          variant: GlassButtonVariant.quiet,
          loading: _busy,
          onPressed: _delete,
        ),
      ],
    );
  }

  Widget _buildStaged(AppLocalizations l10n) {
    final _StagedClip staged = _staged!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            GlassIconButton(
              icon: _previewPlaying ? Icons.pause : Icons.play_arrow,
              tooltip: l10n.adminAudioPreview,
              onPressed: _togglePreview,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(staged.label, maxLines: 1, overflow: TextOverflow.ellipsis)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            GlassButton(label: l10n.adminAudioRetake, variant: GlassButtonVariant.quiet, onPressed: _retake),
            GlassButton(
              key: const ValueKey('admin-audio-save'),
              label: l10n.adminAudioSave,
              loading: _busy,
              onPressed: _save,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecorderControls(AppLocalizations l10n) {
    final bool recording = _recorderStatus == _RecorderStatus.recording;
    final bool paused = _recorderStatus == _RecorderStatus.paused;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_recorderStatus == _RecorderStatus.idle)
          GlassButton(
            key: const ValueKey('admin-audio-record-start'),
            label: l10n.adminAudioRecordStart,
            icon: Icons.mic,
            onPressed: _startRecording,
          )
        else if (recording)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlassIconButton(icon: Icons.pause, tooltip: l10n.adminAudioRecordPause, onPressed: _pauseRecording),
              const SizedBox(width: AppSpacing.sm),
              GlassIconButton(icon: Icons.stop, tooltip: l10n.adminAudioRecordStop, onPressed: _stopRecording),
              const SizedBox(width: AppSpacing.sm),
              Text(l10n.adminAudioRecording),
            ],
          )
        else if (paused)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlassIconButton(
                icon: Icons.fiber_manual_record,
                tooltip: l10n.adminAudioRecordResume,
                onPressed: _resumeRecording,
              ),
              const SizedBox(width: AppSpacing.sm),
              GlassIconButton(icon: Icons.stop, tooltip: l10n.adminAudioRecordStop, onPressed: _stopRecording),
            ],
          ),
        const SizedBox(height: AppSpacing.sm),
        GlassButton(
          key: const ValueKey('admin-audio-upload-file'),
          label: l10n.adminAudioUploadFile,
          icon: Icons.upload_file,
          variant: GlassButtonVariant.secondary,
          onPressed: _pickFile,
        ),
      ],
    );
  }
}
