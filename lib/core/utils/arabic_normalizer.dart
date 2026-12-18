/// Normalises text for searching only (spec §8). Stored and displayed text
/// is never changed.
///
/// * removes Arabic diacritics (harakat, tanween, shadda, sukun, superscript
///   alef) and the tatweel;
/// * treats أ إ آ ٱ as ا, ة as ه, ى as ي, ؤ as و and ئ as ي;
/// * converts Arabic-Indic and Eastern Arabic-Indic digits to 0–9;
/// * lower-cases Latin letters and collapses whitespace and punctuation.
abstract final class ArabicNormalizer {
  static final RegExp _diacritics = RegExp('[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]');
  static final RegExp _separators = RegExp('[\\s\u00A0\u200E\u200F\u2066-\u2069\u00AB\u00BB"\u201C\u201D()\\[\\]\u060C,.:;\\-\u2013\u2014_/\\\\]+');

  static String normalize(String input) {
    final StringBuffer out = StringBuffer();
    for (final int rune in input.replaceAll(_diacritics, '').runes) {
      out.write(_mapRune(rune));
    }
    return out.toString().toLowerCase().replaceAll(_separators, ' ').trim();
  }

  static String _mapRune(int rune) {
    switch (rune) {
      case 0x0623: // أ
      case 0x0625: // إ
      case 0x0622: // آ
      case 0x0671: // ٱ
        return 'ا';
      case 0x0629: // ة
        return 'ه';
      case 0x0649: // ى
        return 'ي';
      case 0x0624: // ؤ
        return 'و';
      case 0x0626: // ئ
        return 'ي';
    }
    if (rune >= 0x0660 && rune <= 0x0669) return String.fromCharCode(0x30 + rune - 0x0660);
    if (rune >= 0x06F0 && rune <= 0x06F9) return String.fromCharCode(0x30 + rune - 0x06F0);
    return String.fromCharCode(rune);
  }

  /// Whether every word of [query] occurs in [text] (both normalised).
  static bool matches(String text, String query) {
    final String haystack = normalize(text);
    final List<String> words = normalize(query).split(' ').where((w) => w.isNotEmpty).toList();
    return words.every(haystack.contains);
  }
}
