import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/bidi.dart';
import '../../../../core/utils/contrast.dart';
import '../../../../localization/generated/app_localizations.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../theme/app_typography.dart';
import '../../../../theme/museum_colors.dart';

/// The short name of a WCAG rating: "AAA", "AA" (standard level names,
/// the same in both languages), "AA large" or "Below AA".
String contrastRatingLabel(AppLocalizations l10n, ContrastRating rating) => switch (rating) {
      ContrastRating.aaa => 'AAA',
      ContrastRating.aa => 'AA',
      ContrastRating.aaLarge => l10n.contrastLargeOnly,
      ContrastRating.fail => l10n.contrastFail,
    };

/// What a screen reader says for [ratio]: "Contrast 13.84 to 1, AAA".
String contrastSpokenLabel(AppLocalizations l10n, double ratio) =>
    l10n.contrastRatioSpoken(formatContrastValue(ratio), contrastRatingLabel(l10n, ratingFor(ratio)));

/// A small pill with the WCAG rating of [ratio] (and the ratio itself when
/// [showRatio] is true).
///
/// By default it is drawn in the theme's status colours with an icon, so the
/// rating never depends on colour alone. With [foreground] it is drawn in
/// that colour instead: palette swatches use the measured text colour, so
/// the chip itself is the sample of the pair it rates.
class ContrastRatingChip extends StatelessWidget {
  const ContrastRatingChip({super.key, required this.ratio, this.showRatio = false, this.foreground});

  final double ratio;
  final bool showRatio;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors museum = MuseumColors.of(context);
    final ContrastRating rating = ratingFor(ratio);
    final Color color = foreground ??
        switch (rating) {
          ContrastRating.aaa || ContrastRating.aa => museum.success,
          ContrastRating.aaLarge => museum.warning,
          ContrastRating.fail => theme.colorScheme.error,
        };
    final IconData icon = switch (rating) {
      ContrastRating.aaa || ContrastRating.aa => Icons.check_circle_outline,
      ContrastRating.aaLarge => Icons.text_fields,
      ContrastRating.fail => Icons.error_outline,
    };
    final TextStyle style = AppTypography.tabular(
      AppTypography.withWeight(theme.textTheme.labelMedium!, FontWeight.w600).copyWith(color: color, height: 1.2),
    );
    final String label = contrastRatingLabel(l10n, rating);

    return Semantics(
      container: true,
      label: contrastSpokenLabel(l10n, ratio),
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: foreground == null ? color.withValues(alpha: 0.10) : null,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          border: Border.all(color: color.withValues(alpha: foreground == null ? 0.45 : 0.7)),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.sm, AppSpacing.xs, AppSpacing.smd, AppSpacing.xs),
          // One rich text (not a Row) so the chip works in bounded and
          // unbounded slots alike and wraps instead of overflowing.
          child: Text.rich(
            TextSpan(
              children: [
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
                    child: Icon(icon, size: 16, color: color),
                  ),
                ),
                TextSpan(text: showRatio ? '$label · ${Bidi.isolateLtr(formatContrastRatio(ratio))}' : label),
              ],
            ),
            style: style,
          ),
        ),
      ),
    );
  }
}
