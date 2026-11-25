part of '../../core_display_area.dart';

class _HistoryChips extends StatelessWidget {
  const _HistoryChips({
    required this.chipsList,
    required this.hasError,
    required this.errorMessage,
    required this.isCollapsed,
    this.band,
  });

  final List<CoreCalculatorChip> chipsList;
  final bool hasError;
  final String errorMessage;
  final bool isCollapsed;
  final CoreWorkedFirstBand? band;

  static const double _expandedVerticalPadding = CoreSpacing.space3;

  static double largeTextFactor(
    BuildContext context,
    AppTypographyExtension typography,
  ) {
    final fontSize = typography.bodyMediumSemiBold.fontSize;
    if (fontSize == null || fontSize <= 0) return 1;
    return math.max(
      1,
      MediaQuery.textScalerOf(context).scale(fontSize) / fontSize,
    );
  }

  static double chipRowHeight(
    BuildContext context,
    AppTypographyExtension typography,
  ) {
    final valueStyle = typography.bodyMediumSemiBold;
    final lineHeight = (valueStyle.fontSize ?? 0) *
        largeTextFactor(context, typography) *
        (valueStyle.height ?? 1);
    final pillHeight = lineHeight +
        CoreCalculatorChipTheme.padding.vertical +
        2 * CoreCalculatorChipTheme.borderWidth;
    return math.max(CoreCalculatorChip.minTapTargetSize, pillHeight);
  }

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

    final band = this.band;
    final lastChip = chipsList.length - 1;
    final _BandPaint? bandPaint = band == null || band.start > lastChip
        ? null
        : (
            start: band.start,
            end: math.min(band.end, lastChip),
            fill: colors.backgroundWorkedFirstBand,
            edge: colors.lineWorkedFirstBand,
          );
    final wrap = _BandedWrap(
      spacing: CoreSpacing.space2,
      // The 48 dp chip boxes of two rows touch; their pills stay 18 dp apart.
      runSpacing: 0,
      // A chip is a 48 dp box with its pill in the middle; the error message is
      // a plain pill. Centring each row keeps them on one line.
      crossAxisAlignment: WrapCrossAlignment.center,
      band: bandPaint,
      children: chipWidgets,
    );

    if (isCollapsed) {
      return _collapsedTape(
        context,
        typography,
        wrap,
        roomForTheBandAtEachSide:
            bandPaint == null ? 0 : _RenderBandedWrap.sideReach,
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: _expandedVerticalPadding),
      child: wrap,
    );
  }

  Widget _collapsedTape(
    BuildContext context,
    AppTypographyExtension typography,
    Widget wrap, {
    required double roomForTheBandAtEachSide,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final widthWithRoomForTheBand =
            constraints.maxWidth + 2 * roomForTheBandAtEachSide;
        return OverflowBox(
          fit: OverflowBoxFit.deferToChild,
          minWidth: widthWithRoomForTheBand,
          maxWidth: widthWithRoomForTheBand,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: 2 * chipRowHeight(context, typography),
            ),
            child: SingleChildScrollView(
              reverse: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: roomForTheBandAtEachSide,
              ),
              child: wrap,
            ),
          ),
        );
      },
    );
  }
}
