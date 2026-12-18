import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../models/museum_collection.dart';
import '../../routing/app_routes.dart';
import '../../services/collection_search.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_typography.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import '../../widgets/collection/collection_view.dart';
import '../../widgets/glass/glass_button.dart';
import '../../widgets/glass/glass_card.dart';
import '../../widgets/glass/glass_container.dart';
import '../../widgets/glass/glass_search_field.dart';
import '../../widgets/glass/glass_states.dart';
import '../../widgets/motion/entrance.dart';
import '../collection/widgets/choice_pill.dart';
import '../collection/widgets/collection_facets.dart';
import '../public/widgets/public_page.dart';
import 'widgets/search_logic.dart';
import 'widgets/search_sections.dart';

/// The search page (spec §8, §8.3, §11): one large field, a choice of the
/// fields searched (all, name, description, materials), instant results
/// (name matches first, then description matches, then other fields),
/// suggestions computed from the collection, and the query and scope kept in
/// the URL (`/search?q=...&in=description`).
///
/// Matching ignores diacritics and hamza / taa marbuta / alef maqsura
/// variants ([CollectionSearch]); the displayed text is never altered or
/// highlighted.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialText = '', this.initialScope});

  /// Search text from the URL (`/search?q=`).
  final String initialText;

  /// Search scope; when null it is read from the route's `in` parameter.
  final SearchScope? initialScope;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const Duration _urlDelay = Duration(milliseconds: 300);

  late final TextEditingController _controller = TextEditingController(text: widget.initialText);
  late String _text = widget.initialText;
  SearchScope _scope = SearchScope.all;

  /// The scope the address named last (back/forward changes it).
  SearchScope? _addressScope;
  Timer? _urlTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _readAddressScope();
  }

  /// Follows the address's scope when it changes (first build, back/forward).
  void _readAddressScope() {
    final SearchScope scope = widget.initialScope ?? _routeScope() ?? SearchScope.all;
    if (scope == _addressScope) return;
    _addressScope = scope;
    _scope = scope;
  }

  SearchScope? _routeScope() {
    try {
      return SearchScope.fromName(GoRouterState.of(context).uri.queryParameters[CollectionQuery.scopeParam]);
    } on GoError {
      return null;
    }
  }

  @override
  void didUpdateWidget(SearchScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool typing = _urlTimer?.isActive ?? false;
    if (oldWidget.initialText != widget.initialText && !typing && widget.initialText.trim() != _text.trim()) {
      _controller.text = widget.initialText;
      _text = widget.initialText;
    }
    _readAddressScope();
  }

  @override
  void dispose() {
    _urlTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    setState(() => _text = text);
    _urlTimer?.cancel();
    _urlTimer = Timer(_urlDelay, () => _syncUrl(typing: true));
  }

  /// Writes the query into the URL. While typing, the current history entry
  /// is replaced (Back leaves the page instead of replaying partial words),
  /// and nothing happens once an artifact has been opened on top of this
  /// page: a late go() would close it.
  void _syncUrl({bool typing = false}) {
    if (!mounted) return;
    _urlTimer?.cancel();
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final String location = context.namedLocation(AppRoute.search.name, queryParameters: _addressQuery());
    if (typing) {
      Router.neglect(context, () => context.go(location));
    } else {
      context.go(location);
    }
  }

  /// The address parameters of the current text and scope.
  Map<String, String> _addressQuery() => CollectionQuery(text: _text, scope: _scope).toQueryParameters();

  void _setScope(SearchScope scope) {
    if (scope == _scope) return;
    setState(() {
      _scope = scope;
      _addressScope = scope;
    });
    _syncUrl();
  }

  void _fill(String text) {
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    setState(() => _text = text);
    _syncUrl();
  }

  void _openInCollection() {
    context.goNamed(AppRoute.collection.name, queryParameters: _addressQuery());
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final WindowClass window = WindowClass.of(context);
    const double width = 920;

    final Widget field = Theme(
      // A larger field than the toolbar search: the page is about it.
      data: theme.copyWith(
        textTheme: theme.textTheme.copyWith(
          bodyLarge: theme.textTheme.bodyLarge?.copyWith(fontSize: window.isMobile ? 17 : 20),
        ),
      ),
      child: GlassSearchField(
        key: const ValueKey('search-field'),
        controller: _controller,
        hintText: l10n.srchHint,
        autofocus: window.isWide,
        onChanged: _onChanged,
        onSubmitted: (_) => _syncUrl(),
      ),
    );

    return PublicPage(
      spacing: AppSpacing.xxl,
      sections: [
        PageSection(
          maxWidth: width,
          child: Entrance(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EditorialHeading(eyebrow: l10n.searchEyebrow, title: l10n.searchTitle, large: true),
                const SizedBox(height: AppSpacing.xl),
                GlassContainer(
                  // An inline panel of grouped controls (field, scope, fields
                  // list), not a card — crystal is the quiet material DESIGN_SYSTEM.md
                  // §6 reserves for that, and it avoids stacking a second,
                  // more prominent glass layer directly around the field's
                  // own liquid glass pill.
                  material: GlassMaterial.crystal,
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  padding: EdgeInsets.all(window.isMobile ? AppSpacing.md : AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      field,
                      const SizedBox(height: AppSpacing.md),
                      _ScopeSelector(scope: _scope, onChanged: _setScope),
                      const SizedBox(height: AppSpacing.lg),
                      const SearchedFields(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        PageSection(
          maxWidth: width,
          child: CollectionView(builder: _results),
        ),
      ],
    );
  }

  Widget _results(BuildContext context, MuseumCollection collection) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);

    if (_text.trim().isEmpty) {
      return Column(
        key: const ValueKey('search-idle'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.searchPrompt, style: theme.textTheme.bodyLarge?.copyWith(color: colors.mutedText)),
          const SizedBox(height: AppSpacing.xl),
          SearchSuggestionsView(suggestions: SearchSuggestions.of(collection), onPick: _fill),
        ],
      );
    }

    final SearchResults results = SearchResults.of(collection, _text, l10n, scope: _scope);
    final Widget count = Semantics(
      liveRegion: true,
      container: true,
      child: Text(
        l10n.artifactCount(results.total),
        key: const ValueKey('search-count'),
        style: AppTypography.withWeight(theme.textTheme.titleLarge!, FontWeight.w600),
      ),
    );

    if (results.total == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          count,
          const SizedBox(height: AppSpacing.lg),
          GlassCard(
            key: const ValueKey('search-no-results'),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl, horizontal: AppSpacing.lg),
            child: GlassEmptyState(
              icon: Icons.search_off_outlined,
              title: l10n.searchNoResultsTitle,
              message: l10n.searchNoResultsBody,
              action: Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.smd,
                runSpacing: AppSpacing.smd,
                children: [
                  if (_scope != SearchScope.all)
                    GlassButton(
                      key: const ValueKey('search-all-fields'),
                      label: l10n.srchEmptyAllFields,
                      icon: Icons.travel_explore,
                      onPressed: () => _setScope(SearchScope.all),
                    ),
                  GlassButton(
                    key: const ValueKey('search-clear'),
                    label: l10n.clearSearch,
                    icon: Icons.close,
                    variant: GlassButtonVariant.secondary,
                    onPressed: () => _fill(''),
                  ),
                ],
              ),
            ),
          ),
          if (_latinOnly(_text)) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.srchEmptyArabicNote,
              key: const ValueKey('search-arabic-note'),
              style: theme.textTheme.bodyMedium?.copyWith(color: colors.mutedText),
            ),
          ],
          const SizedBox(height: AppSpacing.xxl),
          SearchSuggestionsView(suggestions: SearchSuggestions.of(collection), onPick: _fill),
        ],
      );
    }

    final bool english = Localizations.localeOf(context).languageCode == 'en';
    return Column(
      key: const ValueKey('search-results'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            count,
            GlassButton(
              key: const ValueKey('search-open-collection'),
              label: l10n.srchRefineInCollection,
              icon: Icons.tune,
              variant: GlassButtonVariant.secondary,
              onPressed: _openInCollection,
            ),
          ],
        ),
        if (english) ...[const SizedBox(height: AppSpacing.lg), const EnglishNotice()],
        if (results.nameHits.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          SearchResultGroup(id: 'name', title: l10n.searchNameMatches, hits: results.nameHits, collection: collection),
        ],
        if (results.descriptionHits.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          SearchResultGroup(
            id: 'description',
            title: l10n.srchDescriptionMatches,
            hits: results.descriptionHits,
            collection: collection,
          ),
        ],
        if (results.otherHits.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          SearchResultGroup(
            id: 'other',
            title: l10n.searchOtherMatches,
            hits: results.otherHits,
            collection: collection,
          ),
        ],
      ],
    );
  }
}

bool _latinOnly(String text) => RegExp('[A-Za-z]').hasMatch(text) && !RegExp('[\u0600-\u06FF]').hasMatch(text);

/// The fields the search covers, as pills: all, name, description, materials.
class _ScopeSelector extends StatelessWidget {
  const _ScopeSelector({required this.scope, required this.onChanged});

  final SearchScope scope;
  final ValueChanged<SearchScope> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    return Semantics(
      container: true,
      label: l10n.srchScopeLabel,
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
            child: Text(l10n.srchScopeLabel, style: theme.textTheme.labelLarge?.copyWith(color: colors.mutedText)),
          ),
          for (final SearchScope s in SearchScope.values)
            ChoicePill(
              key: ValueKey('search-scope-${s.name}'),
              label: CollectionFacets.scopeLabel(l10n, s),
              selected: s == scope,
              onTap: () => onChanged(s),
            ),
        ],
      ),
    );
  }
}
