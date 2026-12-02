import 'package:flutter/material.dart';

import '../../../ripplearc_coreui.dart';
import 'core_chip_theme.dart';

/// The size variant of a [CoreChip].
///
/// [small] and [medium] share the same visual appearance (light grey
/// background). [large] is the Figma Suggestion Strip Chip: 48 high on a
/// white/inverse background with a `lineMid` outline. [mini] is the large
/// chip's secondary form: the same surface and outline at the medium height.
/// No size has a shadow.
enum CoreChipSize {
  /// Small size variant.
  small,

  /// Medium size variant.
  medium,

  /// Large size variant.
  large,

  /// The large chip's secondary form: its page-background surface and
  /// `lineMid` outline at the medium chip's padding, no shadow, and a
  /// semibold value instead of the heavy unit. The value-only chips on the
  /// conversions row of a two-row [CoreSuggestionArea] (calculator prototype
  /// `sc-mini`), which read as a quieter echo of the full-size row above.
  mini,
}

/// The outline style of a [CoreChip].
enum CoreChipOutline {
  /// A solid 1px border resolved by [CoreChipTheme.borderColor].
  solid,

  /// A dashed `outlineFocus` outline over the chip's usual fill — the look of
  /// a tentative offer, such as a bind suggestion in [CoreSuggestionArea] that
  /// relabels an existing value instead of adding one. Painted by
  /// [CoreDashedBorderDecoration].
  dashed,

  /// A solid `lineHighlight` outline at twice the border width — the look of
  /// a deterministic suggestion in [CoreSuggestionArea], the rule that fired
  /// from the named dimensions on screen (Figma Suggestion Strip Chip,
  /// `Deterministic`). The padding gives the extra width back so the chip
  /// measures the same as a solid one.
  highlight,
}

/// A selectable chip that supports three sizes, an optional leading icon,
/// a persistent close (×) button, and animated visual feedback for default,
/// pressed, and selected states.
///
/// ## Sizes
/// [CoreChipSize.small] and [CoreChipSize.medium] share the same visual.
/// [CoreChipSize.large] uses a white surface, 48 high, and
/// [CoreChipSize.mini] keeps that surface at the medium height. No size has
/// a shadow. Text styles are resolved per size by [CoreChipTheme].
///
/// ## Outline
/// [CoreChipOutline.dashed] swaps the solid border for a dashed offer outline
/// while keeping every size, state and animation the same.
///
/// ## State ownership
/// The caller owns **selection** via [selected] ([ValueNotifier<bool>]).
/// The ephemeral pressed state is managed internally.
///
/// ## Example
/// ```dart
/// final isSelected = ValueNotifier<bool>(false);
///
/// CoreChip(
///   label: 'Filter',
///   selected: isSelected,
///   size: CoreChipSize.medium,
///   icon: CoreIcons.check,
///   onTap: () => debugPrint('toggled'),
///   onRemove: () => debugPrint('removed'),
/// )
/// ```
class CoreChip extends StatefulWidget {
  /// Key of the chip's outlined surface, for widget-test finders.
  static const Key surfaceKey = Key('core_chip_surface');

  /// Key of the focus ring drawn around the close (×) icon.
  static const Key closeFocusRingKey = Key('core_chip_close_focus_ring');

  /// Creates a selectable chip. At least one of [label], [value] or [unit]
  /// must be set.
  const CoreChip({
    super.key,
    this.label,
    this.value,
    this.unit,
    required this.selected,
    this.size = CoreChipSize.medium,
    this.icon,
    this.onTap,
    this.onRemove,
    this.withCloseIcon = false,
    this.isSmartChip = false,
    this.outline = CoreChipOutline.solid,
    this.semanticsLabel,
    this.removeSemanticsLabel,
    this.focusNode,
    this.autofocus = false,
  }) : assert(
          label != null || value != null || unit != null,
          'At least one of label, value, or unit must be provided.',
        );

  /// An optional focus node to use as the focus node for this widget.
  final FocusNode? focusNode;

  /// True if this widget will be selected as the initial focus when no other
  /// node in its scope is currently focused.
  final bool autofocus;

  /// Whether this chip acts as a "smart chip" (briefly highlights on tap instead of toggling selection).
  final bool isSmartChip;

  /// The outline style. Defaults to [CoreChipOutline.solid].
  final CoreChipOutline outline;

  /// Overrides the label announced by screen readers.
  ///
  /// Defaults to [label], [value] and [unit] joined with spaces. Pass a
  /// localised string when the visible text does not read well aloud
  /// (`'12.57yd²'` → "Convert to 12.57 square yards").
  final String? semanticsLabel;

  /// The primary text displayed on the chip.
  final String? label;

  /// Optional secondary text displayed after [label], styled in a darker color.
  final String? value;

  /// Optional unit displayed after [value], styled in heavy weight.
  final String? unit;

  /// Controls and reflects the selected state of the chip.
  ///
  /// The chip toggles this value on tap and notifies [onTap] afterwards.
  final ValueNotifier<bool> selected;

  /// The size variant of the chip. Defaults to [CoreChipSize.medium].
  final CoreChipSize size;

  /// Optional leading icon displayed before the label.
  final CoreIconData? icon;

  /// Called after the chip is tapped and [selected] has been toggled.
  final VoidCallback? onTap;

  /// Called when the user taps the close (×) icon.
  ///
  /// The caller is responsible for removing the chip from the widget tree.
  ///
  /// In a parent that forces a width, a closable chip keeps its own width at
  /// the start edge.
  final VoidCallback? onRemove;

  /// Draws the close (×) button after the text. It shows only when
  /// [onRemove] is also set. Defaults to false.
  final bool withCloseIcon;

  /// Overrides the label screen readers announce for the close (×) button.
  ///
  /// Defaults to "Remove" and the chip's text. Pass a localised string.
  final String? removeSemanticsLabel;

  @override
  State<CoreChip> createState() => _CoreChipState();
}

class _CoreChipState extends State<CoreChip> {
  final ValueNotifier<bool> _pressed = ValueNotifier(false);
  final ValueNotifier<bool> _highlighted = ValueNotifier(false);
  FocusNode? _ownFocusNode;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());
  final ValueNotifier<bool> _focused = ValueNotifier(false);
  bool _isCloseFocused = false;

  void _handleTap() {
    widget.onTap?.call();

    if (widget.isSmartChip) {
      _highlighted.value = true;
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) {
          _highlighted.value = false;
        }
      });
    } else {
      widget.selected.value = !widget.selected.value;
    }
  }

  void _handleFocusChange() {
    _focused.value = _focusNode.hasFocus;
  }

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
    _focused.value = _focusNode.hasFocus;
  }

  @override
  void didUpdateWidget(CoreChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      // Move the listener to the new node. The chip's own node is kept until
      // dispose, so it is never disposed while the InkWell still holds it.
      (oldWidget.focusNode ?? _ownFocusNode)
          ?.removeListener(_handleFocusChange);
      _focusNode.addListener(_handleFocusChange);
      _focused.value = _focusNode.hasFocus;
    }
    // The × leaves the tree without calling onFocusChange(false), so the
    // ring would come back with it.
    if (!_hasCloseIcon) _isCloseFocused = false;
  }

  @override
  void dispose() {
    _pressed.dispose();
    _highlighted.dispose();
    _focusNode.removeListener(_handleFocusChange);
    _ownFocusNode?.dispose();
    _focused.dispose();
    super.dispose();
  }

  bool get _hasCloseIcon => widget.withCloseIcon && widget.onRemove != null;

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);
    final chipRadius = BorderRadius.circular(CoreSpacing.space6);
    final chip = ValueListenableBuilder<bool>(
      valueListenable: widget.selected,
      builder: (context, isSelected, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: _pressed,
          builder: (context, isPressed, __) {
            return ValueListenableBuilder<bool>(
              valueListenable: _highlighted,
              builder: (context, isHighlighted, __) {
                return ValueListenableBuilder<bool>(
                  valueListenable: _focused,
                  builder: (context, isFocused, ___) {
                    final activeFocused = isFocused || isHighlighted;
                    return Semantics(
                        label: widget.semanticsLabel ??
                            [widget.label, widget.value, widget.unit]
                                .where((e) => e != null)
                                .join(' '),
                        button: true,
                        container: true,
                        selected: isSelected,
                        child: Material(
                            color: colors.transparent,
                            child: InkWell(
                              splashFactory: NoSplash.splashFactory,
                              overlayColor: WidgetStateProperty.all(
                                colors.transparent,
                              ),
                              focusNode: _focusNode,
                              autofocus: widget.autofocus,
                              onHighlightChanged: (value) =>
                                  _pressed.value = value,
                              borderRadius: chipRadius,
                              onTap: _handleTap,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: CoreSpacing.space2,
                                ),
                                child: AnimatedContainer(
                                  key: CoreChip.surfaceKey,
                                  duration: CoreChipTheme.animationDuration,
                                  foregroundDecoration:
                                      CoreChipTheme.dashedOutline(
                                    outline: widget.outline,
                                    isFocused: activeFocused,
                                    colors: colors,
                                  ),
                                  padding: CoreChipTheme.padding(widget.size) -
                                      EdgeInsetsDirectional.all(
                                        CoreChipTheme.borderWidthFor(
                                              isFocused: activeFocused,
                                              outline: widget.outline,
                                            ) -
                                            CoreChipTheme.borderWidth,
                                      ),
                                  decoration: BoxDecoration(
                                    color: CoreChipTheme.background(
                                      size: widget.size,
                                      isSelected: isSelected,
                                      isPressed: isPressed,
                                      isFocused: activeFocused,
                                      colors: colors,
                                      outline: widget.outline,
                                    ),
                                    borderRadius: chipRadius,
                                    border: Border.fromBorderSide(
                                      BorderSide(
                                        color: CoreChipTheme.borderColor(
                                          size: widget.size,
                                          isSelected: isSelected,
                                          isPressed: isPressed,
                                          isFocused: activeFocused,
                                          colors: colors,
                                          outline: widget.outline,
                                        ),
                                        width: CoreChipTheme.borderWidthFor(
                                          isFocused: activeFocused,
                                          outline: widget.outline,
                                        ),
                                      ),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (widget.icon case final icon?) ...[
                                        CoreIconWidget(
                                          icon: icon,
                                          size: CoreSpacing.space5,
                                          color: colors.outlineFocus,
                                        ),
                                        const SizedBox(
                                            width: CoreSpacing.space2),
                                      ],
                                      Flexible(
                                        child: Padding(
                                          padding: EdgeInsetsDirectional.only(
                                            end: _hasCloseIcon
                                                ? CoreSpacing.space2
                                                : 0,
                                          ),
                                          child: ExcludeSemantics(
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                if (widget.label
                                                    case final label?)
                                                  Flexible(
                                                    child: Text(
                                                      label,
                                                      style: CoreChipTheme
                                                          .labelStyle(
                                                        size: widget.size,
                                                        typography: typography,
                                                        colors: colors,
                                                        outline: widget.outline,
                                                      ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                if (widget.label != null &&
                                                    (widget.value != null ||
                                                        widget.unit != null))
                                                  SizedBox(
                                                      width: CoreChipTheme
                                                          .labelGap(
                                                              widget.size)),
                                                if (widget.value
                                                    case final value?)
                                                  Flexible(
                                                    child: Text(
                                                      value,
                                                      style: CoreChipTheme
                                                          .valueStyle(
                                                        size: widget.size,
                                                        typography: typography,
                                                        colors: colors,
                                                        outline: widget.outline,
                                                      ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                if (widget.unit
                                                    case final unit?)
                                                  Flexible(
                                                    child: Text(
                                                      unit,
                                                      style: CoreChipTheme
                                                          .unitStyle(
                                                        size: widget.size,
                                                        typography: typography,
                                                        colors: colors,
                                                        outline: widget.outline,
                                                      ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                      if (_hasCloseIcon)
                                        DecoratedBox(
                                          key: CoreChip.closeFocusRingKey,
                                          position:
                                              DecorationPosition.foreground,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: _isCloseFocused
                                                ? Border.all(
                                                    color: colors.outlineFocus,
                                                    width: CoreChipTheme
                                                        .borderWidthFor(
                                                      isFocused: true,
                                                    ),
                                                    strokeAlign: BorderSide
                                                        .strokeAlignOutside,
                                                  )
                                                : null,
                                          ),
                                          child: CoreIconWidget(
                                            icon: CoreIcons.close,
                                            size: CoreSpacing.space5,
                                            color: colors.iconGrayMid,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            )));
                  },
                );
              },
            );
          },
        );
      },
    );
    if (!_hasCloseIcon) return chip;
    // The × gets a 48 dp tap target of its own at the chip's end. It
    // overlaps the end of the text, as the date chip's × does, so the chip
    // keeps its size. Pressing it shows the chip's pressed look. Focusing it
    // draws a ring around the × and leaves the chip border at rest, so Tab
    // on the chip and Tab on the × look different. A small chip is under
    // 48 dp high, so the Stack is at least 48 dp high with the chip centred.
    final closable = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: CoreSpacing.space12),
      child: Stack(
        alignment: AlignmentDirectional.center,
        children: [
          chip,
          PositionedDirectional(
            top: 0,
            bottom: 0,
            end: 0,
            width: CoreSpacing.space12,
            child: Semantics(
              button: true,
              label: widget.removeSemanticsLabel ??
                  'Remove ${[
                    widget.label,
                    widget.value,
                    widget.unit,
                  ].where((e) => e != null).join(' ')}',
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  key: const Key('close_icon'),
                  onTap: widget.onRemove,
                  onHighlightChanged: (value) => _pressed.value = value,
                  onFocusChange: (value) =>
                      setState(() => _isCloseFocused = value),
                  splashFactory: NoSplash.splashFactory,
                  overlayColor: WidgetStateProperty.all(colors.transparent),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    // A parent that forces a wider box (an Expanded) would stretch the
    // Stack and move the target off the × to the far end. The Align keeps
    // the Stack the chip's size, at the start like a Row child.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: closable,
    );
  }
}
