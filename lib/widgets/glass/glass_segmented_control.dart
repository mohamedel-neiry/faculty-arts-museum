import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../theme/app_motion.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_typography.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import '../motion/spring_press.dart';
import 'focus_ring.dart';
import 'glass_container.dart';
import 'liquid_glass_painter.dart';

/// One option of a [GlassSegmentedControl].
@immutable
class GlassSegment<T> {
  const GlassSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// A single-choice control (theme, language, lighting preset): a crystal
/// glass track ([GlassMaterial.crystal]) with a liquid-glass indicator that
/// glides to the chosen segment on a spring ([SpringCurve]; it jumps when
/// motion is reduced).
///
/// Segments share the width equally and are at least [AppTargets.minTouch]
/// tall. Labels are never scaled down (that would defeat the visitor's text
/// size): when a label and its icon do not fit on one line, the icons are
/// left out; when a label still does not fit, it wraps and every segment
/// grows taller together. Each segment is a focusable button announced as
/// selected or not, within a mutually exclusive group.
class GlassSegmentedControl<T> extends StatelessWidget {
  const GlassSegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.semanticLabel,
  });

  final List<GlassSegment<T>> segments;
  final T selected;
  final ValueChanged<T>? onChanged;
  final String? semanticLabel;

  static const double _iconSize = 18;
  static const double _iconGap = AppSpacing.xs + 2;
  static const double _labelPadding = AppSpacing.sm;

  static TextStyle _labelStyle(ThemeData theme, {required bool selected}) =>
      AppTypography.withWeight(theme.textTheme.labelLarge!, selected ? FontWeight.w600 : FontWeight.w500);

  /// Chooses how the segments are laid out in [width]: the fewest rows in
  /// which no single word of any label has to break, and icons only where
  /// every icon and label fit on one line. Measured at the selected (heavier)
  /// weight, so selecting a segment never changes the layout.
  ///
  /// When the parent leaves room for only one row of touch targets (a
  /// toolbar), the segments stay on one row and labels must fit on one line;
  /// if they still do not, they are cut short with an ellipsis (never scaled
  /// down) and the full label stays available to screen readers.
  _SegmentLayout _layout(BuildContext context, double width, double maxHeight) {
    final ThemeData theme = Theme.of(context);
    final TextStyle style = _labelStyle(theme, selected: true);
    final TextScaler scaler = MediaQuery.textScalerOf(context);
    final TextDirection direction = Directionality.of(context);
    final Locale? locale = Localizations.maybeLocaleOf(context);
    double measure(String text) {
      final TextPainter painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
        locale: locale,
        maxLines: 1,
      )..layout();
      final double result = painter.width;
      painter.dispose();
      return result;
    }

    final List<double> labelWidths = [for (final GlassSegment<T> segment in segments) measure(segment.label)];
    double widestWord = 0;
    for (final GlassSegment<T> segment in segments) {
      for (final String word in segment.label.split(RegExp(r'\s+'))) {
        if (word.isNotEmpty) widestWord = math.max(widestWord, measure(word));
      }
    }

    final int count = segments.length;
    final bool heightFixed = maxHeight < 2 * AppTargets.minTouch;
    final int maxRows = heightFixed ? 1 : count;
    // With a fixed height a label cannot grow onto a second line.
    final double needed = heightFixed ? labelWidths.reduce(math.max) : widestWord;
    int? columns;
    for (int rows = 1; rows <= maxRows; rows++) {
      final int candidate = (count / rows).ceil();
      // Every segment stays a full touch target wide, too.
      if (width / candidate >= AppTargets.minTouch && needed <= width / candidate - 2 * _labelPadding) {
        columns = candidate;
        break;
      }
    }
    if (columns == null) {
      // In a fixed-height bar: one row, labels cut short. Otherwise one
      // segment per row, using the full width; a word longer than that
      // breaks across lines rather than being cut.
      return heightFixed
          ? _SegmentLayout(columns: count, showIcons: false, singleLine: true)
          : const _SegmentLayout(columns: 1, showIcons: false, singleLine: false);
    }
    final double available = width / columns - 2 * _labelPadding;
    bool showIcons = segments.any((segment) => segment.icon != null);
    for (int i = 0; i < count && showIcons; i++) {
      final double icon = segments[i].icon == null ? 0 : _iconSize + _iconGap;
      if (labelWidths[i] + icon > available) showIcons = false;
    }
    return _SegmentLayout(columns: columns, showIcons: showIcons, singleLine: heightFixed);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool dark = scheme.brightness == Brightness.dark;
    final int index = segments.indexWhere((segment) => segment.value == selected);
    final Duration duration = AppMotion.reduced(context) ? Duration.zero : AppMotion.medium;
    final BoxDecoration indicator = BoxDecoration(
      color: scheme.primary.withValues(alpha: dark ? 0.22 : 0.12),
      borderRadius: BorderRadius.circular(AppRadii.pill),
      border: Border.all(color: scheme.primary.withValues(alpha: 0.35)),
    );

    return Semantics(
      container: true,
      label: semanticLabel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const double inset = AppSpacing.xs;
          final double width = constraints.hasBoundedWidth ? constraints.maxWidth - 2 * inset : segments.length * 120.0;
          final double maxHeight = constraints.maxHeight - 2 * inset;
          final _SegmentLayout layout = _layout(context, width, maxHeight);
          final bool singleRow = layout.columns >= segments.length;

          Widget row(int from) {
            final int to = math.min(from + layout.columns, segments.length);
            // The row sets the height: at least a touch target, more when a
            // label wraps; the segments of a row share the tallest height.
            return ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppTargets.minTouch),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int i = from; i < to; i++)
                      Expanded(
                        child: _Segment<T>(
                          segment: segments[i],
                          showIcon: layout.showIcons,
                          singleLine: layout.singleLine,
                          selected: i == index,
                          // On one row a single indicator glides between
                          // the segments; on several, each marks itself.
                          highlight: singleRow ? null : indicator,
                          duration: duration,
                          onTap: onChanged == null ? null : () => onChanged!(segments[i].value),
                        ),
                      ),
                    // Keeps the segments of a shorter last row the same width.
                    for (int i = to; i < from + layout.columns; i++) const Expanded(child: SizedBox.shrink()),
                  ],
                ),
              ),
            );
          }

          final Widget content;
          if (singleRow) {
            final double segmentWidth = width / segments.length;
            content = Stack(
              children: [
                if (index >= 0)
                  AnimatedPositionedDirectional(
                    duration: duration == Duration.zero ? duration : const Duration(milliseconds: 460),
                    curve: const SpringCurve(GlassSprings.glide, 0.46),
                    start: index * segmentWidth,
                    top: 0,
                    bottom: 0,
                    width: segmentWidth,
                    // The gliding indicator is a small liquid pane: tinted,
                    // with the rim light and specular highlight on top.
                    child: LiquidGlassOverlay(
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                      optics: LiquidGlassPainter.tinted(GlassTheme.of(context).activeOptics),
                      edge: const Color(0x00000000),
                      edgeHighlight: GlassTheme.of(context).edgeHighlight,
                      showStreak: false,
                      parts: LiquidGlassParts.rim,
                      child: DecoratedBox(decoration: indicator),
                    ),
                  ),
                row(0),
              ],
            );
          } else {
            content = Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (int from = 0; from < segments.length; from += layout.columns) row(from)],
            );
          }

          return GlassContainer(
            material: GlassMaterial.crystal,
            showShadow: false,
            borderRadius: BorderRadius.circular(singleRow ? AppRadii.pill : AppRadii.lg),
            padding: const EdgeInsets.all(inset),
            child: SizedBox(width: width, child: content),
          );
        },
      ),
    );
  }
}

@immutable
class _SegmentLayout {
  const _SegmentLayout({required this.columns, required this.showIcons, required this.singleLine});

  /// Segments per row (all of them: a single row).
  final int columns;
  final bool showIcons;

  /// Labels stay on one line (the parent fixes the height).
  final bool singleLine;
}

class _Segment<T> extends StatefulWidget {
  const _Segment({
    required this.segment,
    required this.showIcon,
    required this.singleLine,
    required this.selected,
    required this.highlight,
    required this.duration,
    required this.onTap,
  });

  final GlassSegment<T> segment;
  final bool showIcon;
  final bool singleLine;
  final bool selected;

  /// Drawn behind the segment while selected, when there is no gliding
  /// indicator (several rows).
  final BoxDecoration? highlight;
  final Duration duration;
  final VoidCallback? onTap;

  @override
  State<_Segment<T>> createState() => _SegmentState<T>();
}

class _SegmentState<T> extends State<_Segment<T>> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final Color foreground = widget.selected ? theme.colorScheme.onSurface : colors.mutedText;
    final BorderRadius radius = BorderRadius.circular(AppRadii.pill);
    final BoxDecoration? highlight = widget.highlight;
    return FocusRing(
      focused: _focused,
      borderRadius: radius,
      gap: 1,
      child: Semantics(
        button: true,
        selected: widget.selected,
        inMutuallyExclusiveGroup: true,
        // Without a highlight nothing is drawn behind the segment; with
        // one, it fades in and out. (Drawn behind, not as a container
        // decoration: a border would inset, and shrink, the touch target.)
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedOpacity(
                opacity: highlight != null && widget.selected ? 1 : 0,
                duration: widget.duration,
                curve: AppMotion.standard,
                child: DecoratedBox(decoration: highlight ?? const BoxDecoration()),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: widget.onTap,
                onFocusChange: (value) => setState(() => _focused = value),
                borderRadius: radius,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: GlassSegmentedControl._labelPadding,
                      vertical: AppSpacing.xs,
                    ),
                    // Never scaled down: the label wraps instead (between
                    // words; the control chose enough width for every word).
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.showIcon && widget.segment.icon != null) ...[
                          Icon(widget.segment.icon, size: GlassSegmentedControl._iconSize, color: foreground),
                          const SizedBox(width: GlassSegmentedControl._iconGap),
                        ],
                        Flexible(
                          child: Text(
                            widget.segment.label,
                            textAlign: TextAlign.center,
                            maxLines: widget.singleLine ? 1 : null,
                            overflow: widget.singleLine ? TextOverflow.ellipsis : null,
                            style: GlassSegmentedControl._labelStyle(
                              theme,
                              selected: widget.selected,
                            ).copyWith(color: foreground),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
