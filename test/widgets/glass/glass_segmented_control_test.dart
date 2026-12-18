import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/providers/core_providers.dart';
import 'package:kfs_digital_museum/services/preferences_service.dart';
import 'package:kfs_digital_museum/theme/app_theme.dart';
import 'package:kfs_digital_museum/theme/app_tokens.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_segmented_control.dart';
import 'package:kfs_digital_museum/widgets/settings/display_options.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

Future<void> _pumpControl(
  WidgetTester tester, {
  required AppLanguage language,
  required double textScale,
  required Widget control,
  double width = 360,
}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  useInMemoryPreferences();
  final PreferencesService preferences = (await tester.runAsync(PreferencesService.create))!;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [preferencesServiceProvider.overrideWithValue(preferences)],
      child: MaterialApp(
        theme: AppTheme.build(AppThemeRequest.identity(variant: AppThemeVariant.light, language: language)),
        locale: language.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Align(alignment: Alignment.topCenter, child: control),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
}

/// The tappable segments of the control.
Finder _segments(Finder control) => find.descendant(of: control, matching: find.byType(InkWell));

void _expectReadableSegments(WidgetTester tester, Finder control, {required int count}) {
  expect(tester.takeException(), isNull, reason: 'no overflow');
  expect(find.descendant(of: control, matching: find.byType(FittedBox)), findsNothing);

  final Finder segments = _segments(control);
  expect(segments, findsNWidgets(count));
  for (final Element segment in segments.evaluate()) {
    final Size size = tester.getSize(find.byElementPredicate((e) => e == segment));
    expect(size.height, greaterThanOrEqualTo(AppTargets.minTouch), reason: 'touch target height');
    expect(size.width, greaterThanOrEqualTo(AppTargets.minTouch), reason: 'touch target width');
  }

  final BuildContext context = tester.element(control);
  final double themeSize = Theme.of(context).textTheme.labelLarge!.fontSize!;
  final TextScaler scaler = MediaQuery.textScalerOf(context);
  final Rect bounds = tester.getRect(control);
  final Iterable<RenderParagraph> labels = tester.renderObjectList<RenderParagraph>(
    // The labels (icons are RichText too, but not Text).
    find.descendant(
      of: find.descendant(of: control, matching: find.byType(Text)),
      matching: find.byType(RichText),
    ),
  );
  expect(labels, hasLength(count));
  for (final RenderParagraph label in labels) {
    // The label is drawn at the theme size times the visitor's text scale:
    // nothing scales it down, neither its style nor a transform above it.
    expect(label.text.style!.fontSize, themeSize);
    expect(label.textScaler, scaler);
    expect(label.getTransformTo(null).getMaxScaleOnAxis(), 1.0);
    // Shown in full, inside the control.
    expect(label.didExceedMaxLines, isFalse);
    expect(label.size.width, lessThanOrEqualTo(bounds.width));
    final Rect labelRect = MatrixUtils.transformRect(label.getTransformTo(null), Offset.zero & label.size);
    expect(
      bounds.inflate(0.5).contains(labelRect.topLeft) && bounds.inflate(0.5).contains(labelRect.bottomRight),
      isTrue,
      reason: '${label.text.toPlainText()} lies inside the control',
    );
  }
}

/// A control built directly in a test (not one of the app's settings).
const ValueKey<String> _testKey = ValueKey('test-segmented');

void main() {
  final Finder theme = find.byKey(const ValueKey('theme-segmented'));

  for (final AppLanguage language in AppLanguage.values) {
    for (final double scale in [1.0, 1.3]) {
      testWidgets('theme control on a 360 px phone, ${language.code}, text ×$scale: readable 48 px segments', (
        tester,
      ) async {
        await _pumpControl(tester, language: language, textScale: scale, control: const ThemeSegmentedControl());
        _expectReadableSegments(tester, theme, count: 4);
      });
    }
  }

  testWidgets('very large text: the segments go onto several rows instead of shrinking', (tester) async {
    await _pumpControl(tester, language: AppLanguage.arabic, textScale: 2, control: const ThemeSegmentedControl());
    _expectReadableSegments(tester, theme, count: 4);
    final List<double> tops = [
      for (final Element e in _segments(theme).evaluate()) tester.getTopLeft(find.byElementPredicate((x) => x == e)).dy,
    ];
    expect(tops.toSet().length, greaterThan(1), reason: 'more than one row');
  });

  testWidgets('with room to spare: one row, icons shown, segments in reading order', (tester) async {
    await _pumpControl(
      tester,
      language: AppLanguage.arabic,
      textScale: 1,
      width: 1200,
      control: const SizedBox(width: 900, child: ThemeSegmentedControl()),
    );
    _expectReadableSegments(tester, theme, count: 4);
    expect(find.descendant(of: theme, matching: find.byType(Icon)), findsNWidgets(4));
    final List<Offset> origins = [
      for (final Element e in _segments(theme).evaluate()) tester.getTopLeft(find.byElementPredicate((x) => x == e)),
    ];
    expect(origins.map((o) => o.dy).toSet(), hasLength(1));
    // Right to left: each segment starts to the left of the previous one.
    for (int i = 1; i < origins.length; i++) {
      expect(origins[i].dx, lessThan(origins[i - 1].dx));
    }
  });

  testWidgets('in a fixed-height bar: one row of 48 px segments, labels cut short but never shrunk', (tester) async {
    await _pumpControl(
      tester,
      language: AppLanguage.english,
      textScale: 1.3,
      control: const SizedBox(width: 300, height: 56, child: ThemeSegmentedControl()),
    );
    expect(tester.takeException(), isNull, reason: 'no overflow');
    final Finder segments = _segments(theme);
    expect(segments, findsNWidgets(4));
    final Set<double> tops = {};
    for (final Element e in segments.evaluate()) {
      final Rect rect = tester.getRect(find.byElementPredicate((x) => x == e));
      expect(rect.height, greaterThanOrEqualTo(AppTargets.minTouch));
      tops.add(rect.top);
    }
    expect(tops, hasLength(1), reason: 'a single row');
    final BuildContext context = tester.element(theme);
    for (final RenderParagraph label in tester.renderObjectList<RenderParagraph>(
      find.descendant(
        of: find.descendant(of: theme, matching: find.byType(Text)),
        matching: find.byType(RichText),
      ),
    )) {
      expect(label.text.style!.fontSize, Theme.of(context).textTheme.labelLarge!.fontSize);
      expect(label.textScaler, MediaQuery.textScalerOf(context));
      expect(label.getTransformTo(null).getMaxScaleOnAxis(), 1.0);
    }
  });

  testWidgets('a word too long even for a full row: one segment per row, the label wraps instead of being cut', (
    tester,
  ) async {
    final Finder long = find.byKey(_testKey);
    await _pumpControl(
      tester,
      language: AppLanguage.english,
      textScale: 1,
      control: SizedBox(
        width: 160,
        child: GlassSegmentedControl<int>(
          key: _testKey,
          selected: 0,
          onChanged: (_) {},
          segments: const [
            GlassSegment(value: 0, label: 'A'),
            GlassSegment(value: 1, label: 'Extraordinarilylongsinglewordlabel'),
            GlassSegment(value: 2, label: 'C'),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull, reason: 'no overflow');
    final List<Rect> rects = [
      for (final Element e in _segments(long).evaluate()) tester.getRect(find.byElementPredicate((x) => x == e)),
    ];
    expect(rects.map((r) => r.top).toSet(), hasLength(3), reason: 'one segment per row');
    for (final Rect rect in rects) {
      expect(rect.height, greaterThanOrEqualTo(AppTargets.minTouch));
      expect(rect.width, greaterThanOrEqualTo(AppTargets.minTouch));
    }
    for (final RenderParagraph label in tester.renderObjectList<RenderParagraph>(
      find.descendant(of: find.descendant(of: long, matching: find.byType(Text)), matching: find.byType(RichText)),
    )) {
      expect(label.didExceedMaxLines, isFalse, reason: '${label.text.toPlainText()} shown in full');
    }
  });

  testWidgets('many short segments in a narrow space stay at least 48 px wide (more rows)', (tester) async {
    final Finder many = find.byKey(_testKey);
    await _pumpControl(
      tester,
      language: AppLanguage.english,
      textScale: 1,
      control: SizedBox(
        width: 200,
        child: GlassSegmentedControl<int>(
          key: _testKey,
          selected: 0,
          onChanged: (_) {},
          segments: [for (int i = 0; i < 6; i++) GlassSegment(value: i, label: '$i')],
        ),
      ),
    );
    expect(tester.takeException(), isNull, reason: 'no overflow');
    for (final Element e in _segments(many).evaluate()) {
      final Size size = tester.getSize(find.byElementPredicate((x) => x == e));
      expect(size.width, greaterThanOrEqualTo(AppTargets.minTouch), reason: 'touch target width');
      expect(size.height, greaterThanOrEqualTo(AppTargets.minTouch), reason: 'touch target height');
    }
  });

  testWidgets('tapping a segment still selects it', (tester) async {
    await _pumpControl(tester, language: AppLanguage.english, textScale: 1.3, control: const ThemeSegmentedControl());
    final AppLocalizations l10n = AppLocalizations.of(tester.element(theme));
    await tester.tap(find.descendant(of: theme, matching: find.text(l10n.themeShortMidnight)));
    await tester.pump(const Duration(milliseconds: 500));
    final GlassSegmentedControl<AppThemePreference> control = tester.widget<GlassSegmentedControl<AppThemePreference>>(
      theme,
    );
    expect(control.selected, AppThemePreference.midnight);
  });
}
