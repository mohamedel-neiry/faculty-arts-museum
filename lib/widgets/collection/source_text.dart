import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../theme/app_typography.dart';
import '../../theme/museum_colors.dart';

/// Verbatim Arabic catalogue text (spec R1).
///
/// It is always laid out right-to-left in an Arabic font, also inside the
/// English interface, so the PDF's mixed Arabic/Latin order
/// (`2435 – 2429 قبل الميلاد`) is kept. The string is never altered.
class SourceText extends StatelessWidget {
  const SourceText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
    this.display = false,
    this.textAlign,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  /// Uses the Arabic display face (Cairo) instead of the text face.
  final bool display;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final TextStyle base = style ?? DefaultTextStyle.of(context).style;
    final bool englishUi = Directionality.of(context) == TextDirection.ltr;
    final Widget paragraph = Text(
      text,
      textDirection: TextDirection.rtl,
      textAlign: textAlign ?? TextAlign.start,
      maxLines: maxLines,
      overflow: overflow,
      locale: const Locale('ar'),
      style: base.copyWith(
        fontFamily: display ? AppFontFamilies.cairo : AppFontFamilies.ibmPlexSansArabic,
        fontFamilyFallback: const [AppFontFamilies.inter],
        height: display ? 1.45 : 1.7,
      ),
    );
    if (!englishUi || textAlign != null) return paragraph;
    // In the English interface the block sits on the reading side (left),
    // shrink-wrapped to its longest line, while each line stays
    // right-aligned Arabic: no ragged edge where Arabic lines begin.
    return Align(alignment: AlignmentDirectional.topStart, heightFactor: 1, child: paragraph);
  }
}

/// The value of an optional source field: the verbatim text, or the
/// localised "Not provided" in muted italics (nothing is guessed, spec R2).
class FieldValueText extends StatelessWidget {
  const FieldValueText(this.value, {super.key, this.style, this.maxLines, this.overflow});

  final String? value;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final String? text = value;
    if (text == null || text.trim().isEmpty) {
      final TextStyle base = style ?? DefaultTextStyle.of(context).style;
      return Text(
        AppLocalizations.of(context).notProvided,
        style: base.copyWith(color: MuseumColors.of(context).mutedText, fontStyle: FontStyle.italic),
      );
    }
    return SourceText(text, style: style, maxLines: maxLines, overflow: overflow);
  }
}
