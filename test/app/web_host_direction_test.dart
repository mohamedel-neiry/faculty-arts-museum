import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The host page declares the document's language and direction
/// (`<html lang="ar" dir="rtl">`, kept current by `DocumentLanguageSync`),
/// but Flutter's own DOM must stay left-to-right: its accessibility nodes and
/// text-input elements are absolutely positioned for an LTR containing block.
/// Under an inherited `direction: rtl`, Chrome shifted each node by its own
/// width (measured in the Phase 2 browser QA: the 3D stage's node was centred
/// at x = 177 instead of 811 at 1440 px, and off-screen on a tablet).
void main() {
  final String html = File('web/index.html').readAsStringSync();

  test('the document carries the language and direction', () {
    expect(html, contains('<html lang="ar" dir="rtl">'));
  });

  test("Flutter's host element keeps a left-to-right containing block", () {
    expect(RegExp(r'flutter-view\s*\{\s*direction:\s*ltr;\s*\}').hasMatch(html), isTrue);
  });
}
