import 'package:material_ui/material_ui.dart';

import '../../../../theme/app_tokens.dart';

/// Two blocks side by side when there is room for both, stacked otherwise.
///
/// Columns keep their natural heights (no intrinsic measuring), so blocks
/// that contain layout builders, menus or text fields can be paired safely.
class ComponentColumns extends StatelessWidget {
  const ComponentColumns({
    super.key,
    required this.start,
    required this.end,
    this.minColumnWidth = 420,
    this.gap = AppSpacing.xl,
  });

  /// Shown first: on the right in Arabic, on the left in English.
  final Widget start;
  final Widget end;

  /// Each column must be at least this wide, otherwise the blocks stack.
  final double minColumnWidth;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < minColumnWidth * 2 + gap) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [start, SizedBox(height: gap), end],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: start),
            SizedBox(width: gap),
            Expanded(child: end),
          ],
        );
      },
    );
  }
}

/// Equal columns like `DsGrid`, but never more columns than [maxColumns], so
/// a short row of specimens fills the width instead of leaving empty cells.
///
/// Rows size to their tallest child, so children must support intrinsic
/// sizing (no [LayoutBuilder] inside).
class ComponentGrid extends StatelessWidget {
  const ComponentGrid({
    super.key,
    required this.children,
    required this.maxColumns,
    this.minChildWidth = 200,
    this.spacing = AppSpacing.md,
  });

  final List<Widget> children;
  final int maxColumns;
  final double minChildWidth;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final int columns =
            ((constraints.maxWidth + spacing) / (minChildWidth + spacing)).floor().clamp(1, maxColumns);
        if (columns == 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: spacing),
                children[i],
              ],
            ],
          );
        }
        final List<Widget> rows = [];
        for (int start = 0; start < children.length; start += columns) {
          final List<Widget> cells = [];
          for (int column = 0; column < columns; column++) {
            final int index = start + column;
            if (column > 0) cells.add(SizedBox(width: spacing));
            cells.add(Expanded(child: index < children.length ? children[index] : const SizedBox.shrink()));
          }
          if (rows.isNotEmpty) rows.add(SizedBox(height: spacing));
          rows.add(IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: cells),
          ));
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
      },
    );
  }
}
