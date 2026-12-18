import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Two columns inside a scrolling page: [main] at the reading start and
/// [side] at the reading end (right in LTR, left in RTL). While the page
/// scrolls past the pair, [side] stays in view [topInset] below the top of
/// the viewport (a "sticky" side panel, like `position: sticky`), and stops
/// at the bottom of [main]. A [side] taller than the viewport scrolls with
/// the page until its bottom reaches [bottomInset] above the viewport's
/// bottom and then sticks there, so its end (e.g. Apply / Discard) stays in
/// view while the visitor works through [main].
///
/// Cheap by design: scrolling only moves [side] at paint time (no layout and
/// no rebuild), and both columns sit in their own [RepaintBoundary], so a
/// scroll frame only re-composites two layers. Hit testing, focus traversal,
/// `ensureVisible` and semantics all use the shifted position.
class StickySideBySide extends StatelessWidget {
  const StickySideBySide({
    super.key,
    required this.main,
    required this.side,
    required this.sideWidth,
    this.gap = 32,
    this.topInset = 0,
    this.bottomInset = 0,
  });

  final Widget main;
  final Widget side;

  /// Width of [side] (at most half the available width).
  final double sideWidth;
  final double gap;

  /// Distance between the top of the viewport and [side] while it sticks.
  final double topInset;

  /// Distance between the bottom of the viewport and a tall [side] while it
  /// sticks.
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    return _StickySideBySide(
      position: Scrollable.maybeOf(context)?.position,
      sideWidth: sideWidth,
      gap: gap,
      topInset: topInset,
      bottomInset: bottomInset,
      textDirection: Directionality.of(context),
      children: [
        RepaintBoundary(child: main),
        RepaintBoundary(child: side),
      ],
    );
  }
}

class _StickySideBySide extends MultiChildRenderObjectWidget {
  const _StickySideBySide({
    required this.position,
    required this.sideWidth,
    required this.gap,
    required this.topInset,
    required this.bottomInset,
    required this.textDirection,
    required super.children,
  });

  final ScrollPosition? position;
  final double sideWidth;
  final double gap;
  final double topInset;
  final double bottomInset;
  final TextDirection textDirection;

  @override
  RenderStickySideBySide createRenderObject(BuildContext context) => RenderStickySideBySide(
    position: position,
    sideWidth: sideWidth,
    gap: gap,
    topInset: topInset,
    bottomInset: bottomInset,
    textDirection: textDirection,
  );

  @override
  void updateRenderObject(BuildContext context, RenderStickySideBySide renderObject) {
    renderObject
      ..position = position
      ..sideWidth = sideWidth
      ..gap = gap
      ..topInset = topInset
      ..bottomInset = bottomInset
      ..textDirection = textDirection;
  }
}

class _StickyParentData extends ContainerBoxParentData<RenderBox> {}

/// Render object of [StickySideBySide]; public for tests.
class RenderStickySideBySide extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _StickyParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _StickyParentData> {
  RenderStickySideBySide({
    required this._position,
    required this._sideWidth,
    required this._gap,
    required this._topInset,
    this._bottomInset = 0,
    required this._textDirection,
  });

  ScrollPosition? _position;
  set position(ScrollPosition? value) {
    if (identical(value, _position)) return;
    if (attached) _position?.removeListener(markNeedsPaint);
    _position = value;
    if (attached) _position?.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  double _sideWidth;
  set sideWidth(double value) {
    if (value == _sideWidth) return;
    _sideWidth = value;
    markNeedsLayout();
  }

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _topInset;
  set topInset(double value) {
    if (value == _topInset) return;
    _topInset = value;
    markNeedsPaint();
  }

  double _bottomInset;
  set bottomInset(double value) {
    if (value == _bottomInset) return;
    _bottomInset = value;
    markNeedsPaint();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox? get _main => firstChild;
  RenderBox? get _side => _main == null ? null : childAfter(_main!);

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _StickyParentData) child.parentData = _StickyParentData();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _position?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _position?.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void performLayout() {
    final RenderBox? main = _main;
    final RenderBox? side = _side;
    final double width = constraints.maxWidth;
    if (main == null || side == null || !width.isFinite) {
      size = constraints.smallest;
      return;
    }
    final double sideWidth = math.min(_sideWidth, width / 2);
    final double mainWidth = math.max(0, width - sideWidth - _gap);
    main.layout(BoxConstraints.tightFor(width: mainWidth), parentUsesSize: true);
    side.layout(BoxConstraints.tightFor(width: sideWidth), parentUsesSize: true);
    size = constraints.constrain(Size(width, math.max(main.size.height, side.size.height)));
    final bool rtl = _textDirection == TextDirection.rtl;
    (main.parentData! as _StickyParentData).offset = Offset(rtl ? width - mainWidth : 0, 0);
    (side.parentData! as _StickyParentData).offset = Offset(rtl ? 0 : mainWidth + _gap, 0);
  }

  /// How far [side] is moved down to stay in view.
  double get sideShift {
    final RenderBox? side = _side;
    if (side == null || !hasSize || !attached) return 0;
    final RenderAbstractViewport? viewport = RenderAbstractViewport.maybeOf(this);
    if (viewport == null) return 0;
    final double top = localToGlobal(Offset.zero, ancestor: viewport).dy;
    final double limit = math.max(0, size.height - side.size.height);
    final Object port = viewport;
    final double viewportHeight = port is RenderBox && port.hasSize ? port.size.height : double.infinity;
    // A side that fits below the top inset sticks to the top; a taller one
    // sticks by its bottom.
    final double target = side.size.height <= viewportHeight - _topInset - _bottomInset
        ? _topInset - top
        : viewportHeight - _bottomInset - side.size.height - top;
    return target.clamp(0, limit);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final RenderBox? main = _main;
    final RenderBox? side = _side;
    if (main == null || side == null) return;
    context.paintChild(main, offset + (main.parentData! as _StickyParentData).offset);
    context.paintChild(side, offset + (side.parentData! as _StickyParentData).offset + Offset(0, sideShift));
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    Offset childOffset = (child.parentData! as _StickyParentData).offset;
    if (identical(child, _side)) childOffset += Offset(0, sideShift);
    transform.translateByDouble(childOffset.dx, childOffset.dy, 0, 1);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final RenderBox? main = _main;
    final RenderBox? side = _side;
    if (main == null || side == null) return false;
    final Offset sideOffset = (side.parentData! as _StickyParentData).offset + Offset(0, sideShift);
    final bool hitSide = result.addWithPaintOffset(
      offset: sideOffset,
      position: position,
      hitTest: (result, transformed) => side.hitTest(result, position: transformed),
    );
    if (hitSide) return true;
    return result.addWithPaintOffset(
      offset: (main.parentData! as _StickyParentData).offset,
      position: position,
      hitTest: (result, transformed) => main.hitTest(result, position: transformed),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) => _intrinsicHeight(width, min: true);

  @override
  double computeMaxIntrinsicHeight(double width) => _intrinsicHeight(width, min: false);

  double _intrinsicHeight(double width, {required bool min}) {
    final RenderBox? main = _main;
    final RenderBox? side = _side;
    if (main == null || side == null) return 0;
    final double sideWidth = math.min(_sideWidth, width / 2);
    final double mainWidth = math.max(0, width - sideWidth - _gap);
    final double a = min ? main.getMinIntrinsicHeight(mainWidth) : main.getMaxIntrinsicHeight(mainWidth);
    final double b = min ? side.getMinIntrinsicHeight(sideWidth) : side.getMaxIntrinsicHeight(sideWidth);
    return math.max(a, b);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final RenderBox? main = _main;
    final RenderBox? side = _side;
    final double width = constraints.maxWidth;
    if (main == null || side == null || !width.isFinite) return constraints.smallest;
    final double sideWidth = math.min(_sideWidth, width / 2);
    final double mainWidth = math.max(0, width - sideWidth - _gap);
    final double height = math.max(
      main.getDryLayout(BoxConstraints.tightFor(width: mainWidth)).height,
      side.getDryLayout(BoxConstraints.tightFor(width: sideWidth)).height,
    );
    return constraints.constrain(Size(width, height));
  }
}
