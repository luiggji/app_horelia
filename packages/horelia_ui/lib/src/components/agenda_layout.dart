import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';

/// The measures of the salon agenda (`contracts/componentes-agenda.md`,
/// spec 005). Each one lives here only, so a change asked by the owner is a
/// change of one line.
abstract final class HAgendaScale {
  /// Height of one hour on the day timeline with a mouse: the whole day of
  /// 09:00 to 18:00 fits a laptop screen.
  static const double hourHeightPointer = 66;

  /// Height of one hour with touch (tablet or touch screen): 30 minutes
  /// become 48, the minimum touch area (ADR-0018).
  static const double hourHeightTouch = 96;

  /// The gutter with the hours, left of the columns.
  static const double gutterWidth = 56;

  /// The header of a professional's column: photo of 36 with the ring.
  static const double columnHeaderHeight = 64;

  /// The narrowest a professional's column gets before the timeline scrolls
  /// sideways.
  static const double minColumnWidth = 160;

  /// The room left free under each entry of the timeline.
  static const double entryGap = 2;

  /// Below this height an entry with a mark shows the mark in place of its
  /// second line.
  static const double shortEntryHeight = 72;

  /// Least height of an entry in the phone list.
  static const double listEntryMinHeight = 56;

  /// Width of the side panel of the detail and the actions.
  static const double panelWidth = 408;

  /// From this width on the agenda shows columns and the side panel; below
  /// it, the phone list and bottom sheets (ADR-0013).
  static const double wideBreakpoint = 1024;

  /// Width of the column with the professionals in the week grid.
  static const double weekStaffColumnWidth = 168;

  /// Height of a professional's row in the week grid.
  static const double weekRowHeight = 146;

  /// How many times a week cell lists at most.
  static const int weekCellMaxLines = 3;

  /// Whether the screen of [context] is wide enough for columns and the
  /// side panel.
  static bool isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wideBreakpoint;
}

/// The hatch of a closed day, a day off and the cleaning time: stripes of 2
/// in `line` over `surface`, at 45 degrees.
class HAgendaHatch extends StatelessWidget {
  /// Creates the hatch behind [child].
  const HAgendaHatch({this.child, this.borderRadius, super.key});

  /// What goes over the hatch.
  final Widget? child;

  /// The corners, when the hatch is a piece of its own.
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    Widget hatch = CustomPaint(
      painter: _HatchPainter(stripe: colors.line, background: colors.surface),
      child: child,
    );
    if (borderRadius != null) {
      hatch = ClipRRect(borderRadius: borderRadius!, child: hatch);
    }
    return hatch;
  }
}

class _HatchPainter extends CustomPainter {
  const _HatchPainter({required this.stripe, required this.background});

  final Color stripe;
  final Color background;

  static const double _stripeWidth = 2;
  static const double _period = 10;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = background);
    final paint = Paint()
      ..color = stripe
      ..strokeWidth = _stripeWidth;
    final reach = size.width + size.height;
    for (var x = -size.height; x < reach; x += _period) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HatchPainter oldDelegate) =>
      oldDelegate.stripe != stripe || oldDelegate.background != background;
}

/// A column that never cuts a child in half (owner's rule: no text cut with
/// an ellipsis, `design-system.md` 5f).
///
/// Every child is laid out at the full width and its own height, wrapping
/// its text. The first child always shows. The next ones show in order while
/// they fit whole in the height given; the first one that does not fit and
/// every one after it are left out. With no height limit, every child shows.
/// What is left out still has to be in the label read by screen readers.
class HFitColumn extends MultiChildRenderObjectWidget {
  /// Creates the column.
  const HFitColumn({
    required super.children,
    this.spacing = 0,
    this.keepFirst = true,
    super.key,
  });

  /// The room between two children shown.
  final double spacing;

  /// Whether the first child shows even when it does not fit (the name of
  /// an entry). Without it, a first child that does not fit leaves too.
  final bool keepFirst;

  @override
  RenderHFitColumn createRenderObject(BuildContext context) =>
      RenderHFitColumn(spacing: spacing, keepFirst: keepFirst);

  @override
  void updateRenderObject(BuildContext context, RenderHFitColumn renderObject) {
    renderObject
      ..spacing = spacing
      ..keepFirst = keepFirst;
  }
}

/// The parent data of a child of [HFitColumn].
class HFitColumnParentData extends ContainerBoxParentData<RenderBox> {
  /// Whether the child fits and is painted.
  bool visible = false;
}

/// The render object of [HFitColumn].
class RenderHFitColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, HFitColumnParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, HFitColumnParentData> {
  /// Creates the render object.
  RenderHFitColumn({required this._spacing, this._keepFirst = true});

  double _spacing;
  bool _keepFirst;

  /// Whether the first child shows even when it does not fit.
  bool get keepFirst => _keepFirst;
  set keepFirst(bool value) {
    if (value == _keepFirst) return;
    _keepFirst = value;
    markNeedsLayout();
  }

  /// The room between two children shown.
  double get spacing => _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  /// How many children are shown after the last layout.
  int get visibleCount {
    var count = 0;
    var child = firstChild;
    while (child != null) {
      if ((child.parentData! as HFitColumnParentData).visible) count++;
      child = childAfter(child);
    }
    return count;
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! HFitColumnParentData) {
      child.parentData = HFitColumnParentData();
    }
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final limit = constraints.maxHeight;
    final childConstraints = BoxConstraints(maxWidth: width);
    var y = 0.0;
    var open = true;
    var first = true;
    var child = firstChild;
    while (child != null) {
      final data = child.parentData! as HFitColumnParentData;
      child.layout(childConstraints, parentUsesSize: true);
      final top = first ? 0.0 : y + spacing;
      final bottom = top + child.size.height;
      final fits = (first && _keepFirst) || (open && bottom <= limit + 0.01);
      data
        ..visible = fits
        ..offset = Offset(0, top);
      if (fits) {
        y = bottom;
        first = false;
      } else {
        open = false;
      }
      child = data.nextSibling;
    }
    final height = limit.isFinite ? math.max(y, constraints.minHeight) : y;
    size = constraints.constrain(Size(width, math.min(height, limit)));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    context.pushClipRect(needsCompositing, offset, Offset.zero & size, (
      context,
      offset,
    ) {
      var child = firstChild;
      while (child != null) {
        final data = child.parentData! as HFitColumnParentData;
        if (data.visible) context.paintChild(child, offset + data.offset);
        child = data.nextSibling;
      }
    });
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    var child = lastChild;
    while (child != null) {
      final data = child.parentData! as HFitColumnParentData;
      if (data.visible) {
        final hit = result.addWithPaintOffset(
          offset: data.offset,
          position: position,
          hitTest: (result, transformed) =>
              child!.hitTest(result, position: transformed),
        );
        if (hit) return true;
      }
      child = data.previousSibling;
    }
    return false;
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    var child = firstChild;
    while (child != null) {
      final data = child.parentData! as HFitColumnParentData;
      if (data.visible) visitor(child);
      child = data.nextSibling;
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) {
    var width = 0.0;
    var child = firstChild;
    while (child != null) {
      width = math.max(width, child.getMaxIntrinsicWidth(height));
      child = childAfter(child);
    }
    return width;
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    final child = firstChild;
    return child == null ? 0 : child.getMinIntrinsicHeight(width);
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    var height = 0.0;
    var count = 0;
    var child = firstChild;
    while (child != null) {
      height += child.getMaxIntrinsicHeight(width);
      count++;
      child = childAfter(child);
    }
    return height + spacing * math.max(0, count - 1);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final width = constraints.maxWidth;
    var y = 0.0;
    var first = true;
    var child = firstChild;
    while (child != null) {
      final height = child.getDryLayout(BoxConstraints(maxWidth: width)).height;
      final top = first ? 0.0 : y + spacing;
      if (!first && top + height > constraints.maxHeight + 0.01) break;
      y = top + height;
      first = false;
      child = childAfter(child);
    }
    return constraints.constrain(Size(width, y));
  }
}
