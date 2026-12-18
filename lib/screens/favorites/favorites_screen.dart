import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../models/artifact.dart';
import '../../models/museum_collection.dart';
import '../../providers/collection_providers.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/collection/collection_view.dart';
import '../../widgets/glass/glass_button.dart';
import '../../widgets/glass/glass_dialog.dart';
import '../../widgets/motion/entrance.dart';
import '../public/widgets/public_page.dart';
import 'widgets/favorites_widgets.dart';

/// The visitor's saved artifacts (spec §14, A12), kept in this browser
/// only. The most recently saved come first; IDs that are not in the
/// collection are left out (and left in storage untouched).
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool confirmed = await showGlassConfirmDialog(
      context: context,
      title: l10n.favoritesClearTitle,
      message: l10n.favoritesClearMessage,
      confirmLabel: l10n.favoritesClearAll,
      destructive: true,
      icon: Icons.delete_sweep_outlined,
    );
    if (!confirmed) return;
    ref.read(favoritesProvider.notifier).clear();
    if (!context.mounted) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.favoritesCleared), duration: const Duration(seconds: 2)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> saved = ref.watch(favoritesProvider);
    final bool english = Directionality.of(context) == TextDirection.ltr;

    Widget heading({required bool canClear}) => EditorialHeading(
      large: true,
      eyebrow: l10n.favoritesEyebrow,
      title: l10n.pageFavorites,
      lead: l10n.favoritesLead,
      trailing: canClear
          ? GlassButton(
              key: const ValueKey('favorites-clear-all'),
              label: l10n.favoritesClearAll,
              icon: Icons.delete_sweep_outlined,
              variant: GlassButtonVariant.secondary,
              onPressed: () => _confirmClear(context, ref),
            )
          : null,
    );

    final Widget localNote = FavoritesNote(icon: Icons.devices_outlined, text: l10n.favoritesLocalNote);

    if (saved.isEmpty) {
      return PublicPage(
        spacing: AppSpacing.xl,
        sections: [
          Entrance(child: heading(canClear: false)),
          const Entrance(index: 1, child: FavoritesEmptyState()),
          localNote,
        ],
      );
    }

    return PublicPage(
      spacing: AppSpacing.xl,
      sections: [
        Entrance(child: heading(canClear: true)),
        CollectionView(
          builder: (context, collection) {
            final List<Artifact> artifacts = _resolve(saved, collection);
            final bool someMissing = artifacts.length < saved.length;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.favoritesCount(artifacts.length),
                    key: const ValueKey('favorites-count'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                localNote,
                if (someMissing) ...[
                  const SizedBox(height: AppSpacing.sm),
                  FavoritesNote(icon: Icons.info_outline, text: l10n.favoritesUnavailableNote),
                ],
                if (english && artifacts.isNotEmpty) ...[const SizedBox(height: AppSpacing.md), const EnglishNotice()],
                const SizedBox(height: AppSpacing.lg),
                if (artifacts.isEmpty)
                  const FavoritesEmptyState()
                else
                  FavoritesGrid(artifacts: artifacts, collection: collection),
              ],
            );
          },
        ),
      ],
    );
  }

  /// Saved IDs resolved against the collection, most recently saved first.
  static List<Artifact> _resolve(List<String> saved, MuseumCollection collection) => [
    for (final String id in saved.reversed)
      if (collection.artifactById(id) case final Artifact artifact) artifact,
  ];
}
