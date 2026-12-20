part of '../core_date_picker.dart';

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isSelected,
    required this.isToday,
    required this.isEnabled,
    required this.onTap,
    required this.semanticLabel,
  });

  /// Null renders an empty, non-interactive cell (e.g. padding before the
  /// 1st of the month).
  final int? day;
  final bool isSelected;
  final bool isToday;
  final bool isEnabled;
  final VoidCallback onTap;
  final String semanticLabel;

  static const double _cellSize = CoreSpacing.space10;

  @override
  Widget build(BuildContext context) {
    final dayValue = day;
    if (dayValue == null) {
      return const SizedBox(width: _cellSize, height: _cellSize);
    }
    // dayValue is non-null past this point.

    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);

    final textColor = !isEnabled
        ? colors.textDisable
        : isSelected
            ? colors.textInverse
            : colors.textDark;

    final textStyle = isSelected
        ? typography.bodyLargeMedium.copyWith(color: textColor)
        : typography.bodyLargeRegular.copyWith(color: textColor);

    final decoration = BoxDecoration(
      shape: BoxShape.circle,
      color: isSelected ? colors.outlineFocus : colors.transparent,
      border: !isSelected && isToday
          ? Border.all(color: colors.lineHighlight, width: CoreStrokes.hairline)
          : null,
    );

    return Semantics(
      label: semanticLabel,
      button: true,
      selected: isSelected,
      enabled: isEnabled,
      // excludeSemantics drops the InkResponse's tap, so the node carries
      // its own: a screen reader can pick the day, and the tap target
      // guidelines check it.
      onTap: isEnabled ? onTap : null,
      excludeSemantics: true,
      child: Material(
        key: CoreDatePicker.dayInkLayerKey(dayValue),
        type: MaterialType.transparency,
        // The whole grid slot takes the tap; the circle is drawn inside it,
        // 4 dp in from the slot's shorter side, so 40 dp across in the grid's
        // 48 dp rows.
        child: LayoutBuilder(
          builder: (context, constraints) {
            final diameter =
                constraints.biggest.shortestSide - 2 * CoreSpacing.space1;
            // The whole slot takes the tap, and the press is clipped to the
            // circle: unclipped, Android's splash grows past it into the slot
            // and the next day. It sits outside the Ink: Ink pads its child by
            // today's 1 dp ring. The fill is Ink, not a Container, so the press
            // ink is drawn after it and shows on the selected day too.
            return _CircleClippedInkResponse(
              diameter: diameter,
              onTap: isEnabled ? onTap : null,
              child: Center(
                child: Ink(
                  width: diameter,
                  height: diameter,
                  decoration: decoration,
                  child: Center(child: Text('$dayValue', style: textStyle)),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CircleClippedInkResponse extends InkResponse {
  const _CircleClippedInkResponse({
    required this.diameter,
    super.onTap,
    super.child,
  }) : super(
          containedInkWell: true,
          highlightShape: BoxShape.circle,
          customBorder: const CircleBorder(),
          radius: diameter / 2,
        );

  final double diameter;

  @override
  RectCallback getRectCallback(RenderBox referenceBox) => () => Rect.fromCenter(
        center: referenceBox.size.center(Offset.zero),
        width: diameter,
        height: diameter,
      );
}
