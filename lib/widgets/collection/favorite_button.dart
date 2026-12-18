import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../providers/collection_providers.dart';
import '../../theme/app_tokens.dart';
import '../glass/glass_button.dart';
import '../glass/glass_icon_button.dart';

/// Saves or removes an artifact from the visitor's favorites (persisted in
/// the browser). [labelled] shows a text button; otherwise a round icon.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({
    super.key,
    required this.artifactId,
    this.labelled = false,
    this.glass = true,
    this.size = AppTargets.minTouch,
  });

  final String artifactId;
  final bool labelled;
  final bool glass;

  /// Diameter of the icon form; defaults to the standard touch target.
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool saved = ref.watch(isFavoriteProvider(artifactId));
    void toggle() {
      ref.read(favoritesProvider.notifier).toggle(artifactId);
      final ScaffoldMessengerState? messenger = ScaffoldMessenger.maybeOf(context);
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(saved ? l10n.removedFromFavorites : l10n.addedToFavorites),
          duration: const Duration(seconds: 2),
        ));
    }

    if (labelled) {
      return GlassButton(
        key: ValueKey('favorite-$artifactId'),
        label: saved ? l10n.removeFromFavorites : l10n.addToFavorites,
        icon: saved ? Icons.favorite : Icons.favorite_border,
        variant: saved ? GlassButtonVariant.secondary : GlassButtonVariant.primary,
        onPressed: toggle,
      );
    }
    return GlassIconButton(
      key: ValueKey('favorite-$artifactId'),
      icon: Icons.favorite_border,
      selectedIcon: Icons.favorite,
      selected: saved,
      tooltip: saved ? l10n.removeFromFavorites : l10n.addToFavorites,
      glass: glass,
      size: size,
      onPressed: toggle,
    );
  }
}
