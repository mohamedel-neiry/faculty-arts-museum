import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/core/utils/arabic_normalizer.dart';

void main() {
  group('ArabicNormalizer.normalize', () {
    test('removes diacritics (harakat, tanween, shadda, sukun, superscript alef)', () {
      expect(ArabicNormalizer.normalize('مُحَمَّدٌ'), 'محمد');
      expect(ArabicNormalizer.normalize('يُقدم'), 'يقدم');
      expect(ArabicNormalizer.normalize('كِتَابًا مَكْتُوبٍ'), 'كتابا مكتوب');
      expect(ArabicNormalizer.normalize('هٰذا'), 'هذا');
    });

    test('removes the tatweel', () {
      expect(ArabicNormalizer.normalize('عـــربي'), 'عربي');
      expect(ArabicNormalizer.normalize('متـحف'), 'متحف');
    });

    test('unifies alef forms: أ إ آ ٱ become ا', () {
      expect(ArabicNormalizer.normalize('أخناتون'), 'اخناتون');
      expect(ArabicNormalizer.normalize('إيزيس'), 'ايزيس');
      expect(ArabicNormalizer.normalize('آمون'), 'امون');
      expect(ArabicNormalizer.normalize('ٱلملك'), 'الملك');
    });

    test('taa marbuta becomes haa, alef maqsura becomes yaa', () {
      expect(ArabicNormalizer.normalize('القاهرة'), 'القاهره');
      expect(ArabicNormalizer.normalize('القاهرة'), ArabicNormalizer.normalize('القاهره'));
      expect(ArabicNormalizer.normalize('البطلمى'), 'البطلمي');
    });

    test('hamza on waw and yaa are unified', () {
      expect(ArabicNormalizer.normalize('مؤسسة'), 'موسسه');
      expect(ArabicNormalizer.normalize('رئيس'), 'رييس');
    });

    test('converts Arabic-Indic and Eastern Arabic-Indic digits', () {
      expect(ArabicNormalizer.normalize('٠١٢٣٤٥٦٧٨٩'), '0123456789');
      expect(ArabicNormalizer.normalize('۰۱۲۳۴۵۶۷۸۹'), '0123456789');
      expect(ArabicNormalizer.normalize('الأسرة ١٨'), 'الاسره 18');
    });

    test('lower-cases Latin letters', () {
      expect(ArabicNormalizer.normalize('JE30346'), 'je30346');
      expect(ArabicNormalizer.normalize('ART-0001'), 'art 0001');
    });

    test('collapses whitespace and punctuation and trims', () {
      expect(ArabicNormalizer.normalize('  كاعبر   (شيخ البلد)  '), 'كاعبر شيخ البلد');
      expect(ArabicNormalizer.normalize('نيويورك ، أمريكا'), 'نيويورك امريكا');
      expect(ArabicNormalizer.normalize('2435 – 2429'), '2435 2429');
      expect(ArabicNormalizer.normalize(''), '');
    });

    test('never alters the input string itself', () {
      const String source = 'رأس تمثال للملك أخناتون';
      ArabicNormalizer.normalize(source);
      expect(source, 'رأس تمثال للملك أخناتون');
    });
  });

  group('ArabicNormalizer.matches', () {
    const String name = 'رأس تمثال للملك أخناتون';

    test('matches regardless of hamza and diacritics', () {
      expect(ArabicNormalizer.matches(name, 'اخناتون'), isTrue);
      expect(ArabicNormalizer.matches(name, 'إخناتون'), isTrue);
      expect(ArabicNormalizer.matches(name, 'رَأْس'), isTrue);
    });

    test('requires every word of a multi-word query, in any order', () {
      expect(ArabicNormalizer.matches(name, 'تمثال اخناتون'), isTrue);
      expect(ArabicNormalizer.matches(name, 'اخناتون راس'), isTrue);
      expect(ArabicNormalizer.matches(name, 'تمثال نفرتيتي'), isFalse);
    });

    test('matches partial words and Latin case-insensitively', () {
      expect(ArabicNormalizer.matches(name, 'اخنا'), isTrue);
      expect(ArabicNormalizer.matches('JE30346', 'je303'), isTrue);
    });

    test('an empty or blank query matches everything', () {
      expect(ArabicNormalizer.matches(name, ''), isTrue);
      expect(ArabicNormalizer.matches(name, '   '), isTrue);
    });

    test('does not match unrelated text', () {
      expect(ArabicNormalizer.matches(name, 'سيرابيس'), isFalse);
    });
  });
}
