import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../models/artifact.dart';
import '../../models/museum_collection.dart';
import '../../providers/compare_provider.dart';
import '../../services/collection_search.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_typography.dart';
import '../../theme/museum_colors.dart';
import '../collection/artifact_photo.dart';
import '../collection/source_text.dart';
import '../glass/glass_bottom_sheet.dart';
import '../glass/glass_search_field.dart';

/// Opens the sheet that adds artifacts of [collection] to the comparison.
/// Several can be added before closing it; it stops at the maximum.
Future<void> showCompareAddSheet(BuildContext context, {required MuseumCollection collection}) {
  return showGlassBottomSheet<void>(
    context: context,
    title: AppLocalizations.of(context).cmpAddSheetTitle,
    builder: (sheetContext) => CompareAddSheet(collection: collection),
  );
}

/// A searchable list of the collection; a tap adds or removes an artifact.
class CompareAddSheet extends ConsumerStatefulWidget {
  const CompareAddSheet({super.key, required this.collection});

  final MuseumCollection collection;

  @override
  ConsumerState<CompareAddSheet> createState() => _CompareAddSheetState();
}

class _CompareAddSheetState extends ConsumerState<CompareAddSheet> {
  String _text = '';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final List<String> selected = ref.watch(compareSelectionProvider);
    final bool full = selected.length >= maxCompareArtifacts;
    final List<Artifact> matches = CollectionSearch.apply(
      widget.collection,
      CollectionQuery(text: _text, sort: CollectionSort.relevance),
    );
    final MediaQueryData media = MediaQuery.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassSearchField(
          key: const ValueKey('compare-add-search'),
          hintText: l10n.cmpAddSearchHint,
          onChanged: (value) => setState(() => _text = value),
        ),
        const SizedBox(height: AppSpacing.smd),
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.cmpSlotsLeft(maxCompareArtifacts - selected.length),
            key: const ValueKey('compare-add-slots'),
            style: theme.textTheme.labelLarge?.copyWith(color: full ? theme.colorScheme.primary : colors.mutedText),
          ),
        ),
        const SizedBox(height: AppSpacing.smd),
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: (media.size.height * 0.55).clamp(220, 560)),
          child: matches.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Text(
                    l10n.cmpAddNoResults,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(color: colors.mutedText),
                  ),
                )
              : ListView.separated(
                  key: const ValueKey('compare-add-list'),
                  shrinkWrap: true,
                  itemCount: matches.length,
                  separatorBuilder: (context, index) => Divider(height: 1, color: colors.hairline),
                  itemBuilder: (context, index) {
                    final Artifact artifact = matches[index];
                    final bool isSelected = selected.contains(artifact.id);
                    return _PickerRow(
                      artifact: artifact,
                      collection: widget.collection,
                      selected: isSelected,
                      enabled: isSelected || !full,
                      onTap: () => ref.read(compareSelectionProvider.notifier).toggle(artifact.id),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.artifact,
    required this.collection,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final Artifact artifact;
  final MuseumCollection collection;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final Museum? museum = collection.museumById(artifact.museumId);
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: '${artifact.nameAr}, ${artifact.id}',
      hint: selected ? l10n.compareRemove : l10n.compareAdd,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: ValueKey('compare-add-${artifact.id}'),
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(AppRadii.md),
          child: Opacity(
            opacity: enabled ? 1 : 0.45,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.xs),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                    child: SizedBox(
                      width: 48,
                      height: 56,
                      child: ArtifactThumbnail(artifact: artifact, showCaption: false),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.smd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SourceText(
                          artifact.nameAr,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.withWeight(theme.textTheme.bodyLarge!, FontWeight.w600),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Row(
                          children: [
                            Text(
                              artifact.id,
                              textDirection: TextDirection.ltr,
                              style: AppTypography.tabular(theme.textTheme.labelMedium!)
                                  .copyWith(color: colors.mutedText),
                            ),
                            if (museum != null) ...[
                              Text('  ·  ', style: theme.textTheme.labelMedium?.copyWith(color: colors.mutedText)),
                              Flexible(
                                child: SourceText(
                                  museum.nameAr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelMedium?.copyWith(color: colors.mutedText),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  SizedBox(
                    width: AppTargets.minTouch,
                    height: AppTargets.minTouch,
                    child: Icon(
                      selected ? Icons.check_circle : Icons.add_circle_outline,
                      color: selected ? theme.colorScheme.primary : colors.mutedText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
