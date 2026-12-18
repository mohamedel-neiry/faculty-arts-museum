import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/core/constants/app_constants.dart';
import 'package:kfs_digital_museum/core/utils/bidi.dart';

void main() {
  test('permanent artifact IDs are ART- followed by four digits', () {
    expect(AppConstants.isValidArtifactId('ART-0001'), isTrue);
    expect(AppConstants.isValidArtifactId('ART-0021'), isTrue);
    for (final invalid in ['ART-1', 'art-0001', 'ART-00001', 'JE30346', 'a01', '']) {
      expect(AppConstants.isValidArtifactId(invalid), isFalse, reason: invalid);
    }
  });

  test('isolateLtr wraps text in LRI ... PDI without changing it', () {
    final String isolated = Bidi.isolateLtr('ART-0005');
    expect(isolated.codeUnits.first, 0x2066);
    expect(isolated.codeUnits.last, 0x2069);
    expect(isolated.substring(1, isolated.length - 1), 'ART-0005');
  });
}
