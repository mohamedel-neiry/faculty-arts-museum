import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../localization/generated/app_localizations.dart';
import '../../../../theme/app_motion.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../theme/app_typography.dart';
import '../../../../theme/glass_theme.dart';
import '../../../../theme/museum_colors.dart';
import '../../../../widgets/glass/glass_button.dart';
import '../../../../widgets/glass/glass_container.dart';
import '../../../../widgets/glass/glass_icon_button.dart';
import '../ds_page.dart';
import 'demo_feedback.dart';
import 'display_reset.dart';

/// Every [GlassButton] variant and state, all live: simple buttons report
/// the press, the loading button runs a short timed save, and the
/// destructive button really resets the display settings after asking.
class ButtonsDemo extends ConsumerStatefulWidget {
  const ButtonsDemo({super.key});

  /// How long the loading specimen stays busy.
  static const Duration saveDuration = Duration(milliseconds: 1200);

  @override
  ConsumerState<ButtonsDemo> createState() => _ButtonsDemoState();
}

class _ButtonsDemoState extends ConsumerState<ButtonsDemo> {
  Timer? _saveTimer;
  bool _saving = false;

  @override
  void dispose() {
    _saveTimer?.cancel();
    super.dispose();
  }

  void _announce(String label) {
    showDemoSnackBar(context, AppLocalizations.of(context).actionTriggered(label));
  }

  void _save() {
    _saveTimer?.cancel();
    setState(() => _saving = true);
    _saveTimer = Timer(ButtonsDemo.saveDuration, () {
      if (!mounted) return;
      setState(() => _saving = false);
      showDemoSnackBar(context, AppLocalizations.of(context).savedMessage);
    });
  }

  Future<void> _reset() async {
    final bool confirmed = await confirmDisplayReset(context, ref);
    if (!mounted) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    showDemoSnackBar(context, confirmed ? l10n.confirmResultYes : l10n.confirmResultNo);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DsLabel(l10n.compBtnVariants),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            GlassButton(
              key: const ValueKey('btn-primary'),
              label: l10n.btnPrimary,
              icon: Icons.museum_outlined,
              onPressed: () => _announce(l10n.btnPrimary),
            ),
            GlassButton(
              key: const ValueKey('btn-secondary'),
              label: l10n.btnSecondary,
              variant: GlassButtonVariant.secondary,
              onPressed: () => _announce(l10n.btnSecondary),
            ),
            GlassButton(
              key: const ValueKey('btn-quiet'),
              label: l10n.btnQuiet,
              variant: GlassButtonVariant.quiet,
              onPressed: () => _announce(l10n.btnQuiet),
            ),
            GlassButton(
              key: const ValueKey('btn-disabled'),
              label: l10n.btnDisabled,
              onPressed: null,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        DsLabel(l10n.compBtnStates),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            GlassButton(
              key: const ValueKey('btn-loading'),
              label: l10n.btnLoading,
              icon: Icons.save_outlined,
              loading: _saving,
              onPressed: _save,
            ),
            GlassButton(
              key: const ValueKey('btn-destructive'),
              label: l10n.btnDestructive,
              icon: Icons.restart_alt,
              destructive: true,
              onPressed: _reset,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        DsLabel(l10n.compBtnLarge),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: GlassButton(
            key: const ValueKey('btn-large'),
            label: l10n.btnPrimary,
            trailingIcon: Icons.arrow_forward,
            large: true,
            magnetic: true,
            onPressed: () => _announce(l10n.btnPrimary),
          ),
        ),
        const Divider(height: AppSpacing.xxl),
        DsLabel(l10n.iconButtonsLabel),
        const IconButtonsDemo(),
      ],
    );
  }
}

/// Round [GlassIconButton]s that each do something visible: zoom a small
/// specimen in and out, report a demonstration press in a snack bar, and
/// switch a selected state on and off (a toggle that stores nothing).
class IconButtonsDemo extends StatefulWidget {
  const IconButtonsDemo({super.key});

  @override
  State<IconButtonsDemo> createState() => _IconButtonsDemoState();
}

class _IconButtonsDemoState extends State<IconButtonsDemo> {
  static const double _minZoom = 0.5;
  static const double _maxZoom = 2;
  static const double _zoomStep = 0.25;

  double _zoom = 1;
  bool _toggled = false;

  void _zoomBy(double delta) {
    setState(() => _zoom = (_zoom + delta).clamp(_minZoom, _maxZoom));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final int percent = (_zoom * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            GlassIconButton(
              key: const ValueKey('icon-zoom-in'),
              icon: Icons.zoom_in,
              tooltip: l10n.tipZoomIn,
              onPressed: _zoom < _maxZoom ? () => _zoomBy(_zoomStep) : null,
            ),
            GlassIconButton(
              key: const ValueKey('icon-zoom-out'),
              icon: Icons.zoom_out,
              tooltip: l10n.tipZoomOut,
              onPressed: _zoom > _minZoom ? () => _zoomBy(-_zoomStep) : null,
            ),
            GlassIconButton(
              key: const ValueKey('icon-demo'),
              icon: Icons.touch_app_outlined,
              tooltip: l10n.demoIconTip,
              onPressed: () => showDemoSnackBar(context, l10n.actionTriggered(l10n.demoIconTip)),
            ),
            GlassIconButton(
              key: const ValueKey('icon-toggle'),
              icon: Icons.radio_button_unchecked,
              selectedIcon: Icons.radio_button_checked,
              tooltip: l10n.demoToggleTip,
              selected: _toggled,
              onPressed: () => setState(() => _toggled = !_toggled),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            ExcludeSemantics(
              child: GlassContainer(
                level: GlassLevel.subtle,
                width: 96,
                height: 64,
                child: Center(
                  child: AnimatedScale(
                    scale: _zoom,
                    duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.fast,
                    curve: AppMotion.standard,
                    child: Icon(Icons.account_balance_outlined, size: 24, color: colors.accentGold),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Flexible(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  l10n.zoomLevel(percent),
                  key: const ValueKey('icon-zoom-level'),
                  style: AppTypography.tabular(theme.textTheme.bodyMedium!).copyWith(color: colors.mutedText),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
