import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/bidi.dart';
import '../../../../core/utils/contrast.dart';
import '../../../../localization/generated/app_localizations.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../theme/app_typography.dart';
import '../../../../theme/glass_theme.dart';
import '../../../../theme/museum_colors.dart';
import '../../../../widgets/common/section_card.dart';
import 'contrast_rating_chip.dart';

/// An opaque colour that text can sit on, with the theme roles that make it.
@immutable
class ContrastBackground {
  const ContrastBackground(this.token, this.color);

  /// Theme role names, shown for designers (e.g. "surface + backdrop.lightPool").
  final String token;

  /// Opaque, as it appears on screen (translucent layers composited).
  final Color color;
}

/// A text colour measured against every realistic colour behind it.
///
/// Pages are transparent over the gallery backdrop, whose pools of light
/// tint the wall away from the flat surface colour. A pair is therefore
/// measured on each of its [backgrounds] and reports the lowest ratio,
/// never the most flattering one.
@immutable
class ContrastPair {
  ContrastPair({
    required this.label,
    required this.foregroundToken,
    required Color foreground,
    required List<ContrastBackground> backgrounds,
  })  : assert(backgrounds.isNotEmpty, 'a pair needs at least one background'),
        _foreground = foreground,
        worst = _lowest(foreground, backgrounds),
        backgrounds = List.unmodifiable(backgrounds);

  final String label;

  /// Theme role name of the text colour, shown for designers (e.g. "onSurface").
  final String foregroundToken;

  /// Every background the pair is measured on.
  final List<ContrastBackground> backgrounds;

  /// The background with the lowest ratio: the one shown and reported.
  final ContrastBackground worst;

  /// The text colour as given (it may be translucent).
  final Color _foreground;

  /// Theme role names of [worst].
  String get backgroundToken => worst.token;

  /// The colour of [worst].
  Color get background => worst.color;

  /// The text colour as it appears on [background].
  Color get foreground => compositeOver(_foreground, worst.color);

  /// The lowest ratio over all [backgrounds].
  double get ratio => ratioOn(worst);

  /// The ratio on one [background].
  double ratioOn(ContrastBackground background) =>
      contrastRatio(compositeOver(_foreground, background.color), background.color);

  static ContrastBackground _lowest(Color foreground, List<ContrastBackground> backgrounds) {
    ContrastBackground lowest = backgrounds.first;
    double lowestRatio = double.infinity;
    for (final ContrastBackground background in backgrounds) {
      final double ratio = contrastRatio(compositeOver(foreground, background.color), background.color);
      if (ratio < lowestRatio) {
        lowest = background;
        lowestRatio = ratio;
      }
    }
    return lowest;
  }

  /// The page colours text can sit on in [theme]: the flat surface, the
  /// surface under the peak of the main pool of light (the top of the
  /// window, where the backdrop's wall colour is the surface) and the
  /// bottom wall under the peak of the second pool.
  static List<ContrastBackground> pageBackgrounds(ThemeData theme) {
    final Color surface = theme.colorScheme.surface;
    final MuseumBackdropColors backdrop = theme.extension<GlassTheme>()!.backdrop;
    return [
      ContrastBackground('surface', surface),
      ContrastBackground('surface + backdrop.lightPool', compositeOver(backdrop.lightPool, surface)),
      ContrastBackground('backdrop.bottom + secondaryPool', compositeOver(backdrop.secondaryPool, backdrop.bottom)),
    ];
  }

  /// Regular glass over each of the [pageBackgrounds], both as its plain fill
  /// and at its top edge, where the sheen lies over the fill (and where card
  /// eyebrows sit). The fill is the one actually painted (the near-opaque
  /// one when transparency is reduced). Blur only averages the colours
  /// behind the glass, so it never takes the backdrop beyond the extremes
  /// measured here.
  static List<ContrastBackground> glassBackgrounds(ThemeData theme) {
    final GlassTheme glass = theme.extension<GlassTheme>()!;
    final Color fill = glass.fillFor(GlassLevel.regular);
    final Color sheened = Color.alphaBlend(glass.sheen, fill);
    return [
      for (final ContrastBackground page in pageBackgrounds(theme)) ...[
        ContrastBackground('glass.regular / ${page.token}', compositeOver(fill, page.color)),
        ContrastBackground('glass.regular + sheen / ${page.token}', compositeOver(sheened, page.color)),
      ],
    ];
  }

  /// The pairs the interface relies on, measured in [theme].
  static List<ContrastPair> of(ThemeData theme, AppLocalizations l10n) {
    final ColorScheme scheme = theme.colorScheme;
    final MuseumColors museum = theme.extension<MuseumColors>()!;
    final List<ContrastBackground> page = pageBackgrounds(theme);
    final List<ContrastBackground> glass = glassBackgrounds(theme);
    // The button fill is opaque, so the backdrop never shows through it.
    final List<ContrastBackground> button = [
      ContrastBackground('primary', compositeOver(scheme.primary, scheme.surface)),
    ];

    ContrastPair pair(String label, String token, Color foreground, List<ContrastBackground> backgrounds) =>
        ContrastPair(label: label, foregroundToken: token, foreground: foreground, backgrounds: backgrounds);

    return [
      pair(l10n.contrastBodyText, 'onSurface', scheme.onSurface, page),
      pair(l10n.contrastMutedText, 'mutedText', museum.mutedText, page),
      pair(l10n.contrastAccent, 'accentGold', museum.accentGold, page),
      pair(l10n.contrastPrimaryButton, 'onPrimary', scheme.onPrimary, button),
      pair(l10n.contrastGlassText, 'onSurface', scheme.onSurface, glass),
      pair(l10n.contrastMutedGlass, 'mutedText', museum.mutedText, glass),
      pair(l10n.contrastAccentGlass, 'accentGold', museum.accentGold, glass),
    ];
  }
}

/// Live WCAG contrast of the active theme's key colour pairs. It is computed
/// on every build, so it follows theme changes (including the cross-fade),
/// and a failing pair is shown as failing.
class LiveContrastBlock extends StatelessWidget {
  const LiveContrastBlock({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors museum = MuseumColors.of(context);
    final List<ContrastPair> pairs = ContrastPair.of(theme, l10n);
    final int passed = pairs.where((pair) => ratingFor(pair.ratio).passesNormalText).length;
    final bool allPass = passed == pairs.length;

    return SectionCard(
      eyebrow: l10n.dsContrastEyebrow,
      title: l10n.dsContrastTitle,
      subtitle: l10n.dsContrastIntro,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.dsContrastWorstCase,
            key: const ValueKey('contrast-worst-case-note'),
            style: theme.textTheme.bodyMedium?.copyWith(color: museum.mutedText),
          ),
          const SizedBox(height: AppSpacing.lg),
          for (int i = 0; i < pairs.length; i++) ...[
            if (i > 0) Divider(height: AppSpacing.lg, color: museum.hairline),
            _ContrastRow(key: ValueKey('contrast-row-$i'), pair: pairs[i]),
          ],
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                allPass ? Icons.verified_outlined : Icons.error_outline,
                size: 20,
                color: allPass ? museum.success : theme.colorScheme.error,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l10n.contrastSummary(passed, pairs.length),
                  key: const ValueKey('contrast-summary'),
                  style: theme.textTheme.bodyMedium?.copyWith(color: museum.mutedText),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ContrastRow extends StatelessWidget {
  const _ContrastRow({super.key, required this.pair});

  final ContrastPair pair;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final MuseumColors museum = MuseumColors.of(context);
    final double ratio = pair.ratio;

    return MergeSemantics(
      child: Row(
        children: [
          ExcludeSemantics(
            child: Container(
              width: AppTargets.minTouch,
              height: AppTargets.minTouch,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: pair.background,
                borderRadius: BorderRadius.circular(AppRadii.smd),
                border: Border.all(color: museum.hairline),
              ),
              child: Text(
                l10n.contrastSampleGlyph,
                style: AppTypography.withWeight(text.titleMedium!, FontWeight.w600).copyWith(
                  color: pair.foreground,
                  height: 1.1,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pair.label, style: text.bodyLarge),
                ExcludeSemantics(
                  child: Text(
                    Bidi.isolateLtr('${pair.foregroundToken} / ${pair.backgroundToken}'),
                    style: text.labelSmall?.copyWith(color: museum.mutedText),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.smd),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ExcludeSemantics(
                child: Text(
                  Bidi.isolateLtr(formatContrastRatio(ratio)),
                  style: AppTypography.tabular(AppTypography.withWeight(text.titleMedium!, FontWeight.w600)),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              ContrastRatingChip(ratio: ratio),
            ],
          ),
        ],
      ),
    );
  }
}
