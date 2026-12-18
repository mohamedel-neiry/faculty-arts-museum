import 'package:material_ui/material_ui.dart';

import '../../theme/app_motion.dart';
import '../../theme/app_tokens.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import 'glass_container.dart';

/// Shows a modal glass bottom sheet.
///
/// On wide windows the sheet is limited to 640 px and centred, so it reads
/// as a panel rather than a full-width strip. It can be dragged down or
/// dismissed with Escape or a tap on the barrier.
Future<T?> showGlassBottomSheet<T>({required BuildContext context, required WidgetBuilder builder, String? title}) {
  final bool reduced = AppMotion.reduced(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: GlassTheme.of(context).barrier,
    constraints: const BoxConstraints(maxWidth: 640),
    sheetAnimationStyle: reduced
        ? const AnimationStyle(duration: AppMotion.reducedFade, reverseDuration: AppMotion.reducedFade)
        : const AnimationStyle(duration: AppMotion.emphasis, reverseDuration: AppMotion.medium),
    builder: (sheetContext) => GlassBottomSheet(title: title, child: builder(sheetContext)),
  );
}

/// The glass surface of a bottom sheet: grabber, optional title, content.
///
/// Soft frosted glass ([GlassMaterial.frosted]) by default: a sheet carries
/// dense text and controls over whatever page lies behind it, so it keeps
/// its diffusion whatever the visitor's glass clarity. Pass [material] for a
/// lighter sheet over a known, calm background.
class GlassBottomSheet extends StatelessWidget {
  const GlassBottomSheet({super.key, required this.child, this.title, this.material = GlassMaterial.frosted});

  final Widget child;
  final String? title;
  final GlassMaterial material;

  @override
  Widget build(BuildContext context) {
    final MediaQueryData media = MediaQuery.of(context);
    final bool wide = media.size.width >= AppBreakpoints.tablet;
    const Radius corner = Radius.circular(AppRadii.xl);
    return Padding(
      padding: EdgeInsets.only(
        bottom: media.viewInsets.bottom + (wide ? AppSpacing.md : 0),
        left: wide ? AppSpacing.md : 0,
        right: wide ? AppSpacing.md : 0,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: GlassContainer(
          material: material,
          borderRadius: wide ? const BorderRadius.all(corner) : const BorderRadius.vertical(top: corner),
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.smd,
            AppSpacing.lg,
            AppSpacing.lg + (wide ? 0 : media.padding.bottom),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ExcludeSemantics(
                  child: SizedBox(
                    width: 40,
                    height: 4,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: MuseumColors.of(context).mutedText.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (title != null) ...[
                Semantics(header: true, child: Text(title!, style: Theme.of(context).textTheme.headlineSmall)),
                const SizedBox(height: AppSpacing.md),
              ],
              Flexible(child: SingleChildScrollView(child: child)),
            ],
          ),
        ),
      ),
    );
  }
}
