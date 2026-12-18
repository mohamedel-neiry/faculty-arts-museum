import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/app/document_language_sync.dart';
import 'package:kfs_digital_museum/core/platform/document_language.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/screens/home/home_screen.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/theme/app_motion.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

Future<void> _pumpFor(WidgetTester tester, [Duration total = const Duration(milliseconds: 900)]) async {
  const Duration frame = Duration(milliseconds: 50);
  for (Duration elapsed = Duration.zero; elapsed < total; elapsed += frame) {
    await tester.pump(frame);
  }
}

Future<void> _openStartPage(WidgetTester tester) async {
  useLargeViewport(tester);
  useInMemoryPreferences();
  final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(buildTestApp(preferences));
  await _pumpFor(tester);
  expect(find.byType(HomeScreen), findsOneWidget);
}

void main() {
  group('<html lang dir>', () {
    test('the non-web implementation is a harmless no-op', () {
      expect(() => applyDocumentLanguage(languageCode: 'en', rightToLeft: false), returnsNormally);
      expect(() => applyDocumentLanguage(languageCode: 'ar', rightToLeft: true), returnsNormally);
    });

    testWidgets('the app applies the language when it starts and whenever it changes', (tester) async {
      final List<String> applied = [];
      void record({required String languageCode, required bool rightToLeft}) =>
          applied.add('$languageCode ${rightToLeft ? 'rtl' : 'ltr'}');

      Widget app(Locale locale) => MaterialApp(
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            builder: (context, child) => DocumentLanguageSync(apply: record, child: child!),
            home: const SizedBox(),
          );

      await tester.pumpWidget(app(const Locale('ar')));
      expect(applied, ['ar rtl']);

      await tester.pumpWidget(app(const Locale('en')));
      expect(applied, ['ar rtl', 'en ltr']);

      // Unrelated rebuilds do not touch the document again.
      await tester.pumpWidget(app(const Locale('en')));
      expect(applied, ['ar rtl', 'en ltr']);
    });

    testWidgets('the app wires it below MaterialApp', (tester) async {
      await _openStartPage(tester);
      expect(find.byType(DocumentLanguageSync), findsOneWidget);
      expect(
        find.ancestor(of: find.byType(HomeScreen), matching: find.byType(DocumentLanguageSync)),
        findsOneWidget,
      );
    });
  });

  group('theme cross-fade', () {
    tearDown(() => TestWidgetsFlutterBinding.instance.platformDispatcher.clearAccessibilityFeaturesTestValue());

    Duration themeFade(WidgetTester tester) =>
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeAnimationStyle!.duration!;

    testWidgets('follows the system reduce-motion setting live', (tester) async {
      await _openStartPage(tester);
      expect(themeFade(tester), AppMotion.themeChange);

      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      await tester.pump();
      expect(themeFade(tester), AppMotion.reducedFade);

      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      await tester.pump();
      expect(themeFade(tester), AppMotion.themeChange);
    });
  });
}
