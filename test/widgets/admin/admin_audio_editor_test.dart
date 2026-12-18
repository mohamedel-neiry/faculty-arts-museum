import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kfs_digital_museum/localization/generated/app_localizations.dart';
import 'package:kfs_digital_museum/models/app_settings.dart';
import 'package:kfs_digital_museum/services/audio_storage_service.dart';
import 'package:kfs_digital_museum/theme/app_theme.dart';
import 'package:kfs_digital_museum/widgets/admin/admin_audio_editor.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pumpEditor(
  WidgetTester tester, {
  String? existingUrl,
  required Future<void> Function() onDetach,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: AppTheme.build(
          const AppThemeRequest.identity(variant: AppThemeVariant.light, language: AppLanguage.english),
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: AdminAudioEditor(
            languageLabel: 'Arabic',
            languageCode: 'ar',
            artifactId: 'ART-0001',
            existingUrl: existingUrl,
            onAttach: (_) async {},
            onDetach: onDetach,
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('with no recording attached, shows record and upload controls', (tester) async {
    await pumpEditor(tester, onDetach: () async {});

    expect(find.byKey(const ValueKey('admin-audio-record-start')), findsOneWidget);
    expect(find.byKey(const ValueKey('admin-audio-upload-file')), findsOneWidget);
    expect(find.byKey(const ValueKey('admin-audio-delete')), findsNothing);
  });

  testWidgets('with a recording attached, shows the delete control instead', (tester) async {
    await pumpEditor(tester, existingUrl: 'https://example.com/audio.mp3', onDetach: () async {});

    expect(find.byKey(const ValueKey('admin-audio-delete')), findsOneWidget);
    expect(find.byKey(const ValueKey('admin-audio-record-start')), findsNothing);
  });

  testWidgets('deleting while storage is not configured shows the localized message, not a crash', (tester) async {
    await pumpEditor(
      tester,
      existingUrl: 'https://example.com/audio.mp3',
      onDetach: () async => throw const AudioStorageUnavailableException('unused — UI uses its own localized text'),
    );

    await tester.tap(find.byKey(const ValueKey('admin-audio-delete')));
    await tester.pumpAndSettle();

    expect(
      find.text('Audio storage is not set up yet. This will work once a storage provider is approved.'),
      findsOneWidget,
    );
  });
}
