// Development tool (artifact area): renders the artifact page in every
// experience mode, the fullscreen gallery and reading mode to PNGs in one
// run, with the bundled fonts. Not part of the test suite.
//
//   flutter test tool/render/render_artifact_matrix_test.dart --dart-define=OUT_DIR=C:/path --dart-define=SET=modes
//
// SET: modes | extra. The "with photographs" gallery uses a flat, clearly
// synthetic test card injected through artifactImageResolverProvider (the
// app itself has no photographs); it exists only in this tool.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/app/museum_app.dart';
import 'package:kfs_digital_museum/models/artifact.dart';
import 'package:kfs_digital_museum/models/museum_collection.dart';
import 'package:kfs_digital_museum/providers/collection_providers.dart';
import 'package:kfs_digital_museum/providers/core_providers.dart';
import 'package:kfs_digital_museum/providers/image_resolver_provider.dart';
import 'package:kfs_digital_museum/repositories/artifact_repository.dart';
import 'package:kfs_digital_museum/routing/app_router.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:material_ui/material_ui.dart';

import '../../test/helpers/test_app.dart';

const String _outDir = String.fromEnvironment('OUT_DIR', defaultValue: '.');
const String _set = String.fromEnvironment('SET', defaultValue: 'modes');

Future<void> _loadFont(String family, List<String> files) async {
  final FontLoader loader = FontLoader(family);
  for (final String file in files) {
    loader.addFont(Future.value(ByteData.view(Uint8List.fromList(File(file).readAsBytesSync()).buffer)));
  }
  await loader.load();
}

Future<void> _loadFonts() async {
  await _loadFont('Cairo', ['assets/fonts/cairo/Cairo-Variable.ttf']);
  await _loadFont('IBMPlexSansArabic', [
    for (final String w in ['Light', 'Regular', 'Medium', 'SemiBold', 'Bold'])
      'assets/fonts/ibm_plex_sans_arabic/IBMPlexSansArabic-$w.ttf',
  ]);
  await _loadFont('Inter', ['assets/fonts/inter/Inter-Variable.ttf']);
  await _loadFont('Manrope', ['assets/fonts/manrope/Manrope-Variable.ttf']);
  final String flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '';
  final File icons = File('$flutterRoot/bin/cache/artifacts/material_fonts/materialicons-regular.otf');
  if (icons.existsSync()) await _loadFont('MaterialIcons', [icons.path]);
}

class _Repo implements ArtifactRepository {
  _Repo(this.artifact);
  final Artifact artifact;
  @override
  Future<MuseumCollection> loadCollection() async =>
      MuseumCollection(artifacts: [artifact], categories: const [], museums: const [], cities: const []);
}

/// A flat synthetic test card (not a photograph).
Future<Uint8List> _testCard(int w, int h, Color color) async {
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder);
  canvas.drawRect(Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()), Paint()..color = color);
  canvas.drawLine(
    Offset.zero,
    Offset(w.toDouble(), h.toDouble()),
    Paint()
      ..color = Colors.white
      ..strokeWidth = 4,
  );
  final ui.Image image = await recorder.endRecording().toImage(w, h);
  final ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

class _Shot {
  const _Shot(this.name, this.route, this.size, this.prefs, {this.photos = false, this.scroll = 0});
  final String name;
  final String route;
  final Size size;
  final Map<String, Object> prefs;
  final bool photos;
  final double scroll;
}

List<_Shot> _shots() {
  const Size d = Size(1440, 900);
  const Size m = Size(390, 844);
  if (_set == 'modes') {
    return [
      for (final String mode in ['classic', 'cinematic', 'gallery', 'explore', 'threeD'])
        for (final Size s in [d, m])
          for (final String lang in ['ar', 'en'])
            _Shot('${mode}_${s.width.toInt()}_$lang', '/artifacts/ART-0001', s, {
              PreferenceKeys.experienceMode: mode,
              PreferenceKeys.language: lang,
            }),
    ];
  }
  return [
    for (final Size s in [d, m])
      for (final String lang in ['ar', 'en']) ...[
        _Shot('gallery-empty_${s.width.toInt()}_$lang', '/artifacts/ART-0001/gallery', s, {
          PreferenceKeys.language: lang,
        }),
        _Shot('gallery-photos_${s.width.toInt()}_$lang', '/artifacts/ART-0001/gallery?image=2', s, {
          PreferenceKeys.language: lang,
        }, photos: true),
        _Shot('reading_${s.width.toInt()}_$lang', '/artifacts/ART-0001/read', s, {PreferenceKeys.language: lang}),
      ],
    const _Shot('reading-large_390_ar', '/artifacts/ART-0001/read', m, {
      PreferenceKeys.readingTextScale: 1.6,
      PreferenceKeys.readingLineSpacing: 'airy',
    }),
    const _Shot('reading_1440_dark', '/artifacts/ART-0001/read', d, {PreferenceKeys.themePreference: 'dark'}),
    const _Shot('classic-dominant_1440_ar', '/artifacts/ART-0001', d, {PreferenceKeys.imagePresentation: 'dominant'}),
    const _Shot('classic_1440_ar_scrolled', '/artifacts/ART-0001', d, {}, scroll: 900),
    const _Shot('cinematic_1440_ar_scrolled', '/artifacts/ART-0001', d, {
      PreferenceKeys.experienceMode: 'cinematic',
    }, scroll: 900),
    const _Shot('explore_1440_ar_scrolled', '/artifacts/ART-0001', d, {
      PreferenceKeys.experienceMode: 'explore',
    }, scroll: 700),
    const _Shot('classic-photos_1440_en', '/artifacts/ART-0001', d, {PreferenceKeys.language: 'en'}, photos: true),
  ];
}

void main() {
  for (final _Shot shot in _shots()) {
    testWidgets('render ${shot.name}', (tester) async {
      await tester.runAsync(_loadFonts);
      useInMemoryPreferences({PreferenceKeys.onboardingCompleted: true, ...shot.prefs});
      tester.view.physicalSize = shot.size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
      final List<Override> overrides = [];
      if (shot.photos) {
        final List<Uint8List> cards = (await tester.runAsync(
          () async => [
            await _testCard(800, 1000, const Color(0xFF6B7F74)),
            await _testCard(1200, 800, const Color(0xFF8A7560)),
            await _testCard(900, 900, const Color(0xFF55606A)),
          ],
        ))!;
        overrides.addAll([
          artifactRepositoryProvider.overrideWithValue(
            _Repo(
              const Artifact(
                id: 'ART-0001',
                workingId: 'a01',
                sequence: 1,
                pdfPage: 2,
                source: ArtifactText({ArtifactField.name: 'كاعبر (شيخ البلد)'}),
                media: ArtifactMedia(images: ['card-1', 'card-2', 'card-3']),
              ),
            ),
          ),
          artifactImageResolverProvider.overrideWithValue(
            MapArtifactImageResolver({
              'card-1': MemoryImage(cards[0]),
              'card-2': MemoryImage(cards[1]),
              'card-3': MemoryImage(cards[2]),
            }),
          ),
        ]);
      }
      final GlobalKey boundary = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: ProviderScope(
            overrides: [
              preferencesServiceProvider.overrideWithValue(preferences),
              initialLocationProvider.overrideWithValue(shot.route),
              ...overrides,
            ],
            child: const MuseumApp(),
          ),
        ),
      );
      for (int elapsed = 0; elapsed < 2500; elapsed += 100) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      if (shot.scroll > 0) {
        final ScrollableState state = tester.state<ScrollableState>(find.byType(Scrollable).first);
        state.position.jumpTo(shot.scroll.clamp(0, state.position.maxScrollExtent));
        for (int i = 0; i < 15; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }
      final RenderRepaintBoundary render = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final ui.Image image = await render.toImage();
        final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$_outDir/${shot.name}.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
      final Object? error = tester.takeException();
      // ignore: avoid_print
      print('wrote ${shot.name}${error == null ? '' : '  EXCEPTION: $error'}');
    });
  }
}
