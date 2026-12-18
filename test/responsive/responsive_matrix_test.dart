// Lays out every Phase 2 page at five window sizes, in Arabic (RTL) and
// English (LTR), scrolls each page from top to bottom and fails on any
// layout error. In tests an overflow is reported as an exception, so this is
// the proof that no page overflows at these sizes (release web builds do not
// report overflows at all).
//
// The test font draws every glyph as a full em square, which is wider than
// the real fonts: a page that fits here has spare room in the browser.
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show FlutterExceptionHandler;
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

const Map<String, Size> _sizes = {
  'desktop 1440×900': Size(1440, 900),
  'laptop 1024×768': Size(1024, 768),
  'tablet 768×1024': Size(768, 1024),
  'phone 390×844': Size(390, 844),
  'small phone 360×640': Size(360, 640),
};

const List<String> _routes = [
  '/',
  '/welcome',
  '/design-system/foundations',
  '/design-system/components',
  '/design-system/motion',
  '/design-system/viewer',
  '/artifacts/ART-0005',
  '/collection',
  '/categories',
  '/search',
  '/favorites',
  '/about',
  '/settings',
  '/no-such-page',
];

/// Public pages checked at the largest text size as well.
const List<String> _largeTextRoutes = ['/', '/collection', '/categories', '/artifacts/ART-0005', '/settings'];

const List<String> _themes = ['light', 'dark', 'midnight'];

/// Pumps frames without waiting for idle: some pages run endless, gentle
/// animations (loading shimmer, auto-rotation) that never settle.
Future<void> _settle(WidgetTester tester) async {
  for (int i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

/// The largest vertical scrollable on screen (the page body).
ScrollPosition? _pageScroll(WidgetTester tester) {
  ScrollPosition? best;
  for (final ScrollableState state in tester.stateList<ScrollableState>(find.byType(Scrollable))) {
    final ScrollPosition position = state.position;
    if (!position.hasContentDimensions || position.axis != Axis.vertical) continue;
    if (best == null || position.viewportDimension > best.viewportDimension) best = position;
  }
  return best;
}

Future<List<String>> _layoutErrors(
  WidgetTester tester, {
  required String route,
  required Size size,
  required String language,
  required String theme,
  double textScale = 1,
}) async {
  useInMemoryPreferences({
    'settings.language': language,
    'settings.themePreference': theme,
    'onboarding.completed': true,
  });
  final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;

  final List<String> errors = [];
  final FlutterExceptionHandler? previous = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    errors.add(details.exceptionAsString().split('\n').first);
    printOnFailure(details.toString());
  };
  try {
    await tester.pumpWidget(buildTestApp(preferences, initialLocation: route));
    // Model assets load through real I/O.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await _settle(tester);

    // Walk down the page so lazily built sections are laid out too.
    for (int step = 0; step < 60; step++) {
      final ScrollPosition? position = _pageScroll(tester);
      if (position == null || position.pixels >= position.maxScrollExtent) break;
      position.jumpTo(math.min(position.pixels + position.viewportDimension * 0.8, position.maxScrollExtent));
      await _settle(tester);
    }
  } finally {
    FlutterError.onError = previous;
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    tester.view.reset();
  }
  return errors;
}

void main() {
  int index = 0;
  for (final String route in _routes) {
    for (final MapEntry<String, Size> size in _sizes.entries) {
      for (final String language in const ['ar', 'en']) {
        final String theme = _themes[index++ % _themes.length];
        testWidgets('$route · ${size.key} · $language · $theme: no layout errors', (tester) async {
          final List<String> errors = await _layoutErrors(
            tester,
            route: route,
            size: size.value,
            language: language,
            theme: theme,
          );
          expect(errors, isEmpty, reason: errors.join('\n'));
        });
      }
    }
  }

  // Larger system text (accessibility) on the narrowest window.
  for (final String route in _routes) {
    for (final String language in const ['ar', 'en']) {
      testWidgets('$route · 360×640 · $language · text ×1.3: no layout errors', (tester) async {
        final List<String> errors = await _layoutErrors(
          tester,
          route: route,
          size: const Size(360, 640),
          language: language,
          theme: 'light',
          textScale: 1.3,
        );
        expect(errors, isEmpty, reason: errors.join('\n'));
      });
    }
  }

  // Text ×1.5 on public pages (narrowest window, and a laptop window).
  for (final String route in _largeTextRoutes) {
    for (final Size size in const [Size(360, 640), Size(1024, 768)]) {
      for (final String language in const ['ar', 'en']) {
        testWidgets('$route · ${size.width.toInt()}×${size.height.toInt()} · $language · text ×1.5: no layout errors', (tester) async {
          final List<String> errors = await _layoutErrors(
            tester,
            route: route,
            size: size,
            language: language,
            theme: 'light',
            textScale: 1.5,
          );
          expect(errors, isEmpty, reason: errors.join('\n'));
        });
      }
    }
  }
}
