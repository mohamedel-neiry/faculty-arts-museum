import 'package:flutter/semantics.dart' show SemanticsAction, SemanticsNode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/providers/settings_provider.dart';
import 'package:kfs_digital_museum/screens/home/home_screen.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_settings_tile.dart';
import 'package:kfs_digital_museum/widgets/settings/display_options.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

Future<void> _pumpFor(WidgetTester tester, [Duration total = const Duration(milliseconds: 900)]) async {
  const Duration frame = Duration(milliseconds: 50);
  for (Duration elapsed = Duration.zero; elapsed < total; elapsed += frame) {
    await tester.pump(frame);
  }
}

Future<void> _openStartPage(WidgetTester tester, [Map<String, Object> stored = const {}]) async {
  useLargeViewport(tester);
  useInMemoryPreferences(stored);
  final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(buildTestApp(preferences));
  await _pumpFor(tester);
  expect(find.byType(HomeScreen), findsOneWidget);
}

AppLocalizations _l10n(WidgetTester tester) => AppLocalizations.of(tester.element(find.byType(HomeScreen)));

AppLanguage _language(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(HomeScreen))).read(settingsProvider).language;

void main() {
  group('LanguageSwitchButton', () {
    testWidgets('screen readers get an activatable button that switches the language', (tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await _openStartPage(tester);
      expect(_language(tester), AppLanguage.arabic);

      final AppLocalizations ar = _l10n(tester);
      final String label = '${ar.changeLanguage}: ${ar.languageEnglish}';
      // Exactly one node carries this label: the button, on its own (not
      // merged with the page title in the same bar).
      final SemanticsNode node = find.semantics.byLabel(label).evaluate().single;
      expect(node.label, label);
      expect(
        node,
        isSemantics(label: label, isButton: true, hasEnabledState: true, isEnabled: true, hasTapAction: true),
      );

      // Activate it the way a screen reader does.
      tester.semantics.tap(find.semantics.byLabel(label));
      await _pumpFor(tester);
      expect(_language(tester), AppLanguage.english);
      expect(Directionality.of(tester.element(find.byType(HomeScreen))), TextDirection.ltr);

      // Now it offers Arabic, and switches back.
      final AppLocalizations en = _l10n(tester);
      final String backLabel = '${en.changeLanguage}: ${en.languageArabic}';
      expect(find.semantics.byLabel(backLabel).evaluate().single.getSemanticsData().hasAction(SemanticsAction.tap),
          isTrue);
      tester.semantics.tap(find.semantics.byLabel(backLabel));
      await _pumpFor(tester);
      expect(_language(tester), AppLanguage.arabic);
      semantics.dispose();
    });

    testWidgets('pointer activation still works', (tester) async {
      await _openStartPage(tester);
      await tester.tap(find.byKey(const ValueKey('language-switch')));
      await _pumpFor(tester);
      expect(_language(tester), AppLanguage.english);
    });
  });

  group('reduce motion toggle', () {
    tearDown(() => TestWidgetsFlutterBinding.instance.platformDispatcher.clearAccessibilityFeaturesTestValue());

    GlassSettingsTile toggle(WidgetTester tester) =>
        tester.widget<GlassSettingsTile>(find.byKey(const ValueKey('toggle-reduce-motion')));

    Future<void> openDisplayOptions(WidgetTester tester) async {
      await tester.tap(find.byTooltip(_l10n(tester).displayOptions));
      await _pumpFor(tester);
      expect(find.byType(DisplayOptionsPanel), findsOneWidget);
    }

    testWidgets('locks and unlocks live when the system setting changes', (tester) async {
      await _openStartPage(tester);
      await openDisplayOptions(tester);
      expect(toggle(tester).onToggle, isNotNull);
      expect(find.text(_l10n(tester).systemReducedMotion), findsNothing);

      // The operating system starts asking for reduced motion while the
      // panel is open: no restart, no other rebuild needed.
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      await tester.pump();
      expect(toggle(tester).onToggle, isNull);
      expect(toggle(tester).toggled, isTrue);
      expect(find.text(_l10n(tester).systemReducedMotion), findsOneWidget);

      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      await tester.pump();
      expect(toggle(tester).onToggle, isNotNull);
      expect(toggle(tester).toggled, isFalse);
      expect(find.text(_l10n(tester).systemReducedMotion), findsNothing);
    });

    testWidgets('the in-app setting alone does not lock its own toggle', (tester) async {
      await _openStartPage(tester, {'settings.reduceMotion': true});
      await openDisplayOptions(tester);
      // Motion is reduced below the shell...
      expect(MediaQuery.disableAnimationsOf(tester.element(find.byType(DisplayOptionsPanel))), isTrue);
      // ...but only by the visitor's setting, which they can turn off again.
      expect(toggle(tester).toggled, isTrue);
      expect(toggle(tester).onToggle, isNotNull);
      expect(find.text(_l10n(tester).systemReducedMotion), findsNothing);
    });
  });
}
