import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/theme/app_theme.dart';
import 'package:kfs_digital_museum/widgets/glass/focus_ring.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);

  CustomPainter? ringPainter(WidgetTester tester) => tester
      .widget<CustomPaint>(find.descendant(of: find.byType(FocusRing), matching: find.byType(CustomPaint)).first)
      .foregroundPainter;

  testWidgets('the ring appears as soon as the keyboard is used, without any rebuild', (tester) async {
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTouch;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(const AppThemeRequest.identity(variant: AppThemeVariant.light, language: AppLanguage.english)),
      home: Center(
        child: FocusRing(
          focused: true,
          borderRadius: BorderRadius.circular(8),
          child: const SizedBox.square(dimension: 48),
        ),
      ),
    ));
    // Mouse / touch: no ring, even on the focused control.
    expect(ringPainter(tester), isNull);

    // Switching to the keyboard changes only FocusManager's highlight mode;
    // nothing else rebuilds the ring.
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
    await tester.pump();
    expect(ringPainter(tester), isNotNull);

    // And back to the mouse.
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTouch;
    await tester.pump();
    expect(ringPainter(tester), isNull);
  });

  testWidgets('stops listening when removed', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(const AppThemeRequest.identity(variant: AppThemeVariant.light, language: AppLanguage.english)),
      home: const FocusRing(focused: false, borderRadius: BorderRadius.zero, child: SizedBox()),
    ));
    await tester.pumpWidget(const SizedBox());
    // A listener left behind would call setState on a disposed State.
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
