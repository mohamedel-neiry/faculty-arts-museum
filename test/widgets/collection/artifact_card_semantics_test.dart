import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/screens/artifact/artifact_details_screen.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

/// Opens the collection grid with semantics on.
Future<void> openCollection(WidgetTester tester, {required String language}) async {
  useLargeViewport(tester, size: const Size(1440, 2400));
  useInMemoryPreferences({'onboarding.completed': true, 'settings.language': language});
  final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(buildTestApp(preferences, initialLocation: '/collection'));
  await pumpUntilFound(tester, find.byKey(const ValueKey('artifact-card-ART-0001')));
  await tester.pump(const Duration(milliseconds: 600));
}

/// Every semantics label in the tree that mentions [text].
List<String> labelsMentioning(WidgetTester tester, String text) => [
  for (final Element element in find.bySemanticsLabel(RegExp(RegExp.escape(text))).evaluate())
    tester.getSemantics(find.byElementPredicate((e) => identical(e, element))).label,
];

void main() {
  const String name = 'كاعبر (شيخ البلد)';

  testWidgets('an artifact card is announced once: name, museum, ID, proposed category (Arabic)', (tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await openCollection(tester, language: 'ar');
    final List<String> labels = labelsMentioning(tester, name);
    expect(labels, hasLength(1), reason: '$labels');
    final String label = labels.single;
    // The name, museum and number appear once each: the card's text is not
    // read again after the label.
    expect(name.allMatches(label), hasLength(1));
    expect('ART-0001'.allMatches(label), hasLength(1));
    expect(label, startsWith('$name، المتحف المصري بالتحرير، ART-0001، '));
    // Real photographs are bundled for every artifact now, so the label
    // ends at the proposed category: no "no photograph yet" suffix.
    expect(label, endsWith('(تصنيف مقترح)'));
    semantics.dispose();
  });

  testWidgets('the English interface uses English separators and labels around the Arabic values', (tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await openCollection(tester, language: 'en');
    final String label = labelsMentioning(tester, name).single;
    expect(label, startsWith('$name, المتحف المصري بالتحرير, ART-0001, '));
    expect(label, endsWith('(Proposed category)'));
    expect(label, isNot(contains('،')));
    semantics.dispose();
  });

  testWidgets('the card keeps its tap and focus actions, and a screen-reader tap opens the artifact', (tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await openCollection(tester, language: 'ar');
    final SemanticsFinder card = find.semantics.byLabel(RegExp('^${RegExp.escape(name)}، '));
    expect(card, findsOne);
    final SemanticsData data = card.evaluate().single.getSemanticsData();
    expect(data.hasAction(SemanticsAction.tap), isTrue, reason: 'a card without a tap action cannot be activated');
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.flagsCollection.isFocused, isNot(Tristate.none), reason: 'the card must stay keyboard-focusable');
    tester.semantics.tap(card);
    await pumpUntilFound(tester, find.byType(ArtifactDetailsScreen));
    expect(find.byType(ArtifactDetailsScreen), findsOneWidget);
    semantics.dispose();
  });
}
