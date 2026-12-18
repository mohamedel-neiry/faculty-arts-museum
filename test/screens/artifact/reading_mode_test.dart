import 'dart:convert';
import 'dart:io';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/providers/collection_providers.dart';
import 'package:kfs_digital_museum/providers/settings_provider.dart';
import 'package:kfs_digital_museum/screens/artifact/artifact_details_screen.dart';
import 'package:kfs_digital_museum/screens/not_found/not_found_screen.dart';
import 'package:kfs_digital_museum/screens/reading/reading_mode_screen.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/widgets/collection/collection_view.dart';
import 'package:material_ui/material_ui.dart';

import 'artifact_test_support.dart';

/// The seed description of artifact [sequence], read directly from the data file.
String? seedDescription(int sequence) {
  final Map<String, dynamic> seed =
      jsonDecode(File('data/artifacts.draft.json').readAsStringSync()) as Map<String, dynamic>;
  final Map<String, dynamic> artifact = (seed['artifacts'] as List).cast<Map<String, dynamic>>().firstWhere(
    (a) => ((a['source'] as Map)['sequence'] as num).toInt() == sequence,
  );
  return (artifact['ar'] as Map)['description'] as String?;
}

Future<void> openReading(
  WidgetTester tester, {
  String id = 'ART-0001',
  String language = 'ar',
  Size size = desktop,
  Map<String, Object> prefs = const {},
}) async {
  await openApp(tester, '/artifacts/$id/read', language: language, size: size, prefs: prefs);
  for (int i = 0; i < 100 && find.byKey(const ValueKey('reading-article')).evaluate().isEmpty; i++) {
    if (find.byKey(const ValueKey('artifact-not-found')).evaluate().isNotEmpty) break;
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  await settleFrames(tester, times: 3);
}

AppSettings settingsOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(ReadingModeScreen))).read(settingsProvider);

double descriptionFontSize(WidgetTester tester) {
  final RenderParagraph paragraph = tester.renderObject(
    find.descendant(of: find.byKey(const ValueKey('reading-description')), matching: find.byType(RichText)).first,
  );
  return paragraph.textScaler.scale(paragraph.text.style!.fontSize!);
}

void main() {
  testWidgets('shows the name and the description verbatim in a reading column', (tester) async {
    await openReading(tester);
    expect(
      find.descendant(of: find.byKey(const ValueKey('reading-name')), matching: find.text('كاعبر (شيخ البلد)')),
      findsOneWidget,
    );
    final String description = seedDescription(1)!;
    expect(
      find.descendant(of: find.byKey(const ValueKey('reading-description')), matching: find.text(description)),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('reading-source-note')), findsOneWidget);
    expect(tester.getSize(find.byKey(const ValueKey('reading-article'))).width, lessThanOrEqualTo(720));
    // Not the artifact page: no table, actions or shell.
    expect(find.byKey(const ValueKey('artifact-actions')), findsNothing);
    expect(find.byKey(const ValueKey('artifact-catalogue')), findsNothing);
    expect(find.byType(EnglishNotice), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('text size and line spacing are saved and come back after a reload', (tester) async {
    await openReading(tester);
    final double before = descriptionFontSize(tester);
    await tester.tap(find.byKey(const ValueKey('reading-larger')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('reading-larger')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(settingsOf(tester).readingTextScale, closeTo(1.2, 1e-9));
    expect(tester.widget<Text>(find.byKey(const ValueKey('reading-size-value'))).data, contains('120'));
    expect(descriptionFontSize(tester), closeTo(before * 1.2, 0.01));

    await tester.tap(find.text('متباعد'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(settingsOf(tester).readingLineSpacing, ReadingLineSpacing.airy);

    // Saved.
    final PreferencesService reloaded = (await tester.runAsync(PreferencesService.create))!;
    expect(reloaded.getDouble(PreferenceKeys.readingTextScale), closeTo(1.2, 1e-9));
    expect(reloaded.getString(PreferenceKeys.readingLineSpacing), 'airy');
  });

  testWidgets('a reload opens with the saved size and spacing applied', (tester) async {
    await openReading(
      tester,
      prefs: {PreferenceKeys.readingTextScale: 1.4, PreferenceKeys.readingLineSpacing: 'compact'},
    );
    expect(settingsOf(tester).readingTextScale, closeTo(1.4, 1e-9));
    expect(settingsOf(tester).readingLineSpacing, ReadingLineSpacing.compact);
    final RenderParagraph paragraph = tester.renderObject(
      find.descendant(of: find.byKey(const ValueKey('reading-description')), matching: find.byType(RichText)).first,
    );
    expect(paragraph.text.style!.height, ReadingLineSpacing.compact.height);
    expect(paragraph.textScaler.scale(10), closeTo(14, 0.01));
    expect(tester.widget<Text>(find.byKey(const ValueKey('reading-size-value'))).data, contains('140'));
  });

  testWidgets('size buttons stop at the limits and reset restores the default', (tester) async {
    await openReading(tester, prefs: {PreferenceKeys.readingTextScale: AppSettings.maxReadingTextScale});
    final Finder larger = find.byKey(const ValueKey('reading-larger'));
    await tester.tap(larger, warnIfMissed: false);
    await tester.pump();
    expect(settingsOf(tester).readingTextScale, AppSettings.maxReadingTextScale);
    await tester.tap(find.byKey(const ValueKey('reading-size-reset')));
    await tester.pump();
    expect(settingsOf(tester).readingTextScale, AppSettings.defaultReadingTextScale);
    for (int i = 0; i < 6; i++) {
      await tester.tap(find.byKey(const ValueKey('reading-smaller')), warnIfMissed: false);
      await tester.pump();
    }
    expect(settingsOf(tester).readingTextScale, AppSettings.minReadingTextScale);
  });

  testWidgets('the language toggle switches to English; the Arabic source stays, with the notice', (tester) async {
    await openReading(tester);
    await tester.tap(find.text('English'));
    await settleFrames(tester, times: 3);
    expect(settingsOf(tester).language, AppLanguage.english);
    expect(Directionality.of(tester.element(find.byKey(const ValueKey('reading-article')))), TextDirection.ltr);
    expect(find.text('Reading mode'), findsOneWidget);
    expect(find.byType(EnglishNotice), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(const ValueKey('reading-description')), matching: find.text(seedDescription(1)!)),
      findsOneWidget,
    );
    final PreferencesService reloaded = (await tester.runAsync(PreferencesService.create))!;
    expect(reloaded.getString(PreferenceKeys.language), 'en');
  });

  testWidgets('an artifact without a description says so honestly', (tester) async {
    // ART-0020 has no description in the catalogue.
    expect(seedDescription(20), anyOf(isNull, isEmpty));
    await openReading(tester, id: 'ART-0020', language: 'en');
    expect(find.byKey(const ValueKey('reading-no-description')), findsOneWidget);
    expect(find.byKey(const ValueKey('reading-description')), findsNothing);
  });

  testWidgets('an artifact without a description from a fixed collection is honest too', (tester) async {
    await openApp(
      tester,
      '/artifacts/ART-0001/read',
      overrides: [
        artifactRepositoryProvider.overrideWithValue(FakeRepository([testArtifact()])),
      ],
    );
    for (int i = 0; i < 100 && find.byKey(const ValueKey('reading-article')).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('قطعة للاختبار'), findsOneWidget);
    expect(find.byKey(const ValueKey('reading-no-description')), findsOneWidget);
  });

  testWidgets('Escape closes reading mode and returns to the artifact page', (tester) async {
    await openReading(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleFrames(tester);
    expect(find.byType(ReadingModeScreen), findsNothing);
    expect(find.byType(ArtifactDetailsScreen), findsOneWidget);
    expect(routerPath(tester), '/artifacts/ART-0001');
  });

  testWidgets('the close button leaves reading mode', (tester) async {
    await openReading(tester);
    await tester.tap(find.byKey(const ValueKey('reading-close')));
    await settleFrames(tester);
    expect(find.byType(ReadingModeScreen), findsNothing);
  });

  testWidgets('an unknown ID shows not-found', (tester) async {
    await openReading(tester, id: 'ART-0999');
    expect(find.byKey(const ValueKey('artifact-not-found')), findsOneWidget);
  });

  testWidgets('a malformed ID shows the not-found page', (tester) async {
    await openApp(tester, '/artifacts/ART-1/read');
    await settleFrames(tester);
    expect(find.byType(NotFoundScreen), findsOneWidget);
  });

  for (final Size size in const [desktop, phone, Size(360, 740)]) {
    for (final String language in const ['ar', 'en']) {
      testWidgets('renders at ${size.width.toInt()} px in $language at the largest size without layout errors', (
        tester,
      ) async {
        await openReading(
          tester,
          size: size,
          language: language,
          prefs: {PreferenceKeys.readingTextScale: AppSettings.maxReadingTextScale},
        );
        expect(find.byKey(const ValueKey('reading-controls')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
