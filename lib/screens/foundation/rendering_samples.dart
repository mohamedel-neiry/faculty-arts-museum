import 'package:flutter/foundation.dart' show immutable;

/// An exact string from `data/artifacts.draft.json`, used to verify Arabic
/// rendering (diacritics, shadda, tanween, mixed-direction dates).
/// `test/screens/rendering_samples_test.dart` checks every sample against the seed.
@immutable
class RenderingSample {
  const RenderingSample({required this.text, required this.workingId, required this.field});

  final String text;

  /// Working id of the source record (a01 = ART-0001 = PDF page 2).
  final String workingId;

  /// Field of the record that contains [text].
  final String field;
}

const List<RenderingSample> renderingSamples = [
  RenderingSample(text: 'كاعبر (شيخ البلد)', workingId: 'a01', field: 'name'),
  RenderingSample(text: '2435 – 2429 قبل الميلاد', workingId: 'a01', field: 'date'),
  RenderingSample(text: 'يُقدم', workingId: 'a01', field: 'description'),
  RenderingSample(text: 'رجلاً', workingId: 'a06', field: 'description'),
  RenderingSample(text: 'مطّعمة', workingId: 'a19', field: 'description'),
];
