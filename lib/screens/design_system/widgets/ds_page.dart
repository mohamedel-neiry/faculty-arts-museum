import 'package:material_ui/material_ui.dart';

import '../../../theme/app_tokens.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/glass/glass_scaffold.dart';
import '../../../widgets/glass/glass_section_header.dart';
import '../../../widgets/motion/entrance.dart';

/// One section page of the design system preview: a large header followed
/// by blocks that enter with a short stagger.
class DsPage extends StatelessWidget {
  const DsPage({
    super.key,
    required this.index,
    required this.eyebrow,
    required this.title,
    required this.intro,
    required this.children,
    this.controller,
  });

  /// Two-digit section number shown in the eyebrow, e.g. "01".
  final String index;
  final String eyebrow;
  final String title;
  final String intro;
  final List<Widget> children;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    return GlassPageList(
      controller: controller,
      children: [
        Entrance(
          child: GlassSectionHeader(index: index, eyebrow: eyebrow, title: title, subtitle: intro, large: true),
        ),
        for (int i = 0; i < children.length; i++) Entrance(index: i + 1, child: children[i]),
      ],
    );
  }
}

/// A small caption above a group of specimens inside a block.
class DsLabel extends StatelessWidget {
  const DsLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(color: MuseumColors.of(context).mutedText),
      ),
    );
  }
}

/// Lays children out in [columns] equal columns on wide windows and in one
/// column on narrow ones. Rows size to their tallest child.
class DsGrid extends StatelessWidget {
  const DsGrid({
    super.key,
    required this.children,
    this.minChildWidth = 260,
    this.spacing = AppSpacing.md,
  });

  final List<Widget> children;

  /// Columns are added while each stays at least this wide.
  final double minChildWidth;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final int columns = ((constraints.maxWidth + spacing) / (minChildWidth + spacing)).floor().clamp(1, 4);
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
