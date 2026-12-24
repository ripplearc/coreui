import 'package:flutter/material.dart';

import '../../../ripplearc_coreui.dart';
import 'parts/row_focus.dart';

/// One choice in a pick-one list: a radio, a [label], and an optional
/// [description] at the far end. This is the library's List item,
/// Type=Option row (Figma 66471:305606).
///
/// Use a column of these rows when only one item can be picked, for example
/// a unit in a Select unit sheet:
///
/// ```dart
/// for (final unit in units)
///   CoreOptionRow(
///     label: unit.symbol,         // 'gal'
///     description: unit.name,     // 'Gallon'
///     selected: unit == picked,
///     onSelected: () => Navigator.of(context).pop(unit),
///   ),
/// ```
///
/// A selected row fills its radio in the dark icon colour and bolds its label
/// in the link colour.
/// Pressing fills the row Background Grey Mid. Tab reaches the row, Enter or
/// Space selects it, and keyboard focus draws a 2 dp `outlineFocus` ring.
/// A screen reader reads one radio node, checked or not, in a group.
///
/// The row is full width with 20 dp sides; it brings its own inset, so the
/// list around it adds none. Sizes and states: `core_option_row.md`.
class CoreOptionRow extends StatelessWidget {
  /// The choice itself, e.g. a unit symbol such as `gal`. It must not be
  /// empty or only whitespace, or it fails an assert: the row would show a
  /// radio with no choice, and a screen reader would read nothing.
  final String label;

  /// Optional supporting text at the end of the row, e.g. `Gallon`.
  /// Null, empty or only spaces draws no supporting text.
  final String? description;

  /// Whether this row is the current pick.
  final bool selected;

  /// Called when the row is tapped or selected from the keyboard, also when
  /// it is already [selected]; the caller decides what a repeat pick does.
  final VoidCallback onSelected;

  /// Whether the row reacts to taps and keyboard focus. A disabled row draws
  /// its texts in the disabled colour and its radio at half opacity.
  final bool enabled;

  /// Accessibility label. Defaults to "description, label", or [label] alone
  /// when there is no [description]. It must not be empty or only
  /// whitespace, or it fails an assert: a screen reader would read the row as
  /// nothing.
  final String? semanticLabel;

  /// Creates an Option row.
  const CoreOptionRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.description,
    this.enabled = true,
    this.semanticLabel,
  });

  static const double _verticalPadding = 15;
  static const double _disabledIconOpacity = 0.5;
  static const double _labelMaxWidthFactor = 0.5;

  String? get _shownDescription {
    final text = description;
    return text == null || text.trim().isEmpty ? null : text;
  }

  String get _defaultSemanticLabel {
    final text = _shownDescription;
    return text == null ? label : '$text, $label';
  }

  Widget _buildRadio(AppColorsExtension colors) {
    return Opacity(
      opacity: enabled ? 1 : _disabledIconOpacity,
      child: CoreIconWidget(
        icon: selected ? CoreIcons.radioChecked : CoreIcons.radio,
        size: CoreIconSize.size24,
        color: selected ? colors.iconDark : colors.lineMid,
      ),
    );
  }

  Widget _buildTexts(
    AppColorsExtension colors,
    AppTypographyExtension typography,
  ) {
    final labelStyle = selected
        ? typography.bodyLargeSemiBold.copyWith(color: colors.textLink)
        : typography.bodyLargeRegular.copyWith(color: colors.textHeadline);
    final labelText = Text(
      label,
      style:
          enabled ? labelStyle : labelStyle.copyWith(color: colors.textDisable),
    );
    final descriptionText = _shownDescription;
    if (descriptionText == null) {
      return labelText;
    }
    // The label keeps its own width up to half the space and the description
    // takes the rest, so a short code such as "yd³" leaves room for a long
    // name on one line.
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        spacing: CoreSpacing.space3,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: constraints.maxWidth * _labelMaxWidthFactor,
            ),
            child: labelText,
          ),
          Expanded(
            child: Text(
              descriptionText,
              textAlign: TextAlign.end,
              style: typography.bodyMediumRegular.copyWith(
                color: enabled ? colors.textBody : colors.textDisable,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Here, not in the constructor: a const constructor's assert can't call
    // trim().
    assert(
      label.trim().isNotEmpty,
      'CoreOptionRow.label is empty or only whitespace',
    );
    assert(
      semanticLabel?.trim().isNotEmpty ?? true,
      'CoreOptionRow.semanticLabel is empty or only whitespace',
    );
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);
    final onActivate = enabled ? onSelected : null;

    // One radio node, like RadioListTile: not a button. The InkWell gives it
    // the tap action and RowFocus makes it focusable.
    return Semantics(
      label: semanticLabel ?? _defaultSemanticLabel,
      checked: selected,
      inMutuallyExclusiveGroup: true,
      enabled: enabled,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onActivate,
          canRequestFocus: false,
          splashFactory: NoSplash.splashFactory,
          // Library Option row, State=Pressed (66471:305619).
          highlightColor: colors.backgroundGrayMid,
          hoverColor: colors.transparent,
          // RowFocus draws the focus look; the ink adds no grey on top.
          focusColor: colors.transparent,
          child: RowFocus(
            onActivate: onActivate,
            radius: BorderRadius.zero,
            child: Padding(
              // Library Option row (66471:305606) padding 15/20/15/20, 54 dp
              // high with the 24 dp radio; CoreSpacing has no 15.
              padding: const EdgeInsets.symmetric(
                horizontal: CoreSpacing.space5,
                vertical: _verticalPadding,
              ),
              child: ExcludeSemantics(
                child: Row(
                  spacing: CoreSpacing.space3,
                  children: [
                    _buildRadio(colors),
                    Expanded(child: _buildTexts(colors, typography)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
