import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/bidi.dart';
import '../../../../localization/generated/app_localizations.dart';
import '../../../../models/app_settings.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../theme/app_typography.dart';
import '../../../../theme/museum_colors.dart';
import '../../../../widgets/common/section_card.dart';
import '../../../foundation/rendering_samples.dart';
import '../ds_page.dart';

/// Display names of the bundled font families.
const Map<String, String> _fontNames = {
  AppFontFamilies.cairo: 'Cairo',
  AppFontFamilies.ibmPlexSansArabic: 'IBM Plex Sans Arabic',
  AppFontFamilies.inter: 'Inter',
  AppFontFamilies.manrope: 'Manrope',
};

String _fontName(TextStyle style) => _fontNames[style.fontFamily] ?? style.fontFamily ?? '';

/// One role of the type scale, shown in both languages.
@immutable
class _TypeRole {
  const _TypeRole({required this.name, required this.token, required this.style, required this.sample});

  final String name;

  /// The [TextTheme] property, e.g. "displaySmall".
  final String token;
  final TextStyle? Function(TextTheme theme) style;
  final String Function(AppLocalizations l10n) sample;
}

/// The type scale in Arabic and Latin (each script in its own direction and
/// font pair), followed by verbatim Arabic strings from the artifact data
/// that check diacritics and mixed-direction text.
class TypographyBlock extends StatelessWidget {
  const TypographyBlock({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors museum = MuseumColors.of(context);
    final AppLanguage language = AppLanguage.fromCode(Localizations.localeOf(context).languageCode);
    final AppLanguage other = language == AppLanguage.arabic ? AppLanguage.english : AppLanguage.arabic;

    final List<_TypeRole> roles = [
      _TypeRole(name: l10n.typeRoleDisplay, token: 'displaySmall', style: (t) => t.displaySmall, sample: (l) => l.appTitle),
      _TypeRole(
        name: l10n.typeRoleHeadline,
        token: 'headlineMedium',
        style: (t) => t.headlineMedium,
        sample: (l) => l.typeSampleHeadline,
      ),
      _TypeRole(name: l10n.typeRoleTitle, token: 'titleLarge', style: (t) => t.titleLarge, sample: (l) => l.typeSampleTitle),
      _TypeRole(name: l10n.typeRoleBody, token: 'bodyLarge', style: (t) => t.bodyLarge, sample: (l) => l.typeSampleBody),
      _TypeRole(
        name: l10n.typeRoleLabel,
        token: 'labelMedium',
        style: (t) => t.labelMedium,
        sample: (l) => l.typeSampleCaption,
      ),
    ];

    final TextTheme arabic = AppTypography.textTheme(AppLanguage.arabic);
    final TextTheme english = AppTypography.textTheme(AppLanguage.english);

    return SectionCard(
      eyebrow: l10n.dsTypeEyebrow,
      title: l10n.dsTypeTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            children: [
              _FontPair(label: l10n.typeFontsHeadings, arabic: arabic.displaySmall!, english: english.displaySmall!),
              _FontPair(label: l10n.typeFontsText, arabic: arabic.bodyLarge!, english: english.bodyLarge!),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (final _TypeRole role in roles) ...[
            Divider(height: AppSpacing.xl, color: museum.hairline),
            _TypeRoleRow(role: role, primary: language, secondary: other),
          ],
          Divider(height: AppSpacing.xxl, color: museum.hairline),
          DsLabel(l10n.typeDiacriticsTitle),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.smd,
            runSpacing: AppSpacing.smd,
            children: [
              for (final RenderingSample sample in renderingSamples) _DiacriticsSample(sample: sample),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.renderingSamplesNote,
            style: theme.textTheme.bodySmall?.copyWith(color: museum.mutedText),
          ),
        ],
      ),
    );
  }
}

class _FontPair extends StatelessWidget {
  const _FontPair({required this.label, required this.arabic, required this.english});

  final String label;
  final TextStyle arabic;
  final TextStyle english;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$label: ', style: TextStyle(color: MuseumColors.of(context).mutedText)),
          TextSpan(
            text: '${_fontName(arabic)} / ${_fontName(english)}',
            style: AppTypography.withWeight(text.labelLarge!, FontWeight.w600),
          ),
        ],
      ),
      style: text.labelLarge,
    );
  }
}

class _TypeRoleRow extends StatelessWidget {
  const _TypeRoleRow({required this.role, required this.primary, required this.secondary});

  final _TypeRole role;
  final AppLanguage primary;
  final AppLanguage secondary;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors museum = MuseumColors.of(context);
    final TextStyle activeStyle = role.style(theme.textTheme)!;
    final TextStyle caption = theme.textTheme.labelMedium!.copyWith(color: museum.mutedText);
    final TextStyle primaryStyle = role.style(AppTypography.textTheme(primary))!;
    final TextStyle secondaryStyle = role.style(AppTypography.textTheme(secondary))!;
    final TextStyle arabicStyle = primary == AppLanguage.arabic ? primaryStyle : secondaryStyle;
    final TextStyle englishStyle = primary == AppLanguage.english ? primaryStyle : secondaryStyle;

    final Widget meta = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(role.name, style: AppTypography.withWeight(theme.textTheme.labelLarge!, FontWeight.w600)),
        ),
        Text(Bidi.isolateLtr(role.token), style: caption),
        Text(
          l10n.typeRoleSpec((activeStyle.fontSize ?? 0).round(), (activeStyle.fontWeight ?? FontWeight.w400).value),
          style: AppTypography.tabular(caption),
        ),
        Text('${_fontName(arabicStyle)} / ${_fontName(englishStyle)}', style: caption),
      ],
    );

    final Widget samples = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Specimen(language: primary, style: primaryStyle.copyWith(color: theme.colorScheme.onSurface), sample: role.sample),
        const SizedBox(height: AppSpacing.xs),
        _Specimen(language: secondary, style: secondaryStyle.copyWith(color: museum.mutedText), sample: role.sample),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 560) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [meta, const SizedBox(height: AppSpacing.smd), samples],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: samples),
            const SizedBox(width: AppSpacing.lg),
            SizedBox(width: 200, child: meta),
          ],
        );
      },
    );
  }
}

/// A sample string in [language], laid out in that language's direction.
class _Specimen extends StatelessWidget {
  const _Specimen({required this.language, required this.style, required this.sample});

  final AppLanguage language;
  final TextStyle style;
  final String Function(AppLocalizations l10n) sample;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: language.isRightToLeft ? TextDirection.rtl : TextDirection.ltr,
      child: Text(
        sample(lookupAppLocalizations(language.locale)),
        style: style,
        textAlign: TextAlign.start,
        locale: language.locale,
      ),
    );
  }
}

/// A verbatim Arabic string from the artifact data, always right-to-left.
class _DiacriticsSample extends StatelessWidget {
  const _DiacriticsSample({required this.sample});

  final RenderingSample sample;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors museum = MuseumColors.of(context);
    final TextStyle style = AppTypography.textTheme(AppLanguage.arabic).headlineSmall!.copyWith(
          color: theme.colorScheme.onSurface,
        );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: museum.hairline),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.md, AppSpacing.smd, AppSpacing.md, AppSpacing.smd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              sample.text,
              style: style,
              textDirection: TextDirection.rtl,
              locale: AppLanguage.arabic.locale,
            ),
            Text(
              l10n.sampleSource(Bidi.isolateLtr('${sample.workingId} · ${sample.field}')),
              style: theme.textTheme.labelSmall?.copyWith(color: museum.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}
