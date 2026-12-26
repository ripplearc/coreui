import 'package:flutter/material.dart';

import '../../../ripplearc_coreui.dart';
import 'core_chip_theme.dart';

/// A non-toggleable input chip that displays a text token with a remove button.
///
/// Unlike [CoreChip], [CoreInputChip] carries no selection state. It represents
/// a committed token (e.g. an email address or tag) that the user can remove by
/// tapping the close (×) button. The remove button meets the 48 dp minimum
/// tap-target requirement.
///
/// Holding the × (or the whole chip with [removeOnChipTap]) shows the library
/// Press look: a `pageBackground` fill with a 1 px `lineDarkOutline` border.
/// Keyboard focus on it draws a `lineHighlight` border at the chip family's
/// focus width (Figma "Tags With Remove", Press and Highlight). Both looks end
/// when [onRemove] becomes null or [removeOnChipTap] changes.
///
/// ## Example
/// ```dart
/// CoreInputChip(
///   label: 'alice@example.com',
///   onRemove: () => setState(() => emails.remove('alice@example.com')),
/// )
/// ```
class CoreInputChip extends StatefulWidget {
  /// Creates a token chip; it shows the close (×) button only when
  /// [onRemove] is set.
  const CoreInputChip({
    super.key,
    required this.label,
    this.onRemove,
    this.removeSemanticLabel,
    this.removeOnChipTap = false,
  });

  /// The text token displayed inside the chip.
  final String label;

  /// Called when the user taps the close (×) button.
  ///
  /// When null, the remove button is not rendered and the chip becomes
  /// display-only (e.g. a locked token in a viewer role).
  final VoidCallback? onRemove;

  /// When true, tapping anywhere on the chip invokes [onRemove], and the
  /// whole chip is exposed as a single semantic button labeled with
  /// [removeSemanticLabel]. The close (×) icon stays visible as the removal
  /// affordance but is no longer a separate tap target.
  ///
  /// For chips whose entire pill clears a value on tap — e.g.
  /// [CoreDateFilterChip]'s active pill. Has no effect while [onRemove] is
  /// null.
  final bool removeOnChipTap;

  /// Semantic label for the remove button.
  ///
  /// Callers should pass a localized string. When null, empty or only
  /// whitespace, defaults to `'Remove $label'` in English — a blank string
  /// would otherwise produce a silent screen-reader announcement for the
  /// remove button.
  ///
  /// Include the chip's [label] in the string (e.g. via a parameterized
  /// translation such as `'Remove {label}'`); a generic label like 'Remove'
  /// makes every chip in a list announce identically to screen readers.
  final String? removeSemanticLabel;

  /// Key used for the close (×) affordance inside the chip.
  ///
  /// Use this in tests to locate it:
  /// `find.byKey(CoreInputChip.removeButtonKey)`. In the default mode the
  /// keyed subtree is the remove button's tap target; with
  /// [removeOnChipTap] the whole chip is the tap target and the key marks
  /// the decorative icon.
  static const Key removeButtonKey = Key('core_input_chip_remove_button');

  /// Finds the chip's fill: `chipGrey` at rest, the library Press look while
  /// the × or the whole chip is held, and a `lineHighlight` border while it
  /// has keyboard focus.
  static const Key fillKey = Key('core_input_chip_fill');

  @override
  State<CoreInputChip> createState() => _CoreInputChipState();
}

class _CoreInputChipState extends State<CoreInputChip> {
  bool _isPressed = false;
  bool _isFocused = false;

  void _setPressed(bool isPressed) => setState(() => _isPressed = isPressed);

  void _setFocused(bool isFocused) => setState(() => _isFocused = isFocused);

  @override
  void didUpdateWidget(CoreInputChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The tap target leaves the tree when the × goes away or the mode
    // switches, without reporting the end of its press or focus.
    final tapTargetRemoved = widget.onRemove == null ||
        widget.removeOnChipTap != oldWidget.removeOnChipTap;
    if (tapTargetRemoved) {
      _isPressed = false;
      _isFocused = false;
    }
  }

  BorderSide _borderFor(AppColorsExtension colors) {
    if (_isPressed) {
      return BorderSide(
        color: colors.lineDarkOutline,
        width: CoreStrokes.hairline,
      );
    }
    if (_isFocused) {
      return BorderSide(
        color: colors.lineHighlight,
        width: CoreChipTheme.borderWidthFor(isFocused: true),
      );
    }
    return BorderSide.none;
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColorsExtension.of(context);
    final typography = AppTypographyExtension.of(context);
    final label = widget.label;
    final removeLabel = widget.removeSemanticLabel;
    final effectiveRemoveLabel =
        removeLabel == null || removeLabel.trim().isEmpty
            ? 'Remove $label'
            : removeLabel;
    final remove = widget.onRemove;
    final wholeChipRemoves = widget.removeOnChipTap && remove != null;
    final chipRadius = BorderRadius.circular(CoreSpacing.space6);

    // The look of each state is the fill and border below, so the InkWell
    // draws no ink of its own.
    Widget tapTarget({Key? key, required Widget child}) => InkWell(
          key: key,
          onTap: remove,
          onHighlightChanged: _setPressed,
          onFocusChange: _setFocused,
          borderRadius: chipRadius,
          splashFactory: NoSplash.splashFactory,
          overlayColor: WidgetStatePropertyAll(colors.transparent),
          child: child,
        );

    final removeIcon = ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: CoreSpacing.space12,
        minHeight: CoreSpacing.space12,
      ),
      // Width and height factor 1: a plain Center would grow to a parent
      // with room to spare, and the chip with it.
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: CoreIconWidget(
          icon: CoreIcons.close,
          color: colors.iconGrayMid,
          size: CoreIconSize.size20,
        ),
      ),
    );

    final chipBody = Padding(
      padding: const EdgeInsets.only(left: CoreSpacing.space3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ExcludeSemantics(
              child: Text(
                label,
                style: typography.bodyMediumSemiBold.copyWith(
                  color: colors.textDark,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ),
          if (remove != null) ...[
            const SizedBox(width: CoreSpacing.space2),
            if (wholeChipRemoves)
              // The whole chip is the tap target; the icon is decorative.
              ExcludeSemantics(
                child: KeyedSubtree(
                  key: CoreInputChip.removeButtonKey,
                  child: removeIcon,
                ),
              )
            else
              Semantics(
                label: effectiveRemoveLabel,
                button: true,
                child: tapTarget(
                  key: CoreInputChip.removeButtonKey,
                  child: removeIcon,
                ),
              ),
          ],
        ],
      ),
    );

    // The chip's own Material draws the fill and border, and gives the label
    // a text style when no Material is above the chip.
    final fill = Material(
      key: CoreInputChip.fillKey,
      // Material would fade the border in over 200 ms while the fill flips at
      // once; both change on the same frame instead.
      animationDuration: Duration.zero,
      color: _isPressed ? colors.pageBackground : colors.chipGrey,
      shape: RoundedRectangleBorder(
        borderRadius: chipRadius,
        side: _borderFor(colors),
      ),
      child: wholeChipRemoves
          ? tapTarget(
              // The whole chip is the tap target here, so it carries the 48 dp
              // Android/iOS minimum tap-target height itself rather than
              // inheriting it from the close icon's constraints.
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(minHeight: CoreSpacing.space12),
                child: chipBody,
              ),
            )
          : chipBody,
    );

    if (wholeChipRemoves) {
      return Semantics(
        label: effectiveRemoveLabel,
        button: true,
        container: true,
        child: fill,
      );
    }

    return Semantics(
      label: label,
      container: true,
      child: fill,
    );
  }
}
