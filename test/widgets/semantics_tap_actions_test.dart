import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/screens/home/home_screen.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

/// Controls whose screen-reader label replaces their visible text must keep
/// the tap action of the InkWell inside them: a node that hides all of its
/// descendants also hides their actions, and a button without a tap action
/// cannot be activated with a screen reader (or by a click on the web while
/// semantics are on).
void main() {
  Future<void> openCollection(WidgetTester tester, {String location = '/collection'}) async {
    useLargeViewport(tester, size: const Size(1440, 2400));
    useInMemoryPreferences({'onboarding.completed': true, 'settings.language': 'ar'});
    final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
    await tester.pumpWidget(buildTestApp(preferences, initialLocation: location));
    await pumpUntilFound(tester, find.byKey(const ValueKey('artifact-card-ART-0001')));
    await tester.pump(const Duration(milliseconds: 600));
  }

  SemanticsData semanticsOf(WidgetTester tester, Key key) => tester.getSemantics(find.byKey(key)).getSemanticsData();

  testWidgets('the site name button keeps its label and tap action, and a screen-reader tap goes home', (tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await openCollection(tester);
    final SemanticsData brand = semanticsOf(tester, const ValueKey('brand-home'));
    expect(brand.flagsCollection.isButton, isTrue);
    expect(brand.hasAction(SemanticsAction.tap), isTrue);
    expect(brand.label, contains('—'));
    tester.semantics.tap(find.semantics.byLabel(brand.label));
    await pumpUntilFound(tester, find.byType(HomeScreen));
    expect(find.byType(HomeScreen), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a category chip keeps its tap action and a screen-reader tap selects it', (tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await openCollection(tester);
    final Finder chip = find
        .byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('category-chip-') &&
              w.key != const ValueKey('category-chip-all'),
        )
        .first;
    final SemanticsData data = tester.getSemantics(chip).getSemanticsData();
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue, reason: 'a chip without a tap action cannot be chosen');
    expect(data.flagsCollection.isSelected, Tristate.isFalse);
    tester.semantics.tap(find.semantics.byLabel(data.label));
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.getSemantics(chip).getSemanticsData().flagsCollection.isSelected, Tristate.isTrue);
    semantics.dispose();
  });

  testWidgets('the filter menus keep their label, value and tap action', (tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await openCollection(tester);
    for (final String id in ['sort', 'category', 'museum']) {
      final SemanticsData data = semanticsOf(tester, ValueKey('filter-$id'));
      expect(data.flagsCollection.isButton, isTrue, reason: id);
      expect(data.hasAction(SemanticsAction.tap), isTrue, reason: 'the $id menu cannot be opened without a tap action');
      expect(data.label, isNotEmpty, reason: id);
    }
    semantics.dispose();
  });
}
