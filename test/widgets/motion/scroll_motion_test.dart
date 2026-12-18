import 'package:flutter/rendering.dart' show RenderFlow;
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/widgets/motion/entrance.dart';
import 'package:kfs_digital_museum/widgets/motion/parallax.dart';
import 'package:kfs_digital_museum/widgets/motion/reveal_on_scroll.dart';
import 'package:material_ui/material_ui.dart';

Widget _page({required List<Widget> children, ScrollController? controller, bool reduceMotion = false}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(size: const Size(400, 600), disableAnimations: reduceMotion),
      child: SingleChildScrollView(controller: controller, child: Column(children: children)),
    ),
  );
}

void main() {
  const ValueKey<String> windowKey = ValueKey('window');
  const ValueKey<String> layerKey = ValueKey('layer');

  Widget band({double lag = 0.4}) => SizedBox(
        key: windowKey,
        height: 200,
        child: ScrollParallax(lag: lag, travel: 240, child: const ColoredBox(key: layerKey, color: Color(0xFF000000))),
      );

  group('ScrollParallax', () {
    testWidgets('lays the layer out taller than its window, so it can travel', (tester) async {
      await tester.pumpWidget(_page(children: [const SizedBox(height: 400), band()]));
      expect(tester.getSize(find.byKey(layerKey)).height, 200 + 240);
    });

    testWidgets('the layer moves at (1 − lag) of the page speed', (tester) async {
      final ScrollController controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_page(controller: controller, children: [const SizedBox(height: 500), band(), const SizedBox(height: 800)]));
      double windowTop() => tester.getRect(find.byKey(windowKey)).top;
      // getRect does not see the paint transform; read it from the Flow.
      final RenderFlow flow = tester.renderObject<RenderFlow>(find.byType(Flow));
      double paintedTop() {
        final Matrix4 transform = Matrix4.identity();
        flow.applyPaintTransform(flow.firstChild!, transform);
        return windowTop() + transform.getTranslation().y;
      }

      controller.jumpTo(100);
      await tester.pump();
      final double window0 = windowTop(), layer0 = paintedTop();
      controller.jumpTo(160);
      await tester.pump();
      final double windowMoved = windowTop() - window0;
      final double layerMoved = paintedTop() - layer0;
      expect(windowMoved, closeTo(-60, 0.01));
      expect(layerMoved, closeTo(windowMoved * (1 - 0.4), 0.5));
    });

    testWidgets('stays still with reduced motion', (tester) async {
      final ScrollController controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_page(
        reduceMotion: true,
        controller: controller,
        children: [const SizedBox(height: 300), band(), const SizedBox(height: 800)],
      ));
      // The layer only fills its window (no travel)...
      expect(tester.getSize(find.byKey(layerKey)).height, 200);
      // ...and is painted without any shift, also while the page scrolls.
      // (The Flow stays in the tree on purpose: removing it would rebuild the
      // layer from scratch whenever reduced motion is toggled.)
      final RenderFlow flow = tester.renderObject<RenderFlow>(find.byType(Flow));
      double shift() {
        final Matrix4 transform = Matrix4.identity();
        flow.applyPaintTransform(flow.firstChild!, transform);
        return transform.getTranslation().y;
      }

      expect(shift(), 0);
      controller.jumpTo(250);
      await tester.pump();
      expect(shift(), 0);
    });

    testWidgets('follows a live reduced-motion toggle (layout as well as paint)', (tester) async {
      final ScrollController controller = ScrollController();
      addTearDown(controller.dispose);
      Widget page({required bool reduce}) => _page(
            reduceMotion: reduce,
            controller: controller,
            children: [const SizedBox(height: 300), band(), const SizedBox(height: 800)],
          );
      double shift() {
        final RenderFlow flow = tester.renderObject<RenderFlow>(find.byType(Flow));
        final Matrix4 transform = Matrix4.identity();
        flow.applyPaintTransform(flow.firstChild!, transform);
        return transform.getTranslation().y;
      }

      await tester.pumpWidget(page(reduce: false));
      controller.jumpTo(150);
      await tester.pump();
      expect(tester.getSize(find.byKey(layerKey)).height, 200 + 240);

      // Turned on: the layer shrinks back to its window and stops shifting
      // (a stale, taller layout would leave it misaligned).
      await tester.pumpWidget(page(reduce: true));
      expect(tester.getSize(find.byKey(layerKey)).height, 200);
      expect(shift(), 0);

      // Turned off again: the layer is tall enough to travel; with a stale
      // window-high layout it would shift up and leave a gap at the bottom.
      await tester.pumpWidget(page(reduce: false));
      expect(tester.getSize(find.byKey(layerKey)).height, 200 + 240);
      expect(shift(), inInclusiveRange(-240, 0));
    });
  });

  group('RevealOnScroll', () {
    testWidgets('a single scroll jump reveals a card that comes into view', (tester) async {
      final ScrollController controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_page(controller: controller, children: [
        const SizedBox(height: 1200),
        const RevealOnScroll(child: SizedBox(key: ValueKey('card'), height: 100)),
        const SizedBox(height: 1200),
      ]));
      await tester.pumpAndSettle();
      Entrance entrance() => tester.widget<Entrance>(find.byType(Entrance));
      expect(entrance().play, isFalse);

      controller.jumpTo(900); // one jump, no further scroll events
      await tester.pumpAndSettle();
      expect(entrance().play, isTrue);
    });

    testWidgets('a card below the fold stays hidden until it is reached', (tester) async {
      await tester.pumpWidget(_page(children: [
        const SizedBox(height: 1200),
        const RevealOnScroll(child: SizedBox(height: 100)),
      ]));
      await tester.pumpAndSettle();
      expect(tester.widget<Entrance>(find.byType(Entrance)).play, isFalse);
    });
  });
}
