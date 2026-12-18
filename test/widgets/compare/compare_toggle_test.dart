import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/models/artifact.dart';
import 'package:kfs_digital_museum/providers/compare_provider.dart';
import 'package:kfs_digital_museum/providers/core_providers.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/theme/app_theme.dart';
import 'package:kfs_digital_museum/widgets/collection/compare_toggle.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

Artifact _artifact(String id) =>
    Artifact(id: id, workingId: id, sequence: 1, pdfPage: 1, source: const ArtifactText({ArtifactField.name: 'قطعة'}));

Future<ProviderContainer> _pump(
  WidgetTester tester,
  List<Artifact> artifacts, {
  AppLanguage language = AppLanguage.arabic,
  bool labelled = false,
  List<String> stored = const [],
}) async {
  useInMemoryPreferences({if (stored.isNotEmpty) 'compare.artifactIds': stored});
  final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [preferencesServiceProvider.overrideWithValue(preferences)],
      child: MaterialApp(
        theme: AppTheme.build(AppThemeRequest.identity(variant: AppThemeVariant.light, language: language)),
        locale: language.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [for (final Artifact a in artifacts) CompareToggleButton(artifact: a, labelled: labelled)],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
  return ProviderScope.containerOf(tester.element(find.byType(Scaffold)));
}

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.tap(find.byKey(ValueKey('compare-$id')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  final AppLocalizations ar = lookupAppLocalizations(const Locale('ar'));
  final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

  testWidgets('adds, says so, and removes again', (tester) async {
    final ProviderContainer container = await _pump(tester, [_artifact('ART-0001')]);
    await _tap(tester, 'ART-0001');
    expect(container.read(compareSelectionProvider), ['ART-0001']);
    expect(find.text(ar.compareAdded), findsOneWidget);
    final IconButton selected = tester.widget(find.byType(IconButton));
    expect(selected.isSelected, isTrue);

    await _tap(tester, 'ART-0001');
    expect(container.read(compareSelectionProvider), isEmpty);
    expect(find.text(ar.compareRemoved), findsOneWidget);
  });

  testWidgets('an invalid ID is reported as not addable, never as "the comparison is full"', (tester) async {
    final ProviderContainer container = await _pump(tester, [_artifact('not-an-id')]);
    await _tap(tester, 'not-an-id');
    expect(container.read(compareSelectionProvider), isEmpty);
    expect(find.text(ar.cmpInvalid), findsOneWidget);
    expect(find.text(ar.compareFull(maxCompareArtifacts)), findsNothing);
  });

  testWidgets('invalid in English too', (tester) async {
    await _pump(tester, [_artifact('ART-1')], language: AppLanguage.english);
    await _tap(tester, 'ART-1');
    expect(find.text(en.cmpInvalid), findsOneWidget);
    expect(find.text(en.compareFull(maxCompareArtifacts)), findsNothing);
  });

  testWidgets('a full comparison says it is full and adds nothing', (tester) async {
    final ProviderContainer container = await _pump(
      tester,
      [_artifact('ART-0005')],
      stored: ['ART-0001', 'ART-0002', 'ART-0003', 'ART-0004'],
    );
    await _tap(tester, 'ART-0005');
    expect(container.read(compareSelectionProvider), ['ART-0001', 'ART-0002', 'ART-0003', 'ART-0004']);
    expect(find.text(ar.compareFull(maxCompareArtifacts)), findsOneWidget);
    expect(find.text(ar.cmpInvalid), findsNothing);
  });

  testWidgets('the labelled form changes its label with the selection; targets are at least 48 px', (tester) async {
    await _pump(tester, [_artifact('ART-0007')], labelled: true);
    expect(find.text(ar.compareAdd), findsOneWidget);
    final Size size = tester.getSize(find.byKey(const ValueKey('compare-ART-0007')));
    expect(size.height, greaterThanOrEqualTo(48));
    await _tap(tester, 'ART-0007');
    expect(find.text(ar.compareRemove), findsOneWidget);
  });
}
