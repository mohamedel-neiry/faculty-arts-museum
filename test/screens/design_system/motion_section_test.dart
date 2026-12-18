import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/providers/settings_provider.dart';
import 'package:kfs_digital_museum/screens/design_system/sections/motion_section.dart';
import 'package:kfs_digital_museum/screens/design_system/widgets/motion_demos/hover_demo.dart';
import 'package:kfs_digital_museum/screens/design_system/widgets/motion_demos/motion_status_panel.dart';
import 'package:kfs_digital_museum/screens/design_system/widgets/motion_demos/motion_token_samples.dart';
import 'package:kfs_digital_museum/screens/design_system/widgets/motion_demos/parallax_demo.dart';
import 'package:kfs_digital_museum/screens/design_system/widgets/motion_demos/reveal_demo.dart';
import 'package:kfs_digital_museum/screens/design_system/widgets/motion_demos/staggered_entrance_demo.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/theme/app_motion.dart';
import 'package:kfs_digital_museum/widgets/brand/museum_emblem.dart';
import 'package:kfs_digital_museum/widgets/motion/parallax.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

const String _motionPath = '/design-system/motion';

/// Opens the motion section in [language] on a [size] window and waits
/// for the page entrance to finish.
Future<ProviderContainer> _pumpMotion(
  WidgetTester tester, {
  Size size = const Size(1440, 900),
  AppLanguage language = AppLanguage.arabic,
  bool reduceMotion = false,
}) async {
  useInMemoryPreferences({PreferenceKeys.language: language.code, PreferenceKeys.reduceMotion: reduceMotion});
  final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
  useLargeViewport(tester, size: size);
  await tester.pumpWidget(buildTestApp(preferences, initialLocation: _motionPath));
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(MotionSection)));
}

AppLocalizations _l10n(WidgetTester tester) => AppLocalizations.of(tester.element(find.byType(MotionSection)));

/// The page's own scrollable (not the navigation rail's).
Finder get _page => find.descendant(of: find.byType(MotionSection), matching: find.byType(Scrollable)).first;

/// Scrolls the page in steps until [finder] is built, then centres it (the
/// glass app bar covers the top edge of the page).
///
/// Scrolls through the scroll position rather than with drag gestures, so
/// it does not depend on what lies under the middle of the window.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  final ScrollPosition position = tester.state<ScrollableState>(_page).position;
  while (finder.evaluate().isEmpty && position.pixels < position.maxScrollExtent) {
    position.jumpTo(math.min(position.pixels + 240, position.maxScrollExtent));
    await tester.pump();
  }
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pumpAndSettle();
}

/// Scrolls to the very end of the page in steps, laying out every block.
Future<void> _scrollToEnd(WidgetTester tester) async {
  final ScrollPosition position = tester.state<ScrollableState>(_page).position;
  while (position.pixels < position.maxScrollExtent) {
    position.jumpTo(math.min(position.pixels + 240, position.maxScrollExtent));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

double _opacityIn(WidgetTester tester, Finder ancestor) =>
    tester.widget<Opacity>(find.descendant(of: ancestor, matching: find.byType(Opacity)).first).opacity;

void main() {
  group('layout', () {
    const List<Size> sizes = [Size(360, 640), Size(390, 844), Size(768, 1024), Size(1280, 800), Size(1440, 900)];
    for (final AppLanguage language in AppLanguage.values) {
      for (final Size size in sizes) {
        testWidgets('${language.code} ${size.width.toInt()}x${size.height.toInt()}: no overflow', (tester) async {
          await _pumpMotion(tester, size: size, language: language);
          final AppLocalizations l10n = _l10n(tester);
          final TextDirection expected = language == AppLanguage.arabic ? TextDirection.rtl : TextDirection.ltr;
          expect(Directionality.of(tester.element(find.byType(MotionSection))), expected);
          expect(find.text(l10n.dsMotionTitle), findsWidgets);
          expect(find.text(l10n.motionStatusTitle), findsWidgets);

          // Scroll through the whole page, so every block is built and laid out.
          await _scrollToEnd(tester);
          // The last block was built (it may already have scrolled past the top).
          expect(find.text(l10n.motionRevealTitle, skipOffstage: false), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  group('duration and curve samples', () {
    testWidgets('each play button runs its token to completion', (tester) async {
      await _pumpMotion(tester, size: const Size(1440, 2600));
      final AppLocalizations l10n = _l10n(tester);

      for (final MotionTokenSample sample in MotionTokenSample.values) {
        final Finder play = find.byKey(MotionTokenRow.playKey(sample));
        final Finder marker = find.byKey(MotionTokenRow.markerKey(sample));
        double position() => (tester.widget<Align>(marker).alignment as AlignmentDirectional).start;

        expect(find.text('${sample.duration.inMilliseconds} ms'), findsOneWidget);
        expect(find.byTooltip('${l10n.play}: ${sample.label(l10n)}'), findsOneWidget);
        expect(position(), -1, reason: '${sample.name} rests at the start');
        final Finder dot = find.descendant(of: marker, matching: find.byType(DecoratedBox));
        final double startX = tester.getCenter(dot).dx;

        await tester.tap(play);
        await tester.pump();
        await tester.pump(sample.duration ~/ 2);
        // Halfway through the duration, the marker is where the token's curve puts it.
        expect(position(), closeTo(sample.curve.transform(0.5) * 2 - 1, 0.02), reason: '${sample.name} is travelling');
        expect(position(), inExclusiveRange(-1, 1));

        await tester.pump(sample.duration);
        expect(position(), 1, reason: '${sample.name} reached the end');
        // Arabic reads right to left: the marker travelled towards the left.
        expect(
          tester.getCenter(dot).dx,
          lessThan(startX - 100),
          reason: '${sample.name} follows the reading direction',
        );
        expect(find.byTooltip('${l10n.replay}: ${sample.label(l10n)}'), findsOneWidget);
      }

      // Replay starts again from the reading start.
      const MotionTokenSample cinematic = MotionTokenSample.cinematic;
      await tester.tap(find.byKey(MotionTokenRow.playKey(cinematic)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(
        (tester.widget<Align>(find.byKey(MotionTokenRow.markerKey(cinematic))).alignment as AlignmentDirectional).start,
        lessThan(0),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('in English the marker travels left to right', (tester) async {
      await _pumpMotion(tester, size: const Size(1440, 2600), language: AppLanguage.english);
      const MotionTokenSample sample = MotionTokenSample.medium;
      final Finder dot = find.descendant(
        of: find.byKey(MotionTokenRow.markerKey(sample)),
        matching: find.byType(DecoratedBox),
      );
      final double startX = tester.getCenter(dot).dx;

      await tester.tap(find.byKey(MotionTokenRow.playKey(sample)));
      await tester.pump();
      await tester.pump(sample.duration);
      await tester.pump(sample.duration);
      expect(tester.getCenter(dot).dx, greaterThan(startX + 100));
    });

    testWidgets('the curves are the motion tokens', (tester) async {
      expect(MotionTokenSample.micro.duration, AppMotion.micro);
      expect(MotionTokenSample.cinematic.duration, AppMotion.cinematic);
      expect(MotionTokenSample.medium.curve, same(AppMotion.standard));
      expect(MotionTokenSample.emphasis.curve, same(AppMotion.emphasizedDecelerate));
      expect(MotionTokenSample.medium.curveValues, 'cubic-bezier(0.2, 0, 0, 1)');
      expect(MotionTokenSample.cinematic.curveValues, 'cubic-bezier(0.05, 0.7, 0.1, 1)');
    });

    testWidgets('with reduced motion the marker fades in at the end instead of travelling', (tester) async {
      await _pumpMotion(tester, size: const Size(1440, 2600), reduceMotion: true);
      const MotionTokenSample sample = MotionTokenSample.cinematic;
      final Finder marker = find.byKey(MotionTokenRow.markerKey(sample));

      await tester.tap(find.byKey(MotionTokenRow.playKey(sample)));
      await tester.pump();
      await tester.pump(AppMotion.reducedFade ~/ 2);
      expect((tester.widget<Align>(marker).alignment as AlignmentDirectional).start, 1);
      expect(_opacityIn(tester, marker), inExclusiveRange(0, 1));

      await tester.pump(AppMotion.reducedFade);
      expect(_opacityIn(tester, marker), 1);
    });
  });

  group('reduced motion status', () {
    testWidgets('the toggle changes the setting and the shell reduces motion', (tester) async {
      final ProviderContainer container = await _pumpMotion(tester);
      final AppLocalizations l10n = _l10n(tester);
      bool disabled() => MediaQuery.disableAnimationsOf(tester.element(find.byType(MotionSection)));

      expect(container.read(settingsProvider).reduceMotion, isFalse);
      expect(disabled(), isFalse);
      expect(find.text(l10n.motionDeviceSetting(l10n.stateOff)), findsOneWidget);
      expect(find.text(l10n.motionEffectiveOff), findsOneWidget);

      await tester.tap(find.byKey(MotionStatusPanel.toggleKey));
      await tester.pumpAndSettle();

      expect(container.read(settingsProvider).reduceMotion, isTrue);
      expect(disabled(), isTrue);
      expect(find.text(l10n.motionEffectiveOn), findsOneWidget);
      final PreferencesService reloaded = (await tester.runAsync(PreferencesService.create))!;
      expect(reloaded.getBool(PreferenceKeys.reduceMotion), isTrue);

      await tester.tap(find.byKey(MotionStatusPanel.toggleKey));
      await tester.pumpAndSettle();
      expect(container.read(settingsProvider).reduceMotion, isFalse);
      expect(disabled(), isFalse);
      expect(find.text(l10n.motionEffectiveOff), findsOneWidget);
    });

    testWidgets('a device preference for reduced motion locks the toggle on', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final ProviderContainer container = await _pumpMotion(tester);
      final AppLocalizations l10n = _l10n(tester);

      expect(find.text(l10n.motionDeviceSetting(l10n.stateOn)), findsOneWidget);
      expect(find.text(l10n.motionEffectiveOn), findsOneWidget);
      expect(find.text(l10n.systemReducedMotion), findsOneWidget);
      final Switch toggle = tester.widget<Switch>(
        find.descendant(of: find.byKey(MotionStatusPanel.toggleKey), matching: find.byType(Switch)),
      );
      expect(toggle.value, isTrue);
      expect(toggle.onChanged, isNull);

      await tester.tap(find.byKey(MotionStatusPanel.toggleKey));
      await tester.pumpAndSettle();
      expect(container.read(settingsProvider).reduceMotion, isFalse);
    });

    testWidgets('the device line follows a device change even when the setting is already on', (tester) async {
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await _pumpMotion(tester, reduceMotion: true);
      final AppLocalizations l10n = _l10n(tester);
      Switch toggle() => tester.widget<Switch>(
        find.descendant(of: find.byKey(MotionStatusPanel.toggleKey), matching: find.byType(Switch)),
      );
      expect(find.text(l10n.motionDeviceSetting(l10n.stateOff)), findsOneWidget);
      expect(find.text(l10n.motionEffectiveOn), findsOneWidget);
      expect(toggle().onChanged, isNotNull);

      // The effective state stays "on", so only the device change can update the panel.
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      await tester.pumpAndSettle();
      expect(find.text(l10n.motionDeviceSetting(l10n.stateOn)), findsOneWidget);
      expect(find.text(l10n.systemReducedMotion), findsOneWidget);
      expect(toggle().onChanged, isNull);

      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      await tester.pumpAndSettle();
      expect(find.text(l10n.motionDeviceSetting(l10n.stateOff)), findsOneWidget);
      expect(find.text(l10n.systemReducedMotion), findsNothing);
      expect(toggle().onChanged, isNotNull);
    });
  });

  group('pointer samples', () {
    /// Moves a mouse from the centre of [target] to [to] (a point inside it)
    /// and lets the follow-up tween finish.
    Future<TestGesture> hover(WidgetTester tester, Finder target, Offset to) async {
      final TestGesture mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(target));
      await tester.pump();
      await mouse.moveTo(to);
      await tester.pump();
      await tester.pump(AppMotion.emphasis);
      await tester.pump(AppMotion.emphasis);
      return mouse;
    }

    final Finder scene = find.byKey(const ValueKey('motion-parallax-scene'));
    final Finder emblem = find.descendant(of: scene, matching: find.byType(MuseumEmblem));
    // The area that tracks the mouse (inside the frame's padding).
    final Finder area = find.descendant(of: scene, matching: find.byType(PointerParallax));
    Finder layer(double depth) => find.descendant(
      of: scene,
      matching: find.byWidgetPredicate((widget) => widget is ParallaxLayer && widget.depth == depth),
    );
    Offset shiftOf(WidgetTester tester, double depth) {
      final Finder transform = find.descendant(of: layer(depth), matching: find.byType(Transform));
      final Matrix4 matrix = tester.widget<Transform>(transform.first).transform;
      return Offset(matrix.storage[12], matrix.storage[13]);
    }

    testWidgets('the parallax layers drift with the mouse, by depth and in opposite directions', (tester) async {
      await _pumpMotion(tester);
      await _scrollTo(tester, scene);
      final Offset emblemBefore = tester.getCenter(emblem);

      // Towards the top-left corner of the scene.
      final TestGesture mouse = await hover(tester, area, tester.getTopLeft(area) + const Offset(8, 8));

      final Offset front = shiftOf(tester, 1);
      final Offset back = shiftOf(tester, -0.5);
      // Front layer: towards the pointer, close to the maximum shift.
      expect(front.dx, lessThan(-AppMotion.parallaxMax * 0.8));
      expect(front.dy, lessThan(-AppMotion.parallaxMax * 0.8));
      expect(front.distance, lessThanOrEqualTo(AppMotion.parallaxMax * math.sqrt2 + 0.01));
      // Back layer: against the pointer, half as far.
      expect(back.dx, closeTo(-front.dx / 2, 0.01));
      expect(back.dy, closeTo(-front.dy / 2, 0.01));
      expect(tester.getCenter(emblem), isNot(emblemBefore));
      await mouse.removePointer();
    });

    testWidgets('with reduced motion the parallax scene stays still under the mouse', (tester) async {
      await _pumpMotion(tester, reduceMotion: true);
      await _scrollTo(tester, scene);
      final Offset emblemBefore = tester.getCenter(emblem);

      final TestGesture mouse = await hover(tester, area, tester.getTopLeft(area) + const Offset(8, 8));
      expect(tester.getCenter(emblem), emblemBefore);
      await mouse.removePointer();
    });

    testWidgets('the magnetic button leans towards the mouse, and not with reduced motion', (tester) async {
      for (final bool reduceMotion in [false, true]) {
        await _pumpMotion(tester, language: AppLanguage.english, reduceMotion: reduceMotion);
        final Finder button = find.byKey(HoverDemo.buttonKey);
        await _scrollTo(tester, button);
        // The outer box stays put; the content inside the magnetic layer moves.
        final Finder label = find.descendant(of: button, matching: find.text(_l10n(tester).magneticButton));
        final Offset before = tester.getCenter(label);

        final TestGesture mouse = await hover(tester, button, tester.getBottomRight(button) - const Offset(4, 4));
        final Offset moved = tester.getCenter(label) - before;
        if (reduceMotion) {
          expect(moved, Offset.zero);
        } else {
          expect(moved.dx, greaterThan(1));
          expect(moved.dy, greaterThan(1));
        }
        await mouse.removePointer();
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  group('samples', () {
    testWidgets('replay re-runs the staggered entrance', (tester) async {
      await _pumpMotion(tester);
      await _scrollTo(tester, find.byKey(StaggeredEntranceDemo.replayKey));
      const int last = StaggeredEntranceDemo.tileCount - 1;
      Finder tile(int index) => find.byKey(StaggeredEntranceDemo.tileKey(index));
      expect(_opacityIn(tester, tile(0)), 1);
      expect(_opacityIn(tester, tile(last)), 1);

      await tester.tap(find.byKey(StaggeredEntranceDemo.replayKey));
      await tester.pump();
      expect(_opacityIn(tester, tile(last)), 0);

      // The first tile is on its way while the last one still waits its turn.
      await tester.pump(const Duration(milliseconds: 200));
      expect(_opacityIn(tester, tile(0)), greaterThan(0));
      expect(_opacityIn(tester, tile(last)), 0);

      await tester.pumpAndSettle();
      for (int i = 0; i <= last; i++) {
        expect(_opacityIn(tester, tile(i)), 1, reason: 'tile $i');
      }
    });

    testWidgets('the scroll band drifts more slowly than the page', (tester) async {
      await _pumpMotion(tester);
      final Finder bandFinder = find.byKey(const ValueKey('motion-scroll-parallax'));
      await _scrollTo(tester, bandFinder);
      final Finder pattern = find.byKey(ScrollParallaxBand.patternKey);
      // Bring the band near the middle of the window.
      final ScrollableState scrollable = tester.state<ScrollableState>(_page);
      final double bandTop = tester.getTopLeft(bandFinder).dy;
      scrollable.position.jumpTo(scrollable.position.pixels + bandTop - 350);
      await tester.pump();

      final double bandBefore = tester.getTopLeft(bandFinder).dy;
      final double patternBefore = tester.getTopLeft(pattern).dy;
      scrollable.position.jumpTo(scrollable.position.pixels + 120);
      await tester.pump();
      final double bandMoved = tester.getTopLeft(bandFinder).dy - bandBefore;
      final double patternMoved = tester.getTopLeft(pattern).dy - patternBefore;

      expect(bandMoved, closeTo(-120, 0.01));
      expect(patternMoved, closeTo(bandMoved * (1 - ScrollParallaxBand.lag), 0.5));
    });

    testWidgets('the scroll band stays still with reduced motion', (tester) async {
      await _pumpMotion(tester, reduceMotion: true);
      final Finder bandFinder = find.byKey(const ValueKey('motion-scroll-parallax'));
      await _scrollTo(tester, bandFinder);
      final Finder pattern = find.byKey(ScrollParallaxBand.patternKey);
      final ScrollableState scrollable = tester.state<ScrollableState>(_page);

      final double offsetBefore = tester.getTopLeft(pattern).dy - tester.getTopLeft(bandFinder).dy;
      scrollable.position.jumpTo(scrollable.position.pixels + 120);
      await tester.pump();
      final double offsetAfter = tester.getTopLeft(pattern).dy - tester.getTopLeft(bandFinder).dy;
      expect(offsetAfter, offsetBefore);
      expect(find.text(_l10n(tester).motionDemoStill), findsWidgets);
    });

    testWidgets('hover samples report presses', (tester) async {
      await _pumpMotion(tester, language: AppLanguage.english);
      final AppLocalizations l10n = _l10n(tester);
      await _scrollTo(tester, find.byKey(HoverDemo.cardKey));

      await tester.tap(find.byKey(HoverDemo.buttonKey));
      await tester.pumpAndSettle();
      expect(find.text(l10n.actionTriggered(l10n.magneticButton)), findsOneWidget);

      await tester.tap(find.byKey(HoverDemo.cardKey));
      await tester.pumpAndSettle();
      expect(find.text(l10n.actionTriggered(l10n.cardInteractiveTitle)), findsOneWidget);
    });

    testWidgets('scroll reveal cards appear when they scroll into view', (tester) async {
      await _pumpMotion(tester);
      await _scrollTo(tester, find.byKey(RevealDemo.cardKey(RevealDemo.cardCount - 1)));
      // No extra scroll: RevealOnScroll measures after the layout of a jump.
      await tester.pumpAndSettle();
      for (int i = 0; i < RevealDemo.cardCount; i++) {
        expect(_opacityIn(tester, find.byKey(RevealDemo.cardKey(i))), 1, reason: 'card $i');
        expect(find.text(_l10n(tester).revealCard(i + 1)), findsOneWidget);
      }
    });
  });

}
