import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../theme/app_motion.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/museum_colors.dart';

/// Pill dots showing the current step. The first dot sits at the reading
/// start, so the row mirrors in Arabic.
///
/// Assistive technology hears "Step 2 of 3" (a live region, so the change is
/// announced when the visitor moves on).
class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({super.key, required this.current, required this.count});

  /// Zero-based index of the current step.
  final int current;
  final int count;

  static const double _dot = 8;
  static const double _activeWidth = 28;
  static const double _height = 6;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MuseumColors museum = MuseumColors.of(context);
    // The pill grows sideways: that is movement, so it jumps when motion is reduced.
    final Duration duration = AppMotion.reduced(context) ? Duration.zero : AppMotion.medium;
    return Semantics(
      container: true,
      liveRegion: true,
      label: l10n.onboardingStepLabel(current + 1, count),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < count; i++)
              Padding(
                padding: EdgeInsetsDirectional.only(end: i == count - 1 ? 0 : AppSpacing.sm),
                child: AnimatedContainer(
                  duration: duration,
                  curve: AppMotion.standard,
                  width: i == current ? _activeWidth : _dot,
                  height: _height,
                  decoration: BoxDecoration(
                    color: i == current ? museum.accentGold : museum.mutedText.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
