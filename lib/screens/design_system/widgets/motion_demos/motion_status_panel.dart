import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../localization/generated/app_localizations.dart';
import '../../../../providers/settings_provider.dart';
import '../../../../theme/app_motion.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../theme/glass_theme.dart';
import '../../../../theme/museum_colors.dart';
import '../../../../widgets/glass/glass_container.dart';
import '../../../../widgets/glass/glass_settings_tile.dart';
import '../ds_page.dart';
import 'motion_hint.dart';

/// Where reduced motion comes from: the device preference, the effective
/// state of this page, and the visitor's in-app setting (a real, persisted
/// toggle bound to [settingsProvider]).
///
/// The device preference is re-read whenever the platform reports a change.
/// When the in-app setting is already on, the effective state (and so the
/// [MediaQuery]) stays the same, so the panel does not rely on an ancestor
/// rebuilding to refresh the device line.
class MotionStatusPanel extends ConsumerStatefulWidget {
  const MotionStatusPanel({super.key});

  static const ValueKey<String> toggleKey = ValueKey('motion-reduce-toggle');

  @override
  ConsumerState<MotionStatusPanel> createState() => _MotionStatusPanelState();
}

class _MotionStatusPanelState extends ConsumerState<MotionStatusPanel> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAccessibilityFeatures() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool system = WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;
    final bool setting = ref.watch(settingsProvider.select((settings) => settings.reduceMotion));
    final bool effective = AppMotion.reduced(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DsGrid(
          minChildWidth: 360,
          spacing: AppSpacing.smd,
          children: [
            _StatusFact(
              key: const ValueKey('motion-status-device'),
              icon: Icons.devices_outlined,
              text: l10n.motionDeviceSetting(system ? l10n.stateOn : l10n.stateOff),
            ),
            _StatusFact(
              key: const ValueKey('motion-status-effective'),
              icon: effective ? Icons.motion_photos_off_outlined : Icons.animation_outlined,
              text: effective ? l10n.motionEffectiveOn : l10n.motionEffectiveOff,
              live: true,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        GlassContainer(
          level: GlassLevel.subtle,
          borderRadius: BorderRadius.circular(AppRadii.md),
          child: GlassSettingsTile.toggle(
            key: MotionStatusPanel.toggleKey,
            icon: Icons.motion_photos_off_outlined,
            title: l10n.reduceMotionLabel,
            subtitle: l10n.reduceMotionHint,
            value: setting || system,
            // The device preference always wins; the setting can only add to it.
            onChanged: system ? null : (value) => ref.read(settingsProvider.notifier).setReduceMotion(value: value),
          ),
        ),
        if (system) ...[
          const SizedBox(height: AppSpacing.sm),
          MotionHint(icon: Icons.info_outline, text: l10n.systemReducedMotion),
        ],
      ],
    );
  }
}

class _StatusFact extends StatelessWidget {
  const _StatusFact({super.key, required this.icon, required this.text, this.live = false});

  final IconData icon;
  final String text;

  /// Announce changes to assistive technology.
  final bool live;

  @override
  Widget build(BuildContext context) {
    final MuseumColors colors = MuseumColors.of(context);
    return GlassContainer(
      level: GlassLevel.subtle,
      borderRadius: BorderRadius.circular(AppRadii.md),
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.smd),
      child: Row(
        children: [
          ExcludeSemantics(child: Icon(icon, size: 20, color: colors.accentGold)),
          const SizedBox(width: AppSpacing.smd),
          Expanded(
            child: Semantics(
              liveRegion: live,
              child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
            ),
          ),
        ],
      ),
    );
  }
}
