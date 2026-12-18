import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/theme/app_theme.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_loading_indicator.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_scaffold.dart';
import 'package:kfs_digital_museum/widgets/glass/glass_skeleton.dart';
import 'package:kfs_digital_museum/widgets/motion/tick_while_painted.dart';
import 'package:material_ui/material_ui.dart';

/// A kept-alive page list ([GlassPageList]) whose first item is [loop].
Widget _page(Widget loop, {required ScrollController controller, bool reduceMotion = false}) {
  return MaterialApp(
    theme: AppTheme.build(const AppThemeRequest.identity(variant: AppThemeVariant.light, language: AppLanguage.english)),
    locale: AppLanguage.english.locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: Scaffold(
          body: GlassPageList(
            controller: controller,
            children: [
              Center(child: loop),
              for (int i = 0; i < 12; i++) SizedBox(height: 400, child: Text('item $i')),
            ],
          ),
        ),
      ),
    ),
  );
}

Future<void> _frames(WidgetTester tester, [int count = 5]) async {
  for (int i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

void main() {
  final Map<String, Widget> loops = {
    'GlassLoadingIndicator': const GlassLoadingIndicator(),
    'GlassSkeletonGroup': const GlassSkeletonGroup(child: GlassSkeleton(width: 120)),
  };

  for (final MapEntry<String, Widget> loop in loops.entries) {
    testWidgets('${loop.key} pauses while kept alive out of view and resumes when shown again', (tester) async {
      final ScrollController controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_page(loop.value, controller: controller));
      await _frames(tester);

      // Visible: the loop runs.
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      // Far out of view: the item stays mounted (kept alive) but is no
      // longer painted, so the loop stops ticking and requests no frames.
      controller.jumpTo(controller.position.maxScrollExtent);
      await _frames(tester);
      expect(find.byType(TickWhilePainted, skipOffstage: false), findsOneWidget);
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);

      // Back in view: painted again, so it resumes.
      controller.jumpTo(0);
      await _frames(tester);
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      expect(tester.binding.hasScheduledFrame, isTrue);

      // And pauses again on the next trip away.
      controller.jumpTo(controller.position.maxScrollExtent);
      await _frames(tester);
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('${loop.key} stays still with reduced motion, in view or not', (tester) async {
      final ScrollController controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_page(loop.value, controller: controller, reduceMotion: true));
      await _frames(tester);
      expect(tester.binding.transientCallbackCount, 0);

      controller.jumpTo(controller.position.maxScrollExtent);
      await _frames(tester);
      controller.jumpTo(0);
      await _frames(tester);
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  }
}
