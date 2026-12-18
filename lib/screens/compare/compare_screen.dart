import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/bidi.dart';
import '../../localization/generated/app_localizations.dart';
import '../../models/artifact.dart';
import '../../models/museum_collection.dart';
import '../../providers/compare_provider.dart';
import '../../routing/app_routes.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_typography.dart';
import '../../theme/museum_colors.dart';
import '../../widgets/collection/collection_view.dart';
import '../../widgets/compare/compare_add_sheet.dart';
import '../../widgets/compare/compare_tray.dart';
import '../../widgets/glass/glass_button.dart';
import '../../widgets/glass/glass_card.dart';
import '../../widgets/glass/glass_states.dart';
import '../../widgets/motion/entrance.dart';
import '../public/widgets/public_page.dart';
import 'compare_rows.dart';
import 'widgets/compare_table.dart';

/// Side-by-side comparison of two to four artifacts (`/compare?ids=...`).
///
/// The address is shareable: a link's `ids` replace the visitor's selection,
/// and every change made here (remove, add, clear, or the tray) moves the
/// address to the new selection, so Back undoes it. Without `ids` the saved
/// selection is shown. Every field is shown exactly as recorded, aligned in
/// rows; missing values say "Not provided"; rows whose values differ can be
/// highlighted. IDs that are not artifacts of the collection are named and
/// dropped, never guessed.
class CompareScreen extends ConsumerStatefulWidget {
  const CompareScreen({super.key, this.ids});

  /// IDs from the address, or null when the address has none.
  final List<String>? ids;

  /// Parses the `ids` query value (`ART-0001,ART-0003`).
  static List<String>? parseIds(String? value) => value == null
      ? null
      : [
          for (final String id in value.split(','))
            if (id.trim().isNotEmpty) id.trim(),
        ];

  @override
  ConsumerState<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends ConsumerState<CompareScreen> {
  bool _highlight = false;

  /// IDs from the link or storage that are not artifacts of the collection.
  List<String> _unknown = const [];

  /// The link named more artifacts than can be compared.
  bool _tooMany = false;

  /// The next address change replaces the history entry (cleaning a link).
  bool _replaceNext = false;

  /// The address IDs (joined) last adopted into the selection.
  String? _adopted;

  /// Set while a pruning of unknown IDs is scheduled.
  bool _pruning = false;

  @override
  void initState() {
    super.initState();
    _adoptAddressIds();
    ref.listenManual<List<String>>(compareSelectionProvider, (previous, next) => _followSelection(next));
  }

  @override
  void didUpdateWidget(CompareScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ids?.join(',') != widget.ids?.join(',')) _adoptAddressIds();
  }

  void _adoptAddressIds() {
    final List<String>? ids = widget.ids;
    if (ids == null) return;
    final List<String> malformed = {
      for (final String id in ids)
        if (!AppConstants.isValidArtifactId(id)) id,
    }.toList();
    final int valid = {
      for (final String id in ids)
        if (AppConstants.isValidArtifactId(id)) id,
    }.length;
    if (malformed.isNotEmpty) _unknown = {..._unknown, ...malformed}.toList();
    if (valid > maxCompareArtifacts) _tooMany = true;
    // Providers cannot change while the tree builds.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final List<String> clean = CompareSelectionNotifier.sanitize(ids);
      // A link that needed cleaning is replaced by its clean address.
      if (clean.join(',') != ids.join(',')) _replaceNext = true;
      ref.read(compareSelectionProvider.notifier).setAll(ids);
      setState(() => _adopted = ids.join(','));
      if (_replaceNext && _sameAsAddress(ref.read(compareSelectionProvider)) == false) {
        _followSelection(ref.read(compareSelectionProvider));
      }
      _replaceNext = false;
    });
  }

  bool _sameAsAddress(List<String> selection) => widget.ids?.join(',') == selection.join(',');

  /// Moves the address to [selection] (when it changed here or in the tray).
  void _followSelection(List<String> selection) {
    if (!mounted || _sameAsAddress(selection)) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final String location = CompareTray.locationFor(selection);
    if (_replaceNext) {
      _replaceNext = false;
      Router.neglect(context, () => context.go(location));
    } else {
      context.go(location);
    }
  }

  /// Drops IDs that are well formed but not in [collection], and says so.
  void _pruneUnknown(MuseumCollection collection, List<String> selection) {
    final List<String> unknown = [
      for (final String id in selection)
        if (collection.artifactById(id) == null) id,
    ];
    if (unknown.isEmpty || _pruning) return;
    _pruning = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pruning = false;
      if (!mounted) return;
      setState(() => _unknown = {..._unknown, ...unknown}.toList());
      _replaceNext = true;
      ref.read(compareSelectionProvider.notifier).setAll([
        for (final String id in ref.read(compareSelectionProvider))
          if (collection.artifactById(id) != null) id,
      ]);
      _replaceNext = false;
    });
  }

  void _resetNotices() {
    if (_unknown.isEmpty && !_tooMany) return;
    setState(() {
      _unknown = const [];
      _tooMany = false;
    });
  }

  void _remove(Artifact artifact) {
    _resetNotices();
    ref.read(compareSelectionProvider.notifier).remove(artifact.id);
  }

  void _clear() {
    _resetNotices();
    ref.read(compareSelectionProvider.notifier).clear();
  }

  Future<void> _add(MuseumCollection collection) async {
    _resetNotices();
    await showCompareAddSheet(context, collection: collection);
    // Changes made in the sheet could not move the address while it was open.
    if (mounted) _followSelection(ref.read(compareSelectionProvider));
  }

  /// The selection changed while another page or sheet was on top of this
  /// one (e.g. the toggle of an artifact page): once this page is current
  /// again, the address catches up.
  void _catchUp(List<String> selection) {
    final List<String>? address = widget.ids;
    if (address == null || _adopted != address.join(',') || _sameAsAddress(selection)) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _followSelection(ref.read(compareSelectionProvider));
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> selection = ref.watch(compareSelectionProvider);
    // Until the address IDs are adopted (next frame), show them directly;
    // afterwards the selection is the truth (it may change on a page opened
    // on top of this one).
    final List<String>? address = widget.ids;
    final List<String> ids = address != null && _adopted != address.join(',')
        ? CompareSelectionNotifier.sanitize(address)
        : selection;
    _catchUp(selection);

    final Widget heading = Entrance(
      child: EditorialHeading(
        large: true,
        eyebrow: l10n.pageCompare,
        title: l10n.compareTitle,
        lead: l10n.compareLead,
        trailing: ids.isEmpty
            ? null
            : GlassButton(
                key: const ValueKey('compare-clear'),
                label: l10n.compareTrayClear,
                icon: Icons.clear_all,
                variant: GlassButtonVariant.secondary,
                onPressed: _clear,
              ),
      ),
    );

    final Widget notices = _Notices(unknown: _unknown, tooMany: _tooMany);

    if (ids.isEmpty) {
      return PublicPage(
        spacing: AppSpacing.xl,
        sections: [
          heading,
          if (_unknown.isNotEmpty || _tooMany) notices,
          GlassCard(
            key: const ValueKey('compare-empty'),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl, horizontal: AppSpacing.lg),
            child: GlassEmptyState(
              icon: Icons.compare_outlined,
              title: l10n.compareEmptyTitle,
              message: l10n.compareEmptyBody,
              action: Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.smd,
                runSpacing: AppSpacing.smd,
                children: [
                  GlassButton(
                    key: const ValueKey('compare-browse'),
                    label: l10n.compareBrowse,
                    icon: Icons.grid_view_outlined,
                    onPressed: () => context.goNamed(AppRoute.collection.name),
                  ),
                  CollectionView(
                    loading: const SizedBox.shrink(),
                    builder: (context, collection) => GlassButton(
                      key: const ValueKey('compare-empty-add'),
                      label: l10n.cmpAddArtifact,
                      icon: Icons.add,
                      variant: GlassButtonVariant.secondary,
                      onPressed: () => _add(collection),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return PublicPage(
      spacing: AppSpacing.xl,
      sections: [
        heading,
        CollectionView(
          builder: (context, collection) {
            if (address == null || _adopted == address.join(',')) _pruneUnknown(collection, selection);
            final List<Artifact> artifacts = [
              for (final String id in ids)
                if (collection.artifactById(id) case final Artifact artifact) artifact,
            ];
            final List<String> missing = [
              for (final String id in ids)
                if (collection.artifactById(id) == null) id,
            ];
            final List<CompareRow> rows = CompareRows.of(artifacts, collection, l10n);
            final bool full = artifacts.length >= maxCompareArtifacts;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_unknown.isNotEmpty || _tooMany || missing.isNotEmpty) ...[
                  _Notices(unknown: {..._unknown, ...missing}.toList(), tooMany: _tooMany),
                  const SizedBox(height: AppSpacing.lg),
                ],
                Entrance(
                  index: 1,
                  child: _CompareControls(
                    count: artifacts.length,
                    differing: rows.where((r) => r.differs).length,
                    highlight: _highlight,
                    onHighlight: artifacts.length > 1 ? (value) => setState(() => _highlight = value) : null,
                    onAdd: full ? null : () => _add(collection),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (artifacts.isEmpty)
                  const SizedBox.shrink()
                else
                  Entrance(
                    index: 2,
                    child: CompareTable(
                      artifacts: artifacts,
                      collection: collection,
                      rows: rows,
                      highlightDifferences: _highlight,
                      onRemove: _remove,
                      onAdd: full ? null : () => _add(collection),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Unknown IDs and an over-long link, reported plainly.
class _Notices extends StatelessWidget {
  const _Notices({required this.unknown, required this.tooMany});

  final List<String> unknown;
  final bool tooMany;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final TextStyle? style = theme.textTheme.bodyMedium?.copyWith(color: colors.mutedText);
    Widget line(Key key, String text) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 2, end: AppSpacing.sm),
            child: Icon(Icons.info_outline, size: 18, color: colors.mutedText),
          ),
          Expanded(
            child: Text(text, key: key, style: style),
          ),
        ],
      ),
    );
    return Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (unknown.isNotEmpty)
            line(const ValueKey('compare-missing'), l10n.cmpUnknownIds(unknown.map(Bidi.isolateLtr).join('، '))),
          if (tooMany) line(const ValueKey('compare-too-many'), l10n.cmpTooMany(maxCompareArtifacts)),
        ],
      ),
    );
  }
}

/// Count, the differences switch, and "Add an artifact".
class _CompareControls extends StatelessWidget {
  const _CompareControls({
    required this.count,
    required this.differing,
    required this.highlight,
    required this.onHighlight,
    required this.onAdd,
  });

  final int count;
  final int differing;
  final bool highlight;
  final ValueChanged<bool>? onHighlight;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final Widget summary = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.compareTrayCount(count),
            key: const ValueKey('compare-count'),
            style: AppTypography.withWeight(theme.textTheme.titleMedium!, FontWeight.w600),
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          count < 2 ? l10n.cmpOneMore : l10n.cmpSlotsLeft(maxCompareArtifacts - count),
          key: const ValueKey('compare-hint'),
          style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText),
        ),
      ],
    );

    final Widget toggle = MergeSemantics(
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: const ValueKey('compare-highlight'),
          borderRadius: BorderRadius.circular(AppRadii.pill),
          onTap: onHighlight == null ? null : () => onHighlight!(!highlight),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppTargets.minTouch),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: AppSpacing.smd, end: AppSpacing.xs),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.cmpHighlightDifferences, style: theme.textTheme.labelLarge),
                        if (count > 1)
                          Text(
                            l10n.cmpDifferencesCount(differing),
                            key: const ValueKey('compare-differences-count'),
                            style: theme.textTheme.labelSmall?.copyWith(color: colors.mutedText),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Switch(value: highlight && onHighlight != null, onChanged: onHighlight),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.md,
      children: [
        summary,
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            toggle,
            if (onAdd != null)
              GlassButton(
                key: const ValueKey('compare-add'),
                label: l10n.cmpAddArtifact,
                icon: Icons.add,
                variant: GlassButtonVariant.secondary,
                onPressed: onAdd,
              ),
          ],
        ),
      ],
    );
  }
}
