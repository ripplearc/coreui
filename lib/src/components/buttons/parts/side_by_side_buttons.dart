import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../../../ripplearc_coreui.dart';
import '../../drawn_text_style.dart';

/// Two [CoreButton]s that are always side by side, 12 dp apart, with the same
/// width and the same height.
///
/// The labels wrap between words. When a word of either label does not fit
/// with 20 dp side padding, both buttons use 8 dp. When it still does not
/// fit, both labels get smaller by the same ratio, only as much as needed and
/// not past 16 dp; text that is already smaller keeps its size. It answers intrinsic and dry layout questions with the
/// size it lays out at.
class SideBySideButtons extends StatelessWidget {
  /// The button at the start.
  final CoreButton first;

  /// The button at the end.
  final CoreButton second;

  /// Creates the pair. Both buttons must pass [canFit].
  const SideBySideButtons({
    super.key,
    required this.first,
    required this.second,
  });

  @override
  Widget build(BuildContext context) {
    // The same Material as inside CoreButton, so the labels are measured with
    // the default text style they are drawn with.
    return Material(
      type: MaterialType.transparency,
      child: Builder(
        builder: (context) {
          final firstNeed = _needOf(context, first);
          final secondNeed = _needOf(context, second);
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: CoreSpacing.space3,
              children: [
                Expanded(
                  child: ButtonLabelFit(
                    own: firstNeed,
                    other: secondNeed,
                    child: first,
                  ),
                ),
                Expanded(
                  child: ButtonLabelFit(
                    own: secondNeed,
                    other: firstNeed,
                    child: second,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Whether the label of [button] can be fitted: a large [CoreButton] with a
  /// label and no child, not [CoreButtonVariant.social] or
  /// [CoreButton.spaceOut].
  static bool canFit(CoreButton button) =>
      button.label != null &&
      button.child == null &&
      button.size == CoreButtonSize.large &&
      button.variant != CoreButtonVariant.social &&
      !button.spaceOut;

  static ButtonLabelNeed _needOf(BuildContext context, CoreButton button) {
    final style = context.drawnTextStyle(
      coreButtonLabelStyle(
        AppTypographyExtension.of(context),
        size: button.size,
        variant: button.variant,
      ),
    );
    final textScaler = MediaQuery.textScalerOf(context);
    final painter = TextPainter(
      text: TextSpan(text: button.label, style: style),
      textDirection: Directionality.of(context),
      locale: Localizations.maybeLocaleOf(context),
      textScaler: textScaler,
    )..layout();
    final longestWord = painter.minIntrinsicWidth;
    painter.dispose();

    final icon = button.icon;
    final iconSize =
        icon?.size ?? IconTheme.of(context).size ?? CoreSpacing.space6;
    return (
      longestWord: longestWord,
      iconAndGap: icon == null
          ? 0
          : iconSize + (icon.padding?.horizontal ?? 0) + CoreSpacing.space2,
      fontSize: textScaler.scale(style.fontSize ?? kDefaultFontSize),
    );
  }
}

/// The text style of the label of a [CoreButton] of this size and variant.
TextStyle coreButtonLabelStyle(
  AppTypographyExtension typography, {
  required CoreButtonSize size,
  required CoreButtonVariant variant,
}) =>
    variant == CoreButtonVariant.social
        ? typography.bodyLargeMedium
        : size == CoreButtonSize.small
            ? typography.bodyMediumSemiBold
            : typography.bodyLargeSemiBold;

/// What a button needs to show its label with no word split: the width of its
/// longest word and the font size, both at the user's text size, and the
/// width of its icon with the gap beside it.
typedef ButtonLabelNeed = ({
  double longestWord,
  double iconAndGap,
  double fontSize,
});

/// Tells the [CoreButton] under it to fit its label together with the button
/// beside it. See [SideBySideButtons].
class ButtonLabelFit extends InheritedWidget {
  /// The needs of the button under this widget.
  final ButtonLabelNeed own;

  /// The needs of the button beside it, which is as wide.
  final ButtonLabelNeed other;

  /// The side padding of a button that fits its label. The label leaves the
  /// rest of the usual 20 dp free while every word fits.
  static const double sidePadding = CoreSpacing.space2;

  /// Creates the fit for the button in [child].
  const ButtonLabelFit({
    super.key,
    required this.own,
    required this.other,
    required super.child,
  });

  /// The fit of the nearest pair of buttons, or null outside a pair.
  static ButtonLabelFit? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ButtonLabelFit>();

  @override
  bool updateShouldNotify(ButtonLabelFit oldWidget) =>
      own != oldWidget.own || other != oldWidget.other;
}

/// Lays out the label of a button in a [SideBySideButtons] pair.
class FittedButtonLabel extends SingleChildRenderObjectWidget {
  /// The needs of this button and the one beside it.
  final ButtonLabelFit fit;

  /// Creates the fitted label around the text in [child].
  const FittedButtonLabel({
    super.key,
    required this.fit,
    required Widget super.child,
  });

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFittedButtonLabel(fit.own, fit.other);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderFittedButtonLabel)
      ..own = fit.own
      ..other = fit.other;
  }
}

class _RenderFittedButtonLabel extends RenderBox
    with RenderObjectWithChildMixin<RenderBox> {
  _RenderFittedButtonLabel(this._own, this._other);

  static const double _minFontSize = 16;
  static const double _extraSidePadding =
      2 * (CoreSpacing.space5 - ButtonLabelFit.sidePadding);
  static const double _roundingSlack = 0.01;

  ButtonLabelNeed _own;
  set own(ButtonLabelNeed value) {
    if (value == _own) return;
    _own = value;
    markNeedsLayout();
  }

  ButtonLabelNeed _other;
  set other(ButtonLabelNeed value) {
    if (value == _other) return;
    _other = value;
    markNeedsLayout();
  }

  double _scale = 1;

  RenderBox get _label => child as RenderBox;

  double get _smallestScale => math.min(
        1,
        _minFontSize / math.min(_own.fontSize, _other.fontSize),
      );

  ({double textWidth, double scale}) _fitInto(double maxWidth) {
    if (!maxWidth.isFinite) return (textWidth: maxWidth, scale: 1);
    final contentWidth = maxWidth + _own.iconAndGap;
    final fitsWithUsualPadding = [_own, _other].every(
      (need) =>
          need.longestWord + need.iconAndGap <=
          contentWidth - _extraSidePadding + _roundingSlack,
    );
    if (fitsWithUsualPadding) {
      return (
        textWidth: maxWidth - _extraSidePadding + _roundingSlack,
        scale: 1,
      );
    }
    final scale = [_own, _other]
        .map((need) => (contentWidth - need.iconAndGap) / need.longestWord)
        .reduce(math.min)
        .clamp(_smallestScale, 1.0);
    return (textWidth: maxWidth / scale + _roundingSlack, scale: scale);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _label.getMinIntrinsicWidth(double.infinity) * _smallestScale;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _label.getMaxIntrinsicWidth(double.infinity) + _extraSidePadding;

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final (:textWidth, :scale) = _fitInto(constraints.maxWidth);
    final text = _label.getDryLayout(BoxConstraints(maxWidth: textWidth));
    return constraints.constrain(text * scale);
  }

  @override
  double? computeDryBaseline(BoxConstraints constraints, TextBaseline base) {
    final (:textWidth, :scale) = _fitInto(constraints.maxWidth);
    final baseline =
        _label.getDryBaseline(BoxConstraints(maxWidth: textWidth), base);
    return baseline == null ? null : baseline * scale;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final distance = _label.getDistanceToActualBaseline(baseline);
    return distance == null ? null : distance * _scale;
  }

  @override
  void performLayout() {
    final (:textWidth, :scale) = _fitInto(constraints.maxWidth);
    _scale = scale;
    _label.layout(BoxConstraints(maxWidth: textWidth), parentUsesSize: true);
    size = constraints.constrain(_label.size * scale);
  }

  Matrix4 get _transform => Matrix4.diagonal3Values(_scale, _scale, 1);

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.multiply(_transform);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(
        transform: _transform,
        position: position,
        hitTest: (result, position) =>
            _label.hitTest(result, position: position),
      );

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_scale == 1) {
      layer = null;
      context.paintChild(_label, offset);
      return;
    }
    layer = context.pushTransform(
      needsCompositing,
      offset,
      _transform,
      (context, offset) => context.paintChild(_label, offset),
      oldLayer: layer as TransformLayer?,
    );
  }
}
