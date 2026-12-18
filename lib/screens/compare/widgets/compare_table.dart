import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../localization/collection_labels.dart';
import '../../../localization/generated/app_localizations.dart';
import '../../../models/artifact.dart';
import '../../../models/museum_collection.dart';
import '../../../routing/app_routes.dart';
import '../../../theme/app_motion.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/glass_theme.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/collection/artifact_photo.dart';
import '../../../widgets/collection/source_text.dart';
import '../../../widgets/glass/glass_container.dart';
import '../../artifact/widgets/artifact_info.dart' show ArtifactFieldValue;
import '../compare_rows.dart';

/// The comparison table: one glass column per artifact, every row aligned
/// across the columns (a row is as tall as its tallest value), values exactly
/// as recorded and "Not provided" where the catalogue has nothing.
///
/// Wide windows show a label column at the start and, while there is room
/// for another artifact, an "Add an artifact" slot at the end. Narrow
/// windows drop the label column and repeat each label above its value; when
/// the columns do not fit, the table scrolls sideways.
class CompareTable extends StatefulWidget {
  const CompareTable({
    super.key,
    required this.artifacts,
    required this.collection,
    required this.rows,
    required this.highlightDifferences,
    required this.onRemove,
    this.onAdd,
  });

  final List<Artifact> artifacts;
  final MuseumCollection collection;
  final List<CompareRow> rows;
  final bool highlightDifferences;
  final ValueChanged<Artifact> onRemove;

  /// Opens the artifact picker; null when the comparison is full.
  final VoidCallback? onAdd;

  /// Narrower than this, the label column is dropped.
  static const double labelledMinWidth = 720;

  @override
  State<CompareTable> createState() => _CompareTableState();
}

class _CompareTableState extends State<CompareTable> {
  final ScrollController _horizontal = ScrollController();

  @override
  void dispose() {
    _horizontal.dispose();
    super.dispose();
  }

  TableRow _previewRow(_CompareLayout layout) => TableRow(
    key: const ValueKey('compare-row-preview'),
    children: [
      if (layout.labelled)
        const TableCell(verticalAlignment: TableCellVerticalAlignment.bottom, child: _PreviewLabel()),
      for (final Artifact artifact in widget.artifacts)
        Padding(
          key: ValueKey('compare-column-${artifact.id}'),
          padding: const EdgeInsets.fromLTRB(
            _gap / 2 + AppSpacing.md,
            AppSpacing.smd,
            _gap / 2 + AppSpacing.md,
            AppSpacing.md,
          ),
          child: _PreviewCell(artifact: artifact, wide: layout.labelled, onRemove: () => widget.onRemove(artifact)),
        ),
      if (layout.addSlot) const SizedBox.shrink(),
    ],
  );

  TableRow _dataRow(_CompareLayout layout, CompareRow row, Color tint, BorderSide hairline) {
    final bool highlighted = widget.highlightDifferences && row.differs;
    return TableRow(
      key: ValueKey('compare-row-${row.id}'),
      decoration: BoxDecoration(
        color: highlighted ? tint : null,
        border: Border(top: hairline),
      ),
      children: [
        if (layout.labelled) _LabelCell(row: row, highlighted: highlighted),
        for (final Artifact artifact in widget.artifacts)
          Padding(
            key: ValueKey('compare-cell-${row.id}-${artifact.id}'),
            padding: const EdgeInsets.symmetric(horizontal: _gap / 2 + AppSpacing.md, vertical: AppSpacing.md),
            child: _ValueCell(
              row: row,
              artifact: artifact,
              collection: widget.collection,
              showLabel: !layout.labelled,
              highlighted: highlighted,
            ),
          ),
        if (layout.addSlot) const SizedBox.shrink(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final _CompareLayout layout = _CompareLayout(
          width: constraints.maxWidth,
          artifactCount: widget.artifacts.length,
          canAdd: widget.onAdd != null,
        );
        final Color tint = theme.colorScheme.primary.withValues(alpha: 0.08);
        final BorderSide hairline = BorderSide(color: colors.hairline);

        final Widget table = Table(
          key: const ValueKey('compare-table'),
          columnWidths: {
            if (layout.labelled) 0: FixedColumnWidth(layout.labelWidth),
            for (int i = 0; i < layout.columns; i++) (layout.labelled ? i + 1 : i): FixedColumnWidth(layout.slot),
          },
          defaultVerticalAlignment: TableCellVerticalAlignment.top,
          children: [
            _previewRow(layout),
            for (final CompareRow row in widget.rows) _dataRow(layout, row, tint, hairline),
          ],
        );

        final Widget stack = _ColumnStack(
          layout: layout,
          artifactCount: widget.artifacts.length,
          onAdd: widget.onAdd,
          child: table,
        );

        if (!layout.scrolls) {
          return Align(alignment: AlignmentDirectional.topStart, child: stack);
        }
        return _HorizontalScroller(controller: _horizontal, child: stack);
      },
    );
  }
}

const double _gap = AppSpacing.md;

/// Column geometry of the table at one available width.
class _CompareLayout {
  const _CompareLayout._({
    required this.labelled,
    required this.addSlot,
    required this.columns,
    required this.labelWidth,
    required this.column,
    required this.slot,
    required this.total,
    required this.scrolls,
  });

  factory _CompareLayout({required double width, required int artifactCount, required bool canAdd}) {
    final bool labelled = width >= CompareTable.labelledMinWidth;
    final bool addSlot = labelled && canAdd;
    final int columns = artifactCount + (addSlot ? 1 : 0);
    final double labelWidth = labelled ? (width >= 1100 ? 176 : 144) : 0;
    final double minColumn = labelled ? 220 : 164;
    final double fit = (width - labelWidth) / columns - _gap;
    final double column = fit.clamp(minColumn, 380);
    final double slot = column + _gap;
    final double total = labelWidth + slot * columns;
    return _CompareLayout._(
      labelled: labelled,
      addSlot: addSlot,
      columns: columns,
      labelWidth: labelWidth,
      column: column,
      slot: slot,
      total: total,
      scrolls: total > width + 0.5,
    );
  }

  final bool labelled;
  final bool addSlot;
  final int columns;
  final double labelWidth;
  final double column;
  final double slot;
  final double total;
  final bool scrolls;
}

class _PreviewLabel extends StatelessWidget {
  const _PreviewLabel();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.md, bottom: AppSpacing.md),
      child: Text(l10n.cmpPreviewRow, style: theme.textTheme.labelLarge?.copyWith(color: colors.mutedText)),
    );
  }
}

/// The glass column backdrops behind the table, plus the add slot when there is room.
class _ColumnStack extends StatelessWidget {
  const _ColumnStack({required this.layout, required this.artifactCount, required this.onAdd, required this.child});

  final _CompareLayout layout;
  final int artifactCount;
  final VoidCallback? onAdd;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: layout.total,
      child: Stack(
        children: [
          for (int i = 0; i < artifactCount; i++)
            PositionedDirectional(
              start: layout.labelWidth + i * layout.slot + _gap / 2,
              width: layout.column,
              top: 0,
              bottom: 0,
              child: const _ColumnGlass(),
            ),
          child,
          if (layout.addSlot)
            PositionedDirectional(
              start: layout.labelWidth + artifactCount * layout.slot + _gap / 2,
              width: layout.column,
              top: 0,
              bottom: 0,
              child: _AddSlot(onAdd: onAdd!),
            ),
        ],
      ),
    );
  }
}

class _ColumnGlass extends StatelessWidget {
  const _ColumnGlass();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: GlassContainer(
          material: GlassMaterial.liquid,
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
      ),
    );
  }
}

/// The swipe hint above a table that scrolls sideways.
class _HorizontalScroller extends StatelessWidget {
  const _HorizontalScroller({required this.controller, required this.child});

  final ScrollController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(Icons.swipe_outlined, size: 18, color: colors.mutedText),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                l10n.cmpScrollHint,
                key: const ValueKey('compare-scroll-hint'),
                style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.smd),
        Scrollbar(
          controller: controller,
          thumbVisibility: true,
          child: SingleChildScrollView(
            key: const ValueKey('compare-horizontal-scroll'),
            controller: controller,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: child,
          ),
        ),
      ],
    );
  }
}

/// The image (or the labelled placeholder niche) with the open and remove actions.
class _PreviewCell extends StatelessWidget {
  const _PreviewCell({required this.artifact, required this.wide, required this.onRemove});

  final Artifact artifact;
  final bool wide;
  final VoidCallback onRemove;

  void _open(BuildContext context) => context.pushNamed(
    AppRoute.artifact.name,
    pathParameters: {AppRoute.artifactIdParam: artifact.id},
    extra: artifact,
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (wide)
              Flexible(
                child: TextButton.icon(
                  key: ValueKey('compare-open-${artifact.id}'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, AppTargets.minTouch),
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                  ),
                  onPressed: () => _open(context),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: Text(l10n.compareOpenArtifact, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              )
            else
              IconButton(
                key: ValueKey('compare-open-${artifact.id}'),
                tooltip: l10n.compareOpenArtifact,
                icon: const Icon(Icons.open_in_new, size: 20),
                onPressed: () => _open(context),
              ),
            IconButton(
              key: ValueKey('compare-remove-${artifact.id}'),
              tooltip: l10n.cmpRemoveNamed(artifact.nameAr),
              icon: Icon(Icons.close, size: 20, color: colors.mutedText),
              onPressed: onRemove,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        // Large enough to be useful; the labelled placeholder until photographs exist.
        Semantics(
          button: true,
          label: '${artifact.nameAr} — ${l10n.compareOpenArtifact}',
          excludeSemantics: true,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              key: ValueKey('compare-image-${artifact.id}'),
              borderRadius: BorderRadius.circular(AppRadii.md),
              onTap: () => _open(context),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.md),
                child: AspectRatio(
                  aspectRatio: 4 / 5,
                  child: ArtifactThumbnail(artifact: artifact, compact: !wide),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          artifact.id,
          textDirection: TextDirection.ltr,
          textAlign: TextAlign.start,
          style: AppTypography.tabular(theme.textTheme.labelMedium!).copyWith(color: colors.mutedText),
        ),
      ],
    );
  }
}

class _LabelCell extends StatelessWidget {
  const _LabelCell({required this.row, required this.highlighted});

  final CompareRow row;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    return Semantics(
      label: highlighted ? l10n.cmpRowDiffers(row.label) : row.label,
      excludeSemantics: true,
      child: Container(
        key: ValueKey('compare-label-${row.id}'),
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: highlighted ? theme.colorScheme.primary : Colors.transparent, width: 3),
          ),
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.smd, AppSpacing.md, AppSpacing.md, AppSpacing.md),
        child: Text(
          row.label,
          style:
              (highlighted
                      ? AppTypography.withWeight(theme.textTheme.labelLarge!, FontWeight.w600)
                      : theme.textTheme.labelLarge)
                  ?.copyWith(color: highlighted ? theme.colorScheme.onSurface : colors.mutedText),
        ),
      ),
    );
  }
}

/// One value, exactly as recorded ("Not provided" when absent).
class _ValueCell extends StatelessWidget {
  const _ValueCell({
    required this.row,
    required this.artifact,
    required this.collection,
    required this.showLabel,
    required this.highlighted,
  });

  final CompareRow row;
  final Artifact artifact;
  final MuseumCollection collection;
  final bool showLabel;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final Widget value = switch (row.kind) {
      CompareRowKind.name => ArtifactFieldValue(
        artifact: artifact,
        field: ArtifactField.name,
        style: AppTypography.withWeight(theme.textTheme.titleMedium!, FontWeight.w600),
      ),
      CompareRowKind.category => switch (collection.categoryById(artifact.categoryId)) {
        final MuseumCategory category => Text(l10n.categoryName(category), style: theme.textTheme.bodyMedium),
        null => FieldValueText(null, style: theme.textTheme.bodyMedium),
      },
      CompareRowKind.field => ArtifactFieldValue(
        artifact: artifact,
        field: row.field!,
        style: theme.textTheme.bodyMedium,
      ),
    };
    if (!showLabel) return value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (highlighted) ...[
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: theme.colorScheme.primary, shape: BoxShape.circle),
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            Flexible(
              child: Text(
                highlighted ? l10n.cmpRowDiffers(row.label) : row.label,
                style: theme.textTheme.labelSmall?.copyWith(color: colors.mutedText),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        value,
      ],
    );
  }
}

/// The empty slot that opens the artifact picker.
class _AddSlot extends StatefulWidget {
  const _AddSlot({required this.onAdd});

  final VoidCallback onAdd;

  @override
  State<_AddSlot> createState() => _AddSlotState();
}

class _AddSlotState extends State<_AddSlot> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final BorderRadius radius = BorderRadius.circular(AppRadii.lg);
    return Semantics(
      button: true,
      label: l10n.cmpAddArtifact,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: const ValueKey('compare-add-slot'),
          borderRadius: radius,
          onTap: widget.onAdd,
          onHover: (value) => setState(() => _hover = value),
          child: CustomPaint(
            painter: _DashedBorderPainter(
              color: (_hover ? theme.colorScheme.primary : colors.mutedText).withValues(alpha: _hover ? 0.7 : 0.45),
              radius: AppRadii.lg,
            ),
            // Level with the images of the compared artifacts.
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, 180, AppSpacing.md, AppSpacing.md),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RepaintBoundary(
                      child: AnimatedScale(
                        scale: _hover ? 1.06 : 1,
                        duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.fast,
                        child: GlassContainer(
                          material: GlassMaterial.liquid,
                          borderRadius: BorderRadius.circular(AppRadii.pill),
                          width: 56,
                          height: 56,
                          child: Icon(Icons.add, color: theme.colorScheme.primary),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.cmpAddArtifact,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.onSurface),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final Path outline = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)).deflate(0.6));
    for (final metric in outline.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 10) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) => oldDelegate.color != color || oldDelegate.radius != radius;
}
