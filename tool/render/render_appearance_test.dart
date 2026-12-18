// Development tool: renders one route of the real app to a PNG with the
// bundled fonts, without a browser. It is not part of the test suite
// (`flutter test` runs test/ only).
//
// Usage (from the project root):
//   flutter test tool/render/render_screen_test.dart \
//     --dart-define=ROUTE=/collection --dart-define=WIDTH=1440 --dart-define=HEIGHT=900 \
//     --dart-define=OUT=C:/path/out.png \
//     --dart-define=PREFS='{"settings.language":"en","settings.themePreference":"dark"}'
//
// PREFS is a JSON object of stored preferences (keys from PreferenceKeys);
// string, bool, int, double and string-list values are supported.
// SCROLL scrolls the first scrollable down by that many pixels before the
// capture. The capture shows real glass blur only as far as the test
// renderer supports it; the browser build is the final reference.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:material_ui/material_ui.dart';

import '../../test/helpers/test_app.dart';

const String _route = String.fromEnvironment('ROUTE', defaultValue: '/');
const int _width = int.fromEnvironment('WIDTH', defaultValue: 1440);
const int _height = int.fromEnvironment('HEIGHT', defaultValue: 900);
const String _out = String.fromEnvironment('OUT', defaultValue: 'render.png');
const String _prefs = String.fromEnvironment('PREFS', defaultValue: '{}');
const int _scroll = int.fromEnvironment('SCROLL', defaultValue: 0);
const int _settleMs = int.fromEnvironment('SETTLE_MS', defaultValue: 2500);

Future<void> _loadFont(String family, List<String> files) async {
  final FontLoader loader = FontLoader(family);
  for (final String file in files) {
    final List<int> bytes = File(file).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(Uint8List.fromList(bytes).buffer)));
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

void main() {
  testWidgets('render $_route', (tester) async {
    await tester.runAsync(_loadFonts);
    final Map<String, Object> stored = {};
    (jsonDecode(_prefs) as Map<String, dynamic>).forEach((key, value) {
      stored[key] = value is List ? value.cast<String>() : value as Object;
    });
    useInMemoryPreferences(stored);
    tester.view.physicalSize = Size(_width.toDouble(), _height.toDouble());
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final PreferencesService preferences = await tester.runAsync(PreferencesService.create) as PreferencesService;
    final GlobalKey boundary = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: buildTestApp(preferences, initialLocation: _route),
      ),
    );
    for (int elapsed = 0; elapsed < _settleMs; elapsed += 100) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
    if (_scroll > 0) {
      final Finder scrollable = find.byType(Scrollable);
      if (scrollable.evaluate().isNotEmpty) {
        final ScrollableState state = tester.state<ScrollableState>(scrollable.first);
        state.position.jumpTo(_scroll.toDouble().clamp(0, state.position.maxScrollExtent));
        for (int i = 0; i < 15; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }
    }
    final RenderRepaintBoundary render = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final ui.Image image = await render.toImage();
      final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
      File(_out).writeAsBytesSync(png!.buffer.asUint8List());
    });
    // ignore: avoid_print
    print('wrote $_out');
  });
}
