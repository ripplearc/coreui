part of '../../core_geometry_area.dart';

class _SizeCard extends StatelessWidget {
  // No `key` param: always constructed without one internally. If this
  // widget is ever promoted to public, restore `super.key` so callers can
  // control identity in the reorderable list.
  _SizeCard({
    required this.index,
    required this.layout,
    required this.values,
    required this.dragHandleLabel,
    required this.isReorderable,
    required this.cardKey,
    required this.editButtonKey,
    required this.deleteButtonKey,
    this.editSemanticsLabel,
    this.deleteSemanticsLabel,
    this.onEdit,
    this.onDelete,
    this.onTap,
    this.isHighlighted = false,
    this.flash,
  }) : assert(
          values.length == layout.columnWidths.length,
          '_SizeCard: values.length (${values.length}) must equal '
          'columnWidths.length (${layout.columnWidths.length})',
        );

  final int index;
  final _TableLayout layout;
  final List<String> values;
  final String? dragHandleLabel;
  final bool isReorderable;
  final Key cardKey;
  final Key editButtonKey;
  final Key deleteButtonKey;
  final String? editSemanticsLabel;
  final String? deleteSemanticsLabel;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;
  final bool isHighlighted;
  final Animation<double>? flash;

  static const _borderWidth = 1.5;
  static const _flashRingWidth = 2.0;
  static const margin = EdgeInsets.symmetric(
    horizontal: CoreSpacing.space3,
    vertical: CoreSpacing.space1,
  );

  /// Minimum tap-target edge for the row's action buttons. The table reserves
  /// this per button in its layout, so both must read the same value.
  static const double actionSize = CoreSpacing.space12;

  // A 48 dp box around a 20 px icon: the box is invisible and only sets the tap
  // target, which CoreIconWidget(onTap:) cannot do — it builds an IconButton
  // with zero padding and empty constraints.
  Widget _actionButton({
    required Key? key,
    required CoreIconData icon,
    required Color color,
    required String? semanticLabel,
    required VoidCallback onTap,
  }) {
    assert(
      semanticLabel?.trim().isNotEmpty ?? true,
      'A size row button label is empty or only whitespace, so a screen '
      'reader would read the button as nothing',
    );
    return Semantics(
      key: key,
      container: true,
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // The empty drag handler below is not a scroll a screen reader can use.
        excludeFromSemantics: true,
        // Claims horizontal drags only when the row is dismissible, so a
        // sloppy swipe here cannot delete by gesture. This costs no scrolling:
        // on a dismissible row the Dismissible already consumes horizontal
        // drags along the row's whole width, so the table does not scroll from
        // the row body either — measured, not assumed. On a non-dismissible
        // row nothing is claimed and the table scrolls normally.
        onHorizontalDragStart: onDelete == null ? null : (_) {},
        // Its own Material above the card's fill, so the press and keyboard
        // focus show, as a circle in the 48 dp box.
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: CoreSpacing.space12,
                  minHeight: CoreSpacing.space12,
                ),
                child: Center(
                  child: CoreIconWidget(
                    icon: icon,
                    size: CoreIconSize.size20,
                    color: color,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The tree is the same with and without a flash, so a button in the card
    // keeps the focus while the flash starts and ends.
    final flash = this.flash ?? kAlwaysDismissedAnimation;
    return AnimatedBuilder(
      animation: flash,
      builder: (context, _) => _buildCard(context, flash.value),
    );
  }

  Widget _buildCard(BuildContext context, double flashStrength) {
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);
    final restingColor = Theme.of(context).brightness == Brightness.dark
        ? colors.backgroundGrayLight
        : colors.buttonInverse;
    final cardRadius = BorderRadius.circular(CoreSpacing.space2);
    // The fill is Ink on the card's own Material, so a press on the row is
    // drawn above it; the drop highlight's border and the flash's ring are
    // drawn above both, and the ring is outside the card, so no cell moves.
    return Container(
      key: cardKey,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: cardRadius,
        boxShadow: CoreShadows.small,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: cardRadius,
        border: isHighlighted
            ? Border.all(color: colors.lineHighlight, width: _borderWidth)
            : flashStrength == 0
                ? null
                : Border.all(
                    color:
                        colors.lineHighlight.withValues(alpha: flashStrength),
                    width: _flashRingWidth,
                    strokeAlign: BorderSide.strokeAlignOutside,
                  ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Ink(
          decoration: BoxDecoration(
            color: flashStrength == 0
                ? restingColor
                : Color.lerp(
                    restingColor,
                    colors.backgroundBlueMid,
                    flashStrength,
                  ),
            borderRadius: cardRadius,
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: cardRadius,
            // The pencil is the row's keyboard path, so the row adds no Tab
            // stop of its own. An InkWell still tints itself while a child
            // (the pencil or the trash) has focus, so its focus colour is
            // clear: the focus look stays on that button.
            canRequestFocus: false,
            focusColor: colors.transparent,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: CoreSpacing.space2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (isReorderable)
                    ReorderableDragStartListener(
                      index: index,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.grab,
                        child: SizedBox(
                          width: layout.leadingSpace - CoreSpacing.space4,
                          child: Center(
                            child: RotatedBox(
                              quarterTurns: 1,
                              child: CoreIconWidget(
                                icon: CoreIcons.dragIndicator,
                                size: CoreIconSize.size20,
                                color: colors.lineDarkOutline,
                                semanticLabel: dragHandleLabel,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  else
                    // Keeps the value columns aligned with the header, which always
                    // indents by the full leading space.
                    SizedBox(width: layout.leadingSpace - CoreSpacing.space4),
                  ...values.asMap().entries.map(
                        (entry) => Expanded(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: CoreSpacing.space1,
                            ),
                            child: _SizeCardValue(
                              entry.value,
                              style: typography.bodyMediumMedium.copyWith(
                                color: colors.textDark,
                              ),
                            ),
                          ),
                        ),
                      ),
                  if (onEdit case final onEdit?)
                    _actionButton(
                      key: editButtonKey,
                      icon: CoreIcons.edit,
                      color: colors.textLink,
                      semanticLabel: editSemanticsLabel,
                      onTap: onEdit,
                    ),
                  if (onDelete case final onDelete?)
                    _actionButton(
                      key: deleteButtonKey,
                      icon: CoreIcons.delete,
                      color: colors.iconRed,
                      semanticLabel: deleteSemanticsLabel,
                      onTap: onDelete,
                    ),
                  SizedBox(width: layout.isScrollable ? 0 : CoreSpacing.space3),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SizeCardValue extends StatelessWidget {
  const _SizeCardValue(this.value, {required this.style});

  final String value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    // A value wraps between its words and is never cut. A word wider than
    // the column would break inside itself, and "1219m" over "m" reads as
    // another size, so the value shrinks until that word fits its line.
    return LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        child: SizedBox(
          width: math.max(constraints.maxWidth, _widestWord(context)),
          child: Text(value, style: style),
        ),
      ),
    );
  }

  double _widestWord(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(text: value, style: context.drawnTextStyle(style)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout();
    final width = painter.minIntrinsicWidth;
    painter.dispose();
    return width.ceilToDouble();
  }
}
