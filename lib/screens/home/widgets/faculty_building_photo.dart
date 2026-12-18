import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/glass_theme.dart';
import '../../../widgets/motion/parallax.dart';

/// The home hero's main visual: the faculty's own photograph of its
/// building, supplied unmodified. Shown whole (never cropped or distorted)
/// inside a glass-framed card that drifts gently with the pointer, matching
/// the rest of the hero's parallax feel.
class FacultyBuildingPhoto extends StatelessWidget {
  const FacultyBuildingPhoto({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      image: true,
      label: l10n.homeHeroArtLabel,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: PointerParallax(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.xl),
            clipBehavior: Clip.hardEdge,
            child: ColoredBox(
              color: GlassTheme.of(context).backdrop.lightPool.withValues(alpha: 0.06),
              child: Image.asset(
                'assets/images/brand/faculty_building.webp',
                fit: BoxFit.contain,
                excludeFromSemantics: true,
                // Falls back to the original, full-resolution JPEG if WebP
                // decoding is ever unavailable on some platform.
                errorBuilder: (context, error, stackTrace) => Image.asset(
                  'assets/images/brand/faculty_building.jpg',
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
