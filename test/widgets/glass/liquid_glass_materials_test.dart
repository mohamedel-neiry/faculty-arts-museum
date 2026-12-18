import 'dart:async' show unawaited;
import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/theme/app_theme.dart';
import 'package:kfs_digital_museum/theme/glass_theme.dart';
import 'package:kfs_digital_museum/widgets/glass/focus_ring.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_bottom_sheet.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_button.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_card.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_chip.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_container.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_dialog.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_icon_button.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_search_field.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_segmented_control.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_states.dart';
import 'package:kfs_digital_museum/widgets/glass/liquid_glass_painter.dart';
import 'package:kfs_digital_museum/widgets/motion/spring_press.dart';
import 'package:material_ui/material_ui.dart';

ThemeData themeFor({
  GlassClarity clarity = GlassClarity.clear,
  GlassIntensity intensity = GlassIntensity.standard,
  bool reduceTransparency = false,
  AppThemeVariant variant = AppThemeVariant.light,
}) => AppTheme.build(
  AppThemeRequest(
    variant: variant,
    language: AppLanguage.english,
    appearance: AppearanceSettings.recommended.copyWith(clarity: clarity, intensity: intensity),
    reduceTransparency: reduceTransparency,
  ),
);

Widget host(Widget child, {ThemeData? theme, bool disableAnimations = false}) => MaterialApp(
  theme: theme ?? themeFor(),
  locale: const Locale('en'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  builder: (context, app) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: disableAnimations),
    child: app!,
  ),
  home: Scaffold(body: Center(child: child)),
);

Finder blurIn(Finder of) => find.descendant(of: of, matching: find.byType(BackdropFilter));

/// The fill painted by a glass surface (the last stop of its sheen gradient).
Color fillOf(WidgetTester tester, Finder glass) {
  final DecoratedBox box = tester.widget<DecoratedBox>(
    find.descendant(of: glass, matching: find.byType(DecoratedBox)).first,
  );
  return ((box.decoration as BoxDecoration).gradient! as LinearGradient).colors.last;
}

Finder liquidPainters(Finder of, {LiquidGlassParts? parts}) => find.descendant(
  of: of,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is CustomPaint &&
        widget.painter is LiquidGlassPainter &&
        (parts == null || (widget.painter! as LiquidGlassPainter).parts == parts),
  ),
);

/// The horizontal scale applied by the nearest [SpringPress] around [of].
double pressScale(WidgetTester tester, Finder of) {
  final Finder transform = find.descendant(
    of: find.ancestor(of: of, matching: find.byType(SpringPress)).first,
    matching: find.byType(Transform),
  );
  return tester.widget<Transform>(transform.first).transform.entry(0, 0);
}

void main() {
  group('materials and clarity', () {
    for (final GlassClarity clarity in GlassClarity.values) {
      testWidgets('every material paints its theme fill and blur with ${clarity.name} glass', (tester) async {
        final ThemeData theme = themeFor(clarity: clarity);
        final GlassTheme glass = theme.extension<GlassTheme>()!;
        await tester.pumpWidget(
          host(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final GlassMaterial material in GlassMaterial.values)
                  GlassContainer(key: ValueKey(material), material: material, width: 200, height: 60),
              ],
            ),
            theme: theme,
          ),
        );
        for (final GlassMaterial material in GlassMaterial.values) {
          final Finder surface = find.byKey(ValueKey(material));
          expect(fillOf(tester, surface), glass.fillForMaterial(material), reason: material.name);
          final bool blurs = glass.blurForMaterial(material) >= 0.5;
          expect(blurIn(surface), blurs ? findsOneWidget : findsNothing, reason: material.name);
        }
        // Edge glass is only a rim: no fill and no blur, whatever the clarity.
        expect(glass.fillForMaterial(GlassMaterial.edge).a, 0);
        expect(blurIn(find.byKey(const ValueKey(GlassMaterial.edge))), findsNothing);
      });
    }

    test('clear glass is the most transparent and least blurred; frosted the most diffused', () {
      final GlassTheme clear = themeFor(clarity: GlassClarity.clear).extension<GlassTheme>()!;
      final GlassTheme balanced = themeFor(clarity: GlassClarity.balanced).extension<GlassTheme>()!;
      final GlassTheme frosted = themeFor(clarity: GlassClarity.frosted).extension<GlassTheme>()!;
      for (final GlassMaterial material in [GlassMaterial.crystal, GlassMaterial.liquid, GlassMaterial.floating]) {
        expect(
          clear.fillForMaterial(material).a,
          lessThan(balanced.fillForMaterial(material).a),
          reason: material.name,
        );
        expect(
          balanced.fillForMaterial(material).a,
          lessThan(frosted.fillForMaterial(material).a),
          reason: material.name,
        );
        expect(clear.blurForMaterial(material), lessThan(balanced.blurForMaterial(material)), reason: material.name);
        expect(balanced.blurForMaterial(material), lessThan(frosted.blurForMaterial(material)), reason: material.name);
        // Clear glass blurs only a little (spec Part 5: not heavily frosted by default).
        expect(clear.blurForMaterial(material), lessThanOrEqualTo(10), reason: material.name);
      }
      // Soft frosted glass exists for readability: clear glass does not thin it.
      expect(clear.fillForMaterial(GlassMaterial.frosted), balanced.fillForMaterial(GlassMaterial.frosted));
      expect(clear.blurForMaterial(GlassMaterial.frosted), balanced.blurForMaterial(GlassMaterial.frosted));
      // The hierarchy: crystal is the most transparent, frosted the most filled.
      expect(clear.fillForMaterial(GlassMaterial.crystal).a, lessThan(clear.fillForMaterial(GlassMaterial.liquid).a));
      expect(clear.fillForMaterial(GlassMaterial.liquid).a, lessThan(clear.fillForMaterial(GlassMaterial.frosted).a));
    });

    testWidgets('the default material of each level is unchanged (older API)', (tester) async {
      final GlassTheme glass = themeFor().extension<GlassTheme>()!;
      await tester.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final GlassLevel level in GlassLevel.values)
                GlassContainer(key: ValueKey(level), level: level, width: 120, height: 40),
            ],
          ),
        ),
      );
      for (final GlassLevel level in GlassLevel.values) {
        expect(fillOf(tester, find.byKey(ValueKey(level))), glass.fillForMaterial(level.material), reason: level.name);
      }
    });
  });

  group('optics', () {
    testWidgets('the liquid optics are painted in their own RepaintBoundary, under and over the content', (
      tester,
    ) async {
      const Key key = ValueKey('glass');
      await tester.pumpWidget(host(const GlassContainer(key: key, width: 240, height: 120, child: Text('Label'))));
      final Finder glass = find.byKey(key);
      final Finder body = liquidPainters(glass, parts: LiquidGlassParts.body);
      final Finder rim = liquidPainters(glass, parts: LiquidGlassParts.rim);
      expect(body, findsOneWidget);
      expect(rim, findsOneWidget);
      for (final Finder painter in [body, rim]) {
        Widget? parent;
        tester.element(painter).visitAncestorElements((element) {
          parent = element.widget;
          return false;
        });
        expect(parent, isA<RepaintBoundary>(), reason: 'the static optics never repaint with the content');
      }
      // The body is painted before (under) the text, the rim after (over) it.
      final List<Element> order = [tester.element(body), tester.element(find.text('Label')), tester.element(rim)];
      final List<Element> all = find.descendant(of: glass, matching: find.byWidget(order[0].widget)).evaluate().toList()
        ..addAll(find.descendant(of: glass, matching: find.byType(Text)).evaluate())
        ..addAll(find.descendant(of: glass, matching: find.byWidget(order[2].widget)).evaluate());
      expect(all, order);
    });

    test('the painter only repaints when its inputs change', () {
      final GlassTheme glass = themeFor().extension<GlassTheme>()!;
      LiquidGlassPainter painter(LiquidGlassOptics optics) => LiquidGlassPainter(
        borderRadius: BorderRadius.circular(12),
        optics: optics,
        edge: glass.edge,
        edgeHighlight: glass.edgeHighlight,
      );
      expect(painter(glass.optics).shouldRepaint(painter(glass.optics)), isFalse);
      expect(painter(glass.optics).shouldRepaint(painter(LiquidGlassOptics.none)), isTrue);
    });

    for (final AppThemeVariant variant in AppThemeVariant.values) {
      testWidgets('${variant.name}: glass intensity changes the rim and the specular highlight', (tester) async {
        final Map<GlassIntensity, LiquidGlassOptics> painted = {};
        final Map<GlassIntensity, Color> topRim = {};
        for (final GlassIntensity intensity in GlassIntensity.values) {
          final ThemeData theme = themeFor(intensity: intensity, variant: variant);
          final GlassTheme glass = theme.extension<GlassTheme>()!;
          await tester.pumpWidget(host(const GlassContainer(width: 240, height: 120), theme: theme));
          // MaterialApp animates between themes; let it arrive.
          await tester.pumpAndSettle();
          final LiquidGlassPainter rim =
              tester
                      .widget<CustomPaint>(liquidPainters(find.byType(GlassContainer), parts: LiquidGlassParts.rim))
                      .painter!
                  as LiquidGlassPainter;
          painted[intensity] = rim.optics;
          topRim[intensity] = LiquidGlassPainter.topRimColor(rim.optics, glass.edgeHighlight);
        }
        expect(painted[GlassIntensity.soft]!.rimLight.a, lessThan(painted[GlassIntensity.standard]!.rimLight.a));
        expect(painted[GlassIntensity.standard]!.rimLight.a, lessThan(painted[GlassIntensity.rich]!.rimLight.a));
        expect(painted[GlassIntensity.soft]!.specular.a, lessThan(painted[GlassIntensity.rich]!.specular.a));
        expect(topRim[GlassIntensity.soft]!.a, lessThan(topRim[GlassIntensity.standard]!.a));
        expect(topRim[GlassIntensity.standard]!.a, lessThan(topRim[GlassIntensity.rich]!.a));
      });
    }

    test('tinted optics soften the highlight on saturated panes but keep the rim', () {
      final LiquidGlassOptics optics = themeFor().extension<GlassTheme>()!.optics;
      final LiquidGlassOptics tinted = LiquidGlassPainter.tinted(optics);
      expect(tinted.rimLight, optics.rimLight);
      expect(tinted.specular.a, lessThan(optics.specular.a));
      expect(tinted.reflection.a, lessThan(optics.reflection.a));
      expect(tinted.streak.a, 0);
      expect(LiquidGlassPainter.tinted(LiquidGlassOptics.none), LiquidGlassOptics.none);
    });
  });

  group('reduce transparency', () {
    testWidgets('solid fills, no blur and no optics on every material and control', (tester) async {
      final ThemeData theme = themeFor(reduceTransparency: true, clarity: GlassClarity.frosted);
      final GlassTheme glass = theme.extension<GlassTheme>()!;
      await tester.pumpWidget(
        host(
          SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final GlassMaterial material in GlassMaterial.values)
                  GlassContainer(key: ValueKey(material), material: material, width: 200, height: 50),
                GlassButton(label: 'Primary', onPressed: () {}),
                GlassButton(label: 'Secondary', variant: GlassButtonVariant.secondary, onPressed: () {}),
                GlassIconButton(icon: Icons.add, tooltip: 'Add', onPressed: () {}),
                GlassChip(label: 'Chip', selected: true, onPressed: () {}),
                const SizedBox(width: 300, child: GlassSearchField(hintText: 'Search')),
                SizedBox(
                  width: 300,
                  child: GlassSegmentedControl<int>(
                    segments: const [
                      GlassSegment(value: 0, label: 'A'),
                      GlassSegment(value: 1, label: 'B'),
                    ],
                    selected: 0,
                    onChanged: (_) {},
                  ),
                ),
                const GlassEmptyState(title: 'Empty'),
              ],
            ),
          ),
          theme: theme,
        ),
      );
      expect(find.byType(BackdropFilter), findsNothing);
      expect(liquidPainters(find.byType(MaterialApp)), findsNothing);
      for (final GlassMaterial material in GlassMaterial.values) {
        final Color fill = fillOf(tester, find.byKey(ValueKey(material)));
        expect(fill, glass.materialStyle(material).fallbackFill, reason: material.name);
        if (material != GlassMaterial.edge) expect(fill.a, greaterThan(0.9), reason: material.name);
      }
    });

    testWidgets('dialogs and sheets add no blur either', (tester) async {
      await tester.pumpWidget(host(const SizedBox.shrink(), theme: themeFor(reduceTransparency: true)));
      final BuildContext context = tester.element(find.byType(SizedBox).last);
      unawaited(
        showGlassDialog<void>(
          context: context,
          builder: (_) => const GlassDialog(title: 'Dialog'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(BackdropFilter), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      unawaited(showGlassBottomSheet<void>(context: context, builder: (_) => const Text('Sheet')));
      await tester.pumpAndSettle();
      expect(find.text('Sheet'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNothing);
    });
  });

  group('overlays', () {
    testWidgets('a dialog blurs only its own frosted surface, never the whole page', (tester) async {
      final ThemeData theme = themeFor();
      await tester.pumpWidget(host(const SizedBox.shrink(), theme: theme));
      final BuildContext context = tester.element(find.byType(SizedBox).last);
      unawaited(
        showGlassDialog<void>(
          context: context,
          builder: (_) => const GlassDialog(title: 'Dialog'),
        ),
      );
      await tester.pumpAndSettle();
      final Size window = tester.view.physicalSize / tester.view.devicePixelRatio;
      for (final Element filter in find.byType(BackdropFilter).evaluate()) {
        final Size size = (filter.renderObject! as RenderBox).size;
        expect(
          size.width * size.height,
          lessThan(window.width * window.height * 0.5),
          reason: 'no full-screen BackdropFilter',
        );
      }
      final GlassContainer surface = tester.widget<GlassContainer>(
        find.descendant(of: find.byType(GlassDialog), matching: find.byType(GlassContainer)).first,
      );
      expect(surface.material, GlassMaterial.frosted);
      expect(blurIn(find.byType(GlassDialog)), findsOneWidget);
      expect(tester.widget<ModalBarrier>(find.byType(ModalBarrier).last).color, theme.extension<GlassTheme>()!.barrier);
    });

    testWidgets('a bottom sheet is soft frosted glass by default', (tester) async {
      await tester.pumpWidget(host(const SizedBox.shrink()));
      final BuildContext context = tester.element(find.byType(SizedBox).last);
      unawaited(showGlassBottomSheet<void>(context: context, title: 'Sheet', builder: (_) => const Text('Body')));
      await tester.pumpAndSettle();
      final GlassContainer surface = tester.widget<GlassContainer>(
        find.descendant(of: find.byType(GlassBottomSheet), matching: find.byType(GlassContainer)).first,
      );
      expect(surface.material, GlassMaterial.frosted);
    });
  });

  group('controls', () {
    setUp(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional);
    tearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);

    testWidgets('buttons are named buttons for assistive technology and at least 48 px tall', (tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final GlassButtonVariant variant in GlassButtonVariant.values)
                GlassButton(key: ValueKey(variant), label: 'Act ${variant.name}', variant: variant, onPressed: () {}),
              GlassIconButton(icon: Icons.close, tooltip: 'Close', onPressed: () {}),
              GlassChip(label: 'Filter', selected: false, onPressed: () {}),
            ],
          ),
        ),
      );
      for (final GlassButtonVariant variant in GlassButtonVariant.values) {
        final SemanticsData node = tester.getSemantics(find.text('Act ${variant.name}')).getSemanticsData();
        expect(node.flagsCollection.isButton, isTrue, reason: variant.name);
        expect(node.flagsCollection.isFocused, isNot(Tristate.none), reason: '${variant.name} is focusable');
        expect(node.hasAction(SemanticsAction.tap), isTrue, reason: variant.name);
        expect(tester.getSize(find.byKey(ValueKey(variant))).height, greaterThanOrEqualTo(48), reason: variant.name);
      }
      final SemanticsData close = tester.getSemantics(find.byType(IconButton)).getSemanticsData();
      expect(close.flagsCollection.isButton, isTrue);
      expect('${close.label}${close.tooltip}', contains('Close'), reason: 'the tooltip names the icon button');
      expect(tester.getSize(find.byType(GlassIconButton)).height, greaterThanOrEqualTo(48));
      final SemanticsData chip = tester.getSemantics(find.text('Filter')).getSemanticsData();
      expect(chip.flagsCollection.isButton, isTrue);
      expect(
        chip.flagsCollection.isSelected,
        Tristate.isFalse,
        reason: 'a toggle chip reports that it is not selected',
      );
      expect(tester.getSize(find.byType(GlassChip)).height, greaterThanOrEqualTo(48));
      semantics.dispose();
    });

    testWidgets('keyboard focus draws the focus ring and lifts the secondary glass', (tester) async {
      await tester.pumpWidget(
        host(GlassButton(label: 'Secondary', variant: GlassButtonVariant.secondary, onPressed: () {})),
      );
      CustomPaint ring() => tester.widget<CustomPaint>(
        find.descendant(of: find.byType(FocusRing), matching: find.byType(CustomPaint)).first,
      );
      double emphasis() => tester
          .widget<GlassContainer>(find.descendant(of: find.byType(GlassButton), matching: find.byType(GlassContainer)))
          .emphasis;
      expect(ring().foregroundPainter, isNull);
      expect(emphasis(), 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(ring().foregroundPainter, isNotNull);
      expect(emphasis(), GlassButton.hoverEmphasis);
      // The secondary surface is liquid glass with its rim.
      final GlassContainer surface = tester.widget<GlassContainer>(
        find.descendant(of: find.byType(GlassButton), matching: find.byType(GlassContainer)),
      );
      expect(surface.material, GlassMaterial.liquid);
      expect(liquidPainters(find.byType(GlassButton), parts: LiquidGlassParts.rim), findsOneWidget);
    });

    testWidgets('the primary button is a tinted liquid pane with softened optics', (tester) async {
      final GlassTheme glass = themeFor().extension<GlassTheme>()!;
      await tester.pumpWidget(host(GlassButton(label: 'Go', onPressed: () {})));
      final LiquidGlassPainter painter =
          tester.widget<CustomPaint>(liquidPainters(find.byType(GlassButton))).painter! as LiquidGlassPainter;
      expect(painter.optics, LiquidGlassPainter.tinted(glass.optics));
      await tester.pumpWidget(host(const GlassButton(label: 'Off', onPressed: null)));
      expect(liquidPainters(find.byType(GlassButton)), findsNothing, reason: 'a disabled pane is flat');
    });

    for (final bool reduced in [false, true]) {
      testWidgets('press feedback springs down and back${reduced ? ' (not with reduced motion)' : ''}', (tester) async {
        int taps = 0;
        await tester.pumpWidget(
          host(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GlassButton(label: 'Press', onPressed: () => taps++),
                GlassIconButton(icon: Icons.add, tooltip: 'Add', onPressed: () => taps++),
                GlassChip(label: 'Chip', onPressed: () => taps++),
                GlassCard(
                  onTap: () => taps++,
                  child: const SizedBox(width: 200, height: 80, child: Text('Card')),
                ),
              ],
            ),
            disableAnimations: reduced,
          ),
        );
        for (final Finder target in [
          find.text('Press'),
          find.byIcon(Icons.add),
          find.text('Chip'),
          find.text('Card'),
        ]) {
          final TestGesture gesture = await tester.startGesture(tester.getCenter(target));
          await tester.pump(const Duration(milliseconds: 150));
          await tester.pump(const Duration(milliseconds: 150));
          final double down = pressScale(tester, target);
          if (reduced) {
            expect(down, 1, reason: '$target: no movement with reduced motion');
          } else {
            expect(down, lessThan(1), reason: '$target springs down while pressed');
            expect(down, greaterThan(0.94), reason: '$target: a subtle press');
          }
          await gesture.up();
          await tester.pumpAndSettle();
          expect(pressScale(tester, target), closeTo(1, 1e-3), reason: '$target springs back');
        }
        expect(taps, 4);
      });
    }

    testWidgets('a chip toggles and reports the selected state; off is crystal, on is liquid', (tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      bool selected = false;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) =>
                GlassChip(label: 'Statues', selected: selected, onPressed: () => setState(() => selected = !selected)),
          ),
        ),
      );
      GlassContainer surface() => tester.widget<GlassContainer>(find.byKey(const ValueKey('glass-chip-surface')));
      expect(surface().material, GlassMaterial.crystal);
      await tester.tap(find.text('Statues'));
      await tester.pumpAndSettle();
      expect(selected, isTrue);
      expect(surface().material, GlassMaterial.liquid);
      expect(tester.getSemantics(find.text('Statues')).getSemanticsData().flagsCollection.isSelected, Tristate.isTrue);
      expect(find.byIcon(Icons.check), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('a removable chip has a separate, named remove button', (tester) async {
      int removed = 0;
      await tester.pumpWidget(
        host(
          GlassChip(label: 'Deities', onPressed: () {}, onDeleted: () => removed++, deleteTooltip: 'Remove Deities'),
        ),
      );
      await tester.tap(find.byTooltip('Remove Deities'));
      expect(removed, 1);
    });

    testWidgets('an icon button uses crystal glass by default and the material it is given', (tester) async {
      await tester.pumpWidget(
        host(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlassIconButton(key: const ValueKey('a'), icon: Icons.add, tooltip: 'A', onPressed: () {}),
              GlassIconButton(
                key: const ValueKey('b'),
                icon: Icons.remove,
                tooltip: 'B',
                material: GlassMaterial.floating,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      GlassContainer of(String key) => tester.widget<GlassContainer>(
        find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(GlassContainer)),
      );
      expect(of('a').material ?? of('a').level.material, GlassMaterial.crystal);
      expect(of('b').material, GlassMaterial.floating);
    });

    testWidgets('a hovered search field moves towards floating glass; focus tints the rim', (tester) async {
      final ThemeData theme = themeFor();
      await tester.pumpWidget(
        host(
          const SizedBox(width: 320, child: GlassSearchField(hintText: 'Search')),
          theme: theme,
        ),
      );
      GlassContainer surface() => tester.widget<GlassContainer>(find.byType(GlassContainer));
      expect(surface().material, GlassMaterial.liquid);
      expect(surface().emphasis, 0);
      final TestGesture mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(GlassSearchField)));
      await tester.pump();
      expect(surface().emphasis, greaterThan(0));
      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(surface().edgeColor, theme.colorScheme.primary);
    });

    testWidgets('the status disc of empty and error states is crystal glass without blur', (tester) async {
      await tester.pumpWidget(host(const GlassEmptyState(title: 'Nothing here', message: 'Yet')));
      final GlassContainer disc = tester.widget<GlassContainer>(find.byKey(const ValueKey('glass-status-disc')));
      expect(disc.material, GlassMaterial.crystal);
      expect(blurIn(find.byKey(const ValueKey('glass-status-disc'))), findsNothing);
      expect(find.text('Nothing here'), findsOneWidget);
    });
  });
}
