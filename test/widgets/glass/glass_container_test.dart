import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/theme/app_theme.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_container.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child, {bool reduceTransparency = false}) => MaterialApp(
      theme: AppTheme.build(AppThemeRequest.identity(variant: AppThemeVariant.light, language: AppLanguage.english, reduceTransparency: reduceTransparency)),
      home: Scaffold(body: Center(child: SizedBox(width: 200, height: 120, child: child))),
    );

Finder _blurIn(Key key) => find.descendant(of: find.byKey(key), matching: find.byType(BackdropFilter));

/// The fill painted by the surface (its sheen gradient's last stop).
Color _fillOf(WidgetTester tester, Key key) {
  final DecoratedBox box = tester.widget<DecoratedBox>(
    find.descendant(of: find.byKey(key), matching: find.byType(DecoratedBox)).first,
  );
  final LinearGradient gradient = (box.decoration as BoxDecoration).gradient! as LinearGradient;
  return gradient.colors.last;
}

void main() {
  testWidgets('glass blurs its backdrop by default', (tester) async {
    const Key key = ValueKey('glass');
    await tester.pumpWidget(_host(const GlassContainer(key: key)));
    expect(_blurIn(key), findsOneWidget);
  });

  testWidgets('blurBackdrop: false keeps the same fill but adds no blur', (tester) async {
    const Key blurred = ValueKey('blurred');
    const Key sharp = ValueKey('sharp');
    await tester.pumpWidget(_host(const Column(
      children: [
        Expanded(child: GlassContainer(key: blurred)),
        Expanded(child: GlassContainer(key: sharp, blurBackdrop: false)),
      ],
    )));
    expect(_blurIn(sharp), findsNothing);
    expect(_blurIn(blurred), findsOneWidget);
    expect(_fillOf(tester, sharp), _fillOf(tester, blurred), reason: 'only the blur is dropped, not the glass');
  });

  testWidgets('glass nested inside glass does not blur again', (tester) async {
    const Key inner = ValueKey('inner');
    await tester.pumpWidget(_host(const GlassContainer(
      blurBackdrop: false,
      child: GlassContainer(key: inner),
    )));
    expect(_blurIn(inner), findsNothing);
  });

  testWidgets('reduce transparency removes every blur', (tester) async {
    const Key key = ValueKey('glass');
    await tester.pumpWidget(_host(const GlassContainer(key: key), reduceTransparency: true));
    expect(_blurIn(key), findsNothing);
  });
}
