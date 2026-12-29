import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The title row and the actions of a bar whose title wraps.
///
/// The actions sit at the end, centred on the title row, or in line with its
/// top when [centered] is false, while the title's longest word still fits
/// beside them. Otherwise they move under it, at the end, inside
/// [stackedPadding]. Extra height is shared above and below. It answers
/// intrinsic and dry layout questions with the sizes it lays out at.
class TitleAndActionsLayout extends MultiChildRenderObjectWidget {
  /// The space above and below the actions when they are under the title row.
  final EdgeInsets stackedPadding;

  /// Whether the title row and the actions are centred on each other when side
  /// by side, as by default. When false, their tops line up.
  final bool centered;

  /// Creates the layout.
  TitleAndActionsLayout({
    super.key,
    required Widget titleRow,
    required Widget actions,
    required this.stackedPadding,
    this.centered = true,
  }) : super(children: [titleRow, actions]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTitleAndActions(
        Directionality.of(context),
        stackedPadding,
        centered,
      );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderTitleAndActions)
      ..textDirection = Directionality.of(context)
      ..stackedPadding = stackedPadding
      ..centered = centered;
  }
}

class _TitleAndActionsParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderTitleAndActions extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TitleAndActionsParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TitleAndActionsParentData> {
  _RenderTitleAndActions(
    this._textDirection,
    this._stackedPadding,
    this._centered,
  );

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  EdgeInsets _stackedPadding;
  set stackedPadding(EdgeInsets value) {
    if (value == _stackedPadding) return;
    _stackedPadding = value;
    markNeedsLayout();
  }

  bool _centered;
  set centered(bool value) {
    if (value == _centered) return;
    _centered = value;
    markNeedsLayout();
  }

  RenderBox get _titleRow => firstChild as RenderBox;
  RenderBox get _actions => lastChild as RenderBox;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TitleAndActionsParentData) {
      child.parentData = _TitleAndActionsParentData();
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
        _titleRow.getMinIntrinsicWidth(height),
        _actions.getMinIntrinsicWidth(height),
      );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _titleRow.getMaxIntrinsicWidth(height) +
      _actions.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  double? computeDryBaseline(BoxConstraints constraints, TextBaseline base) =>
      null;

  @override
  void performLayout() {
    final (:size, :titleSize, :actionsSize, :stacked) =
        _layout(constraints, ChildLayoutHelper.layoutChild);
    this.size = size;
    final isRtl = _textDirection == TextDirection.rtl;
    final stackedTop = (size.height -
            titleSize.height -
            _stackedPadding.vertical -
            actionsSize.height) /
        2;
    double sideBySideTop(Size child) =>
        _centered ? (size.height - child.height) / 2 : 0;
    (_titleRow.parentData as _TitleAndActionsParentData).offset = Offset(
      isRtl ? size.width - titleSize.width : 0,
      stacked ? stackedTop : sideBySideTop(titleSize),
    );
    (_actions.parentData as _TitleAndActionsParentData).offset = Offset(
      isRtl ? 0 : size.width - actionsSize.width,
      stacked
          ? stackedTop + titleSize.height + _stackedPadding.top
          : sideBySideTop(actionsSize),
    );
  }

  ({Size size, Size titleSize, Size actionsSize, bool stacked}) _layout(
    BoxConstraints constraints,
    ChildLayouter layoutChild,
  ) {
    final width = constraints.maxWidth;
    final actionsSize = layoutChild(_actions, BoxConstraints(maxWidth: width));
    final stacked = actionsSize.width > 0 &&
        _titleRow.getMinIntrinsicWidth(double.infinity) >
            width - actionsSize.width;
    final titleSize = layoutChild(
      _titleRow,
      BoxConstraints.tightFor(
        width: stacked ? width : width - actionsSize.width,
      ),
    );
    final height = stacked
        ? titleSize.height + _stackedPadding.vertical + actionsSize.height
        : math.max(titleSize.height, actionsSize.height);
    return (
      size: constraints.constrain(Size(width, height)),
      titleSize: titleSize,
      actionsSize: actionsSize,
      stacked: stacked,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
