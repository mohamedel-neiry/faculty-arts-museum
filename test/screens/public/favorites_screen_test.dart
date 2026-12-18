import 'package:flutter/foundation.dart' show FlutterExceptionHandler;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/screens/favorites/favorites_screen.dart';
import 'package:kfs_digital_museum/screens/public/widgets/public_page.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/widgets/collection/collection_view.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_dialog.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

const Size phone = Size(390, 844);
const Size desktop = Size(1440, 900);
const Size tallDesktop = Size(1440, 2400);

final AppLocalizations ar = lookupAppLocalizations(const Locale('ar'));
final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

Future<void> settle(WidgetTester tester, {int frames = 12}) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  for (int i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<PreferencesService> openFavorites(
  WidgetTester tester, {
  Size size = desktop,
  List<String>? saved,
  bool english = false,
}) async {
  useLargeViewport(tester, size: size);
  useInMemoryPreferences({
    'onboarding.completed': true,
    if (english) 'settings.language': 'en',
    PreferenceKeys.favorites: ?saved,
  });
  final PreferencesService service = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(buildTestApp(service, initialLocation: '/favorites'));
  await settle(tester);
  return service;
}

Future<List<String>?> storedFavorites(WidgetTester tester) async {
  final PreferencesService reloaded = (await tester.runAsync(PreferencesService.create))!;
  return reloaded.getStringList(PreferenceKeys.favorites);
}

GoRouter routerOf(WidgetTester tester) => GoRouter.of(tester.element(find.byType(FavoritesScreen)));

Finder pageScrollable() => find.descendant(of: find.byType(PublicPage), matching: find.byType(Scrollable)).first;

Future<void> scrollToEnd(WidgetTester tester) async {
  for (int i = 0; i < 8; i++) {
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

void main() {
  testWidgets('empty favorites show the arched empty state, the local note and a CTA (Arabic, mobile)', (tester) async {
    final List<String> errors = await pageErrors(() async {
      await openFavorites(tester, size: phone);
      await scrollToEnd(tester);
    });
    expect(errors, isEmpty);
    expect(find.byKey(const ValueKey('favorites-empty')), findsOneWidget);
    expect(find.text(ar.favoritesEmptyTitle), findsOneWidget);
    expect(find.text(ar.favoritesLocalNote), findsOneWidget);
    expect(find.byKey(const ValueKey('favorites-clear-all')), findsNothing);
    expect(Directionality.of(tester.element(find.byType(FavoritesScreen))), TextDirection.rtl);
  });

  testWidgets('the empty state CTA opens the collection', (tester) async {
    await openFavorites(tester);
    final GoRouter router = routerOf(tester);
    await tester.ensureVisible(find.byKey(const ValueKey('favorites-explore')));
    await tester.tap(find.byKey(const ValueKey('favorites-explore')));
    await settle(tester, frames: 6);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/collection');
  });

  testWidgets('saved artifacts are listed most recent first; unknown IDs are ignored (English, desktop)', (tester) async {
    await openFavorites(
      tester,
      size: tallDesktop,
      english: true,
      saved: ['ART-0003', 'ART-0001', 'ART-9999', 'not-an-id'],
    );
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('artifact-card-ART-0001')), findsOneWidget);
    expect(find.byKey(const ValueKey('artifact-card-ART-0003')), findsOneWidget);
    expect(find.text(en.favoritesCount(2)), findsOneWidget);
    expect(find.text(en.favoritesUnavailableNote), findsOneWidget);
    expect(find.text(en.favoritesLocalNote), findsOneWidget);
    // The English interface explains why artifact names stay Arabic.
    expect(find.byType(EnglishNotice), findsOneWidget);
    // ART-0001 was saved after ART-0003, so it comes first (left in LTR).
    final double first = tester.getTopLeft(find.byKey(const ValueKey('artifact-card-ART-0001'))).dx;
    final double second = tester.getTopLeft(find.byKey(const ValueKey('artifact-card-ART-0003'))).dx;
    expect(first, lessThan(second));
    expect(Directionality.of(tester.element(find.byType(FavoritesScreen))), TextDirection.ltr);
  });

  testWidgets('the heart removes an artifact and the change persists across a reload', (tester) async {
    await openFavorites(tester, size: tallDesktop, saved: ['ART-0002', 'ART-0005']);
    expect(find.text(ar.favoritesCount(2)), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('favorite-ART-0005')));
    await settle(tester, frames: 4);
    expect(find.byKey(const ValueKey('artifact-card-ART-0005')), findsNothing);
    expect(find.byKey(const ValueKey('artifact-card-ART-0002')), findsOneWidget);
    expect(find.text(ar.favoritesCount(1)), findsOneWidget);
    expect(await storedFavorites(tester), ['ART-0002']);

    // Reload the app on the same storage.
    await tester.pumpWidget(const SizedBox());
    final PreferencesService reloaded = (await tester.runAsync(PreferencesService.create))!;
    await tester.pumpWidget(buildTestApp(reloaded, initialLocation: '/favorites'));
    await settle(tester);
    expect(find.byKey(const ValueKey('artifact-card-ART-0002')), findsOneWidget);
    expect(find.byKey(const ValueKey('artifact-card-ART-0005')), findsNothing);
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('clear all asks for confirmation; cancel keeps, confirm clears and persists', (tester) async {
    await openFavorites(tester, size: tallDesktop, saved: ['ART-0001', 'ART-0010', 'ART-0020']);
    expect(find.text(ar.favoritesCount(3)), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('favorites-clear-all')));
    await settle(tester, frames: 5);
    expect(find.byType(GlassConfirmDialog), findsOneWidget);
    expect(find.text(ar.favoritesClearTitle), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(GlassConfirmDialog), matching: find.text(ar.cancel)));
    await settle(tester, frames: 5);
    expect(find.byType(GlassConfirmDialog), findsNothing);
    expect(find.text(ar.favoritesCount(3)), findsOneWidget);
    expect(await storedFavorites(tester), hasLength(3));

    await tester.tap(find.byKey(const ValueKey('favorites-clear-all')));
    await settle(tester, frames: 5);
    await tester.tap(find.descendant(of: find.byType(GlassConfirmDialog), matching: find.text(ar.favoritesClearAll)));
    await settle(tester, frames: 5);
    expect(find.byType(GlassConfirmDialog), findsNothing);
    expect(find.byKey(const ValueKey('favorites-empty')), findsOneWidget);
    expect(await storedFavorites(tester), isEmpty);

    await tester.pumpWidget(const SizedBox());
    final PreferencesService reloaded = (await tester.runAsync(PreferencesService.create))!;
    await tester.pumpWidget(buildTestApp(reloaded, initialLocation: '/favorites'));
    await settle(tester);
    expect(find.byKey(const ValueKey('favorites-empty')), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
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
        bool noteShown = false;
        final List<String> errors = await pageErrors(() async {
          await openFavorites(
            tester,
            size: size,
            english: english,
            saved: ['ART-0001', 'ART-0004', 'ART-0012', 'ART-0020', 'ART-0021'],
          );
          noteShown = find.text(english ? en.favoritesLocalNote : ar.favoritesLocalNote).evaluate().length == 1;
          await scrollToEnd(tester);
        });
        expect(errors, isEmpty);
        expect(noteShown, isTrue);
        // The developer credit belongs to Settings only.
        expect(find.byKey(const ValueKey('developer-credit')), findsNothing);
        expect(find.text('م. محمد النعيري'), findsNothing);
      });
    }
  }
}
