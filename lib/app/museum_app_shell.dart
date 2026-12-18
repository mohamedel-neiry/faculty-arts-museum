import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/brand/museum_backdrop.dart';
import '../widgets/motion/system_reduced_motion.dart';

/// Wraps every route (it is the `MaterialApp.builder`).
///
/// * Paints the museum backdrop once, behind the Navigator, so pages and
///   glass surfaces stay transparent and page transitions do not repaint it.
/// * Folds the visitor's "reduce motion" setting into
///   [MediaQueryData.disableAnimations]. The operating-system preference is
///   always honoured; the setting can only add to it. The system value on
///   its own stays available through [SystemReducedMotion].
/// * Applies the visitor's text size app-wide: [MediaQueryData.textScaler]
///   becomes the operating-system scale multiplied by
///   [TextSizePreference.scale].
class MuseumAppShell extends ConsumerWidget {
  const MuseumAppShell({super.key, required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool settingReduces = ref.watch(settingsProvider.select((settings) => settings.reduceMotion));
    final TextSizePreference textSize = ref.watch(settingsProvider.select((settings) => settings.textSize));
    final MediaQueryData media = MediaQuery.of(context);
    final bool systemReduces = media.disableAnimations;
    // Always the same tree, whatever the setting: toggling reduced motion
    // or the text size must not rebuild the pages below from scratch.
    return MediaQuery(
      data: media.copyWith(
        disableAnimations: settingReduces || systemReduces,
        textScaler: AppTheme.textScalerFor(textSize, media.textScaler),
      ),
      child: SystemReducedMotion(
        reduces: systemReduces,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const MuseumBackdrop(),
            ?child,
          ],
        ),
      ),
    );
  }
}
