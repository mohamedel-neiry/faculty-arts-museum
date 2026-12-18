import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/screens/home/home_screen.dart';
import 'package:kfs_digital_museum/screens/onboarding/onboarding_screen.dart';
import 'package:kfs_digital_museum/screens/splash/splash_screen.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/theme/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

/// Pumps frame by frame (the splash's entrance animation and preload run on
/// real timers).
Future<void> pumpFor(WidgetTester tester, Duration total) async {
  const Duration frame = Duration(milliseconds: 50);
  for (Duration elapsed = Duration.zero; elapsed < total; elapsed += frame) {
    await tester.pump(frame);
  }
}

/// Opens the app at its real entry point. [stored] is the browser storage
/// (SharedPreferencesWithCache stores keys without a prefix).
Future<void> openAtSplash(WidgetTester tester, [Map<String, Object> stored = const {}]) async {
  useLargeViewport(tester);
  useInMemoryPreferences(stored);
  final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(buildTestApp(preferences, initialLocation: '/splash'));
  await tester.pump();
  expect(find.byType(SplashScreen), findsOneWidget);
}

/// Longer than the splash entrance and its model timeout together.
const Duration splashMaximum = Duration(seconds: 6);

const ValueKey<String> enterKey = ValueKey('splash-enter');

void main() {
  testWidgets('the splash never leaves on its own, on a first visit', (tester) async {
    await openAtSplash(tester);
    await pumpFor(tester, splashMaximum);
    // No timer ever navigates away: the splash is still here, waiting for
    // the visitor to press Enter Museum.
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
  });

  testWidgets('the splash never leaves on its own, for a returning visitor', (tester) async {
    await openAtSplash(tester, {'onboarding.completed': true});
    await pumpFor(tester, splashMaximum);
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('pressing Enter Museum on a first visit leads to the introduction', (tester) async {
    await openAtSplash(tester);
    await pumpFor(tester, const Duration(milliseconds: 300));

    await tester.tap(find.byKey(enterKey));
    await pumpFor(tester, const Duration(milliseconds: 800));
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
  });

  testWidgets('pressing Enter Museum for a returning visitor leads to the start page', (tester) async {
    await openAtSplash(tester, {'onboarding.completed': true});
    await pumpFor(tester, const Duration(milliseconds: 300));

    await tester.tap(find.byKey(enterKey));
    await pumpFor(tester, const Duration(milliseconds: 800));
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
  });

  testWidgets('screen readers: Enter Museum is a proper, labelled button, and the title is a heading of its own', (
    tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    await openAtSplash(tester);
    // Mid-entrance (1.9 s): the title and the institution are fading in.
    await pumpFor(tester, const Duration(milliseconds: 1300));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
    final AppLocalizations l10n = AppLocalizations.of(tester.element(find.byType(SplashScreen)));

    final SemanticsNode enter = find.semantics.byLabel(l10n.enterMuseum).evaluate().single;
    expect(enter, isSemantics(label: l10n.enterMuseum, isButton: true, isFocusable: true, hasTapAction: true));

    // The title and the institution are not part of any button.
    final SemanticsNode title = find.semantics.byLabel(l10n.appTitle).evaluate().single;
    expect(title, isSemantics(label: l10n.appTitle, isHeader: true, isButton: false, hasTapAction: false));
    final SemanticsNode institution = find.semantics.byLabel(l10n.institutionName).evaluate().single;
    expect(institution, isSemantics(label: l10n.institutionName, isButton: false, hasTapAction: false));
    // No node mixes the button's action with the page text.
    expect(
      find.semantics.byPredicate(
        (node) => node.label.contains(l10n.appTitle) && node.label.contains(l10n.enterMuseum),
      ),
      findsNothing,
    );

    // The button is a full touch target.
    final Size size = tester.getSize(find.byKey(enterKey));
    expect(size.height, greaterThanOrEqualTo(AppTargets.minTouch));
    expect(size.width, greaterThanOrEqualTo(AppTargets.minTouch));

    // Activating it the way a screen reader does leaves the splash.
    tester.semantics.tap(find.semantics.byLabel(l10n.enterMuseum));
    await pumpFor(tester, const Duration(milliseconds: 800));
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byType(SplashScreen), findsNothing);
    handle.dispose();
  });
}
