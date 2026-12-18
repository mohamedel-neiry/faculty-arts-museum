import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/providers/onboarding_provider.dart';
import 'package:kfs_digital_museum/screens/home/home_screen.dart';
import 'package:kfs_digital_museum/screens/onboarding/onboarding_screen.dart';
import 'package:kfs_digital_museum/screens/onboarding/widgets/onboarding_illustration.dart';
import 'package:kfs_digital_museum/screens/onboarding/widgets/onboarding_page_indicator.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_button.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

const Size smallPhone = Size(360, 640);
const Size phone = Size(390, 844);
const Size tablet = Size(768, 1024);
const Size laptop = Size(1280, 800);
const Size desktop = Size(1440, 900);

const Key continueKey = ValueKey('onboarding-continue');
const Key backKey = ValueKey('onboarding-back');
const Key skipKey = ValueKey('onboarding-skip');
const Key languageKey = ValueKey('language-switch');

/// Pumps frame by frame: the last step has a perpetual animation
/// (the auto-rotating model), so pumpAndSettle would never return.
Future<void> pumpFor(WidgetTester tester, [Duration total = const Duration(milliseconds: 1600)]) async {
  const Duration frame = Duration(milliseconds: 50);
  for (Duration elapsed = Duration.zero; elapsed < total; elapsed += frame) {
    await tester.pump(frame);
  }
}

Future<void> openOnboarding(
  WidgetTester tester, {
  Size size = phone,
  Map<String, Object> preferences = const {},
}) async {
  useLargeViewport(tester, size: size);
  useInMemoryPreferences(preferences);
  final PreferencesService service = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(buildTestApp(service, initialLocation: '/welcome'));
  await pumpFor(tester);
}

int currentStep(WidgetTester tester) =>
    tester.widget<OnboardingPageIndicator>(find.byType(OnboardingPageIndicator)).current;

TextDirection directionOf(WidgetTester tester) => Directionality.of(tester.element(find.byType(OnboardingScreen)));

/// Text that is actually shown (laptop layouts keep invisible copies of
/// every step to reserve the tallest text).
Finder shown(String text) => find.text(text).hitTestable();

Future<void> tapAndWait(WidgetTester tester, Key key) async {
  await tester.tap(find.byKey(key));
  await pumpFor(tester);
}

Future<void> expectCompletedOnStartPage(WidgetTester tester) async {
  expect(find.byType(HomeScreen), findsOneWidget);
  expect(find.byType(OnboardingScreen), findsNothing);
  final ProviderContainer container = ProviderScope.containerOf(tester.element(find.byType(HomeScreen)));
  expect(container.read(onboardingProvider), isTrue);
  // A fresh service over the same store simulates reloading the page.
  final PreferencesService reloaded = (await tester.runAsync(PreferencesService.create))!;
  expect(reloaded.getBool('onboarding.completed'), isTrue);
}

void main() {
  group('first step', () {
    testWidgets('renders in Arabic, right to left', (tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await openOnboarding(tester);

      expect(directionOf(tester), TextDirection.rtl);
      expect(shown('اكتشف التراث المصري'), findsOneWidget);
      expect(shown('01 / 02'), findsOneWidget);
      expect(shown('متابعة'), findsOneWidget);
      expect(shown('تخطٍّ'), findsOneWidget);
      expect(find.byKey(backKey), findsNothing);
      expect(find.byKey(languageKey), findsOneWidget);
      expect(currentStep(tester), 0);
      expect(find.bySemanticsLabel('الخطوة 1 من 2'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('renders in English, left to right', (tester) async {
      final SemanticsHandle semantics = tester.ensureSemantics();
      await openOnboarding(tester, size: desktop, preferences: {'settings.language': 'en'});

      expect(directionOf(tester), TextDirection.ltr);
      expect(shown('Discover Egyptian heritage'), findsOneWidget);
      expect(shown('Continue'), findsOneWidget);
      expect(shown('Skip'), findsOneWidget);
      expect(shown('Archaeology Educational Museum'), findsOneWidget);
      expect(find.byKey(backKey), findsNothing);
      expect(find.bySemanticsLabel('Step 1 of 2'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('the language can be switched on the first screen', (tester) async {
      await openOnboarding(tester);
      await tapAndWait(tester, languageKey);

      expect(directionOf(tester), TextDirection.ltr);
      expect(shown('Discover Egyptian heritage'), findsOneWidget);
      expect(currentStep(tester), 0);
    });
  });

  group('navigation', () {
    for (final Size size in [phone, desktop]) {
      testWidgets('Continue advances and Back goes back (${size.width.toInt()} px)', (tester) async {
        await openOnboarding(tester, size: size);

        await tapAndWait(tester, continueKey);
        expect(currentStep(tester), 1);
        expect(shown('استكشف القطع الأثرية'), findsOneWidget);
        expect(shown('02 / 02'), findsOneWidget);
        expect(shown('السابق'), findsOneWidget);

        await tapAndWait(tester, backKey);
        expect(currentStep(tester), 0);
        expect(shown('اكتشف التراث المصري'), findsOneWidget);
        expect(find.byKey(backKey), findsNothing);
      });
    }

    testWidgets('swiping follows the reading direction', (tester) async {
      await openOnboarding(tester);

      // Arabic: the next page lies to the left, so the content moves right.
      await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
      await pumpFor(tester);
      expect(currentStep(tester), 1);
      expect(shown('استكشف القطع الأثرية'), findsOneWidget);

      await tapAndWait(tester, languageKey);
      expect(directionOf(tester), TextDirection.ltr);
      // English: the previous page lies to the right, so swiping right goes back.
      await tester.fling(find.byType(PageView), const Offset(300, 0), 1000);
      await pumpFor(tester);
      expect(currentStep(tester), 0);
      expect(shown('Discover Egyptian heritage'), findsOneWidget);
    });

    testWidgets('a second Continue during the page animation completes the introduction', (tester) async {
      await openOnboarding(tester);
      await tester.tap(find.byKey(continueKey));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.byKey(continueKey));
      await pumpFor(tester);
      await expectCompletedOnStartPage(tester);
    });

    testWidgets('fast arrow presses end on the page of the current step', (tester) async {
      await openOnboarding(tester);
      // Arabic: left is forward, right is back.
      for (final LogicalKeyboardKey key in [
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowLeft,
      ]) {
        await tester.sendKeyEvent(key);
        await tester.pump(const Duration(milliseconds: 40));
      }
      await pumpFor(tester);
      expect(currentStep(tester), 1);
      expect(tester.widget<PageView>(find.byType(PageView)).controller!.page, 1);
    });

    testWidgets('Skip completes the introduction and is remembered', (tester) async {
      await openOnboarding(tester);
      await tapAndWait(tester, skipKey);
      await expectCompletedOnStartPage(tester);
    });

    testWidgets('Begin the tour on the last step completes the introduction', (tester) async {
      await openOnboarding(tester, size: desktop);
      await tapAndWait(tester, continueKey);

      expect(currentStep(tester), 1);
      expect(shown('ابدأ الجولة'), findsOneWidget);
      expect(shown('02 / 02'), findsOneWidget);
      // Skip keeps its place but is hidden: "Begin the tour" does the same.
      expect(find.byKey(skipKey).hitTestable(), findsNothing);

      await tapAndWait(tester, continueKey);
      await expectCompletedOnStartPage(tester);
    });
  });

  group('browser history', () {
    /// Records what the router reports to the browser (URL and history).
    List<MethodCall> recordHistory(WidgetTester tester) {
      final List<MethodCall> calls = [];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.navigation, (call) async {
        calls.add(call);
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.navigation, null));
      return calls;
    }

    /// The `replace` flags of the history updates that opened the start page.
    List<Object?> startPageUpdates(List<MethodCall> calls) => [
      for (final MethodCall call in calls)
        if (call.method == 'routeInformationUpdated' && Uri.parse((call.arguments as Map)['uri'] as String).path == '/')
          (call.arguments as Map)['replace'],
    ];

    for (final (String how, Future<void> Function(WidgetTester) leave) in <(String, Future<void> Function(WidgetTester))>[
      ('Skip', (tester) => tapAndWait(tester, skipKey)),
      ('Begin the tour', (tester) async {
        await tapAndWait(tester, continueKey);
        await tapAndWait(tester, continueKey);
      }),
      ('Escape', (tester) async {
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await pumpFor(tester);
      }),
    ]) {
      testWidgets('$how replaces the introduction in the browser history', (tester) async {
        final List<MethodCall> calls = recordHistory(tester);
        await openOnboarding(tester);
        // The introduction's own entry is in place before the visitor leaves.
        expect(
          calls.where((call) => call.method == 'routeInformationUpdated').map((call) => (call.arguments as Map)['uri']),
          contains('/welcome'),
        );
        calls.clear();

        await leave(tester);
        await expectCompletedOnStartPage(tester);
        // The start page replaces the /welcome entry instead of being pushed
        // after it, so the browser's Back button cannot return to it.
        expect(startPageUpdates(calls), isNotEmpty);
        expect(startPageUpdates(calls), everyElement(isTrue));
      });
    }
  });

  group('keyboard', () {
    testWidgets('arrows follow the reading direction, Enter continues, Escape skips', (tester) async {
      await openOnboarding(tester, size: desktop);

      // Arabic (RTL): the left arrow moves forward.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await pumpFor(tester);
      expect(currentStep(tester), 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await pumpFor(tester);
      expect(currentStep(tester), 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await pumpFor(tester);
      expect(currentStep(tester), 0, reason: 'there is nothing before the first step');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await pumpFor(tester);
      expect(currentStep(tester), 1);

      // English (LTR): the right arrow moves forward.
      await tapAndWait(tester, languageKey);
      expect(directionOf(tester), TextDirection.ltr);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await pumpFor(tester);
      expect(currentStep(tester), 1);
      expect(shown('Explore archaeological artifacts'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await pumpFor(tester);
      expect(currentStep(tester), 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await pumpFor(tester);
      await expectCompletedOnStartPage(tester);
    });

    testWidgets('Enter on the last step begins the tour', (tester) async {
      await openOnboarding(tester, size: desktop);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await pumpFor(tester);
      expect(currentStep(tester), 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await pumpFor(tester);
      await expectCompletedOnStartPage(tester);
    });

    testWidgets('Escape skips on a phone too', (tester) async {
      await openOnboarding(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await pumpFor(tester);
      await expectCompletedOnStartPage(tester);
    });

    testWidgets('arrows also move the pages on a phone', (tester) async {
      await openOnboarding(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await pumpFor(tester);

      expect(currentStep(tester), 1);
      final PageView pageView = tester.widget<PageView>(find.byType(PageView));
      expect(pageView.controller!.page, 1);
      expect(shown('استكشف القطع الأثرية'), findsOneWidget);
    });

    testWidgets('Enter on the focused Back button goes back, and focus moves to Continue', (tester) async {
      await openOnboarding(tester, size: desktop);
      await tapAndWait(tester, continueKey);
      expect(currentStep(tester), 1);

      FocusNode focusOf(Key key) => tester.widget<GlassButton>(find.byKey(key)).focusNode!;
      focusOf(backKey).requestFocus();
      await tester.pump();
      expect(focusOf(backKey).hasPrimaryFocus, isTrue);

      // Enter activates the focused button (Back), not "continue".
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await pumpFor(tester);
      expect(currentStep(tester), 0);
      expect(find.byKey(backKey), findsNothing);
      // Back is gone on the first step: keyboard focus lands on Continue.
      expect(focusOf(continueKey).hasPrimaryFocus, isTrue);
    });
  });

  group('reduced motion', () {
    /// Start x of the second step's title one frame into the change and
    /// after it ends (laptop layout).
    Future<(List<double>, List<double>)> titleTravel(WidgetTester tester, {required bool reduced}) async {
      await openOnboarding(
        tester,
        size: desktop,
        preferences: {'settings.language': 'en', 'settings.reduceMotion': reduced},
      );
      await tester.tap(find.byKey(continueKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      final Finder title = find.text('Explore archaeological artifacts');
      List<double> xs() => [
        for (final Element e in title.evaluate()) (e.renderObject! as RenderBox).localToGlobal(Offset.zero).dx,
      ];
      final List<double> during = xs();
      await pumpFor(tester);
      return (during, xs());
    }

    testWidgets('the laptop text slides normally', (tester) async {
      final (List<double> during, List<double> after) = await titleTravel(tester, reduced: false);
      expect(during, isNot(equals(after)), reason: 'sanity check: without reduced motion the text moves');
    });

    testWidgets('with reduced motion the laptop text only fades', (tester) async {
      final (List<double> during, List<double> after) = await titleTravel(tester, reduced: true);
      expect(during, after);
    });

    testWidgets('with reduced motion the phone pages jump instead of sliding', (tester) async {
      await openOnboarding(tester, preferences: {'settings.reduceMotion': true});
      await tester.tap(find.byKey(continueKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.widget<PageView>(find.byType(PageView)).controller!.page, 1);
    });
  });

  group('direction and accessibility', () {
    for (final bool arabic in [true, false]) {
      final String name = arabic ? 'Arabic' : 'English';
      final Map<String, Object> language = arabic ? const {} : const {'settings.language': 'en'};

      testWidgets('layout follows the reading direction in $name', (tester) async {
        // Laptop: text at the reading start, illustration and Skip at the reading end.
        await openOnboarding(tester, size: desktop, preferences: language);
        final double text = tester.getCenter(shown(arabic ? 'اكتشف التراث المصري' : 'Discover Egyptian heritage')).dx;
        final double scene = tester.getCenter(find.byType(HeritagePhoto)).dx;
        final double skip = tester.getCenter(find.byKey(skipKey)).dx;
        final double middle = desktop.width / 2;
        if (arabic) {
          expect(text, greaterThan(middle));
          expect(scene, lessThan(middle));
          expect(skip, lessThan(middle));
        } else {
          expect(text, lessThan(middle));
          expect(scene, greaterThan(middle));
          expect(skip, greaterThan(middle));
        }

        // Phone: Back at the reading start, Continue after it, Skip at the top end.
        await openOnboarding(tester, preferences: language);
        await tapAndWait(tester, continueKey);
        final double back = tester.getCenter(find.byKey(backKey)).dx;
        final double next = tester.getCenter(find.byKey(continueKey)).dx;
        expect(arabic ? back > next : back < next, isTrue);
        final double phoneSkip = tester.getCenter(find.byKey(skipKey)).dx;
        expect(phoneSkip, arabic ? lessThan(phone.width / 2) : greaterThan(phone.width / 2));
      });

      for (final Size size in [smallPhone, desktop]) {
        testWidgets('48 px labelled targets on every step at ${size.width.toInt()} px in $name', (tester) async {
          final SemanticsHandle semantics = tester.ensureSemantics();
          await openOnboarding(tester, size: size, preferences: language);
          for (int step = 0; step < 2; step++) {
            expect(currentStep(tester), step);
            await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
            await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
            if (step < 1) await tapAndWait(tester, continueKey);
          }
          semantics.dispose();
        });
      }
    }
  });

  group('layout', () {
    for (final Map<String, Object> language in [
      <String, Object>{},
      <String, Object>{'settings.language': 'en'},
    ]) {
      final String name = language.isEmpty ? 'Arabic' : 'English';
      for (final Size size in [smallPhone, phone, tablet, laptop, desktop]) {
        testWidgets('no overflow on any step at ${size.width.toInt()}x${size.height.toInt()} in $name', (tester) async {
          await openOnboarding(tester, size: size, preferences: language);
          for (int step = 0; step < 2; step++) {
            expect(currentStep(tester), step);
            expect(tester.takeException(), isNull);
            if (step < 1) await tapAndWait(tester, continueKey);
          }
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('a very short laptop window does not break the layout', (tester) async {
      await openOnboarding(tester, size: const Size(1280, 120));
      expect(tester.takeException(), isNull);
      expect(currentStep(tester), 0);
    });
  });
}
