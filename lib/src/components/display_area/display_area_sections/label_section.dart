part of '../core_display_area.dart';

class _LabelSection extends StatelessWidget {
  /// Creates a [_LabelSection].
  const _LabelSection({
    required this.label,
    this.isTyping = false,
    this.trailing,
    this.displayReadsLabel = false,
  });

  /// The main text label to be displayed.
  final String? label;

  /// Whether to show the typing indicator animation next to the label.
  /// Defaults to false.
  final bool isTyping;

  final Widget? trailing;

  /// Whether the display itself reads [label], so that it is no second stop.
  final bool displayReadsLabel;

  static const double _dotsBoxHeight = CoreSpacing.space2 + CoreSpacing.space6;

  static double extraHeightOfTrailing(BuildContext context) => math.max(
        0,
        CoreSpacing.space12 -
            _lineHeight(
              context,
              AppTypographyExtension.of(context).titleMediumSemiBold,
            ),
      );

  static double _lineHeight(BuildContext context, TextStyle style) =>
      MediaQuery.textScalerOf(context).scale(style.fontSize ?? 0) *
      (style.height ?? 1);

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    if (trailing == null) return _buildLabel(context, MainAxisSize.max);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: CoreSpacing.space12),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: math.max(
                  0,
                  constraints.maxWidth -
                      CoreSpacing.space4 -
                      CoreSpacing.space12,
                ),
              ),
              child: _buildLabel(context, MainAxisSize.min),
            ),
            const SizedBox(width: CoreSpacing.space4),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                heightFactor: 1,
                child: trailing,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(BuildContext context, MainAxisSize mainAxisSize) {
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);
    final style =
        typography.titleMediumSemiBold.copyWith(color: colors.textDark);
    final text = ExcludeSemantics(
      excluding: displayReadsLabel,
      child: Text(
        label ?? '',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textWidthBasis: TextWidthBasis.longestLine,
        style: style,
      ),
    );
    if (!isTyping) {
      return Row(
        mainAxisSize: mainAxisSize,
        children: [Flexible(child: text)],
      );
    }
    final lineHeight = _lineHeight(context, style);
    final lastLineHeight =
        lineHeight > _dotsBoxHeight ? lineHeight : _dotsBoxHeight;
    return Row(
      mainAxisSize: mainAxisSize,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(
          child: Padding(
            padding: EdgeInsets.only(bottom: (lastLineHeight - lineHeight) / 2),
            child: text,
          ),
        ),
        SizedBox(
          height: lastLineHeight,
          child: const Center(
            child: Padding(
              padding: EdgeInsets.only(top: CoreSpacing.space2),
              child: CoreWritingDots(size: CoreSpacing.space6),
            ),
          ),
        ),
      ],
    );
  }
}
