import 'package:flutter/material.dart';

import '../../../ripplearc_coreui.dart';
import '../buttons/parts/side_by_side_buttons.dart';
import '../layouts/start_end_layout.dart';

/// The total of an estimate: a small label such as "Total", the amount under
/// it, and an optional small note line under the amount, such as
/// "Cost $3,658.62 · Markup $550.96" (Figma Estimate Total Bar).
///
/// The default bar sits fixed at the bottom of an estimate screen. It has the
/// sticky shadow, keeps clear of the bottom safe area, and holds two optional
/// slots: [trailing] to the right of the total (Layout=One row, for example
/// one Preview button) and [actions] under it (Layout=Two rows, for example
/// "+ Add cost" and "Preview" side by side). The bar lays out the slots and
/// adds no tap area of its own.
///
/// [CoreEstimateTotalBar.documentPreview] is the total at the end of the
/// document preview: a 1 dp line on top, no shadow, no note and no slots
/// (Layout=Document Preview).
///
/// The amount keeps the same size with or without the note. The label and the
/// note wrap instead of being cut. The amount is always one line and is never
/// cut: it shrinks only when it is wider than the bar. Label, amount and note
/// are read as one node.
///
/// ```dart
/// CoreEstimateTotalBar(
///   label: l10n.estimateTotalLabel,
///   amount: '\$4,209.58',
///   note: l10n.estimateCostAndMarkupNote('\$3,658.62', '\$550.96'),
///   actions: (
///     CoreButton(label: l10n.addCostButton, onPressed: onAddCost),
///     CoreButton(label: l10n.previewButton, onPressed: onPreview),
///   ),
/// )
/// ```
class CoreEstimateTotalBar extends StatelessWidget {
  /// The small label above the amount, already localised, e.g. "Total".
  /// Empty or only spaces fails an assert.
  final String label;

  /// The amount, already formatted, e.g. "$4,209.58". Empty or only spaces
  /// fails an assert.
  final String amount;

  /// The small line under the amount, already localised. Null, empty or only
  /// spaces draws no line.
  final String? note;

  /// The two buttons under the total, e.g. "+ Add cost" and "Preview": always
  /// side by side, never stacked, with the same width and height, also when
  /// [CoreButton.fullWidth] is false. The first is at the start: on the right
  /// in right-to-left text.
  ///
  /// Their labels wrap between words. When a word of either label does not
  /// fit with 20 dp side padding, both buttons use 8 dp. When it still does
  /// not fit, both labels get smaller together, only as much as needed and not
  /// past 16 dp. Text that is already smaller than 16 dp, at a small text size,
  /// keeps its size. A word that does not fit at that size breaks inside, so
  /// it needs a shorter word.
  ///
  /// Each is a large [CoreButton] with a [CoreButton.label]. A button with a
  /// [CoreButton.child], another size, [CoreButtonVariant.social] or
  /// [CoreButton.spaceOut] fails an assert.
  final (CoreButton, CoreButton)? actions;

  /// Shown to the right of the total and centred on it, e.g. one Preview
  /// button. It takes its own width, up to half of the row; a full-width
  /// [CoreButton] fills that half. When it needs more than half, for example
  /// at a large text size, or the amount or a word of the total does not fit
  /// beside it, it moves under the total, 12 dp below, at the end. In
  /// right-to-left text it sits on the left. It cannot contain a
  /// [LayoutBuilder]: the bar throws.
  final Widget? trailing;

  final bool _isDocumentPreview;

  /// Key of the bar's fill, for widget-test finders.
  static const Key barKey = Key('core_estimate_total_bar');

  /// Key of the amount text, for widget-test finders.
  static const Key amountKey = Key('core_estimate_total_bar_amount');

  /// Key of the note text, for widget-test finders.
  static const Key noteKey = Key('core_estimate_total_bar_note');

  /// Creates the bar at the bottom of an estimate screen.
  const CoreEstimateTotalBar({
    super.key,
    required this.label,
    required this.amount,
    this.note,
    this.actions,
    this.trailing,
  }) : _isDocumentPreview = false;

  /// Creates the total at the end of the document preview.
  const CoreEstimateTotalBar.documentPreview({
    super.key,
    required this.label,
    required this.amount,
  })  : note = null,
        actions = null,
        trailing = null,
        _isDocumentPreview = true;

  String? get _shownNote {
    final value = note;
    return value == null || value.trim().isEmpty ? null : value;
  }

  @override
  Widget build(BuildContext context) {
    // Here, not in the constructor: a const constructor's assert can't call
    // trim().
    assert(
      label.trim().isNotEmpty,
      'CoreEstimateTotalBar.label is empty or only whitespace',
    );
    assert(
      amount.trim().isNotEmpty,
      'CoreEstimateTotalBar.amount is empty or only whitespace',
    );
    assert(
      switch (actions) {
        (final first, final second) =>
          SideBySideButtons.canFit(first) && SideBySideButtons.canFit(second),
        null => true,
      },
      'CoreEstimateTotalBar.actions must be two large CoreButtons with a '
      'label and no child, not social and not spaceOut',
    );
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);
    final shownNote = _shownNote;

    final total = MergeSemantics(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: typography.bodyMediumRegular.copyWith(
              color: colors.textBody,
            ),
          ),
          // One line that shrinks only when it is wider than the bar.
          // IntrinsicWidth makes the whole amount, spaces included, the
          // narrowest it measures, so `trailing` moves under before the
          // amount would shrink.
          IntrinsicWidth(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                amount,
                key: amountKey,
                style: typography.headlineMediumSemiBold.copyWith(
                  color: colors.textHeadline,
                ),
              ),
            ),
          ),
          if (shownNote != null)
            Text(
              shownNote,
              key: noteKey,
              style: typography.bodySmallRegular.copyWith(
                color: colors.textBody,
              ),
            ),
        ],
      ),
    );
    // Its own Material gives the text the theme's default style, so the text
    // does not fall back to Flutter's error style (a yellow double underline)
    // when no Material is above the bar.
    final themedTotal = Material(type: MaterialType.transparency, child: total);

    if (_isDocumentPreview) {
      return DecoratedBox(
        key: barKey,
        decoration: BoxDecoration(
          color: colors.pageBackground,
          border: Border(top: BorderSide(color: colors.lineLight)),
        ),
        // The storyboard's .total-row padding (CUJ 7 sub-flow C).
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            CoreSpacing.space5,
            CoreSpacing.space3,
            CoreSpacing.space5,
            CoreSpacing.space2,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: themedTotal,
          ),
        ),
      );
    }

    final trailingSlot = trailing;
    final actionsSlot = actions;
    return DecoratedBox(
      key: barKey,
      decoration: BoxDecoration(
        color: colors.pageBackground,
        border: Border(top: BorderSide(color: colors.lineLight)),
        boxShadow: CoreShadows.sticky,
      ),
      child: SafeArea(
        top: false,
        // Measured on storyboard CUJ 7 frames 1 and 2d: 12 dp above the
        // label, 16 dp at the sides, 8 dp under the total.
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            CoreSpacing.space4,
            CoreSpacing.space3,
            CoreSpacing.space4,
            CoreSpacing.space2,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: CoreSpacing.space3,
            children: [
              if (trailingSlot == null)
                themedTotal
              else
                StartEndLayout(
                  start: themedTotal,
                  end: trailingSlot,
                  centered: true,
                  stackedGap: CoreSpacing.space3,
                ),
              if (actionsSlot case (final first, final second))
                SideBySideButtons(first: first, second: second),
            ],
          ),
        ),
      ),
    );
  }
}
