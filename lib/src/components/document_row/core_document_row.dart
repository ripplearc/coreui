import 'package:flutter/material.dart';

import '../../../ripplearc_coreui.dart';
import '../layouts/start_end_layout.dart';

enum _DocumentRowType { summary, line, category, subtotal, markup }

/// One row of the price list in the client document (Figma Document Row,
/// Look=Client copy): a label at the start and an amount at the end.
///
/// Each type has its own constructor:
/// - [CoreDocumentRow.summary]: one category's total on the Summary level,
///   with a 1 dp line at its foot.
/// - [CoreDocumentRow.category]: the small heading over a category's lines on
///   the Detailed level, with the category's total. Without an amount it
///   heads a category on the Quantities level.
/// - [CoreDocumentRow.line]: one line on the Detailed level, with an optional
///   [detail] under the name, e.g. "16 h at $52.00/h".
/// - [CoreDocumentRow.subtotal]: the Subtotal, with a 1 dp line above it.
/// - [CoreDocumentRow.markup]: the markup line, with optional per-category
///   [rates] on their own line under the row.
///
/// No row has a fill, and every row fills the width it is given. The label
/// wraps onto more lines where the text allows a break, such as a space or
/// after a slash. The amount is always one line and is never cut: when it
/// needs more than half of the row, or the longest part of the label or
/// detail that cannot wrap does not fit beside it, it moves under the label,
/// at the end, and shrinks if it is still wider than the row. A parent that
/// measures the row first, such as [IntrinsicHeight], gets the size it lays
/// out at. Each row is read as one node, and the category heading is read as
/// a heading.
///
/// ```dart
/// Column(
///   crossAxisAlignment: CrossAxisAlignment.stretch,
///   children: [
///     CoreDocumentRow.category(label: 'Materials', amount: r'$1,436.62'),
///     CoreDocumentRow.line(
///       label: 'Flooring — floor area',
///       amount: r'$1,026.68',
///       detail: '410.67 ft²',
///     ),
///     CoreDocumentRow.subtotal(label: 'Subtotal', amount: r'$3,658.62'),
///     CoreDocumentRow.markup(label: 'Markup 15%', amount: r'$550.96'),
///   ],
/// )
/// ```
class CoreDocumentRow extends StatelessWidget {
  /// The label at the start, already localised, e.g. "Materials" or the name
  /// of a line. An empty label, or one of only spaces, fails an assert.
  final String label;

  /// The amount at the end, already formatted, e.g. "$1,436.62". Only
  /// [CoreDocumentRow.category] may leave it out, with null, an empty string
  /// or only spaces. On every other type a blank amount fails an assert.
  final String? amount;

  /// The small line under the name of a [CoreDocumentRow.line], e.g.
  /// "410.67 ft²" or "16 h at $52.00/h". Null, empty or only spaces draws no
  /// line.
  final String? detail;

  /// The per-category rates of a [CoreDocumentRow.markup], each already
  /// formatted, e.g. `['Materials 20%', 'Labor +$199.98']`. They go on their
  /// own line under the row, 4 dp below the label and the amount, joined with
  /// " · ". The line wraps between rates: a rate breaks inside itself only
  /// when it alone is wider than the row. Empty entries and entries of only
  /// spaces are left out; with none left, no line is drawn.
  final List<String> rates;

  final _DocumentRowType _type;

  /// Key of the label text, for widget-test finders.
  static const Key labelKey = Key('core_document_row_label');

  /// Key of the amount text, for widget-test finders.
  static const Key amountKey = Key('core_document_row_amount');

  /// Key of the detail text of a line, for widget-test finders.
  static const Key detailKey = Key('core_document_row_detail');

  /// Key of the rates line of the markup row, for widget-test finders.
  static const Key ratesKey = Key('core_document_row_rates');

  /// Key of the 1 dp line of the summary and subtotal rows, for widget-test
  /// finders.
  static const Key lineKey = Key('core_document_row_line');

  /// Creates one category's total on the Summary level, with a 1 dp line at
  /// its foot.
  const CoreDocumentRow.summary({
    super.key,
    required this.label,
    required String this.amount,
  })  : detail = null,
        rates = const [],
        _type = _DocumentRowType.summary;

  /// Creates the heading over a category's lines. Leave [amount] out on the
  /// Quantities level.
  const CoreDocumentRow.category({
    super.key,
    required this.label,
    this.amount,
  })  : detail = null,
        rates = const [],
        _type = _DocumentRowType.category;

  /// Creates one line of the Detailed level, with an optional [detail] under
  /// the name.
  const CoreDocumentRow.line({
    super.key,
    required this.label,
    required String this.amount,
    this.detail,
  })  : rates = const [],
        _type = _DocumentRowType.line;

  /// Creates the Subtotal row, with a 1 dp line above it.
  const CoreDocumentRow.subtotal({
    super.key,
    required this.label,
    required String this.amount,
  })  : detail = null,
        rates = const [],
        _type = _DocumentRowType.subtotal;

  /// Creates the markup row, with optional per-category [rates] on their own
  /// line under it.
  const CoreDocumentRow.markup({
    super.key,
    required this.label,
    required String this.amount,
    this.rates = const [],
  })  : detail = null,
        _type = _DocumentRowType.markup;

  static String? _shown(String? value) =>
      value == null || value.trim().isEmpty ? null : value;

  @override
  Widget build(BuildContext context) {
    assert(
      label.trim().isNotEmpty,
      'CoreDocumentRow.label is empty or only whitespace',
    );
    assert(
      _type == _DocumentRowType.category || _shown(amount) != null,
      'CoreDocumentRow.amount is empty or only whitespace',
    );
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);
    // Sizes, colours and padding of the storyboard's .sum-row, .line-row,
    // .cat-band, .sub-row and .markup-row in the client copy (.send-doc),
    // CUJ 7 frames D2 and D2 foot.
    final (labelStyle, amountStyle) = switch (_type) {
      _DocumentRowType.summary => (
          typography.bodyLargeMedium.copyWith(color: colors.textDark),
          typography.bodyLargeSemiBold.copyWith(color: colors.textHeadline),
        ),
      _DocumentRowType.line => (
          typography.bodyLargeRegular.copyWith(color: colors.textDark),
          typography.bodyLargeSemiBold.copyWith(color: colors.textHeadline),
        ),
      _DocumentRowType.category => (
          typography.bodySmallSemiBold.copyWith(color: colors.textDark),
          typography.bodySmallSemiBold.copyWith(color: colors.textBody),
        ),
      _DocumentRowType.subtotal => (
          typography.bodyMediumRegular.copyWith(color: colors.textDark),
          typography.bodyMediumSemiBold.copyWith(color: colors.textBody),
        ),
      _DocumentRowType.markup => (
          typography.bodyMediumMedium.copyWith(color: colors.textDark),
          typography.bodyLargeSemiBold.copyWith(color: colors.textDark),
        ),
    };
    final padding = switch (_type) {
      _DocumentRowType.summary ||
      _DocumentRowType.markup =>
        const EdgeInsets.symmetric(
          horizontal: CoreSpacing.space5,
          vertical: CoreSpacing.space4,
        ),
      _DocumentRowType.line => const EdgeInsets.symmetric(
          horizontal: CoreSpacing.space5,
          vertical: CoreSpacing.space2,
        ),
      _DocumentRowType.category => const EdgeInsets.fromLTRB(
          CoreSpacing.space5,
          CoreSpacing.space5,
          CoreSpacing.space5,
          CoreSpacing.space2,
        ),
      _DocumentRowType.subtotal => const EdgeInsets.fromLTRB(
          CoreSpacing.space5,
          CoreSpacing.space3,
          CoreSpacing.space5,
          CoreSpacing.space2,
        ),
    };

    final shownDetail = _shown(detail);
    final shownRates = [
      for (final rate in rates)
        if (rate.trim().isNotEmpty) rate,
    ];
    final shownAmount = _shown(amount);

    Widget labelBlock = Text(label, key: labelKey, style: labelStyle);
    if (shownDetail != null) {
      final detailStyle = typography.bodyMediumRegular.copyWith(
        color: colors.textBody,
      );
      labelBlock = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          labelBlock,
          Padding(
            // The storyboard's .lsub sits 2 px under the name; no CoreSpacing
            // step is 2 dp.
            padding: const EdgeInsets.only(top: 2),
            child: Text(shownDetail, key: detailKey, style: detailStyle),
          ),
        ],
      );
    }

    // Like a row with an amount, a row without one fills its width, so its
    // label stays at the start in a parent that does not stretch it.
    Widget body = shownAmount == null
        ? Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: 1,
            child: labelBlock,
          )
        : StartEndLayout(
            // Frames cuj8-f7b and cuj8-f7pc centre the Markup label on the
            // amount, with or without the rates line under them.
            centered: _type == _DocumentRowType.markup,
            stackedGap: 0,
            start: labelBlock,
            end: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(shownAmount, key: amountKey, style: amountStyle),
            ),
          );
    if (shownRates.isNotEmpty) {
      final ratesStyle = typography.bodySmallRegular.copyWith(
        color: colors.textBody,
      );
      final rateItems = [
        for (final (index, rate) in shownRates.indexed)
          index < shownRates.length - 1 ? '$rate · ' : rate,
      ];
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CoreSpacing.space1,
        children: [
          body,
          // Frame cuj8-f7pc prints the rates on their own line under the
          // whole Markup row. The Wrap keeps a rate that fits on one line;
          // IntrinsicWidth makes a whole rate the narrowest it can measure,
          // so the narrowest the row can get still fits the widest rate.
          Semantics(
            label: shownRates.join(' · '),
            excludeSemantics: true,
            child: Wrap(
              key: ratesKey,
              children: [
                for (final item in rateItems)
                  IntrinsicWidth(child: Text(item, style: ratesStyle)),
              ],
            ),
          ),
        ],
      );
    }

    Widget content = Padding(padding: padding, child: body);

    if (_type == _DocumentRowType.summary) {
      content = Stack(
        children: [
          content,
          // .sum-row draws its line inside the row (an inset shadow), so the
          // row stays 56 dp tall.
          const PositionedDirectional(
            start: 0,
            end: 0,
            bottom: 0,
            child: CoreDivider(key: lineKey),
          ),
        ],
      );
    } else if (_type == _DocumentRowType.subtotal) {
      content = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [const CoreDivider(key: lineKey), content],
      );
    } else if (_type == _DocumentRowType.category) {
      content = Semantics(header: true, child: content);
    }

    return MergeSemantics(
      // Its own Material gives the text the theme's default style, so the
      // row does not fall back to Flutter's warning style (a yellow double
      // underline) when no Material is above it.
      child: Material(type: MaterialType.transparency, child: content),
    );
  }
}
