import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/theme/app_theme.dart';
import 'package:kfs_digital_museum/widgets/navigation/liquid_lens.dart';
import 'package:kfs_digital_museum/widgets/navigation/liquid_tab_bar.dart';
import 'package:material_ui/material_ui.dart';

/// A bar of three items that reports selections; the host follows them
/// after [followDelay] (null = the host never follows, like a cancelled
/// navigation), like the router does in the app.
class _Host extends StatefulWidget {
  const _Host({super.key, required this.selections, this.initial = 0, this.followDelay = Duration.zero});

  final List<int> selections;
  final int? initial;
  final Duration? followDelay;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late int? selected = widget.initial;

  void select(int? index) => setState(() => selected = index);

  @override
  Widget build(BuildContext context) {
    return LiquidTabBar(
      items: const [
        LiquidTabItemData(key: ValueKey('item-0'), icon: Icons.home_outlined, selectedIcon: Icons.home, label: 'One'),
        LiquidTabItemData(key: ValueKey('item-1'), icon: Icons.star_border, selectedIcon: Icons.star, label: 'Two'),
        LiquidTabItemData(
          key: ValueKey('item-2'),
          icon: Icons.favorite_border,
          selectedIcon: Icons.favorite,
          label: 'Three',
        ),
      ],
      selectedIndex: selected,
      semanticLabel: 'Main navigation',
      onSelected: (index) {
        widget.selections.add(index);
        final Duration? delay = widget.followDelay;
        if (delay == null) return;
        if (delay == Duration.zero) {
          select(index);
        } else {
          Future<void>.delayed(delay, () {
            if (mounted) select(index);
          });
        }
      },
    );
  }
}

Future<void> _pump(
  WidgetTester tester, {
  required List<int> selections,
  TextDirection direction = TextDirection.ltr,
  bool reduceMotion = false,
  int? initial = 0,
  Duration? followDelay = Duration.zero,
  Key? hostKey,
}) async {
  tester.view.physicalSize = const Size(390, 300);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.build(const AppThemeRequest(variant: AppThemeVariant.light)),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: Directionality(textDirection: direction, child: child!),
      ),
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 360,
            child: _Host(key: hostKey, selections: selections, initial: initial, followDelay: followDelay),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

LiquidTabBarState _bar(WidgetTester tester) => tester.state<LiquidTabBarState>(find.byType(LiquidTabBar));

/// Centre of the lens on screen.
double _lensCenterX(WidgetTester tester) => tester.getCenter(find.byType(LiquidLens)).dx;

void main() {
  testWidgets('every item offers at least a 48 px touch target and its own semantics', (tester) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await _pump(tester, selections: []);
    for (int i = 0; i < 3; i++) {
      final Size size = tester.getSize(find.byKey(ValueKey('item-$i')));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(size.width, greaterThanOrEqualTo(48));
    }
    final one = tester.getSemantics(find.bySemanticsLabel('One'));
    expect(one, isSemantics(isButton: true, isSelected: true, isInMutuallyExclusiveGroup: true));
    expect(tester.getSemantics(find.bySemanticsLabel('Two')), isSemantics(isButton: true, isSelected: false));
    expect(find.bySemanticsLabel('Main navigation'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the lens springs to a tapped item and settles exactly there', (tester) async {
    final List<int> selections = [];
    await _pump(tester, selections: selections);
    final double start = _lensCenterX(tester);
    expect(start, closeTo(tester.getCenter(find.byKey(const ValueKey('item-0'))).dx, 0.5));

    await tester.tap(find.byKey(const ValueKey('item-2')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    // In flight: between the two items, still animating.
    expect(_bar(tester).isAnimating, isTrue);
    final double midway = _lensCenterX(tester);
    expect(midway, greaterThan(start));
    expect(midway, lessThan(tester.getCenter(find.byKey(const ValueKey('item-2'))).dx));

    await tester.pumpAndSettle();
    expect(selections, [2]);
    expect(_bar(tester).lensPosition, closeTo(2, 0.001));
    expect(_lensCenterX(tester), closeTo(tester.getCenter(find.byKey(const ValueKey('item-2'))).dx, 0.5));
    // The selected icon switched to its filled form.
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.byIcon(Icons.home_outlined), findsOneWidget);
  });

  testWidgets('rapid taps retarget the lens mid-flight and end on the last tapped item', (tester) async {
    final List<int> selections = [];
    // The host follows each selection a little later, like a router.
    await _pump(tester, selections: selections, followDelay: const Duration(milliseconds: 30));

    await tester.tap(find.byKey(const ValueKey('item-2')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    final double positionBefore = _bar(tester).lensPosition;
    expect(positionBefore, greaterThan(0));
    // Retarget while it is still travelling towards the third item.
    await tester.tap(find.byKey(const ValueKey('item-1')));
    await tester.pump();
    // No jump: the lens continues from where it was.
    expect(_bar(tester).lensPosition, closeTo(positionBefore, 0.2));
    await tester.pump(const Duration(milliseconds: 16));
    await tester.tap(find.byKey(const ValueKey('item-0')));
    await tester.pump(const Duration(milliseconds: 16));
    await tester.tap(find.byKey(const ValueKey('item-1')));
    await tester.pumpAndSettle();

    expect(selections, [2, 1, 0, 1]);
    expect(_bar(tester).shownIndex, 1);
    expect(_bar(tester).lensPosition, closeTo(1, 0.001));
    expect(_bar(tester).isAnimating, isFalse);
  });

  testWidgets('the lens never bounces back to a page passed on the way', (tester) async {
    final List<int> selections = [];
    await _pump(tester, selections: selections, followDelay: const Duration(milliseconds: 50));
    await tester.tap(find.byKey(const ValueKey('item-1')));
    await tester.pump(const Duration(milliseconds: 10));
    await tester.tap(find.byKey(const ValueKey('item-2')));
    // The host now reports the intermediate selection (1) first.
    final List<int?> shown = [];
    for (int i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      shown.add(_bar(tester).shownIndex);
    }
    await tester.pumpAndSettle();
    expect(shown.every((index) => index == 2), isTrue, reason: '$shown');
    expect(_bar(tester).lensPosition, closeTo(2, 0.001));
  });

  testWidgets('tapping the item already on its way does not navigate twice', (tester) async {
    final List<int> selections = [];
    await _pump(tester, selections: selections, followDelay: null);
    await tester.tap(find.byKey(const ValueKey('item-1')));
    await tester.pump(const Duration(milliseconds: 20));
    await tester.tap(find.byKey(const ValueKey('item-1')));
    await tester.pump(const Duration(milliseconds: 20));
    await tester.tap(find.byKey(const ValueKey('item-1')));
    expect(selections, [1]);
    // The host never followed (a cancelled navigation): after the timeout
    // the bar shows the real selection again.
    await tester.pump(LiquidTabBar.pendingTimeout);
    await tester.pumpAndSettle();
    expect(_bar(tester).shownIndex, 0);
    expect(_bar(tester).lensPosition, closeTo(0, 0.001));
  });

  testWidgets('the lens follows selection changes from outside (the route)', (tester) async {
    final GlobalKey<_HostState> host = GlobalKey<_HostState>();
    await _pump(tester, selections: [], hostKey: host);
    host.currentState!.select(2);
    await tester.pumpAndSettle();
    expect(_bar(tester).lensPosition, closeTo(2, 0.001));

    // Not one of the items (e.g. a page of the More menu): the lens fades out.
    host.currentState!.select(null);
    await tester.pumpAndSettle();
    expect(_bar(tester).shownIndex, isNull);
    final FadeTransition fade = tester.widget<FadeTransition>(
      find.ancestor(of: find.byType(LiquidLens), matching: find.byType(FadeTransition)).first,
    );
    expect(fade.opacity.value, 0);

    // Coming back appears in place, without sliding from a stale position.
    host.currentState!.select(1);
    await tester.pump();
    expect(_bar(tester).lensPosition, 1);
    await tester.pumpAndSettle();
    expect(fade.opacity.value, 1);
  });

  testWidgets('right-to-left: item 0 is on the right and the lens is mirrored', (tester) async {
    await _pump(tester, selections: [], direction: TextDirection.rtl);
    final double first = tester.getCenter(find.byKey(const ValueKey('item-0'))).dx;
    final double last = tester.getCenter(find.byKey(const ValueKey('item-2'))).dx;
    expect(first, greaterThan(last));
    expect(_lensCenterX(tester), closeTo(first, 0.5));

    await tester.tap(find.byKey(const ValueKey('item-2')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    // Travelling leftwards.
    expect(_lensCenterX(tester), lessThan(first));
    await tester.pumpAndSettle();
    expect(_lensCenterX(tester), closeTo(last, 0.5));
  });

  testWidgets('reduced motion: the lens moves instantly, items do not scale', (tester) async {
    final List<int> selections = [];
    await _pump(tester, selections: selections, reduceMotion: true);
    final TestGesture gesture = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('item-1'))));
    await tester.pump();
    final AnimatedScale scale = tester.widget<AnimatedScale>(
      find.descendant(of: find.byKey(const ValueKey('item-1')), matching: find.byType(AnimatedScale)),
    );
    expect(scale.scale, 1);
    await gesture.up();
    await tester.pump();
    expect(_bar(tester).isAnimating, isFalse);
    expect(_bar(tester).lensPosition, 1);
    expect(_lensCenterX(tester), closeTo(tester.getCenter(find.byKey(const ValueKey('item-1'))).dx, 0.5));
    await tester.pumpAndSettle();
  });

  testWidgets('touch-down scales the item and release springs it back', (tester) async {
    await _pump(tester, selections: []);
    Finder scaleOf(int i) => find.descendant(of: find.byKey(ValueKey('item-$i')), matching: find.byType(AnimatedScale));
    final TestGesture gesture = await tester.startGesture(tester.getCenter(find.byKey(const ValueKey('item-2'))));
    await tester.pump();
    expect(tester.widget<AnimatedScale>(scaleOf(2)).scale, lessThan(1));
    await gesture.up();
    await tester.pump();
    expect(tester.widget<AnimatedScale>(scaleOf(2)).scale, 1);
    await tester.pumpAndSettle();
  });

  for (final TextDirection direction in TextDirection.values) {
    testWidgets('keyboard: Tab focuses, arrows move in visual order, Enter/Space activate ($direction)', (
      tester,
    ) async {
      final List<int> selections = [];
      await _pump(tester, selections: selections, direction: direction);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      FocusNode? focused() => FocusManager.instance.primaryFocus;
      expect(focused()?.debugLabel, 'LiquidTabBar item 0');

      // The arrow pointing towards the next item on screen moves to it.
      final LogicalKeyboardKey towardsNext = direction == TextDirection.rtl
          ? LogicalKeyboardKey.arrowLeft
          : LogicalKeyboardKey.arrowRight;
      await tester.sendKeyEvent(towardsNext);
      await tester.pump();
      expect(focused()?.debugLabel, 'LiquidTabBar item 1');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(selections, [1]);
      expect(_bar(tester).lensPosition, closeTo(1, 0.001));

      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      expect(focused()?.debugLabel, 'LiquidTabBar item 2');
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(selections, [1, 2]);

      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(focused()?.debugLabel, 'LiquidTabBar item 0');
    });
  }

  testWidgets('a focused item shows a visible focus ring', (tester) async {
    await _pump(tester, selections: []);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final Iterable<Widget> rings = tester.widgetList(
      find.descendant(
        of: find.byType(LiquidTabBar),
        matching: find.byWidgetPredicate((w) => w.runtimeType.toString() == 'FocusRing'),
      ),
    );
    expect(rings.where((w) => (w as dynamic).focused == true), hasLength(1));
  });
}
