import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/models/artifact.dart';
import 'package:kfs_digital_museum/providers/collection_providers.dart';
import 'package:kfs_digital_museum/screens/artifact/artifact_details_screen.dart';
import 'package:kfs_digital_museum/screens/artifact/widgets/artifact_stage.dart';
import 'package:kfs_digital_museum/screens/gallery/fullscreen_gallery_screen.dart';
import 'package:kfs_digital_museum/screens/reading/reading_mode_screen.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/theme/experience/experience_profile.dart';
import 'package:kfs_digital_museum/widgets/collection/artifact_placeholder.dart';
import 'package:material_ui/material_ui.dart';

import 'artifact_test_support.dart';

Future<void> openArtifact(
  WidgetTester tester, {
  ExperienceMode mode = ExperienceMode.classic,
  ImagePresentation presentation = ImagePresentation.editorial,
  String id = 'ART-0001',
  String language = 'ar',
  Size size = desktop,
  List<Override> overrides = const [],
}) async {
  await openApp(
    tester,
    '/artifacts/$id',
    size: size,
    language: language,
    prefs: {PreferenceKeys.experienceMode: mode.name, PreferenceKeys.imagePresentation: presentation.name},
    overrides: overrides,
  );
  for (int i = 0; i < 100 && find.byKey(const ValueKey('artifact-name')).evaluate().isEmpty; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 100));
  }
  await settleFrames(tester);
}

AppLocalizations strings(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(ArtifactDetailsScreen)));

Future<void> scrollToKey(WidgetTester tester, String key) async {
  await tester.scrollUntilVisible(find.byKey(ValueKey(key)), 300, scrollable: find.byType(Scrollable).first);
  await tester.pump(const Duration(milliseconds: 600));
}

double stageHeight(WidgetTester tester) =>
    tester.getSize(find.byKey(const ValueKey('artifact-stage-area')).first).height;

const Map<ExperienceMode, ArtifactLayout> expectedLayouts = {
  ExperienceMode.classic: ArtifactLayout.editorial,
  ExperienceMode.cinematic: ArtifactLayout.cinematic,
  ExperienceMode.gallery: ArtifactLayout.dominantImage,
  ExperienceMode.explore: ArtifactLayout.infoRich,
};

void main() {
  for (final MapEntry<ExperienceMode, ArtifactLayout> entry in expectedLayouts.entries) {
    for (final Size size in const [desktop, phone]) {
      testWidgets('${entry.key.name} mode composes the ${entry.value.name} layout at ${size.width.toInt()} px', (
        tester,
      ) async {
        await openArtifact(tester, mode: entry.key, size: size);
        expect(find.byKey(ValueKey('artifact-layout-${entry.value.name}')), findsOneWidget);
        for (final ArtifactLayout other in ArtifactLayout.values.where((l) => l != entry.value)) {
          expect(find.byKey(ValueKey('artifact-layout-${other.name}')), findsNothing);
        }
        // Every layout: the verbatim name and the actions, and the real
        // photograph now bundled for ART-0001.
        expect(find.text('كاعبر (شيخ البلد)'), findsWidgets);
        expect(find.byKey(const ValueKey('artifact-open-gallery')), findsOneWidget);
        expect(find.byKey(const ValueKey('artifact-open-reading')), findsOneWidget);
        expect(find.byKey(const ValueKey('compare-ART-0001')), findsOneWidget);
        expect(find.byKey(const ValueKey('favorite-ART-0001')), findsOneWidget);
        expect(find.byKey(const ValueKey('artifact-share')), findsOneWidget);
        expect(find.byType(Image), findsWidgets);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('cinematic: full-bleed dark band, frameless stage and floating actions', (tester) async {
    await openArtifact(tester, mode: ExperienceMode.cinematic);
    final Finder band = find.byKey(const ValueKey('artifact-cinematic-band'));
    expect(band, findsOneWidget);
    // Full-bleed: as wide as the window.
    expect(tester.getSize(band).width, desktop.width);
    expect(Theme.of(tester.element(band)).brightness, Brightness.dark);
    expect(tester.widget<ArtifactStage>(find.byType(ArtifactStage)).frame, ArtifactStageFrame.bare);
    expect(find.byKey(const ValueKey('artifact-floating-actions')), findsOneWidget);
    // The catalogue follows below the band.
    await scrollToKey(tester, 'artifact-catalogue');
    expect(find.byKey(const ValueKey('artifact-catalogue')), findsOneWidget);
  });

  testWidgets('gallery mode: the image dominates and a compact card carries name and actions', (tester) async {
    await openArtifact(tester, mode: ExperienceMode.gallery);
    final Finder card = find.byKey(const ValueKey('artifact-summary-card'));
    expect(card, findsOneWidget);
    final double stageWidth = tester.getSize(find.byType(ArtifactStage)).width;
    expect(stageWidth, greaterThan(tester.getSize(card).width * 2));
    expect(find.descendant(of: card, matching: find.byKey(const ValueKey('artifact-actions'))), findsOneWidget);
    // The details table is not crowded into the card.
    expect(find.descendant(of: card, matching: find.byKey(const ValueKey('artifact-catalogue'))), findsNothing);
    await scrollToKey(tester, 'artifact-catalogue');
    expect(find.byKey(const ValueKey('artifact-catalogue')), findsOneWidget);
  });

  testWidgets('explore mode lists every catalogue field verbatim with an honest recorded count', (tester) async {
    await openArtifact(tester, mode: ExperienceMode.explore, id: 'ART-0020');
    final Finder panel = find.byKey(const ValueKey('artifact-info-panel'));
    expect(panel, findsOneWidget);
    for (final ArtifactField field in [...ArtifactField.detailFields, ArtifactField.description]) {
      expect(find.byKey(ValueKey('artifact-entry-${field.key}')), findsOneWidget, reason: field.key);
    }
    // ART-0020 has no provenance and no description: "Not provided", never filled in.
    expect(
      find.descendant(of: find.byKey(const ValueKey('artifact-entry-provenance')), matching: find.text('غير متوفر')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byKey(const ValueKey('artifact-entry-description')), matching: find.text('غير متوفر')),
      findsOneWidget,
    );
    final Text count = tester.widget(find.byKey(const ValueKey('artifact-fields-recorded')));
    final ArtifactDetailsScreen screen = tester.widget(find.byType(ArtifactDetailsScreen));
    expect(screen.artifactId, 'ART-0020');
    // Counted from the data: 10 fields, minus provenance and description.
    expect(count.data, strings(tester).artifactFieldsRecorded(8, ArtifactField.values.length));
  });

  for (final ArtifactLayout layout in const [ArtifactLayout.editorial, ArtifactLayout.infoRich]) {
    testWidgets('image presentation "dominant" enlarges the ${layout.name} stage; the niche keeps its shape', (
      tester,
    ) async {
      final ExperienceMode mode = expectedLayouts.entries.firstWhere((e) => e.value == layout).key;
      // The niche only shows for an artifact without photographs (real ones
      // are bundled for ART-0001 itself now), so a fake stands in here.
      final List<Override> noPhoto = [
        artifactRepositoryProvider.overrideWithValue(FakeRepository([testArtifact()])),
      ];
      await openArtifact(tester, mode: mode, overrides: noPhoto);
      final double editorial = stageHeight(tester);
      final Size nicheEditorial = tester.getSize(find.byKey(const ValueKey('stage-placeholder')));

      await openArtifact(tester, mode: mode, presentation: ImagePresentation.dominant, overrides: noPhoto);
      final double dominant = stageHeight(tester);
      final Size nicheDominant = tester.getSize(find.byKey(const ValueKey('stage-placeholder')));
      expect(dominant, greaterThan(editorial));
      // Never stretched: the placeholder keeps its aspect ratio at both sizes.
      expect(nicheEditorial.width / nicheEditorial.height, closeTo(kNicheAspectRatio, 0.01));
      expect(nicheDominant.width / nicheDominant.height, closeTo(kNicheAspectRatio, 0.01));
    });
  }

  testWidgets('the placeholder is shown, never a picture, and photographs are shown whole', (tester) async {
    await openArtifact(
      tester,
      overrides: [
        artifactRepositoryProvider.overrideWithValue(FakeRepository([photographedArtifact()])),
        testImageResolver(),
      ],
    );
    final Image image = tester.widget(
      find.descendant(of: find.byKey(const ValueKey('stage-photos')), matching: find.byType(Image)).first,
    );
    expect(image.fit, BoxFit.contain);
    expect(find.byType(ArtifactImagePlaceholder), findsNothing);
  });

  testWidgets('the stage button opens the fullscreen gallery at the selected photograph', (tester) async {
    await openArtifact(
      tester,
      overrides: [
        artifactRepositoryProvider.overrideWithValue(FakeRepository([photographedArtifact()])),
        testImageResolver(),
      ],
    );
    await tester.tap(find.byKey(const ValueKey('stage-thumb-1')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const ValueKey('stage-open-gallery')));
    await settleFrames(tester);
    final FullscreenGalleryScreen gallery = tester.widget(find.byType(FullscreenGalleryScreen));
    expect(gallery.initialImage, 2);
    expect(gallery.artifactId, 'ART-0001');
  });

  testWidgets('the reading action opens reading mode and Escape returns to the artifact', (tester) async {
    await openArtifact(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('artifact-open-reading')));
    await tester.tap(find.byKey(const ValueKey('artifact-open-reading')));
    await settleFrames(tester);
    expect(find.byType(ReadingModeScreen), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleFrames(tester);
    expect(find.byType(ReadingModeScreen), findsNothing);
    expect(routerPath(tester), '/artifacts/ART-0001');
  });

  testWidgets('the compare toggle adds the artifact to the comparison', (tester) async {
    final PreferencesService before = await openApp(tester, '/artifacts/ART-0001');
    expect(before, isNotNull);
    for (int i = 0; i < 100 && find.byKey(const ValueKey('artifact-name')).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await settleFrames(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('compare-ART-0001')));
    await tester.tap(find.byKey(const ValueKey('compare-ART-0001')));
    await settleFrames(tester, times: 3);
    final PreferencesService reloaded = (await tester.runAsync(PreferencesService.create))!;
    expect(reloaded.getStringList(PreferenceKeys.compareArtifactIds), ['ART-0001']);
  });

  for (final ExperienceMode mode in ExperienceMode.values) {
    testWidgets('${mode.name} layout renders in English at tablet width without layout errors', (tester) async {
      await openArtifact(tester, mode: mode, language: 'en', size: const Size(820, 1180));
      expect(find.byKey(ValueKey('artifact-layout-${expectedLayouts[mode]!.name}')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
