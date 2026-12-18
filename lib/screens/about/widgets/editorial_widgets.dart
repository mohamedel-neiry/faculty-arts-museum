import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/museum_colors.dart';

/// An empty arched vitrine niche: a hairline arch with a soft inner light
/// and a plinth line. Purely decorative; it never depicts an object.
/// [child] is centred inside the arch.
class ArchedNiche extends StatelessWidget {
  const ArchedNiche({super.key, this.child, this.aspectRatio = 3 / 4});

  final Widget? child;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final MuseumColors colors = MuseumColors.of(context);
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: CustomPaint(
          painter: _ArchPainter(
            line: colors.accentGold.withValues(alpha: dark ? 0.45 : 0.55),
            light: dark ? const Color(0x1AEAD7B9) : const Color(0x26C6A05E),
            wall: dark ? const Color(0x0FFAF3E8) : const Color(0x0A49352A),
          ),
          child: child == null ? const SizedBox.expand() : Center(child: child),
        ),
      ),
    );
  }
}

class _ArchPainter extends CustomPainter {
  const _ArchPainter({required this.line, required this.light, required this.wall});

  final Color line;
  final Color light;
  final Color wall;

  @override
  void paint(Canvas canvas, Size size) {
    final double radius = size.width / 2;
    final Path arch = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, radius)
      ..arcToPoint(Offset(size.width, radius), radius: Radius.circular(radius))
      ..lineTo(size.width, size.height)
      ..close();
    final Rect bounds = Offset.zero & size;
    canvas.drawPath(arch, Paint()..color = wall);
    canvas.drawPath(
      arch,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.45),
          radius: 0.85,
          colors: [light, light.withValues(alpha: 0)],
        ).createShader(bounds),
    );
    final Paint stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawPath(arch, stroke);
    // An inner arch, a thin echo of the outer one.
    final double inset = size.width * 0.08;
    final double innerRadius = radius - inset;
    final Path inner = Path()
      ..moveTo(inset, size.height)
      ..lineTo(inset, radius)
      ..arcToPoint(Offset(size.width - inset, radius), radius: Radius.circular(innerRadius))
      ..lineTo(size.width - inset, size.height);
    canvas.drawPath(inner, stroke..color = line.withValues(alpha: line.a * 0.45));
    // Plinth line.
    final double plinthY = size.height * 0.86;
    canvas.drawLine(Offset(size.width * 0.28, plinthY), Offset(size.width * 0.72, plinthY), stroke..color = line);
  }

  @override
  bool shouldRepaint(_ArchPainter old) => old.line != line || old.light != light || old.wall != wall;
}

/// A small tag marking content whose official text has not been supplied.
class PlaceholderTag extends StatelessWidget {
  const PlaceholderTag({super.key});

  @override
  Widget build(BuildContext context) {
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.smd, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: colors.accentGold.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.edit_note, size: 16, color: colors.accentGold),
          const SizedBox(width: AppSpacing.xs),
          Flexible(child: Text(l10n.aboutPlaceholderTag, style: AppTypography.eyebrow(context))),
        ],
      ),
    );
  }
}

/// Lays [children] out in rows of [columns] equally wide cells.
/// With [equalHeight], the cells of a row share the tallest height.
class EditorialGrid extends StatelessWidget {
  const EditorialGrid({
    super.key,
    required this.children,
    required this.columns,
    this.spacing = AppSpacing.lg,
    this.runSpacing,
    this.equalHeight = false,
  });

  final List<Widget> children;
  final int columns;
  final double spacing;
  final double? runSpacing;
  final bool equalHeight;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = [];
    for (int start = 0; start < children.length; start += columns) {
      final List<Widget> cells = [];
      for (int i = 0; i < columns; i++) {
        if (i > 0) cells.add(SizedBox(width: spacing));
        final int index = start + i;
        cells.add(Expanded(child: index < children.length ? children[index] : const SizedBox.shrink()));
      }
      final Widget row = Row(
        crossAxisAlignment: equalHeight ? CrossAxisAlignment.stretch : CrossAxisAlignment.start,
        children: cells,
      );
      if (rows.isNotEmpty) rows.add(SizedBox(height: runSpacing ?? spacing));
      rows.add(equalHeight ? IntrinsicHeight(child: row) : row);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: rows);
  }
}

/// A gold eyebrow with a short hairline before it.
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 28, height: 1, color: MuseumColors.of(context).accentGold),
        const SizedBox(width: AppSpacing.smd),
        Flexible(child: Text(text, style: AppTypography.eyebrow(context))),
      ],
    );
  }
}
