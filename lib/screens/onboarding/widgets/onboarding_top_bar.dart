import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/glass_theme.dart';
import '../../../widgets/brand/museum_emblem.dart';
import '../../../widgets/glass/glass_button.dart';
import '../../../widgets/glass/glass_container.dart';
import '../../../widgets/settings/display_options.dart';

/// The introduction's top bar: the (placeholder) emblem and the museum name
/// at the reading start; the language switch and Skip at the reading end.
///
/// Skip is hidden, but keeps its space, on the last step, where
/// "Begin the tour" does the same thing.
class OnboardingTopBar extends StatelessWidget {
  const OnboardingTopBar({
    super.key,
    required this.showTitle,
    required this.showSkip,
    required this.onSkip,
  });

  /// Shows the museum name next to the emblem (tablet and wider).
  final bool showTitle;
  final bool showSkip;

  /// Stays set while Skip is hidden: a [GlassButton] is never disabled in
  /// place (see `OnboardingControls`).
  final VoidCallback onSkip;

  static const Key skipKey = ValueKey('onboarding-skip');

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          GlassContainer(
            level: GlassLevel.subtle,
            showShadow: false,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: SizedBox.square(
              dimension: AppTargets.minTouch,
              child: Center(
                // Without the visible name, the emblem carries it for screen readers.
                child: MuseumEmblem(size: 28, semanticsLabel: showTitle ? null : l10n.appTitle),
              ),
            ),
          ),
          if (showTitle) ...[
            const SizedBox(width: AppSpacing.smd),
            Expanded(
              child: Text(
                l10n.appTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.withWeight(theme.textTheme.titleMedium!, FontWeight.w600)
                    .copyWith(color: theme.colorScheme.onSurface),
              ),
            ),
            const SizedBox(width: AppSpacing.smd),
          ] else
            const Spacer(),
          const LanguageSwitchButton(),
          const SizedBox(width: AppSpacing.sm),
          ExcludeFocus(
            excluding: !showSkip,
            child: Visibility(
              visible: showSkip,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: GlassButton(
                key: skipKey,
                label: l10n.onboardingSkip,
                variant: GlassButtonVariant.quiet,
                onPressed: onSkip,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
