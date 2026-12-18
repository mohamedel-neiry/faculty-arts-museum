import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/bidi.dart';
import '../../localization/collection_labels.dart';
import '../../localization/generated/app_localizations.dart';
import '../../localization/preference_labels.dart';
import '../../models/app_settings.dart';
import '../../models/artifact.dart';
import '../../models/museum_collection.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_typography.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import '../../widgets/collection/collection_view.dart';
import '../../widgets/collection/source_text.dart';
import '../../widgets/glass/glass_container.dart';
import '../../widgets/glass/glass_icon_button.dart';
import '../../widgets/glass/glass_segmented_control.dart';
import '../artifact/widgets/artifact_info.dart' show isEnglishUi;
import '../artifact/widgets/artifact_page_parts.dart' show ArtifactNotFound, closeArtifactView;

/// Reading mode of an artifact (`/artifacts/ART-0001/read`), outside the
/// public shell: the name and the catalogue description exactly as
/// recorded, in a calm column of comfortable reading width, without the
/// page's other parts.
///
/// The reading settings bar sets the text size
/// ([AppSettings.readingTextScale], on top of the app-wide text size), the
/// line spacing ([AppSettings.readingLineSpacing]) and the interface
/// language; all are saved. The English interface keeps the Arabic source
/// and says that the translation is pending. An artifact without a
/// description says so. Escape closes.
class ReadingModeScreen extends ConsumerWidget {
  const ReadingModeScreen({super.key, required this.artifactId});

  /// Permanent ID from the URL.
  final String artifactId;

  /// How much one press of "smaller" / "larger" changes the reading scale.
  static const double scaleStep = 0.1;

  /// Widest reading column (logical px): about 70 characters of body text.
  static const double columnWidth = 720;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final bool mobile = WindowClass.of(context).isMobile;
    void close() => closeArtifactView(context, artifactId);

    final Widget header = GlassContainer(
      material: GlassMaterial.floating,
      borderRadius: BorderRadius.circular(mobile ? AppRadii.lg : AppRadii.xl),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              GlassIconButton(
                key: const ValueKey('reading-close'),
                icon: Icons.close,
                tooltip: l10n.readingClose,
                glass: false,
                onPressed: close,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.pageReading,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.xs, AppSpacing.xs, AppSpacing.sm),
            child: _ReadingControls(),
          ),
        ],
      ),
    );

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): close},
      child: Focus(
        autofocus: true,
        child: Scaffold(
          key: const ValueKey('reading-mode'),
          body: SafeArea(
            child: CollectionView(
              builder: (context, collection) => CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      mobile ? AppSpacing.smd : AppSpacing.lg,
                      AppSpacing.md,
                      mobile ? AppSpacing.smd : AppSpacing.lg,
                      0,
                    ),
                    sliver: SliverToBoxAdapter(child: _Column(child: header)),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      mobile ? AppSpacing.lg : AppSpacing.xl,
                      mobile ? AppSpacing.xl : AppSpacing.xxxl,
                      mobile ? AppSpacing.lg : AppSpacing.xl,
                      AppSpacing.section,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: _Column(
                        child: _ReadingArticle(artifactId: artifactId, collection: collection),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Centres [child] in the reading column width.
class _Column extends StatelessWidget {
  const _Column({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: ReadingModeScreen.columnWidth),
        child: child,
      ),
    );
  }
}

/// Text size, line spacing and interface language.
class _ReadingControls extends ConsumerWidget {
  const _ReadingControls();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final double scale = ref.watch(settingsProvider.select((s) => s.readingTextScale));
    final ReadingLineSpacing spacing = ref.watch(settingsProvider.select((s) => s.readingLineSpacing));
    final AppLanguage language = ref.watch(settingsProvider.select((s) => s.language));
    final SettingsNotifier settings = ref.read(settingsProvider.notifier);
    // Rounded to the step so repeated presses never drift.
    double stepped(double value) => (value * 100).round() / 100;
    final bool isDefault = (scale - AppSettings.defaultReadingTextScale).abs() < 0.001;

    Widget labelled(String label, Widget control) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs, bottom: AppSpacing.xxs),
          child: Text(label, style: AppTypography.eyebrow(context, color: colors.mutedText)),
        ),
        control,
      ],
    );

    final Widget size = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassIconButton(
          key: const ValueKey('reading-smaller'),
          icon: Icons.text_decrease,
          tooltip: l10n.readingTextSmaller,
          onPressed: scale > AppSettings.minReadingTextScale + 0.001
              ? () => settings.setReadingTextScale(stepped(scale - ReadingModeScreen.scaleStep))
              : null,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 56),
          child: Text(
            l10n.readingTextSizeValue((scale * 100).round()),
            key: const ValueKey('reading-size-value'),
            textAlign: TextAlign.center,
            style: AppTypography.tabular(theme.textTheme.labelLarge!),
          ),
        ),
        GlassIconButton(
          key: const ValueKey('reading-larger'),
          icon: Icons.text_increase,
          tooltip: l10n.readingTextLarger,
          onPressed: scale < AppSettings.maxReadingTextScale - 0.001
              ? () => settings.setReadingTextScale(stepped(scale + ReadingModeScreen.scaleStep))
              : null,
        ),
        const SizedBox(width: AppSpacing.xxs),
        GlassIconButton(
          key: const ValueKey('reading-size-reset'),
          icon: Icons.format_size,
          tooltip: l10n.readingTextSizeReset,
          glass: false,
          onPressed: isDefault ? null : () => settings.setReadingTextScale(AppSettings.defaultReadingTextScale),
        ),
      ],
    );

    return Semantics(
      container: true,
      label: l10n.readingControlsLabel,
      child: Wrap(
        key: const ValueKey('reading-controls'),
        spacing: AppSpacing.lg,
        runSpacing: AppSpacing.md,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          labelled(l10n.readingTextSizeLabel, size),
          labelled(
            l10n.readingLineSpacingLabel,
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: GlassSegmentedControl<ReadingLineSpacing>(
                key: const ValueKey('reading-line-spacing'),
                semanticLabel: l10n.readingLineSpacingLabel,
                segments: [
                  for (final ReadingLineSpacing value in ReadingLineSpacing.values)
                    GlassSegment(value: value, label: l10n.readingLineSpacingName(value)),
                ],
                selected: spacing,
                onChanged: settings.setReadingLineSpacing,
              ),
            ),
          ),
          labelled(
            l10n.readingLanguageLabel,
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 240),
              child: GlassSegmentedControl<AppLanguage>(
                key: const ValueKey('reading-language'),
                semanticLabel: l10n.readingLanguageLabel,
                segments: [
                  GlassSegment(value: AppLanguage.arabic, label: l10n.languageArabic),
                  GlassSegment(value: AppLanguage.english, label: l10n.languageEnglish),
                ],
                selected: language,
                onChanged: settings.setLanguage,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The name and the description, at the reading size and spacing.
class _ReadingArticle extends ConsumerWidget {
  const _ReadingArticle({required this.artifactId, required this.collection});

  final String artifactId;
  final MuseumCollection collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final bool mobile = WindowClass.of(context).isMobile;
    final double scale = ref.watch(settingsProvider.select((s) => s.readingTextScale));
    final ReadingLineSpacing spacing = ref.watch(settingsProvider.select((s) => s.readingLineSpacing));
    final Artifact? artifact = collection.artifactById(artifactId);
    if (artifact == null) return ArtifactNotFound(artifactId: artifactId);

    final MuseumCategory? category = collection.categoryById(artifact.categoryId);
    final String? description = artifact.source[ArtifactField.description];
    final bool hasDescription = description != null && description.trim().isNotEmpty;
    final bool needsNotice = isEnglishUi(context) && !artifact.hasEnglish(ArtifactField.description);
    final TextStyle? body = theme.textTheme.bodyLarge?.copyWith(fontSize: mobile ? 18 : 20, height: spacing.height);

    return MediaQuery(
      // Reading scale on top of the app-wide text size; the controls keep their size.
      data: MediaQuery.of(context).copyWith(textScaler: ReadingTextScaler(MediaQuery.textScalerOf(context), scale)),
      child: Column(
        key: const ValueKey('reading-article'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(width: 28, height: 1, color: colors.accentGold),
              const SizedBox(width: AppSpacing.smd),
              Flexible(
                child: Text(
                  [Bidi.isolateLtr(artifact.id), if (category != null) l10n.categoryName(category)].join('  ·  '),
                  style: AppTypography.eyebrow(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            header: true,
            child: SourceText(
              artifact.nameAr,
              key: const ValueKey('reading-name'),
              display: true,
              style: AppTypography.withWeight(
                (mobile ? theme.textTheme.headlineLarge : theme.textTheme.displaySmall)!,
                FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.readingSourceNote,
            key: const ValueKey('reading-source-note'),
            style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText),
          ),
          if (needsNotice) ...[const SizedBox(height: AppSpacing.lg), const EnglishNotice(detailed: true)],
          const SizedBox(height: AppSpacing.lg),
          Container(height: 1, color: colors.hairline),
          SizedBox(height: mobile ? AppSpacing.lg : AppSpacing.xl),
          if (hasDescription)
            _ReadingDescription(
              key: const ValueKey('reading-description'),
              artifact: artifact,
              source: description,
              style: body,
            )
          else
            Text(
              l10n.readingNoDescription,
              key: const ValueKey('reading-no-description'),
              style: body?.copyWith(color: colors.mutedText, fontStyle: FontStyle.italic),
            ),
        ],
      ),
    );
  }
}

/// The description at the reader's line spacing: the approved English text
/// in the English interface when it exists, otherwise the Arabic source
/// exactly as written (right to left, Arabic text face, like [SourceText],
/// whose fixed line height would override the reader's spacing).
class _ReadingDescription extends StatelessWidget {
  const _ReadingDescription({super.key, required this.artifact, required this.source, required this.style});

  final Artifact artifact;
  final String source;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final String? english = artifact.english[ArtifactField.description];
    if (isEnglishUi(context) && english != null) return Text(english, style: style);
    return Text(
      source,
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.start,
      locale: const Locale('ar'),
      style: (style ?? DefaultTextStyle.of(context).style).copyWith(
        fontFamily: AppFontFamilies.ibmPlexSansArabic,
        fontFamilyFallback: const [AppFontFamilies.inter],
      ),
    );
  }
}

/// [parent] multiplied by [factor] (the reading scale on top of the app-wide
/// text size).
class ReadingTextScaler extends TextScaler {
  const ReadingTextScaler(this.parent, this.factor);

  final TextScaler parent;
  final double factor;

  @override
  double scale(double fontSize) => parent.scale(fontSize) * factor;

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => parent.textScaleFactor * factor;

  @override
  bool operator ==(Object other) => other is ReadingTextScaler && other.parent == parent && other.factor == factor;

  @override
  int get hashCode => Object.hash(parent, factor);
}
