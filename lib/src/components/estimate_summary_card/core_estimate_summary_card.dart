import 'package:flutter/material.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

/// An extra charge already counted in the line total, shown under it as
/// "incl. delivery  +$85.00".
class CoreEstimateSummaryCharge {
  /// What the charge is, e.g. "incl. delivery" or "incl. 10% waste".
  final String label;

  /// The formatted amount, sign included, e.g. "+$85.00".
  final String amount;

  /// Creates a charge row; both strings arrive formatted and localised.
  const CoreEstimateSummaryCharge({required this.label, required this.amount});
}

/// The "Adds to this estimate" card above a cost form's Add button: what the
/// line adds, an optional extra charge inside it, and the estimate's total
/// before and after.
///
/// Figma "Estimate Change" (`66335:151611`), shared by the material, labor
/// and equipment forms. Every string arrives formatted and localised, so the
/// card never formats money. Its padding, radius and gaps are Figma's own
/// measurements; none of them is a CoreSpacing step. The amount and the rows
/// grow with the text size rather than clip.
///
/// The totals row stays on one line while both totals fit there at full
/// size: the new total in at most half the row, and the " total … →" suffix
/// in at most 70% of the rest. A long estimate name then ellipsises but keeps
/// its first letters. When either total would not fit, as at text size 2.0 on
/// a 320 dp phone, the name and the suffix wrap together as one sentence, and
/// the new total goes on the line below at the end of the row. The whole name
/// then shows and no total shrinks. Only a new total wider than the whole row
/// shrinks to fit, and the amount shrinks to stay on one line, so neither
/// clips.
///
/// [CoreEstimateSummaryCard.empty] is the card before the line can total: a
/// dash in place of the amount and a [note] naming the missing field in place
/// of the totals row.
///
/// The grey "before" text and the dash use `textBody`, not Figma's
/// `textDisable`, which is 2.4:1 on the blue fill in light and 2.6:1 in dark.
///
/// The card is one live region, so a screen reader reads the new totals as
/// the user types.
///
/// ```dart
/// CoreEstimateSummaryCard(
///   title: 'Adds to this estimate',
///   lineTotal: r'$605.00',
///   extraCharge: const CoreEstimateSummaryCharge(
///     label: 'incl. delivery',
///     amount: r'+$85.00',
///   ),
///   estimateName: 'Bedroom 2',
///   totalBeforeSuffix: r' total  $2,993.62 →',
///   totalAfter: r'$3,598.62',
/// )
/// ```
class CoreEstimateSummaryCard extends StatelessWidget {
  /// The caption, e.g. "Adds to this estimate".
  final String title;

  /// What the line adds to the estimate, e.g. "$605.00". Null on an empty card.
  final String? lineTotal;

  /// A charge already counted in [lineTotal], shown in its own row.
  final CoreEstimateSummaryCharge? extraCharge;

  /// The estimate the line is added to, e.g. "Bedroom 2". On a one-line
  /// totals row it is ellipsised first when the row runs out of room; when
  /// the row stacks, it shows whole.
  final String? estimateName;

  /// The text after [estimateName], e.g. " total  $2,993.62 →".
  final String? totalBeforeSuffix;

  /// The estimate's total once the line is added, e.g. "$3,598.62".
  final String? totalAfter;

  /// Why there is no total yet, e.g. "Needs a rate before it can total".
  final String? note;

  /// Shown in place of the amount by [CoreEstimateSummaryCard.empty].
  static const String emptyAmount = '—';

  /// Creates the card for a line that totals: the amount it adds and the
  /// estimate's total before and after.
  const CoreEstimateSummaryCard({
    super.key,
    required this.title,
    required String this.lineTotal,
    this.extraCharge,
    required String this.estimateName,
    required String this.totalBeforeSuffix,
    required String this.totalAfter,
  }) : note = null;

  /// Creates the card before the line can total: a dash for the amount and
  /// [note] in place of the totals row.
  const CoreEstimateSummaryCard.empty({
    super.key,
    required this.title,
    required String this.note,
  })  : lineTotal = null,
        extraCharge = null,
        estimateName = null,
        totalBeforeSuffix = null,
        totalAfter = null;

  static const _padding = EdgeInsets.fromLTRB(15, 13, 15, 12);
  static const _radius = 14.0;
  static const _gap = SizedBox(height: 1);
  static const _dividerPadding = EdgeInsets.only(top: 9, bottom: 7);
  static const _amountHeight = 40.0;
  static const _rowHeight = 24.0;
  static const _amountLetterSpacing = -0.32;

  @override
  Widget build(BuildContext context) {
    // Its own text style, the one a Material gives its children, so the card
    // looks the same on any parent: with no Material above it, every text
    // would take Flutter's fallback style. It also drops an ancestor's
    // maxLines, softWrap and overflow, so the title, the note and the stacked
    // line always wrap. A Material here would put a render box above the live
    // region, and the card's own semantics node would no longer be its top.
    return DefaultTextStyle(
      style: Theme.of(context).textTheme.bodyMedium ??
          DefaultTextStyle.of(context).style,
      child: _buildCard(context),
    );
  }

  Widget _buildCard(BuildContext context) {
    final colors = Theme.of(context).coreColors;
    final typography = Theme.of(context).coreTypography;
    final small = typography.bodySmallRegular.copyWith(color: colors.textBody);
    final charge = extraCharge;
    final note = this.note;
    final silentDash = ExcludeSemantics(
      child: Text(
        emptyAmount,
        style: typography.titleLargeSemiBold.copyWith(color: colors.textBody),
      ),
    );

    return MergeSemantics(
      child: Semantics(
        liveRegion: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.backgroundBlueLight,
            borderRadius: BorderRadius.circular(_radius),
          ),
          child: Padding(
            padding: _padding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: small),
                _gap,
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: _amountHeight),
                  child: Align(
                    alignment: lineTotal == null
                        ? Alignment.centerLeft
                        : Alignment.topLeft,
                    child: switch (lineTotal) {
                      final total? => FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            total,
                            style: typography.headlineLargeSemiBold.copyWith(
                              color: colors.textHeadline,
                              letterSpacing: _amountLetterSpacing,
                            ),
                          ),
                        ),
                      null => silentDash,
                    },
                  ),
                ),
                if (charge != null) ...[
                  _gap,
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: _rowHeight),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            charge.label,
                            style: small,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: CoreSpacing.space2),
                        Text(charge.amount, style: small),
                      ],
                    ),
                  ),
                ],
                _gap,
                Padding(
                  padding: _dividerPadding,
                  child: CoreDivider(color: colors.lineBlue),
                ),
                _gap,
                if ((estimateName, totalBeforeSuffix, totalAfter)
                    case (final name?, final before?, final after?))
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: _rowHeight),
                    child: _TotalsRow(
                      estimateName: name,
                      totalBeforeSuffix: before,
                      totalAfter: after,
                      beforeStyle: small,
                      afterStyle: typography.bodyLargeSemiBold.copyWith(
                        color: colors.textHeadline,
                      ),
                    ),
                  )
                else if (note != null)
                  Text(note, style: small),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TotalsRow extends StatefulWidget {
  final String estimateName;
  final String totalBeforeSuffix;
  final String totalAfter;
  final TextStyle beforeStyle;
  final TextStyle afterStyle;

  const _TotalsRow({
    required this.estimateName,
    required this.totalBeforeSuffix,
    required this.totalAfter,
    required this.beforeStyle,
    required this.afterStyle,
  });

  @override
  State<_TotalsRow> createState() => _TotalsRowState();
}

class _TotalsRowState extends State<_TotalsRow> {
  static const _afterMaxWidthFactor = 0.5;
  static const _suffixMaxWidthFactor = 0.7;

  String get estimateName => widget.estimateName;
  String get totalBeforeSuffix => widget.totalBeforeSuffix;
  String get totalAfter => widget.totalAfter;
  TextStyle get beforeStyle => widget.beforeStyle;
  TextStyle get afterStyle => widget.afterStyle;

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_measureAgain);
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_measureAgain);
    super.dispose();
  }

  void _measureAgain() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, row) {
        final afterWidth = _fullSizeWidth(context, totalAfter, afterStyle);
        final suffixWidth =
            _fullSizeWidth(context, totalBeforeSuffix, beforeStyle);
        final beforeWidth = row.maxWidth - CoreSpacing.space2 - afterWidth;
        final fitsOnOneLine =
            afterWidth <= row.maxWidth * _afterMaxWidthFactor &&
                suffixWidth <= beforeWidth * _suffixMaxWidthFactor;
        return fitsOnOneLine ? _buildOneLine(row) : _buildStacked(row);
      },
    );
  }

  Widget _buildOneLine(BoxConstraints row) {
    return Row(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, before) => Row(
              children: [
                Flexible(
                  child: Text(
                    estimateName,
                    style: beforeStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _ShrinkToFit(
                  maxWidth: before.maxWidth * _suffixMaxWidthFactor,
                  child: Text(totalBeforeSuffix, style: beforeStyle),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: CoreSpacing.space2),
        _ShrinkToFit(
          maxWidth: row.maxWidth * _afterMaxWidthFactor,
          child: Text(totalAfter, style: afterStyle),
        ),
      ],
    );
  }

  Widget _buildStacked(BoxConstraints row) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('$estimateName$totalBeforeSuffix', style: beforeStyle),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: _ShrinkToFit(
            maxWidth: row.maxWidth,
            child: Text(totalAfter, style: afterStyle),
          ),
        ),
      ],
    );
  }

  double _fullSizeWidth(BuildContext context, String text, TextStyle style) {
    // The style is built the way Text builds its own (default style, bold
    // text, spacing overrides), so the width is the width that gets drawn.
    final drawn = DefaultTextStyle.of(context).style.merge(style).copyWith(
          fontWeight: MediaQuery.boldTextOf(context) ? FontWeight.bold : null,
          letterSpacing: MediaQuery.maybeLetterSpacingOverrideOf(context),
          wordSpacing: MediaQuery.maybeWordSpacingOverrideOf(context),
        );
    return TextPainter.computeMaxIntrinsicWidth(
      text: TextSpan(text: text, style: drawn),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    );
  }
}

class _ShrinkToFit extends StatelessWidget {
  final double maxWidth;
  final Widget child;

  const _ShrinkToFit({required this.maxWidth, required this.child});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: FittedBox(fit: BoxFit.scaleDown, child: child),
    );
  }
}
