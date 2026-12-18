import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../theme/app_tokens.dart';
import '../../../widgets/glass/glass_button.dart';
import 'onboarding_step.dart';

/// Back (quiet, absent on the first step) and Continue (primary), which
/// becomes "Begin the tour" on the last step.
///
/// Back sits at the reading start and Continue at the reading end, so both
/// mirror in Arabic together with their arrows.
///
/// Both buttons stay enabled at all times; the screen ignores presses while
/// it is leaving. (Switching a [GlassButton] between enabled and disabled,
/// or into its loading state, while it is on screen currently trips a
/// setState-during-build assertion inside [GlassButton].)
class OnboardingControls extends StatelessWidget {
  const OnboardingControls({
    super.key,
    required this.step,
    required this.expand,
    required this.onBack,
    required this.onContinue,
    this.backFocusNode,
    this.continueFocusNode,
  });

  final OnboardingStep step;

  /// Phones and tablets: Continue fills the row and Back is a compact text button.
  final bool expand;
  final VoidCallback onBack;
  final VoidCallback onContinue;
  final FocusNode? backFocusNode;
  final FocusNode? continueFocusNode;

  static const Key backKey = ValueKey('onboarding-back');
  static const Key continueKey = ValueKey('onboarding-continue');

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Widget continueButton = GlassButton(
      key: continueKey,
      label: step.isLast ? l10n.onboardingStart : l10n.onboardingContinue,
      trailingIcon: Icons.arrow_forward,
      onPressed: onContinue,
      large: true,
      expand: expand,
      magnetic: !expand,
      focusNode: continueFocusNode,
    );
    final Widget? back = step.isFirst
        ? null
        : GlassButton(
            key: backKey,
            label: l10n.onboardingBack,
            icon: expand ? null : Icons.arrow_back,
            variant: GlassButtonVariant.quiet,
            onPressed: onBack,
            large: !expand,
            focusNode: backFocusNode,
          );

    if (expand) {
      return Row(
        children: [
          if (back != null) ...[back, const SizedBox(width: AppSpacing.smd)],
          Expanded(child: continueButton),
        ],
      );
    }
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.smd,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [?back, continueButton],
    );
  }
}
