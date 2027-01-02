import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../theme/app_typography_extension.dart';
import '../../theme/theme_extensions.dart';
import 'core_underline_text_field_size.dart';
import 'underline_field_message.dart';
import 'underline_field_metrics.dart';
import 'underline_field_value_row.dart';

/// A text field drawn as a label over a value with a single rule beneath it,
/// for dense stacked forms such as the "New material, labor or equipment cost"
/// family of screens.
///
/// It is a sibling of [CoreTextField], not a replacement: [CoreTextField]
/// draws an outlined box, this field draws no border at all. The only line is
/// the underline, which shows the focus together with the caret.
///
/// ### Underline
/// At rest the underline is `lineDarkOutline`. While the field has focus it
/// turns `outlineHover`, and the caret is `outlineFocus`. The
/// [CoreUnderlineTextFieldSize.large] size is `outlineHover` at rest too, as
/// the CUJ 4 quantity frames draw it, so its caret shows the focus. A large
/// field with focus and no caret ([readOnly], or `showCursor: false`) turns
/// its underline `outlineFocus` instead. The weight does not
/// change with focus: it is 1px for [CoreUnderlineTextFieldSize.regular] and
/// [CoreUnderlineTextFieldSize.compact], and 2px for
/// [CoreUnderlineTextFieldSize.large]. An [errorText] turns it
/// `statusError`.
///
/// ### Sizes
/// [CoreUnderlineTextFieldSize.compact] draws the same as
/// [CoreUnderlineTextFieldSize.regular]: the design's 6px underline gap is
/// kept at 8px on the 4px grid.
/// [CoreUnderlineTextFieldSize.large] enlarges the label and the value.
///
/// ### Several lines
/// [maxLines] above 1 lets the text wrap. The value row grows with the text
/// up to [maxLines] lines, then the text scrolls inside the field. The
/// underline sits 8px under the last line of text, and the return key adds
/// a new line, so [onSubmitted] does not fire on return unless
/// [textInputAction] says so.
/// The default, 1, keeps one line that scrolls sideways.
///
/// ### Placeholder
/// While the field is empty, [hintText] shows in the value row in
/// `textDisable`. Once a value is typed the hint is gone and no longer sets
/// the width, so a suffix, unit or accessory follows the value.
///
/// ### Prefix, suffix and unit
/// [prefixText], [suffixText] and [unitText] are drawn by the field around the
/// typed text, never inside it. An empty field still reads `$` with a caret,
/// and backspace can never delete it. The value hugs its text when something
/// follows it, so `4 days` reads as one unit.
///
/// ### Slots
/// [labelTrailing], [inlineAccessory] and [trailing] take any widget and own
/// only its position, not its look. The widgets you pass are responsible for
/// their own tap targets and semantics.
///
/// ### Helper and error lines
/// [helperText] and [errorText] share one line under the underline.
/// [helperText] draws a grey line with an info icon. It is a hint, not a
/// warning: the label and the underline keep their normal colors and a screen
/// reader does not announce it. [errorText] replaces it with a red line and
/// turns the label and the underline red. The icon sits beside the first line
/// when the message wraps. The field never decides when a value is wrong: the
/// caller sets [errorText], for instance once the user has left the field.
///
/// ### Tap target
/// A tap anywhere on the field focuses it, on the label, the value row, the
/// underline and the helper or error line. A field drawn under 48px tall, such
/// as a regular field with no label (33px), takes taps up to 48px, centred,
/// without changing the design's spacing. That reach covers only space its
/// parents leave around it, such as the gap to the next row of a form, and
/// never a point that a widget before it in the same row or column takes. In
/// a gap that two such fields both reach, a tap goes to the nearer field. A
/// ListView wraps each item in a box of the item's own size, so there the
/// reach does nothing: give such a row at least 48px with its own vertical
/// padding. The text field's own accessibility node is 48px tall as well.
///
/// ### Text size
/// The label row and the value row are minimum heights. They grow when the
/// user sets a larger text size, so the label is never cut or drawn over the
/// value.
///
/// ### Strings
/// This field owns no user-facing strings. Every label, hint and message is
/// passed in by the caller, who localises it.
///
/// ---
/// ## Examples
///
/// ### 1) A form field with a placeholder
/// ```dart
/// CoreUnderlineTextField(
///   label: 'Equipment',
///   hintText: 'Name the equipment',
///   maxLength: 80,
///   onChanged: (value) => bloc.add(NameChanged(value)),
/// )
/// ```
///
/// ### 2) A value with a prefix and a unit
/// ```dart
/// CoreUnderlineTextField(
///   label: 'Rate',
///   prefixText: r'$',
///   initialValue: '145.00',
///   unitText: '/day',
///   keyboardType: const TextInputType.numberWithOptions(decimal: true),
/// )
/// ```
///
/// ### 3) A helper line with no error
/// ```dart
/// CoreUnderlineTextField(
///   label: 'Delivery',
///   helperText: 'Leave empty if there is no delivery fee.',
/// )
/// ```
///
/// ### 4) A single-question form
/// ```dart
/// CoreUnderlineTextField(
///   size: CoreUnderlineTextFieldSize.large,
///   label: 'Amount',
///   keyboardType: const TextInputType.numberWithOptions(decimal: true),
/// )
/// ```
///
/// ### 5) Text that wraps
/// ```dart
/// CoreUnderlineTextField(
///   label: 'Scope of work',
///   maxLines: 4,
///   initialValue: 'Demolition of the existing kitchen and new flooring.',
/// )
/// ```
///
/// ### 6) An error the caller decides to show
/// ```dart
/// CoreUnderlineTextField(
///   label: 'Quantity',
///   initialValue: '0',
///   errorText: 'Quantity must be more than zero.',
/// )
/// ```
class CoreUnderlineTextField extends StatefulWidget {
  /// The small caption above the value.
  final String? label;

  /// The dimmed text shown in the value row while the field is empty.
  final String? hintText;

  /// Controls the text. When omitted the field keeps its own, seeded with
  /// [initialValue].
  final TextEditingController? controller;

  /// The text the field starts with. Ignored when [controller] is given.
  final String? initialValue;

  /// Owns focus for the field. When omitted the field keeps its own.
  final FocusNode? focusNode;

  /// The size of the field. [CoreUnderlineTextFieldSize.large] enlarges the
  /// label and value. [CoreUnderlineTextFieldSize.compact] draws the same as
  /// regular. Defaults to
  /// [CoreUnderlineTextFieldSize.regular].
  final CoreUnderlineTextFieldSize size;

  /// Called whenever the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user finishes editing with the keyboard's action key.
  final ValueChanged<String>? onSubmitted;

  /// The keyboard to show for this field.
  final TextInputType? keyboardType;

  /// The action key to show on the keyboard.
  final TextInputAction? textInputAction;

  /// Filters or reshapes what the user types.
  ///
  /// These run before the [maxLength] limit, so characters a formatter adds,
  /// such as a thousands comma, count toward [maxLength]. Formatters run only
  /// on typing and paste. A change made through [controller] skips them, so an
  /// on-screen number pad that writes to the controller must apply its own
  /// limit.
  final List<TextInputFormatter>? inputFormatters;

  /// The most characters the field accepts, with no counter drawn. Unlimited
  /// when `null`.
  ///
  /// The limit runs after the [inputFormatters], and only on typing and paste.
  /// A change made through [controller] skips it.
  final int? maxLength;

  /// The most lines the value shows before it scrolls. Above 1 the text wraps
  /// and the field grows with it, one line at a time, up to this many lines;
  /// the return key adds a new line and the underline sits 8px under the last
  /// line.
  /// Defaults to 1, a single line that does not wrap.
  ///
  /// As on one line, the screen reader node is at least 48px tall while the
  /// row is drawn as tall as its lines.
  final int maxLines;

  /// Whether the field takes focus when it is first built.
  final bool autofocus;

  /// A widget beside the label, such as a badge, 8px after it. It makes the
  /// label row 20px tall, so at the regular or compact size the field is 4px
  /// taller than without it. Null draws nothing beside the label.
  final Widget? labelTrailing;

  /// Fixed text drawn before the value, such as `$`. It is part of the field,
  /// not of the typed text, so it shows while the field is empty and backspace
  /// never deletes it.
  ///
  /// A screen reader reads the prefix, the unit and any slot as separate
  /// stops, in this order: prefix, the field (label and value), unit. There
  /// is no spoken label for them yet, so a unit such as `/day` is read as
  /// written.
  final String? prefixText;

  /// Fixed text drawn right after the value in the same size, such as `%`.
  final String? suffixText;

  /// Fixed text drawn right after the value in a smaller size, such as `days`
  /// or `/gal`. Pass it only once there is a value to put it beside.
  final String? unitText;

  /// A widget right after the value and unit, such as a unit chip. The row
  /// grows to fit it and centers the value against it.
  ///
  /// The field gives a slot no tap area of its own, so the widget must size
  /// its own. To keep a 36px look with a 48px target, put a 48px box around it
  /// inside an `OverflowBox(maxHeight: 48)`. A plain 48px box makes the row
  /// 12px taller. Keep it narrow: the value gets the width that is left.
  final Widget? inlineAccessory;

  /// A widget at the far end of the value row, such as a lookup button. The
  /// row grows to fit it and centers the value against it.
  ///
  /// When a one-line value has a suffix, a unit or an accessory and does not
  /// fit beside this widget with 8px between them, for instance at a large text
  /// size, the widget moves 4px under the value, still at the far end. There, a
  /// widget wider than the field is held to the field's width. With [maxLines]
  /// above 1 the widget always stays beside the text.
  ///
  /// The field gives a slot no tap area of its own, so the widget must size
  /// its own. To keep a 36px look with a 48px target, put a 48px box around it
  /// inside an `OverflowBox(maxHeight: 48)`. A plain 48px box makes the row
  /// 12px taller. Keep it narrow: the value gets the width that is left.
  final Widget? trailing;

  /// A line under the field with an info icon, for a hint about what to type.
  /// Replaced by [errorText] while there is one. An empty string draws no
  /// line.
  final String? helperText;

  /// A line under the field with an error icon. While it is set, and not
  /// empty, the label, the underline and the line itself turn to the error
  /// colors, and the underline stays in the error color on focus. It pushes
  /// whatever sits below the field down by one line, and a screen reader
  /// announces it as it appears.
  ///
  /// The field never decides when a value is wrong. The caller sets this, for
  /// instance only once the user has left the field.
  final String? errorText;

  /// Whether the field takes input. A disabled field dims its label, value,
  /// affixes and placeholder to `textDisable`, rests its underline on
  /// `lineMid`, and neither takes focus nor reports taps.
  ///
  /// The colors follow the Figma Text Field `Line Disable` variant.
  final bool enabled;

  /// Whether the value can be read but not edited. A read-only field keeps its
  /// normal look.
  final bool readOnly;

  /// Whether gaining focus selects the whole value, so the first digit typed
  /// replaces it. Use it for a value the app filled in as a suggestion.
  final bool selectAllOnFocus;

  /// Whether the caret shows while the field has focus. Defaults to `true`,
  /// or to `false` for a [readOnly] field. Turn it off for a value edited on
  /// an own number pad, such as a `%` waste field.
  ///
  /// The caret takes 3px of room in the row only while it shows: 2px for
  /// the caret and 1px after it. A suffix, unit or accessory after the value
  /// moves 3px right when the field gains focus and back when it loses it.
  /// With `showCursor: false` nothing moves. In right-to-left text the value
  /// itself moves 3px left when the caret appears.
  final bool? showCursor;

  /// Called when the user taps anywhere on the field except a tappable slot:
  /// the label, the value, the underline, the helper or error line, and any
  /// part of a slot that does not take the tap itself. A screen reader's
  /// double tap calls it too. A tap also focuses the field. Use it to open an
  /// own number pad together with `keyboardType: TextInputType.none`.
  final VoidCallback? onTap;

  /// The key of the underline, for tests to read its color and weight.
  @visibleForTesting
  static const Key underlineKey = Key('core_underline_text_field_underline');

  /// Creates an underline text field.
  const CoreUnderlineTextField({
    super.key,
    this.label,
    this.hintText,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.size = CoreUnderlineTextFieldSize.regular,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.maxLength,
    this.maxLines = 1,
    this.autofocus = false,
    this.labelTrailing,
    this.prefixText,
    this.suffixText,
    this.unitText,
    this.inlineAccessory,
    this.trailing,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.readOnly = false,
    this.selectAllOnFocus = false,
    this.onTap,
    this.showCursor,
  }) : assert(maxLines > 0, 'maxLines must be at least 1');

  @override
  State<CoreUnderlineTextField> createState() => _CoreUnderlineTextFieldState();
}

class _CoreUnderlineTextFieldState extends State<CoreUnderlineTextField> {
  TextEditingController? _ownedController;
  FocusNode? _ownedFocusNode;
  late bool _isEmpty = _controller.text.isEmpty;
  late bool _hasSelection = !_controller.selection.isCollapsed;

  TextEditingController get _controller =>
      widget.controller ??
      (_ownedController ??= TextEditingController(text: widget.initialValue));

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownedFocusNode ??= FocusNode());

  bool get _showsCaret =>
      _focusNode.hasFocus &&
      widget.enabled &&
      (widget.showCursor ?? !widget.readOnly);

  bool get _keepsCaretGap =>
      _showsCaret || (_focusNode.hasFocus && _hasSelection);

  bool get _hintSetsWidth => _isEmpty && (widget.hintText ?? '').isNotEmpty;

  double get _missingCaretWidth {
    if (_showsCaret || _hintSetsWidth) return 0;
    return UnderlineFieldMetrics.caretWidth +
        (_keepsCaretGap ? 0 : UnderlineFieldMetrics.caretGap);
  }

  bool get _isLarge => widget.size == CoreUnderlineTextFieldSize.large;

  bool get _isMultiLine => widget.maxLines > 1;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
    _controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(CoreUnderlineTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownedFocusNode)?.removeListener(
        _onFocusChanged,
      );
      _focusNode.addListener(_onFocusChanged);
      _releaseOwnedFocusNode();
    }
    if (oldWidget.controller != widget.controller) {
      (oldWidget.controller ?? _ownedController)?.removeListener(
        _onTextChanged,
      );
      _controller.addListener(_onTextChanged);
      _isEmpty = _controller.text.isEmpty;
      _hasSelection = !_controller.selection.isCollapsed;
    }
  }

  void _releaseOwnedFocusNode() {
    final owned = _ownedFocusNode;
    if (owned == null || widget.focusNode == null) return;
    _ownedFocusNode = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => owned.dispose());
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _controller.removeListener(_onTextChanged);
    _ownedFocusNode?.dispose();
    _ownedController?.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    setState(() {});
    if (_focusNode.hasFocus && widget.selectAllOnFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _selectAll());
    }
  }

  void _onTextChanged() {
    final isEmpty = _controller.text.isEmpty;
    final hasSelection = !_controller.selection.isCollapsed;
    if (isEmpty == _isEmpty && hasSelection == _hasSelection) return;
    setState(() {
      _isEmpty = isEmpty;
      _hasSelection = hasSelection;
    });
  }

  void _selectAll() {
    if (!mounted || !_focusNode.hasFocus) return;
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _controller.text.length,
    );
  }

  void _handleTap() {
    _focusField();
    widget.onTap?.call();
  }

  void _focusField() {
    if (_focusNode.hasFocus && !widget.readOnly) {
      SystemChannels.textInput.invokeMethod<void>('TextInput.show');
    } else {
      _focusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Its own Material, so the field and all its text draw the same with no
    // Material above it. The field can be drawn under 48px tall (33px with no
    // label), so its touch area reaches past the drawn edges to 48px.
    return _MinTouchHeight(
      child: Material(type: MaterialType.transparency, child: _buildField()),
    );
  }

  Widget _buildField() {
    final theme = Theme.of(context);
    final colors = theme.coreColors;
    final typography = theme.coreTypography;
    final metrics = UnderlineFieldMetrics.of(widget.size);
    final errorText = widget.errorText;
    final hasError = errorText != null && errorText.isNotEmpty;
    final helperText = widget.helperText;
    final hasHelper = helperText != null && helperText.isNotEmpty;
    final message = hasError ? errorText : (hasHelper ? helperText : null);
    final restLineColor = !widget.enabled
        ? colors.lineMid
        : (_isLarge ? colors.outlineHover : colors.lineDarkOutline);
    final focusLineColor =
        _isLarge && !_showsCaret ? colors.outlineFocus : colors.outlineHover;
    final lineColor = _focusNode.hasFocus ? focusLineColor : restLineColor;

    final hasLabelTrailing = widget.labelTrailing != null;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: widget.enabled ? _handleTap : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.label != null || hasLabelTrailing) ...[
            _buildLabel(metrics, typography, colors, hasError: hasError),
            SizedBox(height: metrics.labelGap),
          ],
          _buildValueRow(metrics, typography, colors),
          SizedBox(height: metrics.lineGap),
          Container(
            key: CoreUnderlineTextField.underlineKey,
            height: metrics.strokeWidth,
            color: hasError ? colors.statusError : lineColor,
          ),
          if (message != null)
            UnderlineFieldMessage(text: message, isError: hasError),
        ],
      ),
    );
  }

  Widget _buildLabel(
    UnderlineFieldMetrics metrics,
    AppTypographyExtension typography,
    AppColorsExtension colors, {
    required bool hasError,
  }) {
    final style =
        _isLarge ? typography.bodyMediumRegular : typography.bodySmallRegular;

    final labelTrailing = widget.labelTrailing;

    return Container(
      constraints: BoxConstraints(
        minHeight:
            metrics.labelRowHeightFor(hasTrailing: labelTrailing != null),
      ),
      child: Row(
        children: [
          Flexible(
            child: ExcludeSemantics(
              child: Text(
                widget.label ?? '',
                style: style.copyWith(
                  color: hasError
                      ? colors.textError
                      : (widget.enabled ? colors.textBody : colors.textDisable),
                ),
              ),
            ),
          ),
          if (labelTrailing != null) ...[
            const SizedBox(width: UnderlineFieldMetrics.labelTrailingGap),
            labelTrailing,
          ],
        ],
      ),
    );
  }

  Widget _buildValueRow(
    UnderlineFieldMetrics metrics,
    AppTypographyExtension typography,
    AppColorsExtension colors,
  ) {
    final style = _isLarge
        ? typography.headlineMediumSemiBold
        : typography.bodyLargeRegular;

    final affixColor = widget.enabled ? colors.textBody : colors.textDisable;
    final softStyle = style.copyWith(color: affixColor);
    final unitStyle =
        (_isLarge ? typography.bodyLargeRegular : typography.bodySmallRegular)
            .copyWith(color: affixColor);
    final prefixText = widget.prefixText;
    final suffixText = widget.suffixText;
    final unitText = widget.unitText;
    final inlineAccessory = widget.inlineAccessory;
    final trailing = widget.trailing;
    final input = _buildInput(metrics, style, colors);
    final hugsValue =
        suffixText != null || unitText != null || inlineAccessory != null;

    final valueGroup = Row(
      mainAxisSize: hugsValue ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        if (prefixText != null) ...[
          Text(prefixText, style: softStyle),
        ],
        if (hugsValue)
          Flexible(
            child: IntrinsicWidth(
              child: _WithoutCaretGap(
                keepsGap: _keepsCaretGap,
                child: input,
              ),
            ),
          )
        else
          Expanded(child: input),
        if (suffixText != null) Text(suffixText, style: softStyle),
        if (unitText != null) ...[
          SizedBox(width: metrics.unitGap),
          Text(unitText, style: unitStyle),
        ],
      ],
    );

    final valueWithAccessory = Row(
      mainAxisSize: hugsValue ? MainAxisSize.min : MainAxisSize.max,
      children: [
        if (hugsValue)
          Flexible(child: valueGroup)
        else
          Expanded(child: valueGroup),
        if (inlineAccessory != null) ...[
          const SizedBox(width: UnderlineFieldMetrics.inlineAccessoryGap),
          inlineAccessory,
        ],
      ],
    );

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: metrics.valueRowHeight),
      child: trailing != null && hugsValue && !_isMultiLine
          ? UnderlineFieldValueRow(
              value: valueWithAccessory,
              trailing: trailing,
              reservedWidth: _missingCaretWidth,
            )
          : Row(
              children: [
                Expanded(child: valueWithAccessory),
                if (trailing != null) trailing,
              ],
            ),
    );
  }

  Widget _buildInput(
    UnderlineFieldMetrics metrics,
    TextStyle style,
    AppColorsExtension colors,
  ) {
    final textHeight = MediaQuery.textScalerOf(context)
        .scale((style.fontSize ?? 0) * (style.height ?? 1));
    final rowHeight = math.max(metrics.valueRowHeight, textHeight);
    final fieldHeight = math.max(kMinInteractiveDimension, rowHeight);

    final textField = Semantics(
      label: widget.label,
      onTap: widget.enabled && widget.onTap != null ? _handleTap : null,
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        autofocus: widget.autofocus,
        minLines: 1,
        maxLines: widget.maxLines,
        inputFormatters: [
          ...?widget.inputFormatters,
          if (widget.maxLength != null)
            LengthLimitingTextInputFormatter(widget.maxLength),
        ],
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        onTap: widget.onTap,
        style: style.copyWith(
          color: widget.enabled ? colors.textHeadline : colors.textDisable,
        ),
        cursorColor: colors.outlineFocus,
        showCursor: widget.showCursor,
        cursorWidth: _showsCaret ? UnderlineFieldMetrics.caretWidth : 0,
        cursorHeight: metrics.caretHeight,
        decoration: InputDecoration(
          isCollapsed: true,
          contentPadding: EdgeInsets.symmetric(
            vertical: (fieldHeight - rowHeight) / 2,
          ),
          hintText: _isEmpty ? widget.hintText : null,
          hintStyle: style.copyWith(color: colors.textDisable),
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );

    // The text area is padded to 48px; the row is drawn without that padding.
    // One line knows its height, so an OverflowBox does it. Several lines do
    // not, so the padding is taken back off the measured height.
    if (_isMultiLine) {
      return _UnpaddedHeight(
        padding: (fieldHeight - rowHeight) / 2,
        child: textField,
      );
    }

    return SizedBox(
      height: rowHeight,
      child: OverflowBox(maxHeight: fieldHeight, child: textField),
    );
  }
}

class _UnpaddedHeight extends SingleChildRenderObjectWidget {
  const _UnpaddedHeight({required this.padding, required super.child});

  final double padding;

  @override
  _RenderUnpaddedHeight createRenderObject(BuildContext context) =>
      _RenderUnpaddedHeight(padding);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderUnpaddedHeight renderObject,
  ) {
    renderObject.padding = padding;
  }
}

class _RenderUnpaddedHeight extends RenderShiftedBox {
  _RenderUnpaddedHeight(this._padding) : super(null);

  double _padding;

  set padding(double value) {
    if (value == _padding) return;
    _padding = value;
    markNeedsLayout();
  }

  BoxConstraints _childConstraints(BoxConstraints constraints) =>
      constraints.copyWith(minHeight: 0, maxHeight: double.infinity);

  Size _unpadded(BoxConstraints constraints, Size childSize) =>
      constraints.constrain(
        Size(childSize.width, childSize.height - 2 * _padding),
      );

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(0, super.computeMinIntrinsicHeight(width) - 2 * _padding);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(0, super.computeMaxIntrinsicHeight(width) - 2 * _padding);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return _unpadded(
      constraints,
      child.getDryLayout(_childConstraints(constraints)),
    );
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final childBaseline = child?.getDryBaseline(
      _childConstraints(constraints),
      baseline,
    );
    return childBaseline == null ? null : childBaseline - _padding;
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_childConstraints(constraints), parentUsesSize: true);
    final parentData = child.parentData;
    if (parentData is BoxParentData) {
      parentData.offset = Offset(0, -_padding);
    }
    size = _unpadded(constraints, child.size);
  }
}

class _WithoutCaretGap extends SingleChildRenderObjectWidget {
  const _WithoutCaretGap({required this.keepsGap, required super.child});

  final bool keepsGap;

  @override
  _RenderWithoutCaretGap createRenderObject(BuildContext context) =>
      _RenderWithoutCaretGap(keepsGap: keepsGap);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderWithoutCaretGap renderObject,
  ) {
    renderObject.keepsGap = keepsGap;
  }
}

class _RenderWithoutCaretGap extends RenderShiftedBox {
  _RenderWithoutCaretGap({required bool keepsGap})
      : _keepsGap = keepsGap,
        super(null);

  bool _keepsGap;

  set keepsGap(bool value) {
    if (value == _keepsGap) return;
    _keepsGap = value;
    markNeedsLayout();
  }

  double get _caretGap {
    final child = this.child;
    final editable = child == null ? null : _editableIn(child);
    if (child == null || editable == null) return 0;
    // Flutter's RenderEditable always keeps 1px of empty room after the
    // text, even with no caret (`_kCaretGap` in rendering/editable.dart).
    // The CUJ 4 waste frames draw no room at rest, about 1px beside the
    // caret, and 1px after a selected value (`.tsel{padding:0 1px}`), so
    // the room is kept while the caret or a selection shows.
    if (_keepsGap) return 0;
    // It is dropped only when the text sets the width: a wider hint sets it
    // otherwise, and a hint has no such room.
    final width = child.getMaxIntrinsicWidth(double.infinity);
    final textWidth = editable.getMaxIntrinsicWidth(double.infinity);
    return width > textWidth ? 0 : UnderlineFieldMetrics.caretGap;
  }

  RenderEditable? _editableIn(RenderObject node) {
    RenderEditable? found;
    node.visitChildren((child) {
      found ??= child is RenderEditable ? child : _editableIn(child);
    });
    return found;
  }

  BoxConstraints _childConstraints(BoxConstraints constraints) {
    final gap = _caretGap;
    return constraints.copyWith(
      minWidth: constraints.minWidth + gap,
      maxWidth: constraints.maxWidth + gap,
    );
  }

  Size _withoutGap(BoxConstraints constraints, Size childSize) =>
      constraints.constrain(
        Size(childSize.width - _caretGap, childSize.height),
      );

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.max(0, super.computeMinIntrinsicWidth(height) - _caretGap);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      math.max(0, super.computeMaxIntrinsicWidth(height) - _caretGap);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return _withoutGap(
      constraints,
      child.getDryLayout(_childConstraints(constraints)),
    );
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) =>
      child?.getDryBaseline(_childConstraints(constraints), baseline);

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    // The room overflows this box, so a suffix, unit or accessory is
    // measured from where the text ends: "10%" as in the CUJ 4 waste frame.
    child.layout(_childConstraints(constraints), parentUsesSize: true);
    size = _withoutGap(constraints, child.size);
  }
}

class _MinTouchHeight extends SingleChildRenderObjectWidget {
  const _MinTouchHeight({required super.child});

  @override
  _RenderMinTouchHeight createRenderObject(BuildContext context) =>
      _RenderMinTouchHeight();
}

class _RenderMinTouchHeight extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (size.contains(position)) {
      return super.hitTest(result, position: position);
    }
    final reach = math.max(0.0, (kMinInteractiveDimension - size.height) / 2);
    final isInReach = position.dx >= 0 &&
        position.dx <= size.width &&
        position.dy >= -reach &&
        position.dy <= size.height + reach;
    if (!isInReach || _isTakenByAnEarlierSibling(position)) return false;
    final lastRow = math.max(0.0, size.height - 0.5);
    final onField = Offset(position.dx, position.dy.clamp(0.0, lastRow));
    if (!hitTestChildren(result, position: onField)) return false;
    result.add(BoxHitTestEntry(this, onField));
    return true;
  }

  bool _isTakenByAnEarlierSibling(Offset position) {
    final data = parentData;
    if (data is! ContainerBoxParentData<RenderBox>) return false;
    final inParent = position + data.offset;
    var sibling = data.previousSibling;
    while (sibling != null) {
      final siblingData = sibling.parentData;
      if (siblingData is! ContainerBoxParentData<RenderBox>) return false;
      final isTaken = sibling.hitTest(
            BoxHitTestResult(),
            position: inParent - siblingData.offset,
          ) &&
          !(sibling is _RenderMinTouchHeight &&
              _gapTo(data.offset & size, inParent) <
                  _gapTo(siblingData.offset & sibling.size, inParent));
      if (isTaken) return true;
      sibling = siblingData.previousSibling;
    }
    return false;
  }

  double _gapTo(Rect rect, Offset point) =>
      math.max(0.0, math.max(rect.top - point.dy, point.dy - rect.bottom));
}
