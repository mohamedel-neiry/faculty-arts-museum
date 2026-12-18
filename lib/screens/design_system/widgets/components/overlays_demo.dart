import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../localization/generated/app_localizations.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../theme/museum_colors.dart';
import '../../../../widgets/glass/glass_button.dart';
import '../../../../widgets/glass/glass_dialog.dart';
import '../../../../widgets/settings/display_options.dart';
import 'display_reset.dart';

/// Opens a [GlassDialog], a [GlassConfirmDialog] that really resets the
/// display settings when confirmed, and the display options bottom sheet.
class OverlaysDemo extends ConsumerStatefulWidget {
  const OverlaysDemo({super.key});

  @override
  ConsumerState<OverlaysDemo> createState() => _OverlaysDemoState();
}

class _OverlaysDemoState extends ConsumerState<OverlaysDemo> {
  /// Outcome of the last confirmation; null before the first one.
  bool? _confirmed;

  Future<void> _openDialog() {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return showGlassDialog<void>(
      context: context,
      builder: (dialogContext) => GlassDialog(
        key: const ValueKey('demo-dialog'),
        title: l10n.dialogDemoTitle,
        icon: Icons.info_outline,
        content: Text(l10n.dialogDemoBody),
        actions: [
          GlassButton(
            key: const ValueKey('demo-dialog-close'),
            label: l10n.close,
            autofocus: true,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  Future<void> _openConfirm() async {
    final bool confirmed = await confirmDisplayReset(context, ref);
    if (mounted) setState(() => _confirmed = confirmed);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final bool? confirmed = _confirmed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            GlassButton(
              key: const ValueKey('open-dialog'),
              label: l10n.openDialog,
              icon: Icons.chat_bubble_outline,
              variant: GlassButtonVariant.secondary,
              onPressed: _openDialog,
            ),
            GlassButton(
              key: const ValueKey('open-confirm'),
              label: l10n.openConfirm,
              icon: Icons.restart_alt,
              variant: GlassButtonVariant.secondary,
              onPressed: _openConfirm,
            ),
            GlassButton(
              key: const ValueKey('open-sheet'),
              label: l10n.openSheet,
              icon: Icons.tune,
              variant: GlassButtonVariant.secondary,
              onPressed: () => showDisplayOptionsSheet(context),
            ),
          ],
        ),
        if (confirmed != null) ...[
          const SizedBox(height: AppSpacing.md),
          Semantics(
            liveRegion: true,
            child: Row(
              key: const ValueKey('confirm-result'),
              children: [
                ExcludeSemantics(
                  child: Icon(
                    confirmed ? Icons.check_circle_outline : Icons.info_outline,
                    size: 20,
                    color: confirmed ? colors.success : colors.mutedText,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    confirmed ? l10n.confirmResultYes : l10n.confirmResultNo,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
