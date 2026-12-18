import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/core/utils/contrast.dart';
import 'package:kfs_digital_museum/theme/app_palette.dart';

void main() {
  const Color black = Color(0xFF000000);
  const Color white = Color(0xFFFFFFFF);

  group('relativeLuminance', () {
    test('is 0 for black and 1 for white', () {
      expect(relativeLuminance(black), 0);
      expect(relativeLuminance(white), closeTo(1, 1e-12));
    });

    test('matches known sRGB values', () {
      // Mid grey #808080: ((128/255 + 0.055) / 1.055)^2.4.
      expect(relativeLuminance(const Color(0xFF808080)), closeTo(0.2158605, 1e-6));
      // Pure primaries weigh by their coefficients.
      expect(relativeLuminance(const Color(0xFFFF0000)), closeTo(0.2126, 1e-9));
      expect(relativeLuminance(const Color(0xFF00FF00)), closeTo(0.7152, 1e-9));
      expect(relativeLuminance(const Color(0xFF0000FF)), closeTo(0.0722, 1e-9));
    });

    test('ignores alpha', () {
      expect(relativeLuminance(const Color(0x40FFFFFF)), relativeLuminance(white));
    });
  });

  group('contrastRatio', () {
    test('black on white is 21:1 and does not depend on order', () {
      expect(contrastRatio(black, white), closeTo(21, 1e-9));
      expect(contrastRatio(white, black), closeTo(21, 1e-9));
    });

    test('a colour against itself is 1:1', () {
      expect(contrastRatio(AppPalette.mutedGold, AppPalette.mutedGold), 1);
      expect(contrastRatio(white, white), 1);
    });

    test('matches published reference values', () {
      // #777777 on white is the classic "just below AA" grey: 4.48:1.
      expect(contrastRatio(const Color(0xFF777777), white), closeTo(4.478, 0.001));
      // #767676 on white is the lightest grey that passes AA: 4.54:1.
      expect(contrastRatio(const Color(0xFF767676), white), closeTo(4.542, 0.001));
      // Pure red on white: 4.00:1.
      expect(contrastRatio(const Color(0xFFFF0000), white), closeTo(3.998, 0.001));
    });

    test('identity text colours on the palette', () {
      expect(contrastRatio(AppPalette.darkGreen, AppPalette.museumIvory), greaterThan(WcagContrast.aaa));
      expect(contrastRatio(AppPalette.museumIvory, AppPalette.deepMuseumGreen), greaterThan(WcagContrast.aaa));
      expect(contrastRatio(AppPalette.darkGreen, AppPalette.mutedGold), greaterThan(WcagContrast.aa));
    });
  });

  group('compositeOver', () {
    test('an opaque foreground hides the background', () {
      expect(compositeOver(AppPalette.mutedGold, white), isSameColorAs(AppPalette.mutedGold));
    });

    test('a transparent foreground leaves the background', () {
      expect(compositeOver(const Color(0x00000000), AppPalette.museumIvory), isSameColorAs(AppPalette.museumIvory));
    });

    test('50 % black over white is mid grey and opaque', () {
      final Color result = compositeOver(const Color(0x80000000), white);
      expect(result.a, closeTo(1, 1e-9));
      // 0x80 = 128/255 alpha: each channel is 1 - 128/255.
      expect(result.r, closeTo(1 - 128 / 255, 1e-9));
      expect(result.g, closeTo(1 - 128 / 255, 1e-9));
      expect(result.b, closeTo(1 - 128 / 255, 1e-9));
    });

    test('agrees with Color.alphaBlend', () {
      const Color glass = Color(0x8FFFFDF8);
      expect(compositeOver(glass, AppPalette.museumIvory), isSameColorAs(Color.alphaBlend(glass, AppPalette.museumIvory)));
      const Color veil = Color(0x33091F23);
      const Color halfBackground = Color(0x80FAF3E8);
      final Color expected = Color.alphaBlend(veil, halfBackground);
      final Color actual = compositeOver(veil, halfBackground);
      expect(actual.a, closeTo(expected.a, 1 / 255));
      expect(actual.r, closeTo(expected.r, 1 / 255));
      expect(actual.g, closeTo(expected.g, 1 / 255));
      expect(actual.b, closeTo(expected.b, 1 / 255));
    });
  });

  group('ratingFor', () {
    test('uses the WCAG thresholds without rounding up', () {
      expect(ratingFor(21), ContrastRating.aaa);
      expect(ratingFor(7), ContrastRating.aaa);
      expect(ratingFor(6.99), ContrastRating.aa);
      expect(ratingFor(4.5), ContrastRating.aa);
      expect(ratingFor(4.49), ContrastRating.aaLarge);
      expect(ratingFor(3), ContrastRating.aaLarge);
      expect(ratingFor(2.99), ContrastRating.fail);
      expect(ratingFor(1), ContrastRating.fail);
    });

    test('the #777777 grey is AA large only', () {
      expect(ratingFor(contrastRatio(const Color(0xFF777777), white)), ContrastRating.aaLarge);
    });

    test('pass helpers', () {
      expect(ContrastRating.aaa.passesNormalText, isTrue);
      expect(ContrastRating.aa.passesNormalText, isTrue);
      expect(ContrastRating.aaLarge.passesNormalText, isFalse);
      expect(ContrastRating.aaLarge.passesLargeText, isTrue);
      expect(ContrastRating.fail.passesLargeText, isFalse);
    });
  });

  group('formatting', () {
    test('ratios are truncated to two decimals', () {
      expect(formatContrastRatio(21), '21.00:1');
      expect(formatContrastRatio(4.4999), '4.49:1');
      expect(formatContrastRatio(4.5), '4.50:1');
      expect(formatContrastRatio(4.57), '4.57:1');
      expect(formatContrastRatio(contrastRatio(const Color(0xFF777777), white)), '4.47:1');
    });

    test('hex codes are upper case without alpha', () {
      expect(hexOf(AppPalette.deepMuseumGreen), '#0B302B');
      expect(hexOf(AppPalette.museumIvory), '#FAF3E8');
      expect(hexOf(const Color(0x80000000)), '#000000');
    });
  });
}
