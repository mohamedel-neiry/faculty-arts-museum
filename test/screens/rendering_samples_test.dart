import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/screens/foundation/rendering_samples.dart';

/// Every Arabic sample shown on screen must be an exact substring of the
/// stated field in the seed data, so the rendering check never displays
/// altered or invented text.
void main() {
  test('rendering samples are verbatim strings from data/artifacts.draft.json', () {
    final Map<String, Object?> seed =
        jsonDecode(File('data/artifacts.draft.json').readAsStringSync()) as Map<String, Object?>;
    final List<Map<String, Object?>> artifacts =
        (seed['artifacts']! as List<Object?>).cast<Map<String, Object?>>();

    expect(renderingSamples, isNotEmpty);
    for (final sample in renderingSamples) {
      final Map<String, Object?> record =
          artifacts.singleWhere((artifact) => artifact['id'] == sample.workingId);
      final Map<String, Object?> arabic = record['ar']! as Map<String, Object?>;
      final String? fieldText = arabic[sample.field] as String?;
      expect(fieldText, isNotNull, reason: '${sample.workingId}.${sample.field}');
      expect(fieldText, contains(sample.text), reason: '${sample.workingId}.${sample.field}');
    }
  });
}
