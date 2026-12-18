import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/share_link.dart';
import '../../../core/utils/bidi.dart';
import '../../../localization/collection_labels.dart';
import '../../../localization/generated/app_localizations.dart';
import '../../../models/artifact.dart';
import '../../../models/museum_collection.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/collection/artifact_qr_code.dart';
import '../../../widgets/collection/collection_view.dart';
import '../../../widgets/collection/compare_toggle.dart';
import '../../../widgets/collection/favorite_button.dart';
import '../../../widgets/collection/source_text.dart';
import '../../../widgets/glass/glass_button.dart';
import '../../../widgets/glass/glass_card.dart';
import '../../../widgets/glass/glass_icon_button.dart';
import '../artifact_providers.dart';
import 'artifact_page_parts.dart';

/// Whether the interface is in English.
bool isEnglishUi(BuildContext context) => Localizations.localeOf(context).languageCode == 'en';

/// The value of [field] for display: approved English in the English
/// interface when it exists, otherwise the verbatim Arabic source (or
/// "Not provided"). Nothing is ever translated or altered here.
class ArtifactFieldValue extends StatelessWidget {
  const ArtifactFieldValue({super.key, required this.artifact, required this.field, this.style});

  final Artifact artifact;
  final ArtifactField field;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final String? english = artifact.english[field];
    if (isEnglishUi(context) && english != null) return Text(english, style: style);
    return FieldValueText(artifact.source[field], style: style);
  }
}

/// The information side of the artifact page: eyebrow, the name exactly as
/// written, the actions (favorite, share, compare, fullscreen gallery,
/// reading mode), the English notice, the catalogue table and the catalogue
/// reference.
///
/// [showActions] and [showCatalogue] let a layout move those parts
/// elsewhere (the cinematic layout floats the actions over its stage; the
/// gallery layout shows the catalogue below the image). [nameStyle]
/// overrides the size of the name.
class ArtifactInfo extends StatelessWidget {
  const ArtifactInfo({
    super.key,
    required this.artifact,
    required this.collection,
    this.showActions = true,
    this.showCatalogue = true,
    this.nameStyle,
  });

  final Artifact artifact;

  /// Null while the collection is still loading (the page shows the
  /// artifact it was handed at once).
  final MuseumCollection? collection;
  final bool showActions;
  final bool showCatalogue;
  final TextStyle? nameStyle;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WindowClass window = WindowClass.of(context);
    final MuseumCategory? category = collection?.categoryById(artifact.categoryId);
    final bool needsNotice =
        isEnglishUi(context) &&
        ArtifactField.values.any((field) => artifact.source.has(field) && !artifact.hasEnglish(field));

    final TextStyle? nameStyle =
        this.nameStyle ??
        switch (window) {
          WindowClass.mobile => theme.textTheme.displaySmall,
          WindowClass.tablet => theme.textTheme.displayMedium,
          _ => theme.textTheme.displayMedium,
        };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.smd,
          runSpacing: AppSpacing.sm,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(width: 28, height: 1, color: colors.accentGold),
                const SizedBox(width: AppSpacing.smd),
                Flexible(
                  child: Text(
                    [Bidi.isolateLtr(artifact.id), if (category != null) l10n.categoryName(category)].join('  ·  '),
                    key: const ValueKey('artifact-eyebrow'),
                    style: AppTypography.eyebrow(context),
                  ),
                ),
              ],
            ),
            if (category != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  border: Border.all(color: colors.hairline),
                ),
                child: Text(
                  l10n.proposedCategory,
                  style: theme.textTheme.labelSmall?.copyWith(color: colors.mutedText),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Semantics(
          header: true,
          child: SourceText(
            artifact.nameAr,
            key: const ValueKey('artifact-name'),
            display: true,
            style: nameStyle == null ? null : AppTypography.withWeight(nameStyle, FontWeight.w700),
          ),
        ),
        if (showActions) ...[const SizedBox(height: AppSpacing.lg), ArtifactActions(artifact: artifact)],
        if (needsNotice) ...[const SizedBox(height: AppSpacing.lg), const EnglishNotice(detailed: true)],
        if (showCatalogue) ...[
          SizedBox(height: window.isMobile ? AppSpacing.xl : AppSpacing.xxl),
          ArtifactCatalogue(artifact: artifact),
        ],
      ],
    );
  }
}

/// The catalogue block: the details table, the catalogue reference and the
/// QR panel.
class ArtifactCatalogue extends StatelessWidget {
  const ArtifactCatalogue({super.key, required this.artifact});

  final Artifact artifact;

  @override
  Widget build(BuildContext context) {
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      key: const ValueKey('artifact-catalogue'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.artifactDetailsTitle, style: AppTypography.eyebrow(context, color: colors.mutedText)),
        ),
        const SizedBox(height: AppSpacing.smd),
        ArtifactDetailsTable(artifact: artifact),
        const SizedBox(height: AppSpacing.lg),
        ArtifactCatalogueReference(artifact: artifact),
        const SizedBox(height: AppSpacing.lg),
        ArtifactQrPanel(artifact: artifact),
      ],
    );
  }
}

/// The artifact's actions: favorite, share, compare, the fullscreen gallery
/// and reading mode. [compact] shows round icon buttons (the floating bar
/// of the cinematic layout); otherwise labelled buttons.
///
/// Focus returns to the button that opened the gallery or reading mode
/// when it is closed.
class ArtifactActions extends StatefulWidget {
  const ArtifactActions({super.key, required this.artifact, this.compact = false});

  final Artifact artifact;
  final bool compact;

  @override
  State<ArtifactActions> createState() => _ArtifactActionsState();
}

class _ArtifactActionsState extends State<ArtifactActions> {
  final FocusNode _galleryFocus = FocusNode(debugLabel: 'artifact-open-gallery');
  final FocusNode _readingFocus = FocusNode(debugLabel: 'artifact-open-reading');

  @override
  void dispose() {
    _galleryFocus.dispose();
    _readingFocus.dispose();
    super.dispose();
  }

  Future<void> _open(Future<void> Function() open, FocusNode focus) async {
    await open();
    if (mounted && focus.context != null && focus.canRequestFocus) focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Artifact artifact = widget.artifact;
    void openGallery() => _open(() => openArtifactGallery(context, artifact.id), _galleryFocus);
    void openReading() => _open(() => openArtifactReading(context, artifact.id), _readingFocus);

    if (widget.compact) {
      return Semantics(
        container: true,
        label: l10n.artifactActionsLabel,
        child: Wrap(
          key: const ValueKey('artifact-actions'),
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          alignment: WrapAlignment.center,
          children: [
            // Icon buttons have no focus node of their own: the closed
            // route's focus scope hands focus back to them.
            GlassIconButton(
              key: const ValueKey('artifact-open-gallery'),
              icon: Icons.fullscreen,
              tooltip: l10n.artifactViewFullscreen,
              glass: false,
              onPressed: () => openArtifactGallery(context, artifact.id),
            ),
            GlassIconButton(
              key: const ValueKey('artifact-open-reading'),
              icon: Icons.chrome_reader_mode_outlined,
              tooltip: l10n.artifactOpenReading,
              glass: false,
              onPressed: () => openArtifactReading(context, artifact.id),
            ),
            CompareToggleButton(artifact: artifact, glass: false),
            FavoriteButton(artifactId: artifact.id, glass: false),
            ShareArtifactButton(artifact: artifact, labelled: false),
          ],
        ),
      );
    }
    return Semantics(
      container: true,
      label: l10n.artifactActionsLabel,
      child: Wrap(
        key: const ValueKey('artifact-actions'),
        spacing: AppSpacing.smd,
        runSpacing: AppSpacing.smd,
        children: [
          FavoriteButton(artifactId: artifact.id, labelled: true),
          ShareArtifactButton(artifact: artifact),
          CompareToggleButton(artifact: artifact, labelled: true),
          GlassButton(
            key: const ValueKey('artifact-open-gallery'),
            label: l10n.artifactViewFullscreen,
            icon: Icons.fullscreen,
            variant: GlassButtonVariant.secondary,
            focusNode: _galleryFocus,
            onPressed: openGallery,
          ),
          GlassButton(
            key: const ValueKey('artifact-open-reading'),
            label: l10n.artifactOpenReading,
            icon: Icons.chrome_reader_mode_outlined,
            variant: GlassButtonVariant.secondary,
            focusNode: _readingFocus,
            onPressed: openReading,
          ),
        ],
      ),
    );
  }
}

/// Shares (or copies) the artifact's permanent link and confirms.
class ShareArtifactButton extends ConsumerWidget {
  const ShareArtifactButton({super.key, required this.artifact, this.labelled = true});

  final Artifact artifact;
  final bool labelled;

  Future<void> _share(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(context);
    final String url = ref.read(artifactPermanentUrlProvider(artifact.id));
    final ShareOutcome outcome = await ref.read(shareLinkServiceProvider).share(url: url, title: artifact.nameAr);
    final String? message = switch (outcome) {
      ShareOutcome.shared => l10n.artifactLinkShared,
      ShareOutcome.copied => l10n.artifactLinkCopied,
      ShareOutcome.failed => l10n.artifactShareFailed,
      ShareOutcome.cancelled => null,
    };
    if (message == null) return;
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 2)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!labelled) {
      return GlassIconButton(
        key: const ValueKey('artifact-share'),
        icon: Icons.share_outlined,
        tooltip: AppLocalizations.of(context).artifactShare,
        glass: false,
        onPressed: () => _share(context, ref),
      );
    }
    return GlassButton(
      key: const ValueKey('artifact-share'),
      label: AppLocalizations.of(context).artifactShare,
      icon: Icons.share_outlined,
      variant: GlassButtonVariant.secondary,
      onPressed: () => _share(context, ref),
    );
  }
}

/// The catalogue fields (ArtifactField.detailFields) in a glass table. The
/// labels are the PDF's; the values are verbatim.
class ArtifactDetailsTable extends StatelessWidget {
  const ArtifactDetailsTable({super.key, required this.artifact});

  final Artifact artifact;

  @override
  Widget build(BuildContext context) {
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    const List<ArtifactField> fields = ArtifactField.detailFields;
    return GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < fields.length; i++) ...[
            if (i > 0) Container(height: 1, color: colors.hairline),
            _DetailRow(
              key: ValueKey('artifact-field-${fields[i].key}'),
              label: l10n.fieldLabel(fields[i]),
              value: ArtifactFieldValue(
                artifact: artifact,
                field: fields[i],
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({super.key, required this.label, required this.value});

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final bool mobile = WindowClass.of(context).isMobile;
    final Widget labelText = Text(
      label,
      style: AppTypography.withWeight(theme.textTheme.labelLarge!, FontWeight.w600).copyWith(color: colors.mutedText),
    );
    return MergeSemantics(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: mobile ? AppSpacing.md : AppSpacing.lg, vertical: AppSpacing.smd + 2),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 420) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  labelText,
                  const SizedBox(height: AppSpacing.xxs),
                  value,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: constraints.maxWidth * 0.4,
                  child: Padding(padding: const EdgeInsets.only(top: 3), child: labelText),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: value),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// "Catalogue reference": the permanent ID and the PDF page.
class ArtifactCatalogueReference extends StatelessWidget {
  const ArtifactCatalogueReference({super.key, required this.artifact});

  final Artifact artifact;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.menu_book_outlined, size: 20, color: colors.accentGold),
          const SizedBox(width: AppSpacing.smd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.artifactCatalogueReference, style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.artifactCatalogueReferenceBody(Bidi.isolateLtr(artifact.id), '${artifact.pdfPage}'),
                  key: const ValueKey('artifact-catalogue-reference'),
                  style: AppTypography.tabular(theme.textTheme.bodySmall!).copyWith(color: colors.mutedText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The artifact's permanent address as a QR code (the target of museum
/// labels), with the address itself and an honest note that the code uses
/// the site's current (preview) address until the site has its own domain.
class ArtifactQrPanel extends ConsumerWidget {
  const ArtifactQrPanel({super.key, required this.artifact});

  final Artifact artifact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String url = ref.watch(artifactPermanentUrlProvider(artifact.id));
    final Widget code = ArtifactQrCode(
      key: const ValueKey('artifact-qr-code'),
      data: url,
      semanticLabel: l10n.artifactQrSemantics(url),
    );
    final Widget text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(header: true, child: Text(l10n.artifactQrTitle, style: theme.textTheme.titleSmall)),
        const SizedBox(height: AppSpacing.xs),
        Text(l10n.artifactQrBody, style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText)),
        const SizedBox(height: AppSpacing.smd),
        // The address is always left to right, also in the Arabic interface.
        Directionality(
          textDirection: TextDirection.ltr,
          child: SelectableText(
            url,
            key: const ValueKey('artifact-permanent-url'),
            style: AppTypography.tabular(theme.textTheme.labelMedium!).copyWith(color: theme.colorScheme.onSurface),
          ),
        ),
        const SizedBox(height: AppSpacing.smd),
        Text(
          l10n.artifactQrPreviewNote,
          key: const ValueKey('artifact-qr-preview-note'),
          style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText, fontStyle: FontStyle.italic),
        ),
      ],
    );
    return GlassCard(
      key: const ValueKey('artifact-qr-panel'),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 380) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                text,
                const SizedBox(height: AppSpacing.md),
                Center(child: code),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: text),
              const SizedBox(width: AppSpacing.lg),
              code,
            ],
          );
        },
      ),
    );
  }
}
