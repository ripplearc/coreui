part of '../../core_display_area.dart';

class _HistoryChips extends StatelessWidget {
  const _HistoryChips({
    required this.chipsList,
    required this.hasError,
    required this.errorMessage,
    required this.isCollapsed,
  });

  final List<CoreCalculatorChip> chipsList;
  final bool hasError;
  final String errorMessage;
  final bool isCollapsed;

  static const double _twoRowMaxHeight =
      CoreCalculatorChip.minTapTargetSize * 2;

  static const double _expandedVerticalPadding = CoreSpacing.space3;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);

    final chipWidgets = <Widget>[
      ...chipsList,
      if (hasError && errorMessage.isNotEmpty)
        Semantics(
          label: errorMessage,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: CoreSpacing.space2,
              vertical: CoreSpacing.space1,
            ),
            decoration: BoxDecoration(
              color: colors.chipRed,
              borderRadius: BorderRadius.circular(CoreSpacing.space5),
            ),
            child: ExcludeSemantics(
              child: Text(
                errorMessage,
                style: typography.bodyMediumRegular
                    .copyWith(color: colors.textDark),
              ),
            ),
          ),
        ),
    ];

    final wrap = Wrap(
      spacing: CoreSpacing.space2,
      // The 48 dp chip boxes of two rows touch; their pills stay 18 dp apart.
      runSpacing: 0,
      // A chip is a 48 dp box with its pill in the middle; the error message is
      // a plain pill. Centring each row keeps them on one line.
      crossAxisAlignment: WrapCrossAlignment.center,
      children: chipWidgets,
    );

    if (isCollapsed) {
      return ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: _twoRowMaxHeight),
        child: SingleChildScrollView(
          reverse: true,
          physics: const NeverScrollableScrollPhysics(),
          child: wrap,
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: _expandedVerticalPadding),
      child: wrap,
    );
  }
}
