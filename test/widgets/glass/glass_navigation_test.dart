import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_navigation.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  // Regression: the bar used to stretch over the whole phone screen, so it
  // swallowed taps and drags meant for the page.
  for (final String language in const ['ar', 'en']) {
    testWidgets('phone navigation bar stays a compact bar at the bottom ($language)', (tester) async {
      useInMemoryPreferences({'settings.language': language, 'onboarding.completed': true});
      final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(buildTestApp(preferences, initialLocation: '/design-system/foundations'));
      for (int i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }

      final Rect bar = tester.getRect(find.byType(GlassNavigationBar));
      expect(bar.height, lessThan(120));
      expect(bar.bottom, 844);
      expect(bar.top, greaterThan(700));

      // The middle of the page is outside the bar, so taps and drags there
      // reach the page.
      expect(bar.contains(const Offset(195, 420)), isFalse);

      // Each destination still offers a comfortable touch target.
      for (final Element item in find.descendant(of: find.byType(GlassNavigationBar), matching: find.byType(InkWell)).evaluate()) {
        expect(item.size!.height, greaterThanOrEqualTo(48));
      }

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
