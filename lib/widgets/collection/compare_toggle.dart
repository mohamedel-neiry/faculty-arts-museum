import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../models/artifact.dart';
import '../../providers/compare_provider.dart';
import '../../theme/app_tokens.dart';
import '../glass/glass_button.dart';
import '../glass/glass_icon_button.dart';

/// Adds an artifact to, or removes it from, the comparison
/// ([compareSelectionProvider]), with a short confirmation. When the
/// selection is full it says so instead of silently doing nothing; an
/// artifact without a valid permanent ID is reported as not addable (never
/// as "the comparison is full").
/// [labelled] shows a text button; otherwise a round icon toggle.
class CompareToggleButton extends ConsumerWidget {
  const CompareToggleButton({
    super.key,
    required this.artifact,
    this.labelled = false,
    this.glass = true,
    this.size = AppTargets.minTouch,
  });

  final Artifact artifact;
  final bool labelled;
  final bool glass;

  /// Diameter of the icon form; defaults to the standard touch target.
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool selected = ref.watch(isComparedProvider(artifact.id));

    void toggle() {
      final CompareAddResult? result = ref.read(compareSelectionProvider.notifier).toggle(artifact.id);
      final String message = switch (result) {
        null => l10n.compareRemoved,
        CompareAddResult.added || CompareAddResult.alreadySelected => l10n.compareAdded,
        CompareAddResult.full => l10n.compareFull(maxCompareArtifacts),
        CompareAddResult.invalid => l10n.cmpInvalid,
      };
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 2)));
    }

    if (labelled) {
      return GlassButton(
        key: ValueKey('compare-${artifact.id}'),
        label: selected ? l10n.compareRemove : l10n.compareAdd,
        icon: selected ? Icons.check_circle_outline : Icons.compare_outlined,
        variant: GlassButtonVariant.secondary,
        onPressed: toggle,
      );
    }
    return GlassIconButton(
      key: ValueKey('compare-${artifact.id}'),
      icon: Icons.compare_outlined,
      selectedIcon: Icons.library_add_check_outlined,
      selected: selected,
      tooltip: selected ? l10n.compareRemove : l10n.compareAdd,
      glass: glass,
      size: size,
      onPressed: toggle,
    );
  }
}
