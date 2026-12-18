import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kfs_digital_museum/app/museum_app.dart';
import 'package:kfs_digital_museum/core/platform/share_link.dart';
import 'package:kfs_digital_museum/models/artifact.dart';
import 'package:kfs_digital_museum/models/museum_collection.dart';
import 'package:kfs_digital_museum/providers/core_providers.dart';
import 'package:kfs_digital_museum/providers/image_resolver_provider.dart';
import 'package:kfs_digital_museum/repositories/artifact_repository.dart';
import 'package:kfs_digital_museum/routing/app_router.dart';
import 'package:kfs_digital_museum/screens/artifact/artifact_providers.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

const Size desktop = Size(1440, 900);
const Size phone = Size(390, 844);

/// A valid 1×1 PNG (decodes in tests).
final Uint8List onePixelPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

/// Three in-memory photographs for the gallery tests (the app has none).
const List<String> testImageSources = ['test://photo-1', 'test://photo-2', 'test://photo-3'];

/// Resolves [testImageSources] to in-memory images.
Override testImageResolver() => artifactImageResolverProvider.overrideWithValue(
  MapArtifactImageResolver({for (final String source in testImageSources) source: MemoryImage(onePixelPng)}),
);

/// Serves a fixed collection.
class FakeRepository implements ArtifactRepository {
  FakeRepository(this.artifacts);

  final List<Artifact> artifacts;

  @override
  Future<MuseumCollection> loadCollection() async =>
      MuseumCollection(artifacts: artifacts, categories: const [], museums: const [], cities: const []);
}

class SilentShareService extends ShareLinkService {
  @override
  Future<ShareOutcome> share({required String url, required String title}) async => ShareOutcome.copied;
}

/// ART-0001 with [media] and, optionally, a description.
Artifact testArtifact({ArtifactMedia media = const ArtifactMedia(), String? description}) => Artifact(
  id: 'ART-0001',
  workingId: 'a01',
  sequence: 1,
  pdfPage: 2,
  source: ArtifactText({ArtifactField.name: 'قطعة للاختبار', ArtifactField.description: ?description}),
  media: media,
);

/// An artifact with the three test photographs.
Artifact photographedArtifact() => testArtifact(media: const ArtifactMedia(images: testImageSources));

/// Starts the app at [location] with [prefs] (onboarding done, [language]).
Future<PreferencesService> openApp(
  WidgetTester tester,
  String location, {
  Size size = desktop,
  String language = 'ar',
  Map<String, Object> prefs = const {},
  List<Override> overrides = const [],
}) async {
  useInMemoryPreferences({PreferenceKeys.onboardingCompleted: true, PreferenceKeys.language: language, ...prefs});
  final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
  useLargeViewport(tester, size: size);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        preferencesServiceProvider.overrideWithValue(preferences),
        initialLocationProvider.overrideWithValue(location),
        shareLinkServiceProvider.overrideWithValue(SilentShareService()),
        siteOriginProvider.overrideWithValue('https://museum.example'),
        ...overrides,
      ],
      child: const MuseumApp(),
    ),
  );
  return preferences;
}

/// Pumps frames (and lets real async work run) [times] × 100 ms.
Future<void> settleFrames(WidgetTester tester, {int times = 8}) async {
  for (int i = 0; i < times; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The current router path.
String routerPath(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Scaffold).first)).routerDelegate.currentConfiguration.uri.path;
