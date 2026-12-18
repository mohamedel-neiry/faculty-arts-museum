import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../localization/generated/app_localizations.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../theme/app_typography.dart';
import '../../../../theme/glass_theme.dart';
import '../../../../theme/museum_colors.dart';
import '../../../../widgets/brand/museum_backdrop.dart';
import '../../../../widgets/brand/museum_emblem.dart';
import '../../../../widgets/glass/glass_container.dart';
import '../../../../widgets/glass/glass_section_header.dart';
import '../ds_page.dart';

/// The three glass levels laid over a patterned "vitrine bed", so their
/// blur and translucency are visible.
///
/// The block's own panel is deliberately not a [GlassContainer]: glass
/// nested inside glass never blurs a second time, so inside a glass card the
/// specimens could not show their blur. The panel is painted with the same
/// tokens instead (regular fill, sheen, edge and shadow, without blur).
class GlassLevelsBlock extends StatelessWidget {
  const GlassLevelsBlock({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final GlassTheme glass = GlassTheme.of(context);
    final MuseumColors museum = MuseumColors.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final BorderRadius radius = BorderRadius.circular(AppRadii.lg);
    final GlassLayerStyle panel = glass.style(GlassLevel.regular);
    final Color fill = glass.fillFor(GlassLevel.regular);
    final double padding = WindowClass.of(context).isMobile ? AppSpacing.md : AppSpacing.lg;

    return CustomPaint(
      painter: GlassShadowPainter(borderRadius: radius, shadows: panel.shadows),
      foregroundPainter: GlassEdgePainter(borderRadius: radius, edge: glass.edge, highlight: glass.edgeHighlight),
      child: ClipRRect(
        borderRadius: radius,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.55],
              colors: [Color.alphaBlend(glass.sheen, fill), fill],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassSectionHeader(
                  eyebrow: l10n.dsGlassEyebrow,
                  title: l10n.dsGlassTitle,
                  subtitle: l10n.glassLevelsNote,
                ),
                if (glass.reduceTransparency) ...[
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    key: const ValueKey('glass-reduced-note'),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, size: 20, color: museum.mutedText),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(l10n.glassReducedNote, style: text.bodyMedium?.copyWith(color: museum.mutedText)),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                const _GlassStage(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The patterned bed with the three level specimens on top.
class _GlassStage extends StatelessWidget {
  const _GlassStage();

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final MuseumColors museum = MuseumColors.of(context);
    final bool mobile = WindowClass.of(context).isMobile;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: Stack(
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: DecoratedBox(
                decoration: BoxDecoration(color: scheme.surfaceContainerHigh.withValues(alpha: 0.55)),
                child: CustomPaint(
                  painter: _ArcadePainter(
                    line: scheme.outline.withValues(alpha: 0.55),
                    accent: museum.accentGold.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ),
          ),
          const Positioned.fill(child: ArchOrnament()),
          const PositionedDirectional(start: AppSpacing.lg, top: AppSpacing.md, child: MuseumEmblem(size: 72)),
          const PositionedDirectional(end: AppSpacing.xl, bottom: AppSpacing.md, child: MuseumEmblem(size: 88)),
          Padding(
            padding: EdgeInsets.all(mobile ? AppSpacing.md : AppSpacing.lg),
            // A group of its own: the specimens share one capture of the
            // backdrop taken after the pattern was painted.
            child: BackdropGroup(
              child: DsGrid(
                minChildWidth: 200,
                children: [
                  for (final GlassLevel level in GlassLevel.values) _GlassLevelSpecimen(level: level),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassLevelSpecimen extends StatelessWidget {
  const _GlassLevelSpecimen({required this.level});

  final GlassLevel level;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final TextTheme text = Theme.of(context).textTheme;
    final MuseumColors museum = MuseumColors.of(context);
    final GlassLayerStyle style = GlassTheme.of(context).style(level);
    final (String name, String use) = switch (level) {
      GlassLevel.subtle => (l10n.glassSubtle, l10n.glassSubtleUse),
      GlassLevel.regular => (l10n.glassRegular, l10n.glassRegularUse),
      GlassLevel.elevated => (l10n.glassElevated, l10n.glassElevatedUse),
    };

    return GlassContainer(
      key: ValueKey('glass-level-${level.name}'),
      level: level,
      constraints: const BoxConstraints(minHeight: 160),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: Text(name, style: AppTypography.withWeight(text.titleMedium!, FontWeight.w700)),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(use, style: text.bodySmall?.copyWith(color: museum.mutedText)),
          const SizedBox(height: AppSpacing.md),
          Divider(height: AppSpacing.md, color: museum.hairline),
          Text(
            l10n.glassSpec((style.fill.a * 100).round(), style.blurSigma.round()),
            style: AppTypography.tabular(text.labelMedium!.copyWith(color: museum.mutedText)),
          ),
        ],
      ),
    );
  }
}

/// A row of hairline arches with a small rosette at each keystone: fine
/// detail that makes the blur of the glass above it visible.
class _ArcadePainter extends CustomPainter {
  const _ArcadePainter({required this.line, required this.accent});

  final Color line;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const double bay = 56;
    const double archWidth = bay * 0.72;
    const double radius = archWidth / 2;
    final double base = size.height - AppSpacing.md;
    final double spring = math.max(radius * 2, size.height * 0.28);
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = line;
    final Paint dot = Paint()..color = accent;
    final int count = (size.width / bay).ceil() + 1;
    final double offset = (size.width - (count - 1) * bay) / 2;

    for (int i = 0; i < count; i++) {
      final double cx = offset + i * bay;
      final double left = cx - radius;
      final Path arch = Path()
        ..moveTo(left, base)
        ..lineTo(left, spring)
        ..arcToPoint(Offset(left + archWidth, spring), radius: const Radius.circular(radius))
        ..lineTo(left + archWidth, base);
      canvas.drawPath(arch, stroke);
      canvas.drawCircle(Offset(cx, spring - radius - 6), 2.5, dot);
    }
    // The ledge the arcade stands on, and a cornice line above it.
    canvas.drawLine(Offset(0, base), Offset(size.width, base), stroke);
    canvas.drawLine(Offset(0, spring - radius - 14), Offset(size.width, spring - radius - 14), stroke);
  }

  @override
  bool shouldRepaint(_ArcadePainter oldDelegate) => oldDelegate.line != line || oldDelegate.accent != accent;
}
