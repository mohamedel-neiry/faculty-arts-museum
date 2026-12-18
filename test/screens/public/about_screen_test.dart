import 'package:flutter/foundation.dart' show FlutterExceptionHandler;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kfs_digital_museum/core/utils/bidi.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/models/museum_collection.dart';
import 'package:kfs_digital_museum/providers/collection_providers.dart';
import 'package:kfs_digital_museum/screens/about/about_screen.dart';
import 'package:kfs_digital_museum/screens/about/widgets/about_sections.dart';
import 'package:kfs_digital_museum/screens/about/widgets/editorial_widgets.dart';
import 'package:kfs_digital_museum/screens/public/widgets/public_page.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

const Size phone = Size(390, 844);
const Size desktop = Size(1440, 900);
const Size tallDesktop = Size(1440, 6000);

final AppLocalizations ar = lookupAppLocalizations(const Locale('ar'));
final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

Future<void> settle(WidgetTester tester, {int frames = 12}) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  for (int i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> openAbout(WidgetTester tester, {Size size = desktop, bool english = false, String theme = 'light'}) async {
  useLargeViewport(tester, size: size);
  useInMemoryPreferences({
    'onboarding.completed': true,
    'settings.themePreference': theme,
    if (english) 'settings.language': 'en',
  });
  final PreferencesService service = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(buildTestApp(service, initialLocation: '/about'));
  await settle(tester);
}

Finder pageScrollable() => find.descendant(of: find.byType(PublicPage), matching: find.byType(Scrollable)).first;

Future<void> scrollToEnd(WidgetTester tester) async {
  for (int i = 0; i < 10; i++) {
    final ScrollableState state = tester.state<ScrollableState>(pageScrollable());
    state.position.jumpTo(state.position.maxScrollExtent);
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Runs [body] and returns the layout errors it caused on this page.
///
/// Every error counts, the shared public shell's included.
Future<List<String>> pageErrors(Future<void> Function() body) async {
  final List<String> errors = [];
  final FlutterExceptionHandler? previous = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    final String text = details.toString();
    printOnFailure(text);
    errors.add(details.exceptionAsString().split('\n').first);
  };
  try {
    await body();
  } finally {
    FlutterError.onError = previous;
  }
  return errors;
}

String statValue(WidgetTester tester, String key) {
  final Finder texts = find.descendant(of: find.byKey(ValueKey('about-stat-$key')), matching: find.byType(Text));
  return tester.widget<Text>(texts.first).data!;
}

void main() {
  testWidgets('chapters show their official text; the pull quote stays a clearly marked placeholder (Arabic)', (
    tester,
  ) async {
    await openAbout(tester, size: tallDesktop);
    expect(tester.takeException(), isNull);
    expect(Directionality.of(tester.element(find.byType(AboutScreen))), TextDirection.rtl);
    expect(find.text(ar.siteFullName), findsWidgets);
    expect(find.text(ar.aboutHeroLead), findsOneWidget);

    final List<(String title, String body)> chapters = [
      (ar.aboutChapterIntroduction, ar.aboutChapterIntroductionBody),
      (ar.aboutChapterMission, ar.aboutChapterMissionBody),
      (ar.aboutChapterEducation, ar.aboutChapterEducationBody),
      (ar.aboutChapterFaculty, ar.aboutChapterFacultyBody),
    ];
    for (final (String title, String body) in chapters) {
      final Finder card = find.ancestor(of: find.text(title), matching: find.byType(ChapterCard));
      expect(card, findsOneWidget, reason: title);
      expect(find.descendant(of: card, matching: find.byType(PlaceholderTag)), findsNothing, reason: title);
      expect(find.descendant(of: card, matching: find.text(body)), findsOneWidget, reason: title);
    }
    // The chapters no longer carry a placeholder tag; only the pull quote does.
    final Finder quote = find.byKey(const ValueKey('about-quote-placeholder'));
    expect(find.descendant(of: quote, matching: find.byType(PlaceholderTag)), findsOneWidget);
    expect(find.descendant(of: quote, matching: find.text(ar.aboutQuotePlaceholder)), findsOneWidget);
    expect(find.text(ar.aboutPlaceholderTag), findsOneWidget);
  });

  testWidgets('figures are computed from the loaded collection (21 artifacts)', (tester) async {
    await openAbout(tester, size: tallDesktop);
    final MuseumCollection collection = ProviderScope.containerOf(tester.element(find.byType(AboutScreen)))
        .read(collectionProvider)
        .requireValue;
    expect(collection.artifacts, hasLength(21));
    expect(statValue(tester, 'artifacts'), '${collection.artifacts.length}');
    expect(statValue(tester, 'artifacts'), '21');
    expect(statValue(tester, 'museums'), '${collection.museums.length}');
    expect(statValue(tester, 'cities'), '${collection.cities.length}');
    expect(statValue(tester, 'categories'), '${collection.categories.length}');
    expect(statValue(tester, 'categories'), '5');
    // Verifiable statements about the website.
    expect(find.text(ar.aboutFactVerbatimBody), findsOneWidget);
    expect(find.text(ar.aboutFactCategoriesBody), findsOneWidget);
    expect(find.text(ar.aboutFactMediaBody), findsOneWidget);
    expect(find.text(ar.aboutFactEnglishBody), findsOneWidget);
    expect(find.text(ar.aboutHowTitle), findsOneWidget);
    // The permanent-ID example comes from the data.
    expect(find.textContaining(collection.artifacts.first.id), findsOneWidget);
    // The developer credit belongs to Settings only.
    expect(find.byKey(const ValueKey('developer-credit')), findsNothing);
    expect(find.text('م. محمد النعيري'), findsNothing);
    expect(find.text('برمجة و تطوير'), findsNothing);
  });

  testWidgets('English interface, left to right, with the chapters translated', (tester) async {
    await openAbout(tester, size: tallDesktop, english: true);
    expect(tester.takeException(), isNull);
    expect(Directionality.of(tester.element(find.byType(AboutScreen))), TextDirection.ltr);
    expect(find.text(en.aboutChapterMission), findsOneWidget);
    expect(find.text(en.aboutChapterMissionBody), findsOneWidget);
    expect(find.text(en.aboutChapterIntroductionBody), findsOneWidget);
    expect(find.text(en.aboutChapterEducationBody), findsOneWidget);
    expect(find.text(en.aboutChapterFacultyBody), findsOneWidget);
    expect(find.text(en.aboutPlaceholderTag), findsOneWidget);
    expect(find.text(en.aboutFactEnglishBody), findsOneWidget);
    expect(find.text(en.aboutHowLinksBody(Bidi.isolateLtr('ART-0001'))), findsOneWidget);
  });

  testWidgets('links open the collection and the categories', (tester) async {
    await openAbout(tester, size: tallDesktop);
    final GoRouter router = GoRouter.of(tester.element(find.byType(AboutScreen)));
    await tester.ensureVisible(find.byKey(const ValueKey('about-cta-categories')));
    await tester.tap(find.byKey(const ValueKey('about-cta-categories')));
    await settle(tester, frames: 6);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/categories');

    router.goNamed('about');
    await settle(tester, frames: 6);
    await tester.ensureVisible(find.byKey(const ValueKey('about-cta-collection')));
    await tester.tap(find.byKey(const ValueKey('about-cta-collection')));
    await settle(tester, frames: 6);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/collection');
  });

  for (final Size size in [
    const Size(360, 640),
    phone,
    const Size(768, 1024),
    const Size(1024, 768),
    const Size(1280, 800),
    desktop,
  ]) {
    for (final bool english in [false, true]) {
      testWidgets('lays out without exceptions at ${size.width.toInt()} px (${english ? 'en' : 'ar'})', (tester) async {
        final List<String> errors = await pageErrors(() async {
          await openAbout(tester, size: size, english: english);
          await scrollToEnd(tester);
        });
        expect(errors, isEmpty);
        expect(find.byType(MuseumFooter), findsOneWidget);
      });
    }
  }

  for (final String theme in ['dark', 'midnight']) {
    testWidgets('lays out in the $theme theme on a phone', (tester) async {
      final List<String> errors = await pageErrors(() async {
        await openAbout(tester, size: phone, theme: theme);
        await scrollToEnd(tester);
      });
      expect(errors, isEmpty);
      expect(Theme.of(tester.element(find.byType(AboutScreen))).brightness, Brightness.dark);
    });
  }

  testWidgets('the Admin Login link sits at the very bottom and opens admin sign-in', (tester) async {
    await openAbout(tester, size: tallDesktop);
    await scrollToEnd(tester);
    final Finder link = find.byKey(const ValueKey('about-admin-login'));
    expect(link, findsOneWidget);
    expect(find.descendant(of: link, matching: find.text(ar.aboutAdminLoginLabel)), findsOneWidget);
    // Below the footer's own links (it is the footer's trailing widget,
    // so it sits inside MuseumFooter itself, last).
    final double linkTop = tester.getTopLeft(link).dy;
    for (final String footerLink in const ['footer-home', 'footer-search', 'footer-settings']) {
      expect(
        linkTop,
        greaterThan(tester.getBottomLeft(find.byKey(ValueKey(footerLink))).dy),
        reason: footerLink,
      );
    }

    final GoRouter router = GoRouter.of(tester.element(find.byType(AboutScreen)));
    await tester.tap(link);
    await settle(tester, frames: 6);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/admin/sign-in');
  });

  testWidgets('the Admin Login link is shown, translated, in the English interface too', (tester) async {
    await openAbout(tester, size: tallDesktop, english: true);
    await scrollToEnd(tester);
    expect(
      find.descendant(of: find.byKey(const ValueKey('about-admin-login')), matching: find.text(en.aboutAdminLoginLabel)),
      findsOneWidget,
    );
  });
}
