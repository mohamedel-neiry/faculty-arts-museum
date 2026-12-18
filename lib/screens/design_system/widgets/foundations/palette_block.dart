import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/bidi.dart';
import '../../../../core/utils/contrast.dart';
import '../../../../localization/generated/app_localizations.dart';
import '../../../../theme/app_palette.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../theme/app_typography.dart';
import '../../../../theme/glass_theme.dart';
import '../../../../theme/museum_colors.dart';
import '../../../../widgets/common/section_card.dart';
import '../../../../widgets/glass/glass_card.dart';
import '../ds_page.dart';
import 'contrast_rating_chip.dart';

/// One colour of the owner's identity palette, with its name and role.
@immutable
class PaletteEntry {
  const PaletteEntry({required this.color, required this.name, required this.role});

  final Color color;
  final String name;
  final String role;

  String get hex => hexOf(color);

  /// The two text colours the design system writes on palette colours.
  static const List<Color> textCandidates = [AppPalette.museumIvory, AppPalette.darkGreen];

  /// Whichever of [textCandidates] contrasts more with [color].
  Color get bestText {
    Color best = textCandidates.first;
    for (final Color candidate in textCandidates.skip(1)) {
      if (contrastRatio(candidate, color) > contrastRatio(best, color)) best = candidate;
    }
    return best;
  }

  double get bestRatio => contrastRatio(bestText, color);

  /// The six identity colours (MASTER_PROJECT_SPECIFICATION.md §10).
  static List<PaletteEntry> identity(AppLocalizations l10n) => [
        PaletteEntry(color: AppPalette.deepMuseumGreen, name: l10n.colorDeepGreen, role: l10n.colorDeepGreenRole),
        PaletteEntry(color: AppPalette.darkGreen, name: l10n.colorDarkGreen, role: l10n.colorDarkGreenRole),
        PaletteEntry(color: AppPalette.mutedGold, name: l10n.colorGold, role: l10n.colorGoldRole),
        PaletteEntry(color: AppPalette.warmBeige, name: l10n.colorSand, role: l10n.colorSandRole),
        PaletteEntry(color: AppPalette.museumIvory, name: l10n.colorIvory, role: l10n.colorIvoryRole),
        PaletteEntry(color: AppPalette.historicalBrown, name: l10n.colorBrown, role: l10n.colorBrownRole),
      ];
}

/// The identity palette: six swatches. Selecting one (pointer, touch,
/// Enter or Space) copies its hex code.
class PaletteBlock extends StatelessWidget {
  const PaletteBlock({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SectionCard(
      eyebrow: l10n.dsPaletteEyebrow,
      title: l10n.dsPaletteTitle,
      subtitle: l10n.dsPaletteHint,
      child: DsGrid(
        minChildWidth: 260,
        children: [
          for (final PaletteEntry entry in PaletteEntry.identity(l10n)) PaletteSwatch(entry: entry),
        ],
      ),
    );
  }
}

/// A selectable colour swatch.
class PaletteSwatch extends StatelessWidget {
  const PaletteSwatch({super.key, required this.entry});

  final PaletteEntry entry;

  Future<void> _copy(BuildContext context) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final String hex = entry.hex;
    bool copied = true;
    try {
      await Clipboard.setData(ClipboardData(text: hex));
    } on PlatformException {
      copied = false;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            copied ? l10n.copiedValue(Bidi.isolateLtr(hex)) : l10n.paletteCopyFailed(Bidi.isolateLtr(hex)),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final MuseumColors museum = MuseumColors.of(context);
    final String hex = entry.hex;

    return GlassCard(
      key: ValueKey('swatch-${hex.substring(1)}'),
      level: GlassLevel.subtle,
      padding: const EdgeInsets.all(AppSpacing.smd),
      semanticLabel: '${entry.name}, $hex. ${entry.role}. ${contrastSpokenLabel(l10n, entry.bestRatio)}',
      onTap: () => _copy(context),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: 104),
              padding: const EdgeInsets.all(AppSpacing.smd),
              alignment: AlignmentDirectional.topStart,
              decoration: BoxDecoration(
                // The palette itself is the subject here: raw identity colours.
                color: entry.color,
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(color: museum.hairline),
              ),
              // Drawn in the measured text colour: the badge is the sample.
              child: ContrastRatingChip(ratio: entry.bestRatio, foreground: entry.bestText, showRatio: true),
            ),
            const SizedBox(height: AppSpacing.smd),
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(entry.name, style: AppTypography.withWeight(text.titleSmall!, FontWeight.w700)),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        Bidi.isolateLtr(hex),
                        style: AppTypography.tabular(text.labelLarge!.copyWith(color: museum.mutedText)),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(entry.role, style: text.bodySmall?.copyWith(color: museum.mutedText)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
