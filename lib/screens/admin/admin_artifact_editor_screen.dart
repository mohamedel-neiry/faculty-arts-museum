import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../models/admin_artifact.dart';
import '../../models/artifact.dart';
import '../../providers/admin_artifact_providers.dart';
import '../../routing/app_routes.dart';
import '../../theme/app_tokens.dart';
import '../../theme/museum_colors.dart';
import '../../widgets/admin/admin_audio_editor.dart';
import '../../widgets/glass/glass_button.dart';
import '../../widgets/glass/glass_card.dart';
import '../../widgets/glass/glass_loading_indicator.dart';
import '../../widgets/glass/glass_scaffold.dart';
import '../../widgets/glass/glass_section_header.dart';
import '../../widgets/glass/glass_segmented_control.dart';
import '../../widgets/glass/glass_states.dart';
import '../../widgets/glass/glass_text_field.dart';

/// Add (when [artifactId] is null) or edit (otherwise) one admin-managed
/// artifact. One form serves both; the only difference is whether it loads
/// an existing document first.
class AdminArtifactEditorScreen extends ConsumerStatefulWidget {
  const AdminArtifactEditorScreen({super.key, this.artifactId});

  final String? artifactId;

  @override
  ConsumerState<AdminArtifactEditorScreen> createState() => _AdminArtifactEditorScreenState();
}

enum _Language { arabic, english }

class _AdminArtifactEditorScreenState extends ConsumerState<AdminArtifactEditorScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final Map<ArtifactField, TextEditingController> _ar = {
    for (final ArtifactField field in ArtifactField.values) field: TextEditingController(),
  };
  final Map<ArtifactField, TextEditingController> _en = {
    for (final ArtifactField field in ArtifactField.values) field: TextEditingController(),
  };
  final TextEditingController _category = TextEditingController();

  _Language _language = _Language.arabic;
  bool _loading = true;
  bool _saving = false;
  String? _error;
  AdminArtifact? _existing;

  bool get _isNew => widget.artifactId == null;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_isNew) {
      setState(() => _loading = false);
      return;
    }
    final AdminArtifact? found = await ref.read(adminArtifactRepositoryProvider).getById(widget.artifactId!);
    if (!mounted) return;
    if (found == null) {
      setState(() {
        _loading = false;
        _error = AppLocalizations.of(context).adminArtifactNotFound;
      });
      return;
    }
    for (final ArtifactField field in ArtifactField.values) {
      _ar[field]!.text = found.ar[field] ?? '';
      _en[field]!.text = found.en[field] ?? '';
    }
    _category.text = found.categoryId ?? '';
    setState(() {
      _existing = found;
      _loading = false;
    });
  }

  @override
  void dispose() {
    for (final TextEditingController c in _ar.values) {
      c.dispose();
    }
    for (final TextEditingController c in _en.values) {
      c.dispose();
    }
    _category.dispose();
    super.dispose();
  }

  ArtifactText _textFrom(Map<ArtifactField, TextEditingController> controllers) {
    return ArtifactText({
      for (final ArtifactField field in ArtifactField.values)
        if (controllers[field]!.text.trim().isNotEmpty) field: controllers[field]!.text.trim(),
    });
  }

  Future<void> _save({required bool publish}) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _language = _Language.arabic);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final AdminArtifact draft = AdminArtifact(
        id: widget.artifactId ?? '',
        ar: _textFrom(_ar),
        en: _textFrom(_en),
        media: _existing?.media ?? const ArtifactMedia(),
        categoryId: _category.text.trim().isEmpty ? null : _category.text.trim(),
        published: publish,
      );
      final repository = ref.read(adminArtifactRepositoryProvider);
      if (_isNew) {
        await repository.create(draft);
      } else {
        await repository.update(widget.artifactId!, draft);
      }
      if (mounted) context.go(AppRoute.adminArtifacts.path);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = l10n.adminArtifactSaveError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    if (_loading) {
      return GlassScaffold(
        title: Text(_isNew ? l10n.adminAddArtifact : l10n.adminEditArtifact),
        body: const Center(child: GlassLoadingIndicator()),
      );
    }
    if (_error != null && _existing == null && !_isNew) {
      return GlassScaffold(
        title: Text(l10n.adminEditArtifact),
        body: Center(child: GlassErrorState(title: _error!)),
      );
    }

    return GlassScaffold(
      title: Text(_isNew ? l10n.adminAddArtifact : l10n.adminEditArtifact),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppBreakpoints.readableWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassSectionHeader(title: l10n.adminArtifactFormFields),
                const SizedBox(height: AppSpacing.md),
                GlassSegmentedControl<_Language>(
                  segments: [
                    GlassSegment(value: _Language.arabic, label: l10n.adminLanguageArabic),
                    GlassSegment(value: _Language.english, label: l10n.adminLanguageEnglish),
                  ],
                  selected: _language,
                  onChanged: (value) => setState(() => _language = value),
                ),
                const SizedBox(height: AppSpacing.lg),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: _language == _Language.arabic ? _arabicFields(l10n) : _englishFields(l10n),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                GlassTextFormField(
                  label: l10n.adminCategoryLabel,
                  controller: _category,
                  hintText: l10n.adminCategoryHint,
                ),
                const SizedBox(height: AppSpacing.xl),
                GlassSectionHeader(title: l10n.adminAudioSectionTitle),
                const SizedBox(height: AppSpacing.sm),
                _buildAudioSection(l10n),
                const SizedBox(height: AppSpacing.xl),
                GlassSectionHeader(title: l10n.adminArtifactPreview),
                const SizedBox(height: AppSpacing.sm),
                GlassCard(
                  child: ListenableBuilder(
                    listenable: Listenable.merge(_ar.values),
                    builder: (context, _) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _ar[ArtifactField.name]!.text.isEmpty
                              ? l10n.adminArtifactPreviewEmptyName
                              : _ar[ArtifactField.name]!.text,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        if (_ar[ArtifactField.description]!.text.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(_ar[ArtifactField.description]!.text),
                        ],
                      ],
                    ),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Semantics(
                    liveRegion: true,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.error_outline, size: 20, color: Theme.of(context).colorScheme.error),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    GlassButton(
                      label: l10n.adminSaveDraft,
                      variant: GlassButtonVariant.secondary,
                      loading: _saving,
                      onPressed: () => _save(publish: false),
                    ),
                    GlassButton(
                      label: l10n.adminPublish,
                      loading: _saving,
                      onPressed: () => _save(publish: true),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAudioSection(AppLocalizations l10n) {
    final String? id = widget.artifactId;
    if (id == null) {
      final MuseumColors colors = MuseumColors.of(context);
      return GlassCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, size: 20, color: colors.accentGold),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                l10n.adminAudioUnavailableBeforeSave,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.mutedText),
              ),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AdminAudioEditor(
          key: const ValueKey('admin-audio-ar'),
          languageLabel: l10n.adminLanguageArabic,
          languageCode: 'ar',
          artifactId: id,
          existingUrl: _existing?.media.audioAr,
          onAttach: (result) => _attachAudio(audioAr: result.url),
          onDetach: () => _detachAudio(clearAr: true),
        ),
        const SizedBox(height: AppSpacing.md),
        AdminAudioEditor(
          key: const ValueKey('admin-audio-en'),
          languageLabel: l10n.adminLanguageEnglish,
          languageCode: 'en',
          artifactId: id,
          existingUrl: _existing?.media.audioEn,
          onAttach: (result) => _attachAudio(audioEn: result.url),
          onDetach: () => _detachAudio(clearEn: true),
        ),
      ],
    );
  }

  Future<void> _attachAudio({String? audioAr, String? audioEn}) async {
    final AdminArtifact current = _existing!;
    final ArtifactMedia media = ArtifactMedia(
      images: current.media.images,
      audioAr: audioAr ?? current.media.audioAr,
      audioEn: audioEn ?? current.media.audioEn,
      model3d: current.media.model3d,
    );
    final AdminArtifact updated = current.copyWith(media: media);
    await ref.read(adminArtifactRepositoryProvider).update(widget.artifactId!, updated);
    if (mounted) setState(() => _existing = updated);
  }

  Future<void> _detachAudio({bool clearAr = false, bool clearEn = false}) async {
    final AdminArtifact current = _existing!;
    final ArtifactMedia media = ArtifactMedia(
      images: current.media.images,
      audioAr: clearAr ? null : current.media.audioAr,
      audioEn: clearEn ? null : current.media.audioEn,
      model3d: current.media.model3d,
    );
    final AdminArtifact updated = current.copyWith(media: media);
    await ref.read(adminArtifactRepositoryProvider).update(widget.artifactId!, updated);
    if (mounted) setState(() => _existing = updated);
  }

  List<Widget> _arabicFields(AppLocalizations l10n) => _fieldsFor(_ar, l10n, TextDirection.rtl);

  List<Widget> _englishFields(AppLocalizations l10n) => _fieldsFor(_en, l10n, TextDirection.ltr);

  List<Widget> _fieldsFor(
    Map<ArtifactField, TextEditingController> controllers,
    AppLocalizations l10n,
    TextDirection direction,
  ) {
    final bool requireName = direction == TextDirection.rtl;
    final List<Widget> fields = [];
    for (final ArtifactField field in ArtifactField.values) {
      if (fields.isNotEmpty) fields.add(const SizedBox(height: AppSpacing.md));
      fields.add(
        GlassTextFormField(
          key: ValueKey('admin-field-${direction.name}-${field.key}'),
          label: _fieldLabel(field, l10n),
          controller: controllers[field],
          textDirection: direction,
          maxLines: field == ArtifactField.description ? 5 : 1,
          validator: field == ArtifactField.name && requireName
              ? (value) => (value == null || value.trim().isEmpty) ? l10n.adminArtifactNameRequired : null
              : null,
        ),
      );
    }
    return fields;
  }

  String _fieldLabel(ArtifactField field, AppLocalizations l10n) => switch (field) {
        ArtifactField.name => l10n.adminFieldName,
        ArtifactField.currentCity => l10n.adminFieldCurrentCity,
        ArtifactField.museum => l10n.adminFieldMuseum,
        ArtifactField.date => l10n.adminFieldDate,
        ArtifactField.museumNumber => l10n.adminFieldMuseumNumber,
        ArtifactField.materialsTechniques => l10n.adminFieldMaterialsTechniques,
        ArtifactField.dimensions => l10n.adminFieldDimensions,
        ArtifactField.periodDynasty => l10n.adminFieldPeriodDynasty,
        ArtifactField.provenance => l10n.adminFieldProvenance,
        ArtifactField.description => l10n.adminFieldDescription,
      };
}
