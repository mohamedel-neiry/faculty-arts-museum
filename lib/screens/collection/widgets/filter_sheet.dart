import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../models/museum_collection.dart';
import '../../../services/collection_search.dart';
import '../../../theme/app_tokens.dart';
import '../../../widgets/glass/glass_bottom_sheet.dart';
import '../../../widgets/glass/glass_button.dart';
import 'collection_facets.dart';
import 'filter_panel.dart';

/// Opens the filter sheet of the collection (mobile and tablet). The
/// visitor composes a draft and applies it with "Show N results"; the
/// result is null when the sheet is dismissed.
Future<CollectionQuery?> showCollectionFilterSheet(
  BuildContext context, {
  required MuseumCollection collection,
  required CollectionQuery query,
}) {
  return showGlassBottomSheet<CollectionQuery>(
    context: context,
    title: AppLocalizations.of(context).collectionFiltersSheetTitle,
    builder: (sheetContext) => CollectionFilterSheet(collection: collection, initial: query),
  );
}

class CollectionFilterSheet extends StatefulWidget {
  const CollectionFilterSheet({super.key, required this.collection, required this.initial});

  final MuseumCollection collection;
  final CollectionQuery initial;

  @override
  State<CollectionFilterSheet> createState() => _CollectionFilterSheetState();
}

class _CollectionFilterSheetState extends State<CollectionFilterSheet> {
  late CollectionQuery _draft = widget.initial;

  void _set(CollectionQuery next) => setState(() => _draft = next);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final CollectionFacets facets = CollectionFacets.of(widget.collection, l10n);
    final int results = CollectionSearch.apply(widget.collection, _draft).length;
    final MediaQueryData media = MediaQuery.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // The filters scroll on their own so the apply bar stays in reach.
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: math.max(220, media.size.height - media.padding.vertical - 260)),
          child: SingleChildScrollView(
            key: const ValueKey('sheet-filters-scroll'),
            child: CollectionFilterPanel(
              keyPrefix: 'sheet',
              facets: facets,
              query: _draft,
              onChanged: _set,
              // The scope only matters when there is text to search for.
              showScope: _draft.hasText,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: GlassButton(
                key: const ValueKey('sheet-reset'),
                label: l10n.collectionResetFilters,
                variant: GlassButtonVariant.secondary,
                expand: true,
                // Resets the facets only: the search text stays (the sheet does not
                // edit it), so the count shown is the count applied.
                onPressed: _draft.hasFacets ? () => _set(_draft.withoutFacets()) : null,
              ),
            ),
            const SizedBox(width: AppSpacing.smd),
            Expanded(
              flex: 2,
              child: GlassButton(
                key: const ValueKey('sheet-apply'),
                label: l10n.collectionShowResults(results),
                expand: true,
                onPressed: () => Navigator.of(context).pop(_draft),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
