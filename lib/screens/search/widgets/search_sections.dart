import 'package:material_ui/material_ui.dart';

import '../../../localization/collection_labels.dart';
import '../../../localization/generated/app_localizations.dart';
import '../../../models/artifact.dart';
import '../../../models/museum_collection.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/museum_colors.dart';
import '../../collection/widgets/artifact_list_row.dart';
import '../../collection/widgets/choice_pill.dart';
import 'search_logic.dart';

/// The fields the search covers, shown as quiet labels (not controls).
class SearchedFields extends StatelessWidget {
  const SearchedFields({super.key});

  static const List<ArtifactField> fields = [
    ArtifactField.name,
    ArtifactField.description,
    ArtifactField.museum,
    ArtifactField.museumNumber,
    ArtifactField.currentCity,
    ArtifactField.periodDynasty,
  ];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.searchFieldsLabel, style: theme.textTheme.labelMedium?.copyWith(color: colors.mutedText)),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final ArtifactField field in fields)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.smd, vertical: AppSpacing.xs),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadii.sm),
                  border: Border.all(color: colors.hairline),
                ),
                child: Text(l10n.fieldLabel(field), style: theme.textTheme.labelMedium),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.searchAlsoFields, style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText)),
        const SizedBox(height: AppSpacing.xs),
        Text(l10n.srchAlsoEnglish, style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText)),
      ],
    );
  }
}

/// Suggestion chips computed from the collection; a tap fills the query.
class SearchSuggestionsView extends StatelessWidget {
  const SearchSuggestionsView({super.key, required this.suggestions, required this.onPick});

  final SearchSuggestions suggestions;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);

    Widget group(String id, String title, List<SearchSuggestion> items, IconData icon) {
      if (items.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: theme.textTheme.labelLarge?.copyWith(color: colors.mutedText)),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final SearchSuggestion s in items)
                  ChoicePill(
                    key: ValueKey('suggestion-$id-${s.text}'),
                    label: s.text,
                    source: true,
                    count: s.count,
                    icon: icon,
                    onTap: () => onPick(s.text),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(width: 28, height: 1, color: colors.accentGold),
            const SizedBox(width: AppSpacing.smd),
            Flexible(
              child: Semantics(
                header: true,
                child: Text(l10n.searchSuggestionsTitle, style: AppTypography.eyebrow(context)),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        group('museum', l10n.searchSuggestMuseums, suggestions.museums, Icons.account_balance_outlined),
        group('period', l10n.searchSuggestPeriods, suggestions.periods, Icons.hourglass_empty),
        group('name', l10n.searchSuggestNames, suggestions.names, Icons.search),
      ],
    );
  }
}

/// A titled group of result rows.
class SearchResultGroup extends StatelessWidget {
  const SearchResultGroup({
    super.key,
    required this.id,
    required this.title,
    required this.hits,
    required this.collection,
  });

  final String id;
  final String title;
  final List<SearchHit> hits;
  final MuseumCollection collection;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Column(
      key: ValueKey('search-group-$id'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: Semantics(header: true, child: Text(title, style: theme.textTheme.titleMedium)),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              '${hits.length}',
              style: AppTypography.tabular(theme.textTheme.labelLarge!).copyWith(color: colors.accentGold),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Container(height: 1, color: colors.hairline)),
          ],
        ),
        const SizedBox(height: AppSpacing.smd),
        for (int i = 0; i < hits.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.smd),
          ArtifactListRow(
            key: ValueKey('search-hit-${hits[i].artifact.id}'),
            artifact: hits[i].artifact,
            collection: collection,
            note: hits[i].matchedField == null ? null : l10n.searchMatchedIn(hits[i].matchedField!),
          ),
        ],
      ],
    );
  }
}
