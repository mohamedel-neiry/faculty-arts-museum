import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/screens/splash/splash_screen.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/theme/app_tokens.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_container.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

const ValueKey<String> enterKey = ValueKey('splash-enter');

Future<void> openSplash(WidgetTester tester, Size size, String language) async {
  useLargeViewport(tester, size: size);
  useInMemoryPreferences({'settings.language': language});
  final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(buildTestApp(preferences, initialLocation: '/splash'));
  // Past the entrance animation (frame by frame: it runs on real timers).
  for (int i = 0; i < 50; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(find.byType(SplashScreen), findsOneWidget);
}

Rect cardRect(WidgetTester tester) =>
    tester.getRect(find.ancestor(of: find.byKey(enterKey), matching: find.byType(GlassContainer)).last);

void main() {
  // Landscape windows: the mask on the left, the card on the right, in
  // both languages (the card must not flip to the left in Arabic).
  const List<Size> landscape = [Size(1440, 900), Size(1280, 720), Size(1024, 768), Size(844, 390)];
  // Portrait windows: the photograph above a compact card.
  const List<Size> portrait = [Size(320, 640), Size(360, 740), Size(390, 844), Size(430, 932), Size(820, 1180)];

  for (final String language in ['ar', 'en']) {
    for (final Size size in landscape) {
      testWidgets('$language ${size.width.toInt()}x${size.height.toInt()}: card on the right, beside the mask', (
        tester,
      ) async {
        await openSplash(tester, size, language);
        final Rect card = cardRect(tester);
        expect(card.left, greaterThanOrEqualTo(size.width * 0.5), reason: 'card must sit in the right column');
        expect(card.right, lessThanOrEqualTo(size.width));
        expect(card.width, lessThanOrEqualTo(400));
        expect(card.top, greaterThanOrEqualTo(0));
        expect(card.bottom, lessThanOrEqualTo(size.height));
        expect(tester.getSize(find.byKey(enterKey)).height, greaterThanOrEqualTo(AppTargets.minTouch));
      });
    }

    for (final Size size in portrait) {
      testWidgets('$language ${size.width.toInt()}x${size.height.toInt()}: compact card centred over the full-screen photograph', (
        tester,
      ) async {
        await openSplash(tester, size, language);
        final Rect card = cardRect(tester);
        final Rect photo = tester.getRect(find.byType(Image).first);
        expect(card.left, greaterThanOrEqualTo(0));
        expect(card.right, lessThanOrEqualTo(size.width));
        expect(card.top, greaterThanOrEqualTo(0));
        expect(card.bottom, lessThanOrEqualTo(size.height));
        expect((card.center.dx - size.width / 2).abs(), lessThan(1), reason: 'centred horizontally');
        // Noticeably smaller than before, and roughly centred vertically
        // (not pinned to the top or bottom edge) over the full-screen photo.
        expect(card.width, lessThanOrEqualTo(360));
        // A little slack: the photograph has a continuous, very subtle
        // ambient zoom (see _HeroPhotograph), so its painted size drifts by
        // a percent or two from the screen's even mid-animation.
        expect(
          photo.height,
          closeTo(size.height, size.height * 0.05),
          reason: 'the photograph is the full-screen backdrop',
        );
        expect(card.center.dy, greaterThan(size.height * 0.25));
        expect(card.center.dy, lessThan(size.height * 0.75));
        final Size enter = tester.getSize(find.byKey(enterKey));
        expect(enter.height, greaterThanOrEqualTo(AppTargets.minTouch));
        expect(enter.width, greaterThanOrEqualTo(AppTargets.minTouch));
      });
    }
  }
}
