import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/widgets/motion/magnetic_hover.dart';
import 'package:kfs_digital_museum/widgets/motion/parallax.dart';
import 'package:material_ui/material_ui.dart';

/// A child with state of its own, to see whether it survives.
class _Probe extends StatefulWidget {
  const _Probe({this.focusNode});

  final FocusNode? focusNode;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  Widget build(BuildContext context) => SizedBox(
        width: 200,
        height: 120,
        child: TextButton(focusNode: widget.focusNode, onPressed: () {}, child: const Text('probe')),
      );
}

Widget _host({required bool reduce, required Widget child, ScrollController? controller}) {
  return MaterialApp(
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
        child: SingleChildScrollView(
          controller: controller,
          child: Column(
            children: [
              const SizedBox(height: 40),
              Center(child: child),
              const SizedBox(height: 900),
            ],
          ),
        ),
      ),
    ),
  );
}

void main() {
  final Map<String, Widget Function(Widget child)> wrappers = {
    'PointerParallax + ParallaxLayer': (child) => PointerParallax(child: ParallaxLayer(depth: 1, child: child)),
    'MagneticHover': (child) => MagneticHover(child: child),
    'ScrollParallax': (child) => SizedBox(height: 160, child: ScrollParallax(lag: 0.4, child: child)),
  };

  for (final MapEntry<String, Widget Function(Widget)> wrapper in wrappers.entries) {
    testWidgets('${wrapper.key}: toggling reduced motion keeps the child\'s state and focus', (tester) async {
      final FocusNode focus = FocusNode();
      addTearDown(focus.dispose);
      Widget build({required bool reduce}) => _host(reduce: reduce, child: wrapper.value(_Probe(focusNode: focus)));

      await tester.pumpWidget(build(reduce: false));
      focus.requestFocus();
      await tester.pump();
      final State<_Probe> before = tester.state(find.byType(_Probe));
      expect(focus.hasFocus, isTrue);

      for (final bool reduce in [true, false, true]) {
        await tester.pumpWidget(build(reduce: reduce));
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.state(find.byType(_Probe)), same(before), reason: 'reduce motion: $reduce');
        expect(focus.hasFocus, isTrue, reason: 'reduce motion: $reduce');
      }
    });
  }

  /// The translation of the nearest [Transform] above the probe.
  Offset shiftOf(WidgetTester tester) {
    final Transform transform = tester.widget<Transform>(
      find.ancestor(of: find.byType(_Probe), matching: find.byType(Transform)).first,
    );
    final translation = transform.transform.getTranslation();
    return Offset(translation.x, translation.y);
  }

  Future<void> hoverNearCorner(WidgetTester tester) async {
    final TestGesture mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getTopLeft(find.byType(_Probe)) + const Offset(4, 4));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('MagneticHover leans towards the mouse, but not with reduced motion', (tester) async {
    await tester.pumpWidget(_host(reduce: false, child: const MagneticHover(child: _Probe())));
    await hoverNearCorner(tester);
    expect(shiftOf(tester).distance, greaterThan(1));

    await tester.pumpWidget(_host(reduce: true, child: const MagneticHover(child: _Probe())));
    await tester.pump(const Duration(seconds: 1));
    expect(shiftOf(tester), Offset.zero);
  });

  testWidgets('ParallaxLayer drifts with the mouse, but not with reduced motion', (tester) async {
    Widget layer() => const PointerParallax(child: ParallaxLayer(depth: 1, child: _Probe()));
    await tester.pumpWidget(_host(reduce: false, child: layer()));
    await hoverNearCorner(tester);
    expect(shiftOf(tester).distance, greaterThan(1));

    await tester.pumpWidget(_host(reduce: true, child: layer()));
    await tester.pump(const Duration(seconds: 1));
    expect(shiftOf(tester), Offset.zero);
  });
}
