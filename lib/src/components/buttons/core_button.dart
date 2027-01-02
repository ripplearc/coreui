import 'package:flutter/material.dart';
import 'package:ripplearc_coreui/ripplearc_coreui.dart';

import 'parts/side_by_side_buttons.dart';

/// Defines the size of the button.
enum CoreButtonSize {
  /// At least 48px high.
  large,

  /// At least 40px high.
  medium,

  /// At least 36px high.
  small,
}

/// Determines the presentation style of the button.
enum CoreButtonVariant {
  /// Default button style with a solid background.
  primary,

  /// Button with a white background and border.
  secondary,

  /// Button styled for social media actions.
  social,
}

/// A customizable button widget that supports flexible content.
///
/// Either [label] or [child] must be provided. A [child] also needs a
/// [label] or a [semanticsLabel] for the screen reader.
class CoreButton extends StatefulWidget {
  /// Text on the button. A label too long for one line wraps between words and
  /// never ends in an ellipsis. The button grows taller when the lines need
  /// more than its usual height. Only a single word wider than the space for
  /// the label breaks inside. Not drawn when [child] is set, but still the
  /// name a screen reader reads unless [semanticsLabel] is set. Null needs a
  /// [child].
  final String? label;

  /// Content drawn in place of [label], for anything a plain string cannot
  /// show. The button does not style it. Null draws [label].
  final Widget? child;

  /// Called on tap. When null the button is disabled.
  final VoidCallback? onPressed;

  /// Drawn height of the button, at least 48, 40 or 36 px. Defaults to
  /// [CoreButtonSize.large]. A medium or small button still takes a 48 px
  /// tap box. A [CoreButtonVariant.social] button has no minimum height and
  /// must be large, or the build throws.
  final CoreButtonSize size;

  /// Look of the button. Defaults to [CoreButtonVariant.primary].
  final CoreButtonVariant variant;

  /// Icon beside the label, before it unless [trailing] is true. A
  /// [CoreButtonVariant.social] button pins it to the left edge. Null draws
  /// no icon.
  final CoreIconWidget? icon;

  /// Draws the disabled look and ignores taps, even when [onPressed] is set.
  /// Defaults to `false`.
  final bool isDisabled;

  /// Fills the parent's width when true (the default); otherwise the button
  /// is as wide as its content.
  final bool fullWidth;

  /// Corner radius in px. Defaults to 40, which rounds every size into a
  /// pill.
  final double borderRadius;

  /// Centres the content when true (the default); otherwise it starts at the
  /// start edge. Ignored by [CoreButtonVariant.social].
  final bool centerAlign;

  /// Defaults to `false`. With [centerAlign] and an [icon], the icon goes to
  /// its edge, the label stays centred, and an empty 24 px box holds the other
  /// end. With [centerAlign] and no [icon], the label goes to the start edge,
  /// or to the end edge with [trailing]. Without [centerAlign], the icon
  /// touches the label, and with [trailing] the content starts 24 px further
  /// in. Ignored by [CoreButtonVariant.social].
  final bool spaceOut;

  /// Puts [icon] after the label instead of before it. Defaults to `false`.
  /// Ignored by [CoreButtonVariant.social].
  final bool trailing;

  /// Focuses the button when it first builds. Defaults to `false`.
  final bool autofocus;

  /// Focus node for the button. When null the button makes and disposes
  /// its own.
  final FocusNode? focusNode;

  /// Shadows under the button; null draws none. An enabled
  /// [CoreButtonVariant.secondary] button gets a solid fill when this is not
  /// null, even an empty list; when null, or when disabled, its fill is
  /// transparent.
  final List<BoxShadow>? shadows;

  /// Screen-reader label. When null the reader announces [label]. The
  /// reader never reads [child], so a button with a [child] needs a
  /// non-empty [label] or this; without either, the constructor fails an
  /// assert in debug builds. A [semanticsLabel] that is empty or only
  /// whitespace also fails an assert, with or without a [child]: the reader
  /// would announce nothing.
  final String? semanticsLabel;

  /// Screen-reader hint announced after the label — what a tap does
  /// (`'Edits the rate'`). Pass a localised string; `null` announces none.
  final String? semanticsHint;

  /// Overrides the border colour the [variant] resolves for every state.
  /// `null` keeps the variant's own pressed / focused / resting colours.
  final Color? borderColor;

  /// Overrides the border width the [variant] resolves (`0` for
  /// [CoreButtonVariant.primary], `1` for [CoreButtonVariant.social], `2`
  /// for [CoreButtonVariant.secondary]). Pass
  /// [hairlineBorderWidth] for a chip-style 1 px edge.
  final double? borderWidth;

  /// A 1 px [borderWidth] — the hairline the chips and the display area's
  /// dependent-key pills draw (Figma Dependent Key Chip).
  static const double hairlineBorderWidth = CoreStrokes.hairline;

  /// Width of the focus ring a focused [CoreButtonVariant.primary] or
  /// [CoreButtonVariant.secondary] button draws.
  static const double focusRingWidth = 3;

  /// How far the outer edge of the focus ring sits outside the button. The
  /// 2 px between the button and the ring stay transparent (Figma Focus ring).
  static const double focusRingOffset = 5;

  /// Key of the button's fill and border, for widget-test finders.
  static const Key fillKey = Key('core_button_fill');

  /// Creates a button. Either [label] or [child] must be set, and a [child]
  /// needs a non-empty [label] or [semanticsLabel].
  const CoreButton({
    super.key,
    this.label,
    this.child,
    this.onPressed,
    this.size = CoreButtonSize.large,
    this.variant = CoreButtonVariant.primary,
    this.icon,
    this.isDisabled = false,
    this.fullWidth = true,
    this.borderRadius = CoreSpacing.space10,
    this.spaceOut = false,
    this.trailing = false,
    this.centerAlign = true,
    this.focusNode,
    this.autofocus = false,
    this.shadows,
    this.semanticsLabel,
    this.semanticsHint,
    this.borderColor,
    this.borderWidth,
  })  : assert(
          label != null || child != null,
          'Either label or child must be provided',
        ),
        assert(
          child == null ||
              (label != null && label != '') ||
              (semanticsLabel != null && semanticsLabel != ''),
          'A CoreButton with a child needs a label or a semanticsLabel, '
          'because a screen reader does not read the child',
        );

  @override
  State<CoreButton> createState() => _CoreButtonState();
}

class _CoreButtonState extends State<CoreButton> {
  bool isPressed = false;
  bool isFocused = false;

  late FocusNode _focusNode;
  late final bool _isExternalFocusNode;

  double get _height {
    switch (widget.size) {
      case CoreButtonSize.large:
        return CoreSpacing.space12;
      case CoreButtonSize.medium:
        return CoreSpacing.space10;
      case CoreButtonSize.small:
        return CoreSpacing.space9;
    }
  }

  EdgeInsets get _padding {
    if (ButtonLabelFit.maybeOf(context) != null) {
      return const EdgeInsets.symmetric(
        horizontal: ButtonLabelFit.sidePadding,
      );
    }
    switch (widget.size) {
      case CoreButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: CoreSpacing.space5);
      case CoreButtonSize.medium:
        return const EdgeInsets.symmetric(horizontal: CoreSpacing.space5);
      case CoreButtonSize.small:
        return const EdgeInsets.symmetric(horizontal: CoreSpacing.space4);
    }
  }

  double get _defaultBorderWidth {
    switch (widget.variant) {
      case CoreButtonVariant.primary:
        return 0;
      case CoreButtonVariant.secondary:
        return 2;
      case CoreButtonVariant.social:
        return CoreButton.hairlineBorderWidth;
    }
  }

  Color _getBackgroundColor({
    required bool isEnabled,
    required CoreButtonVariant variant,
    required AppColorsExtension colors,
    required bool isDark,
  }) {
    if (!isEnabled) {
      switch (variant) {
        case CoreButtonVariant.primary:
          return colors.buttonDisable;
        case CoreButtonVariant.secondary:
        case CoreButtonVariant.social:
          return colors.transparent;
      }
    }
    switch (variant) {
      case CoreButtonVariant.primary:
        return isPressed ? colors.buttonPress : colors.buttonSurface;
      case CoreButtonVariant.secondary:
        if (widget.shadows == null) return colors.transparent;
        return isDark ? colors.backgroundGrayLight : colors.buttonInverse;
      case CoreButtonVariant.social:
        if (isPressed) return colors.backgroundGrayMid;
        return isDark ? colors.backgroundGrayLight : colors.buttonInverse;
    }
  }

  Color _getBorderColor(
    bool isEnabled,
    CoreButtonVariant variant,
    AppColorsExtension colors,
  ) {
    if (!isEnabled) {
      return variant == CoreButtonVariant.social
          ? colors.lineMid
          : colors.buttonDisable;
    }
    switch (variant) {
      case CoreButtonVariant.primary:
      case CoreButtonVariant.secondary:
        return isPressed ? colors.buttonPress : colors.buttonSurface;
      case CoreButtonVariant.social:
        return isFocused && !isPressed
            ? colors.lineDarkOutline
            : colors.lineMid;
    }
  }

  Color _getContentColor({
    required bool isEnabled,
    required CoreButtonVariant variant,
    required AppColorsExtension colors,
  }) {
    if (!isEnabled) {
      return variant == CoreButtonVariant.primary
          ? colors.textBody
          : colors.textDisable;
    }
    switch (variant) {
      case CoreButtonVariant.primary:
        return colors.textInverse;
      case CoreButtonVariant.secondary:
        return isPressed ? colors.buttonPress : colors.buttonSurface;
      case CoreButtonVariant.social:
        return colors.textHeadline;
    }
  }

  Widget _buildLabel(bool isEnabled, AppColorsExtension colors) {
    final child = widget.child;
    if (child != null) return child;

    final typography = Theme.of(context).coreTypography;
    final label = widget.label;
    final style = coreButtonLabelStyle(
      typography,
      size: widget.size,
      variant: widget.variant,
    );
    final isCentered =
        widget.centerAlign || widget.variant == CoreButtonVariant.social;

    final text = Text(
      label ?? '',
      textAlign: isCentered ? TextAlign.center : TextAlign.start,
      // As wide as its longest line, so the icon stays close to a wrapped
      // label.
      textWidthBasis: TextWidthBasis.longestLine,
      style: style.copyWith(
        color: _getContentColor(
          isEnabled: isEnabled,
          variant: widget.variant,
          colors: colors,
        ),
      ),
    );
    final fit = ButtonLabelFit.maybeOf(context);
    return fit == null ? text : FittedButtonLabel(fit: fit, child: text);
  }

  Widget _buildContentRow() {
    final colors = Theme.of(context).coreColors;
    final isEnabled = !widget.isDisabled && widget.onPressed != null;

    final labelWidget = _buildLabel(isEnabled, colors);
    final icon = widget.icon;

    if (widget.variant == CoreButtonVariant.social) {
      const logoWithGap = CoreSpacing.space6 + CoreSpacing.space2;
      final content = Stack(
        alignment: Alignment.center,
        children: [
          if (icon != null)
            Align(
              alignment: Alignment.centerLeft,
              heightFactor: 1,
              child: icon,
            ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: icon == null ? 0 : logoWithGap,
            ),
            child: labelWidget,
          ),
        ],
      );
      return widget.fullWidth ? content : IntrinsicWidth(child: content);
    }

    return Row(
      mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: (widget.centerAlign && !widget.spaceOut)
          ? MainAxisAlignment.center
          : (widget.centerAlign && widget.spaceOut)
              ? MainAxisAlignment.spaceBetween
              : MainAxisAlignment.start,
      children: [
        if (!widget.trailing && icon != null) icon,
        if (!widget.trailing && icon != null && !widget.spaceOut)
          const SizedBox(width: CoreSpacing.space2),
        if (widget.trailing && widget.spaceOut)
          const SizedBox(width: CoreSpacing.space6, height: CoreSpacing.space6),
        Flexible(
          fit: FlexFit.loose,
          child: labelWidget,
        ),
        if (widget.trailing && icon != null && !widget.spaceOut)
          const SizedBox(width: CoreSpacing.space2),
        if (widget.trailing && icon != null) icon,
        if (!widget.trailing && widget.spaceOut)
          const SizedBox(width: CoreSpacing.space6, height: CoreSpacing.space6),
      ],
    );
  }

  @override
  void initState() {
    super.initState();
    _isExternalFocusNode = widget.focusNode != null;
    _focusNode = widget.focusNode ?? FocusNode();

    isFocused = widget.autofocus;

    _focusNode.addListener(() {
      setState(() {
        isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    if (!_isExternalFocusNode) {
      _focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Here, not in the constructor: a const constructor's assert can't call
    // trim().
    assert(
      widget.semanticsLabel?.trim().isNotEmpty ?? true,
      'CoreButton.semanticsLabel is empty or only whitespace',
    );
    assert(
      widget.child == null ||
          (widget.semanticsLabel ?? widget.label ?? '').trim().isNotEmpty,
      'A CoreButton with a child needs a label or a semanticsLabel that is '
      'not only whitespace, because a screen reader does not read the child',
    );
    if (widget.variant == CoreButtonVariant.social &&
        widget.size != CoreButtonSize.large) {
      throw ArgumentError('Social button variant must be large size');
    }

    final isEnabled = !widget.isDisabled && widget.onPressed != null;
    final colors = Theme.of(context).coreColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final buttonBody = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        boxShadow: widget.shadows,
      ),
      child: Material(
        color: colors.transparent,
        child: Container(
          width: widget.fullWidth ? double.infinity : null,
          constraints: BoxConstraints(
            minHeight: widget.variant == CoreButtonVariant.social ? 0 : _height,
          ),
          child: DecoratedBox(
            key: CoreButton.fillKey,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              color: _getBackgroundColor(
                isEnabled: isEnabled,
                variant: widget.variant,
                colors: colors,
                isDark: isDark,
              ),
              border: Border.all(
                color: widget.borderColor ??
                    _getBorderColor(isEnabled, widget.variant, colors),
                width: widget.borderWidth ?? _defaultBorderWidth,
              ),
            ),
            child: Padding(
              padding: widget.variant == CoreButtonVariant.social
                  ? const EdgeInsets.symmetric(
                      vertical: CoreSpacing.space3,
                      horizontal: CoreSpacing.space5,
                    )
                  : _padding,
              child: Center(
                widthFactor: widget.fullWidth ? null : 1.0,
                heightFactor: 1.0,
                child: _buildContentRow(),
              ),
            ),
          ),
        ),
      ),
    );

    final showFocusRing = isFocused &&
        isEnabled &&
        (widget.variant == CoreButtonVariant.primary ||
            widget.variant == CoreButtonVariant.secondary);
    final buttonWithFocusRing = Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        buttonBody,
        if (showFocusRing)
          Positioned.fill(
            left: -CoreButton.focusRingOffset,
            top: -CoreButton.focusRingOffset,
            right: -CoreButton.focusRingOffset,
            bottom: -CoreButton.focusRingOffset,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    widget.borderRadius + CoreButton.focusRingOffset,
                  ),
                  border: Border.all(
                    color: colors.outlineFocus,
                    width: CoreButton.focusRingWidth,
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    return Semantics(
      label: widget.semanticsLabel ?? widget.label,
      hint: widget.semanticsHint,
      button: true,
      enabled: isEnabled,
      onTap: isEnabled ? widget.onPressed : null,
      // Exclude semantics from children to ensure the button is treated as a
      // single interactive unit with a clean label, preventing icons or
      // formatted text fragments from being read individually.
      excludeSemantics: true,
      child: Focus(
        focusNode: _focusNode,
        autofocus: widget.autofocus,
        onFocusChange: (focused) => setState(() => isFocused = focused),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: isEnabled ? widget.onPressed : null,
          onTapDown: isEnabled ? (_) => setState(() => isPressed = true) : null,
          onTapUp: isEnabled ? (_) => setState(() => isPressed = false) : null,
          onTapCancel:
              isEnabled ? () => setState(() => isPressed = false) : null,
          child: widget.size == CoreButtonSize.large
              ? buttonWithFocusRing
              : ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: CoreSpacing.space12,
                    minHeight: CoreSpacing.space12,
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: buttonWithFocusRing,
                  ),
                ),
        ),
      ),
    );
  }
}
