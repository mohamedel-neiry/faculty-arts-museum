import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../theme/app_motion.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/glass_theme.dart';
import '../../../widgets/motion/entrance.dart';
import 'onboarding_step.dart';
import 'vitrine_scene.dart';

/// The illustration of one introduction step. Each enters with [Entrance].
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({super.key, required this.step});

  final OnboardingStep step;

  @override
  Widget build(BuildContext context) {
    return switch (step) {
      OnboardingStep.heritage => const Entrance(duration: AppMotion.cinematic, child: HeritagePhoto()),
      // The cards enter one after another on their own.
      OnboardingStep.vitrine => const VitrineScene(),
    };
  }
}

/// Step 1's main visual: the faculty's own photograph of the Egyptian
/// heritage relief, supplied unmodified. Shown whole (never cropped) on a
/// background that matches the glass frame around it, so any letterboxing
/// from the photo's own aspect ratio reads as deliberate, not empty space.
class HeritagePhoto extends StatelessWidget {
  const HeritagePhoto({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      image: true,
      label: l10n.onboarding1Title,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          clipBehavior: Clip.hardEdge,
          child: ColoredBox(
            color: GlassTheme.of(context).backdrop.lightPool.withValues(alpha: 0.06),
            child: Image.asset(
              'assets/images/onboarding/egyptian_heritage.webp',
              fit: BoxFit.contain,
              excludeFromSemantics: true,
              // Falls back to the original, full-resolution JPEG if WebP
              // decoding is ever unavailable on some platform.
              errorBuilder: (context, error, stackTrace) => Image.asset(
                'assets/images/onboarding/egyptian_heritage.jpg',
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
