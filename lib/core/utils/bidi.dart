/// Unicode bidirectional isolates for mixed Arabic / Latin text.
///
/// Built from code points so that no invisible direction characters appear
/// in source files.
abstract final class Bidi {
  static final String _leftToRightIsolate = String.fromCharCode(0x2066);
  static final String _popDirectionalIsolate = String.fromCharCode(0x2069);

  /// Wraps [text] (an ID, path or museum number) so it keeps its left-to-right
  /// order when embedded in right-to-left text.
  static String isolateLtr(String text) => '$_leftToRightIsolate$text$_popDirectionalIsolate';
}
