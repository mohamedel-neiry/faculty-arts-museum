import 'package:material_ui/material_ui.dart';

import '../../theme/app_motion.dart';
import '../../theme/app_tokens.dart';
import '../../theme/glass_theme.dart';
import '../motion/spring_press.dart';
import 'focus_ring.dart';
import 'glass_container.dart';

/// A glass card, drawn in [GlassMaterial.liquid] by default (pass
/// [material] or the older [level] for another one).
///
/// With [onTap] it becomes interactive: on hover or keyboard focus it lifts
/// 2 px and its glass moves towards the next material up (deeper shadow, no
/// glow), a press springs it down slightly ([SpringPress]; no movement when
/// motion is reduced), it shows a keyboard focus ring, and Enter / Space
/// activate it.
class GlassCard extends StatefulWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.level = GlassLevel.regular,
    this.material,
    this.borderRadius,
    this.semanticLabel,
    this.excludeChildSemantics = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final GlassLevel level;

  /// The glass material; defaults to [level]'s material (liquid).
  final GlassMaterial? material;
  final BorderRadiusGeometry? borderRadius;

  /// The scale a pressed card springs down to (larger surfaces move less
  /// than small controls).
  static const double pressedScale = 0.985;

  /// Accessible name for an interactive card (defaults to its text content).
  final String? semanticLabel;

  /// With a [semanticLabel] that already says everything the card shows,
  /// the label replaces the card's text for screen readers instead of being
  /// read before it (which would read the name and number twice). Leave it
  /// off for cards whose content is richer than the label.
  final bool excludeChildSemantics;

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final BorderRadiusGeometry radius =
        widget.borderRadius ??
        BorderRadius.circular(
          widget.material == null
              ? GlassContainer.defaultRadius(widget.level)
              : GlassContainer.defaultMaterialRadius(widget.material!),
        );

    if (widget.onTap == null) {
      // A semantics group of its own: screen readers keep the card apart
      // from its neighbours instead of reading several cards as one block.
      return Semantics(
        container: true,
        child: GlassContainer(
          level: widget.level,
          material: widget.material,
          borderRadius: radius,
          padding: widget.padding,
          child: widget.child,
        ),
      );
    }

    final bool reduced = AppMotion.reduced(context);
    final bool raised = _hovered || _focused || _pressed;
    return FocusRing(
      focused: _focused,
      borderRadius: radius,
      child: SpringPress(
        pressed: _pressed,
        pressedScale: GlassCard.pressedScale,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: raised ? 1 : 0),
          duration: AppMotion.medium,
          curve: AppMotion.standard,
          builder: (context, t, child) => Transform.translate(
            offset: Offset(0, reduced ? 0 : -2 * t),
            child: GlassContainer(
              level: widget.level,
              material: widget.material,
              emphasis: t,
              borderRadius: radius,
              child: child,
            ),
          ),
          child: Semantics(
            button: true,
            label: widget.semanticLabel,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: widget.onTap,
                onHover: (value) => setState(() => _hovered = value),
                onFocusChange: (value) => setState(() => _focused = value),
                onHighlightChanged: (value) => setState(() => _pressed = value),
                borderRadius: radius.resolve(Directionality.of(context)),
                // Only the card's content is hidden from screen readers: the
                // InkWell's tap and focus actions must stay on the node, or the
                // card cannot be activated with a screen reader.
                child: ExcludeSemantics(
                  excluding: widget.excludeChildSemantics && widget.semanticLabel != null,
                  child: Padding(padding: widget.padding, child: widget.child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
