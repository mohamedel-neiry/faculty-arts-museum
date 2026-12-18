import 'package:material_ui/material_ui.dart';

import '../../../../localization/generated/app_localizations.dart';
import '../../../../theme/app_motion.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../theme/glass_theme.dart';
import '../../../../theme/museum_colors.dart';
import '../../../../widgets/glass/glass_button.dart';
import '../../../../widgets/glass/glass_card.dart';
import '../../../../widgets/glass/glass_container.dart';
import '../ds_page.dart';
import 'motion_hint.dart';

/// Hover micro-interactions: a magnetic [GlassButton] on its own small
/// stage, and an interactive [GlassCard] that lifts on hover and focus.
/// Pressing either reports the press below, so both really do something.
class HoverDemo extends StatefulWidget {
  const HoverDemo({super.key});

  static const ValueKey<String> buttonKey = ValueKey('motion-magnetic-button');
  static const ValueKey<String> cardKey = ValueKey('motion-hover-card');
  static const ValueKey<String> feedbackKey = ValueKey('motion-hover-feedback');

  @override
  State<HoverDemo> createState() => _HoverDemoState();
}

/// The sample pressed last.
enum _HoverSample { button, card }

class _HoverDemoState extends State<HoverDemo> {
  _HoverSample? _pressed;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    // Resolved on every build, so the message follows a language change.
    final String? pressed = switch (_pressed) {
      _HoverSample.button => l10n.magneticButton,
      _HoverSample.card => l10n.cardInteractiveTitle,
      null => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DsGrid(
          minChildWidth: 400,
          children: [
            GlassContainer(
              level: GlassLevel.subtle,
              borderRadius: BorderRadius.circular(AppRadii.lg),
              padding: const EdgeInsets.all(AppSpacing.lg),
              constraints: const BoxConstraints(minHeight: 160),
              child: Center(
                child: GlassButton(
                  key: HoverDemo.buttonKey,
                  label: l10n.magneticButton,
                  icon: Icons.ads_click,
                  magnetic: true,
                  onPressed: () => setState(() => _pressed = _HoverSample.button),
                ),
              ),
            ),
            GlassCard(
              key: HoverDemo.cardKey,
              level: GlassLevel.subtle,
              onTap: () => setState(() => _pressed = _HoverSample.card),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(child: Icon(Icons.touch_app_outlined, color: colors.accentGold)),
                  const SizedBox(height: AppSpacing.smd),
                  Text(l10n.cardInteractiveTitle, style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(l10n.cardInteractiveBody, style: theme.textTheme.bodyMedium?.copyWith(color: colors.mutedText)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.smd),
        Semantics(
          key: HoverDemo.feedbackKey,
          liveRegion: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpacing.lg),
            child: pressed == null
                ? const SizedBox.shrink()
                : MotionHint(icon: Icons.check_circle_outline, text: l10n.actionTriggered(pressed)),
          ),
        ),
        if (AppMotion.reduced(context)) ...[
          const SizedBox(height: AppSpacing.xs),
          MotionHint(icon: Icons.motion_photos_off_outlined, text: l10n.motionDemoStill),
        ],
      ],
    );
  }
}
