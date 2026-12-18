import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../localization/generated/app_localizations.dart';
import '../../../../models/app_settings.dart';
import '../../../../providers/settings_provider.dart';
import '../../../../widgets/glass/glass_dialog.dart';

/// Returns theme, motion and transparency to their defaults. The language
/// is the visitor's own choice and is kept.
Future<void> resetDisplaySettings(SettingsNotifier settings) async {
  await settings.setThemePreference(AppThemePreference.system);
  await settings.setReduceMotion(value: false);
  await settings.setReduceTransparency(value: false);
}

/// Asks before resetting the display settings, then really resets them.
/// Resolves to whether the visitor confirmed.
Future<bool> confirmDisplayReset(BuildContext context, WidgetRef ref) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  // Read before awaiting: the caller may be gone when the dialog closes.
  final SettingsNotifier settings = ref.read(settingsProvider.notifier);
  final bool confirmed = await showGlassConfirmDialog(
    context: context,
    title: l10n.confirmDemoTitle,
    message: l10n.confirmDemoBody,
    confirmLabel: l10n.btnDestructive,
    destructive: true,
    icon: Icons.restart_alt,
  );
  if (confirmed) await resetDisplaySettings(settings);
  return confirmed;
}
