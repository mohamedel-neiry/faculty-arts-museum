import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_typography.dart';
import '../../theme/museum_colors.dart';

/// Stand-in for an artifact photograph that has not been supplied yet
/// (spec §7: "tasteful placeholders that are clearly not artifact photos").
///
/// An empty arched vitrine niche with a thin, abstract line glyph of the
/// object type and the caption "Photograph in preparation". It never
/// depicts the artifact itself.
class ArtifactImagePlaceholder extends StatelessWidget {
  const ArtifactImagePlaceholder({
    super.key,
    this.objectType,
    this.showCaption = true,
    this.compact = false,
    this.captionBottomInset = 0,
  });

  /// The analyst's object type (`statue`, `head`, `bust`, `stela`,
  /// `papyrus`, `mummy`, `block_statue`), or null for a neutral glyph.
  final String? objectType;
  final bool showCaption;

  /// Smaller glyph and caption, for thumbnails.
  final bool compact;

  /// Extra space below the caption, so a floating overlay (e.g. the glass
  /// caption at the foot of an image-only card) never covers the label.
  final double captionBottomInset;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final bool dark = theme.brightness == Brightness.dark;
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.photoPendingSemantics,
      image: true,
      excludeSemantics: true,
      child: CustomPaint(
        painter: _NichePainter(
          wall: dark ? const Color(0x14FAF3E8) : const Color(0x1449352A),
          light: dark ? const Color(0x1FEAD7B9) : const Color(0x33FAF3E8),
          line: colors.accentGold.withValues(alpha: dark ? 0.55 : 0.6),
          objectType: objectType,
          compact: compact,
        ),
        child: showCaption
            ? Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.only(bottom: (compact ? AppSpacing.sm : AppSpacing.md) + captionBottomInset),
                  child: Text(
                    l10n.photoPending,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.eyebrow(context, color: colors.mutedText).copyWith(
                      fontSize: compact ? 10 : 11,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              )
            : const SizedBox.expand(),
      ),
    );
  }
}

class _NichePainter extends CustomPainter {
  _NichePainter({
    required this.wall,
    required this.light,
    required this.line,
    required this.objectType,
    required this.compact,
  });

  final Color wall;
  final Color light;
  final Color line;
  final String? objectType;
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect bounds = Offset.zero & size;
    canvas.drawRect(bounds, Paint()..color = wall);

    // Arched niche, inset from the frame.
    final double inset = math.min(size.width, size.height) * (compact ? 0.12 : 0.14);
    final Rect niche = Rect.fromLTRB(inset, inset, size.width - inset, size.height - inset * 0.6);
    final double radius = niche.width / 2;
    final Path arch = Path()
      ..moveTo(niche.left, niche.bottom)
      ..lineTo(niche.left, niche.top + radius)
      ..arcToPoint(Offset(niche.right, niche.top + radius), radius: Radius.circular(radius))
      ..lineTo(niche.right, niche.bottom)
      ..close();
    canvas.drawPath(
      arch,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -0.6),
          radius: 0.9,
          colors: [light, light.withValues(alpha: 0)],
        ).createShader(niche),
    );
    final Paint stroke = Paint()
      ..color = line.withValues(alpha: line.a * 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawPath(arch, stroke);

    // Plinth.
    final double plinthWidth = niche.width * 0.46;
    final double plinthTop = niche.bottom - niche.height * 0.14;
    final Rect plinth = Rect.fromCenter(
      center: Offset(niche.center.dx, plinthTop + niche.height * 0.05),
      width: plinthWidth,
      height: niche.height * 0.1,
    );
    canvas.drawRect(plinth, stroke);

    // Abstract object glyph standing on the plinth.
    final Paint glyph = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = compact ? 1.1 : 1.4
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final double h = niche.height * 0.42;
    final double w = h * 0.42;
    final Offset base = Offset(niche.center.dx, plinth.top);
    switch (objectType) {
      case 'head':
      case 'bust':
        canvas.drawOval(Rect.fromCenter(center: base.translate(0, -h * 0.68), width: w * 0.9, height: h * 0.5), glyph);
        canvas.drawPath(
          Path()
            ..moveTo(base.dx - w * 0.75, base.dy)
            ..quadraticBezierTo(base.dx - w * 0.6, base.dy - h * 0.38, base.dx - w * 0.22, base.dy - h * 0.42)
            ..lineTo(base.dx + w * 0.22, base.dy - h * 0.42)
            ..quadraticBezierTo(base.dx + w * 0.6, base.dy - h * 0.38, base.dx + w * 0.75, base.dy),
          glyph,
        );
      case 'stela':
        final Rect slab = Rect.fromLTWH(base.dx - w * 0.75, base.dy - h, w * 1.5, h);
        canvas.drawPath(
          Path()
            ..moveTo(slab.left, slab.bottom)
            ..lineTo(slab.left, slab.top + w * 0.75)
            ..arcToPoint(Offset(slab.right, slab.top + w * 0.75), radius: Radius.circular(w * 0.75))
            ..lineTo(slab.right, slab.bottom),
          glyph,
        );
        for (int i = 0; i < 4; i++) {
          final double y = slab.top + h * (0.45 + i * 0.13);
          canvas.drawLine(Offset(slab.left + w * 0.3, y), Offset(slab.right - w * 0.3, y), glyph);
        }
      case 'papyrus':
        final Rect sheet = Rect.fromLTWH(base.dx - w * 1.1, base.dy - h * 0.62, w * 2.2, h * 0.5);
        canvas.drawRect(sheet, glyph);
        for (int i = 1; i < 4; i++) {
          final double x = sheet.left + sheet.width * i / 4;
          canvas.drawLine(Offset(x, sheet.top + 4), Offset(x, sheet.bottom - 4), glyph);
        }
      case 'mummy':
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(base.dx - w * 0.38, base.dy - h, w * 0.76, h), Radius.circular(w * 0.38)),
          glyph,
        );
      case 'block_statue':
        canvas.drawRect(Rect.fromLTWH(base.dx - w * 0.6, base.dy - h * 0.62, w * 1.2, h * 0.62), glyph);
        canvas.drawCircle(base.translate(0, -h * 0.8), w * 0.22, glyph);
      default:
        // Standing figure: a slender column on a narrow base.
        canvas.drawCircle(base.translate(0, -h * 0.9), w * 0.22, glyph);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(base.dx - w * 0.3, base.dy - h * 0.74, w * 0.6, h * 0.74),
            Radius.circular(w * 0.12),
          ),
          glyph,
        );
    }
  }

  @override
  bool shouldRepaint(_NichePainter old) =>
      old.wall != wall || old.light != light || old.line != line || old.objectType != objectType || old.compact != compact;
}
